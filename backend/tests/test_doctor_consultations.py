import os
import sys
import unittest
from pathlib import Path
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import doctor_consultations as consultation_api


class _FakeAuth:
    def __init__(self, uid):
        self._uid = uid

    def verify_id_token(self, _token, check_revoked=True):
        return {"uid": self._uid}


class _UnexpectedDatabase:
    def collection(self, _name):
        raise AssertionError("Unauthorized requests must not access Firestore")


class _EmptyEligibilityQuery:
    def where(self, _field, _operator, _value):
        return self

    def stream(self):
        return iter(())


class _EligibilityDatabase:
    def collection(self, name):
        if name != "consultation_requests":
            raise AssertionError("Eligibility must be checked before assignment")
        return _EmptyEligibilityQuery()


class DoctorConsultationRouteTests(unittest.TestCase):
    def setUp(self):
        from flask import Flask

        app = Flask(__name__)
        app.register_blueprint(consultation_api.doctor_consultations)
        self.client = app.test_client()

    def test_username_is_normalized_and_restricted(self):
        self.assertEqual(consultation_api.normalize_username("  Dr.Smith_4 "), "dr.smith_4")
        self.assertIsNone(consultation_api.normalize_username("ab"))
        self.assertIsNone(consultation_api.normalize_username("user name"))
        self.assertIsNone(consultation_api.normalize_username(None))

    def test_doctor_username_uses_the_same_auth_alias_format(self):
        username = consultation_api.normalize_username("Doctor_1")
        self.assertEqual(
            consultation_api.doctor_login_email(username),
            "doctor_1@doctors.misrakchora.invalid",
        )

    def test_deactivation_pending_doctors_are_not_assigned_new_consultations(self):
        self.assertTrue(consultation_api._doctor_available({"active": True}))
        self.assertFalse(
            consultation_api._doctor_available(
                {"active": True, "deactivationPending": True}
            )
        )
        self.assertFalse(consultation_api._doctor_available({"active": False}))

    def test_patient_consultation_creation_requires_authentication(self):
        response = self.client.post(
            "/api/consultations",
            json={
                "departmentId": "general",
                "type": "text_chat",
                "message": "I need help",
            },
        )
        self.assertEqual(response.status_code, 401)
        self.assertEqual(response.get_json()["error"], "authentication_required")

    def test_only_configured_ict_uid_can_open_doctor_management(self):
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(_FakeAuth("other-user"), _UnexpectedDatabase()),
            ):
                response = self.client.get(
                    "/api/ict/doctors",
                    headers={"Authorization": "Bearer test-token"},
                )
        self.assertEqual(response.status_code, 403)
        self.assertEqual(response.get_json()["error"], "ict_admin_required")

    def test_doctor_management_fails_closed_without_ict_bootstrap(self):
        with patch.dict(os.environ, {}, clear=True):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(_FakeAuth("ict-owner"), _UnexpectedDatabase()),
            ):
                response = self.client.get(
                    "/api/ict/doctors",
                    headers={"Authorization": "Bearer test-token"},
                )
        self.assertEqual(response.status_code, 503)
        self.assertEqual(response.get_json()["error"], "ict_admin_not_configured")

    def test_patient_without_approved_eligibility_cannot_start_consultation(self):
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("patient-1"), _EligibilityDatabase()),
        ):
            response = self.client.post(
                "/api/consultations",
                headers={"Authorization": "Bearer test-token"},
                json={
                    "departmentId": "general",
                    "type": "text_chat",
                    "message": "I need help",
                },
            )
        self.assertEqual(response.status_code, 403)
        self.assertEqual(
            response.get_json()["error"],
            "consultation_access_not_approved",
        )

    def test_doctor_identity_cannot_create_patient_consultation(self):
        doctor_auth = _FakeAuth("doctor-1")
        doctor_auth.verify_id_token = lambda _token, check_revoked=True: {
            "uid": "doctor-1",
            "doctor": True,
        }
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(doctor_auth, _UnexpectedDatabase()),
        ):
            response = self.client.post(
                "/api/consultations",
                headers={"Authorization": "Bearer test-token"},
                json={
                    "departmentId": "general",
                    "type": "text_chat",
                    "message": "I need help",
                },
            )
        self.assertEqual(response.status_code, 403)
        self.assertEqual(response.get_json()["error"], "patient_account_required")


if __name__ == "__main__":
    unittest.main()
