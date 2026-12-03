import json
import os
import sys
import unittest
from io import BytesIO
from pathlib import Path
from unittest.mock import Mock, patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import main


class ConsultationEndpointTests(unittest.TestCase):
    def setUp(self):
        self.client = main.app.test_client()
        self.client.environ_base["REMOTE_ADDR"] = (
            f"127.0.0.{(id(self) % 254) + 1}"
        )
        self.environment = patch.dict(
            os.environ,
            {
                "CONSULTATION_ENABLED": "true",
                "FIRESTORE_TTL_ENABLED": "true",
                "FIREBASE_SERVICE_ACCOUNT_JSON": '{"project_id":"test-project"}',
                "FIREBASE_APP_CHECK_SITE_KEY": "test-site-key",
                "FIREBASE_STORAGE_BUCKET": "private-test-bucket",
                "CONSULTATION_PAYMENT_INSTRUCTIONS": "Hospital payment desk",
            },
            clear=False,
        )
        self.environment.start()
        self.addCleanup(self.environment.stop)

    def test_config_stays_disabled_until_storage_and_ttl_are_configured(self):
        with patch.dict(os.environ, {"FIRESTORE_TTL_ENABLED": "false"}):
            response = self.client.get("/api/consultation-config")
        self.assertFalse(response.json["intake_enabled"])
        self.assertFalse(response.json["private_wing_enabled"])
        self.assertEqual(response.json["payment_instructions"], "")

    def test_rejects_missing_eligibility_id_without_writing(self):
        with patch("consultations._verify_app_check", return_value=True):
            response = self.client.post(
                "/api/consultations",
                json={
                    "name": "Test Patient",
                    "phone": "0912345678",
                    "symptoms": "I have had a headache for two days.",
                    "preferred_contact": "phone",
                    "patient_category": "defense_member",
                    "consent": True,
                },
            )
        self.assertEqual(response.status_code, 400)
        self.assertIn("ID/card", response.json["error"])

    def test_creates_free_request_for_manual_review(self):
        document = Mock()
        collection = Mock()
        collection.document.return_value = document
        database = Mock()
        database.collection.return_value = collection

        with (
            patch("consultations._verify_app_check", return_value=True),
            patch("consultations._firestore_client", return_value=database),
        ):
            response = self.client.post(
                "/api/consultations",
                json={
                    "name": "Test Patient",
                    "phone": "+251912345678",
                    "symptoms": "I have had a headache for two days.",
                    "preferred_contact": "phone",
                    "patient_category": "defense_member",
                    "verification_id": "DF-12345",
                    "consent": True,
                },
            )

        self.assertEqual(response.status_code, 201)
        saved = document.create.call_args.args[0]
        self.assertEqual(saved["verification_status"], "pending_manual_verification")
        self.assertEqual(saved["verification_id"], "DF-12345")
        self.assertEqual(saved["retention_days"], 90)
        self.assertIn("expires_at", saved)

    def test_accepts_family_sponsor_and_relationship_instead_of_card(self):
        document = Mock()
        database = Mock()
        database.collection.return_value.document.return_value = document
        with (
            patch("consultations._verify_app_check", return_value=True),
            patch("consultations._firestore_client", return_value=database),
        ):
            response = self.client.post(
                "/api/consultations",
                json={
                    "name": "Test Patient",
                    "phone": "0912345678",
                    "symptoms": "I have had a headache for two days.",
                    "preferred_contact": "sms",
                    "patient_category": "military_family",
                    "sponsor_id": "DF-12345",
                    "relationship_note": "Spouse",
                    "consent": True,
                },
            )
        self.assertEqual(response.status_code, 201)
        saved = document.create.call_args.args[0]
        self.assertEqual(saved["sponsor_id"], "DF-12345")
        self.assertEqual(saved["relationship_note"], "Spouse")

    def test_private_wing_requires_payment_reference_or_receipt(self):
        with patch("consultations._verify_app_check", return_value=True):
            response = self.client.post(
                "/api/consultations",
                json={
                    "name": "Test Patient",
                    "phone": "0912345678",
                    "symptoms": "I have had a headache for two days.",
                    "preferred_contact": "whatsapp",
                    "patient_category": "private_wing",
                    "consent": True,
                },
            )
        self.assertEqual(response.status_code, 400)
        self.assertIn("payment reference", response.json["error"])

    def test_private_request_receipt_is_stored_in_private_bucket(self):
        blob = Mock()
        bucket = Mock()
        bucket.blob.return_value = blob
        document = Mock()
        database = Mock()
        database.collection.return_value.document.return_value = document
        payload = {
            "name": "Test Patient",
            "phone": "0912345678",
            "symptoms": "I have had a headache for two days.",
            "preferred_contact": "phone",
            "patient_category": "private_wing",
            "consent": True,
        }

        with patch("consultations._verify_app_check", return_value=True):
            with patch("consultations._storage_bucket", return_value=bucket):
                with patch("consultations._firestore_client", return_value=database):
                    response = self.client.post(
                        "/api/consultations",
                        data={
                            "payload": json.dumps(payload),
                            "receipt": (
                                BytesIO(b"\x89PNG\r\n\x1a\nreceipt"),
                                "receipt.png",
                            ),
                        },
                        content_type="multipart/form-data",
                    )

        self.assertEqual(response.status_code, 201)
        blob.upload_from_string.assert_called_once()
        saved = document.create.call_args.args[0]
        self.assertTrue(saved["receipt_object"].startswith("consultation-receipts/"))
        self.assertNotIn("receipt_url", saved)

    def test_rejects_receipt_that_is_not_an_image(self):
        with patch("consultations._verify_app_check", return_value=True):
            response = self.client.post(
                "/api/consultations",
                data={
                    "payload": '{"name":"Test Patient"}',
                    "receipt": (BytesIO(b"not an image"), "receipt.png"),
                },
                content_type="multipart/form-data",
            )
        self.assertEqual(response.status_code, 400)
        self.assertIn("valid JPEG", response.json["error"])

    def test_rejects_unapproved_origin(self):
        response = self.client.post(
            "/api/consultations",
            json={},
            headers={
                "Origin": "https://untrusted.example",
                "X-Firebase-AppCheck": "token",
            },
        )
        self.assertEqual(response.status_code, 403)

    def test_requires_an_app_check_token(self):
        response = self.client.post(
            "/api/consultations",
            json={},
        )
        self.assertEqual(response.status_code, 401)


if __name__ == "__main__":
    unittest.main()
