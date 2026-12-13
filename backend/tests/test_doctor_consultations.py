import hashlib
import os
import sys
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import doctor_consultations as consultation_api


class _FakeAuth:
    def __init__(self, uid, custom_claims=None):
        self._uid = uid
        self.custom_claims = custom_claims or {}

    def verify_id_token(self, _token, check_revoked=True):
        return {"uid": self._uid, **self.custom_claims}

    def get_user(self, uid):
        return SimpleNamespace(
            uid=uid,
            custom_claims=dict(self.custom_claims),
            display_name="Test account",
        )

    def set_custom_user_claims(self, _uid, claims):
        self.custom_claims = dict(claims)

    def create_user(self, email, password, display_name):
        return SimpleNamespace(
            uid="created-doctor",
            email=email,
            custom_claims={},
            display_name=display_name,
            password=password,
        )

    def delete_user(self, _uid):
        return None


class _FakeStaffAuth(_FakeAuth):
    def __init__(
        self,
        uid,
        staff_email,
        custom_claims=None,
        account_claims=None,
    ):
        super().__init__(uid)
        self.staff_email = staff_email
        self.custom_claims = custom_claims or {}
        self.account = SimpleNamespace(
            uid="staff-user",
            email=self.staff_email,
            display_name="Test staff member",
            custom_claims=dict(
                self.custom_claims if account_claims is None else account_claims
            ),
            password=None,
        )

    def get_user_by_email(self, email):
        if email != self.staff_email:
            raise _FakeUserNotFound(email)
        return self.account

    def set_custom_user_claims(self, uid, claims):
        self.custom_claims = dict(claims)
        if uid == self.account.uid:
            self.account.custom_claims = dict(claims)

    def create_user(self, email, password):
        self.staff_email = email
        self.account = SimpleNamespace(
            uid="created-unit-user",
            email=email,
            display_name="",
            custom_claims={},
            password=password,
        )
        return self.account

    def update_user(self, uid, password):
        if uid != self.account.uid:
            raise AssertionError("Unexpected user update")
        self.account.password = password
        return self.account


class _FakeUserNotFound(Exception):
    pass


class _FakeDocument:
    def __init__(self, document_id, data=None):
        self.id = document_id
        self.data = data
        self.exists = data is not None

    def to_dict(self):
        return dict(self.data or {})

    def get(self):
        return self

    def create(self, data):
        if self.exists:
            raise RuntimeError("Document already exists")
        self.data = dict(data)
        self.exists = True

    def set(self, data):
        self.data = dict(data)
        self.exists = True

    def update(self, data):
        self.data.update(data)
        self.exists = True

    def delete(self):
        self.data = None
        self.exists = False


class _FakeCollection:
    def __init__(self):
        self.documents = {}

    def document(self, document_id):
        if document_id not in self.documents:
            self.documents[document_id] = _FakeDocument(document_id)
        return self.documents[document_id]

    def stream(self):
        return iter(self.documents.values())

    def where(self, _field, _operator, _value):
        return self


class _FakeTransaction:
    def get(self, reference):
        return reference.get()

    def update(self, reference, data):
        reference.update(data)

    def create(self, reference, data):
        reference.create(data)

    def set(self, reference, data):
        reference.set(data)

    def commit(self):
        return None


class _FakeAdminDatabase:
    def __init__(self):
        self.collections = {}

    def collection(self, name):
        if name not in self.collections:
            self.collections[name] = _FakeCollection()
        return self.collections[name]

    def transaction(self):
        return _FakeTransaction()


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


class _EmptyDoctorCollection:
    def stream(self):
        return iter(())


class _DoctorManagementDatabase:
    def collection(self, name):
        if name != "doctors":
            raise AssertionError("Doctor management should list doctor records")
        return _EmptyDoctorCollection()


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

    def test_configured_ict_uid_can_open_doctor_management(self):
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(_FakeAuth("ict-owner"), _DoctorManagementDatabase()),
            ):
                response = self.client.get(
                    "/api/ict/doctors",
                    headers={"Authorization": "Bearer test-token"},
                )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json(), {"doctors": []})

    def test_ict_admin_can_create_department_with_bilingual_locations(self):
        database = _FakeAdminDatabase()
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(_FakeAuth("ict-owner"), database),
            ):
                response = self.client.post(
                    "/api/ict/departments",
                    headers={"Authorization": "Bearer test-token"},
                    json={
                        "id": "emergency",
                        "name_en": "Emergency",
                        "name_am": "ድንገተኛ",
                        "description_en": "Emergency care",
                        "description_am": "የድንገተኛ እርዳታ",
                        "location_en": "Ground floor",
                        "location_am": "የመሬት ወለል",
                    },
                )
        self.assertEqual(response.status_code, 201)
        self.assertEqual(response.get_json()["location_en"], "Ground floor")
        self.assertEqual(
            database.collection("departments")
            .document("emergency")
            .data["location_am"],
            "የመሬት ወለል",
        )

    def test_department_cannot_be_created_without_both_locations(self):
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(_FakeAuth("ict-owner"), _FakeAdminDatabase()),
            ):
                response = self.client.post(
                    "/api/ict/departments",
                    headers={"Authorization": "Bearer test-token"},
                    json={
                        "id": "emergency",
                        "name_en": "Emergency",
                        "name_am": "ድንገተኛ",
                        "location_en": "Ground floor",
                    },
                )
        self.assertEqual(response.status_code, 400)
        self.assertEqual(
            response.get_json()["error"],
            "invalid_department_details",
        )

    def test_ict_admin_department_listing_returns_bilingual_locations(self):
        database = _FakeAdminDatabase()
        database.collection("departments").document("emergency").create(
            {
                "name_en": "Emergency",
                "name_am": "ድንገተኛ",
                "location_en": "Ground floor",
                "location_am": "የመሬት ወለል",
                "active": True,
            }
        )
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(_FakeAuth("ict-owner"), database),
            ):
                response = self.client.get(
                    "/api/ict/departments",
                    headers={"Authorization": "Bearer test-token"},
                )
        self.assertEqual(response.status_code, 200)
        department = response.get_json()["departments"][0]
        self.assertEqual(department["id"], "emergency")
        self.assertEqual(department["location_en"], "Ground floor")
        self.assertEqual(department["location_am"], "የመሬት ወለል")

    def test_patient_new_private_registration_creates_pending_request(self):
        database = _FakeAdminDatabase()
        auth_client = _FakeAuth("patient-1")
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(auth_client, database),
        ):
            with patch.object(
                consultation_api.firestore,
                "transactional",
                side_effect=lambda function: function,
            ):
                with patch.object(
                    consultation_api,
                    "_send_finance_payment_notification",
                    return_value="sent",
                ) as send_notification:
                    response = self.client.post(
                        "/api/patient/eligibility",
                        headers={"Authorization": "Bearer test-token"},
                        json=self._private_patient_payload("TX-123"),
                    )

        self.assertEqual(response.status_code, 201)
        card_number = response.get_json()["cardNumber"]
        profile = (
            database.collection("patient_profiles")
            .document(card_number)
            .data
        )
        self.assertEqual(profile["category"], "private_patient")
        request = (
            database.collection("consultation_requests")
            .document(response.get_json()["requestId"])
            .data
        )
        self.assertEqual(request["status"], "pending")
        self.assertEqual(request["paymentReference"], "TX-123")
        self.assertEqual(response.get_json()["financeNotificationStatus"], "sent")
        send_notification.assert_called_once_with(
            database, response.get_json()["requestId"]
        )
        claim = database.collection("payment_reference_claims").document(
            consultation_api._payment_reference_fingerprint("TX-123")
        )
        self.assertTrue(claim.exists)

    def _private_patient_payload(self, payment_reference):
        return {
            "category": "private_patient",
            "formLanguage": "both",
            "paymentReference": payment_reference,
            "patientData": {
                "fullNameEn": "Demo Patient",
                "fullNameAm": "የሙከራ ታካሚ",
                "age": 30,
                "gender": "female",
                "regionEn": "Addis Ababa",
                "regionAm": "አዲስ አበባ",
                "zoneEn": "Central",
                "zoneAm": "መሀል",
                "woredaEn": "Woreda 1",
                "woredaAm": "ወረዳ 1",
                "kebeleEn": "Kebele 1",
                "kebeleAm": "ቀበሌ 1",
                "phone": "+251911111111",
            },
        }

    def test_payment_reference_cannot_be_reused_after_submission(self):
        database = _FakeAdminDatabase()
        with patch.object(
            consultation_api.firestore,
            "transactional",
            side_effect=lambda function: function,
        ):
            with patch.object(
                consultation_api,
                "_send_finance_payment_notification",
                return_value="sent",
            ) as send_notification:
                with patch.object(
                    consultation_api,
                    "_firebase_services",
                    return_value=(_FakeAuth("patient-1"), database),
                ):
                    first_response = self.client.post(
                        "/api/patient/eligibility",
                        headers={"Authorization": "Bearer test-token"},
                        json=self._private_patient_payload("  AbC-123  "),
                    )
                with patch.object(
                    consultation_api,
                    "_firebase_services",
                    return_value=(_FakeAuth("patient-2"), database),
                ):
                    second_response = self.client.post(
                        "/api/patient/eligibility",
                        headers={"Authorization": "Bearer test-token"},
                        json=self._private_patient_payload("abc-123"),
                    )

        self.assertEqual(first_response.status_code, 201)
        self.assertEqual(second_response.status_code, 409)
        self.assertEqual(
            second_response.get_json()["error"],
            "payment_reference_already_used",
        )
        self.assertEqual(
            len(list(database.collection("consultation_requests").stream())),
            1,
        )
        self.assertEqual(
            len(list(database.collection("patient_profiles").stream())),
            1,
        )
        send_notification.assert_called_once()

    def test_legacy_payment_reference_cannot_be_reused(self):
        database = _FakeAdminDatabase()
        database.collection("consultation_requests").document("legacy").create(
            {
                "category": "private_patient",
                "paymentReference": "OLD-REF",
            }
        )
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("patient-2"), database),
        ):
            response = self.client.post(
                "/api/patient/eligibility",
                headers={"Authorization": "Bearer test-token"},
                json=self._private_patient_payload("OLD-REF"),
            )
        self.assertEqual(response.status_code, 409)
        self.assertEqual(
            response.get_json()["error"],
            "payment_reference_already_used",
        )

    def test_finance_can_register_and_remove_push_installation(self):
        database = _FakeAdminDatabase()
        fid = "firebase-installation-id-finance-123456"
        installation_id = hashlib.sha256(fid.encode("utf-8")).hexdigest()
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("finance-1", {"finance": True}), database),
        ):
            response = self.client.post(
                "/api/finance/notifications/installation",
                headers={"Authorization": "Bearer test-token"},
                json={"fid": fid},
            )
            self.assertEqual(response.status_code, 200)
            self.assertTrue(
                database.collection("finance_push_installations")
                .document(installation_id)
                .exists
            )
            delete_response = self.client.delete(
                "/api/finance/notifications/installation",
                headers={"Authorization": "Bearer test-token"},
                json={"fid": fid},
            )
        self.assertEqual(delete_response.status_code, 200)
        self.assertFalse(
            database.collection("finance_push_installations")
            .document(installation_id)
            .exists
        )

    def test_non_finance_cannot_register_push_installation(self):
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(
                _FakeAuth("pharmacy-1", {"pharmacy": True}),
                _UnexpectedDatabase(),
            ),
        ):
            response = self.client.post(
                "/api/finance/notifications/installation",
                headers={"Authorization": "Bearer test-token"},
                json={"fid": "firebase-installation-id-finance-123456"},
            )
        self.assertEqual(response.status_code, 403)
        self.assertEqual(response.get_json()["error"], "finance_role_required")

    def test_finance_push_uses_generic_payment_notification(self):
        database = _FakeAdminDatabase()
        fid = "firebase-installation-id-finance-123456"
        database.collection("finance_push_installations").document("install-1").create(
            {"fid": fid}
        )
        send_result = SimpleNamespace(
            success_count=1,
            responses=[SimpleNamespace(success=True, exception=None)],
        )
        with self.client.application.app_context():
            with patch.object(
                consultation_api.messaging,
                "send_each_for_multicast",
                return_value=send_result,
            ) as send_message:
                status = consultation_api._send_finance_payment_notification(
                    database,
                    "request-1",
                )
        self.assertEqual(status, "sent")
        message = send_message.call_args.args[0]
        self.assertEqual(message.data["type"], "payment_verification")
        self.assertEqual(message.data["requestId"], "request-1")
        self.assertEqual(
            message.notification.title,
            "Payment verification needed",
        )
        self.assertNotIn(fid, message.notification.body)
        self.assertEqual(message.fids, [fid])

    def test_finance_role_removal_clears_registered_push_installations(self):
        auth_client = _FakeStaffAuth(
            "ict-owner",
            "finance@example.com",
            {"finance": True},
        )
        database = _FakeAdminDatabase()
        installation = database.collection(
            "finance_push_installations"
        ).document("installation-1")
        installation.create(
            {"uid": "staff-user", "fid": "firebase-installation-id-123456"}
        )
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(auth_client, database),
            ):
                response = self.client.post(
                    "/api/ict/unit-roles",
                    headers={"Authorization": "Bearer test-token"},
                    json={
                        "email": "finance@example.com",
                        "role": "finance",
                        "enabled": False,
                    },
                )
        self.assertEqual(response.status_code, 200)
        self.assertFalse(installation.exists)

    def test_invalid_fcm_installation_is_removed_after_send(self):
        database = _FakeAdminDatabase()
        fid = "firebase-installation-id-finance-123456"
        installation_id = hashlib.sha256(fid.encode("utf-8")).hexdigest()
        installation = database.collection(
            "finance_push_installations"
        ).document(installation_id)
        installation.create({"fid": fid})
        send_result = SimpleNamespace(
            success_count=0,
            responses=[
                SimpleNamespace(
                    success=False,
                    exception=consultation_api.exceptions.InvalidArgumentError(
                        "Invalid FID"
                    ),
                )
            ],
        )
        with self.client.application.app_context():
            with patch.object(
                consultation_api.messaging,
                "send_each_for_multicast",
                return_value=send_result,
            ):
                status = consultation_api._send_finance_payment_notification(
                    database,
                    "request-1",
                )
        self.assertEqual(status, "failed")
        self.assertFalse(installation.exists)

    def test_patient_mixed_language_form_is_rejected(self):
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("patient-1"), _FakeAdminDatabase()),
        ):
            response = self.client.post(
                "/api/patient/eligibility",
                headers={"Authorization": "Bearer test-token"},
                json={
                    "category": "private_patient",
                    "formLanguage": "en",
                    "paymentReference": "TX-123",
                    "patientData": {
                        "fullNameEn": "Demo Patient",
                        "fullNameAm": "የሙከራ ታካሚ",
                        "age": 30,
                        "gender": "female",
                        "regionEn": "Addis Ababa",
                        "zoneEn": "Central",
                        "woredaEn": "Woreda 1",
                        "kebeleEn": "Kebele 1",
                        "phone": "+251911111111",
                    },
                },
            )

        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.get_json()["error"], "invalid_patient_details")

    def test_patient_card_lookup_creates_approved_request(self):
        database = _FakeAdminDatabase()
        database.collection("patient_profiles").document("12345678").create(
            {
                "uid": "old-patient",
                "category": "civil_service_staff",
                "cardNumber": "12345678",
                "formLanguage": "en",
                "profile": {
                    "formLanguage": "en",
                    "fullNameEn": "Demo Civil Staff",
                    "phone": "+251911111111",
                },
            }
        )
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("patient-1"), database),
        ):
            response = self.client.post(
                "/api/patient/card-lookup",
                headers={"Authorization": "Bearer test-token"},
                json={
                    "category": "civil_service_staff",
                    "cardNumber": "12345678",
                },
            )

        self.assertEqual(response.status_code, 200)
        request = (
            database.collection("consultation_requests")
            .document(response.get_json()["requestId"])
            .data
        )
        self.assertEqual(request["status"], "approved")
        self.assertEqual(request["eligibilityCard"], "12345678")

    def test_patient_eligibility_status_uses_backend_admin_read(self):
        database = _FakeAdminDatabase()
        database.collection("consultation_requests").document("request-1").create(
            {
                "uid": "patient-1",
                "status": "pending",
                "category": "private_patient",
                "paymentStatus": "pending",
                "patientCardNumber": "12345678",
            }
        )
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("patient-1"), database),
        ):
            response = self.client.get(
                "/api/patient/eligibility/status",
                headers={"Authorization": "Bearer test-token"},
            )

        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["status"], "pending")
        self.assertEqual(response.get_json()["cardNumber"], "12345678")

    def test_patient_opd_options_only_include_active_doctor_departments(self):
        database = _FakeAdminDatabase()
        database.collection("consultation_requests").document("r1").create(
            {"uid": "patient-1", "status": "approved"}
        )
        database.collection("departments").document("opd_1").create(
            {"name_en": "OPD 1", "active": True}
        )
        database.collection("departments").document("laboratory").create(
            {"name_en": "Laboratory", "active": True}
        )
        database.collection("doctors").document("doctor-1").create(
            {
                "active": True,
                "displayName": "Demo Doctor",
                "departmentIds": ["opd_1"],
            }
        )
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("patient-1"), database),
        ):
            response = self.client.get(
                "/api/patient/opd-options",
                headers={"Authorization": "Bearer test-token"},
            )

        self.assertEqual(response.status_code, 200)
        options = response.get_json()["options"]
        self.assertEqual([option["id"] for option in options], ["opd_1"])
        self.assertEqual(options[0]["doctors"][0]["displayName"], "Demo Doctor")

    def test_ict_admin_creates_doctor_from_specialty_not_department_list(self):
        database = _FakeAdminDatabase()
        database.collection("departments").document("opd").create(
            {"name_en": "OPD", "active": True}
        )
        auth_client = _FakeAuth("ict-owner")
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(auth_client, database),
            ):
                with patch.object(
                    consultation_api.firestore,
                    "transactional",
                    side_effect=lambda function: function,
                ):
                    response = self.client.post(
                        "/api/ict/doctors",
                        headers={"Authorization": "Bearer test-token"},
                        json={
                            "username": "demo-doctor",
                            "temporaryPassword": "a-strong-password",
                            "displayName": "Demo Doctor",
                            "licenseNumber": "LIC-123",
                            "specialty": "general_practitioner",
                        },
                    )

        self.assertEqual(response.status_code, 201)
        profile = (
            database.collection("doctors")
            .document("created-doctor")
            .data
        )
        self.assertEqual(profile["specialty"], "general_practitioner")
        self.assertEqual(profile["departmentIds"], ["opd"])
        self.assertEqual(
            response.get_json()["specialty"],
            "general_practitioner",
        )

    def test_ict_admin_rejects_unknown_doctor_specialty(self):
        auth_client = _FakeAuth("ict-owner")
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(auth_client, _FakeAdminDatabase()),
            ):
                response = self.client.post(
                    "/api/ict/doctors",
                    headers={"Authorization": "Bearer test-token"},
                    json={
                        "username": "demo-doctor",
                        "temporaryPassword": "a-strong-password",
                        "displayName": "Demo Doctor",
                        "licenseNumber": "LIC-123",
                        "specialty": "unknown_specialty",
                    },
                )
        self.assertEqual(response.status_code, 400)
        self.assertEqual(response.get_json()["error"], "invalid_doctor_details")

    def test_ict_admin_can_review_a_pending_patient_request(self):
        database = _FakeAdminDatabase()
        request_ref = database.collection("consultation_requests").document("r1")
        request_ref.create({"status": "pending", "uid": "patient-1"})
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(_FakeAuth("ict-owner"), database),
            ):
                with patch.object(
                    consultation_api.firestore,
                    "transactional",
                    side_effect=lambda function: function,
                ):
                    response = self.client.patch(
                        "/api/ict/consultation-requests/r1",
                        headers={"Authorization": "Bearer test-token"},
                        json={"status": "approved"},
                    )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(request_ref.data["status"], "approved")
        self.assertEqual(request_ref.data["reviewerUid"], "ict-owner")

    def test_ict_admin_can_set_staff_claim_without_removing_existing_claims(self):
        staff_auth = _FakeStaffAuth(
            "ict-owner",
            "clinician@example.com",
            {"department": "general"},
        )
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(staff_auth, _FakeAdminDatabase()),
            ):
                response = self.client.post(
                    "/api/ict/staff-claims",
                    headers={"Authorization": "Bearer test-token"},
                    json={"email": "Clinician@example.com", "enabled": True},
                )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            staff_auth.custom_claims,
            {"department": "general", "staff": True},
        )

    def test_ict_admin_can_refresh_active_doctor_claims(self):
        database = _FakeAdminDatabase()
        database.collection("doctors").document("doctor-1").create(
            {"active": True}
        )
        doctor_auth = _FakeStaffAuth(
            "ict-owner",
            "unused@example.com",
            {"staff": True},
        )
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(doctor_auth, database),
            ):
                response = self.client.post(
                    "/api/ict/doctors/doctor-1/refresh-claims",
                    headers={"Authorization": "Bearer test-token"},
                    json={},
                )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            doctor_auth.custom_claims,
            {"staff": True, "doctor": True, "role": "doctor"},
        )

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

    def test_unit_and_ict_admin_accounts_cannot_create_patient_consultations(self):
        for uid, claims in (
            ("pharmacy-1", {"pharmacy": True}),
            ("ict-owner", {"ict_admin": True}),
        ):
            with self.subTest(uid=uid):
                with patch.object(
                    consultation_api,
                    "_firebase_services",
                    return_value=(_FakeAuth(uid, claims), _UnexpectedDatabase()),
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
                    "patient_account_required",
                )

    def test_session_reports_conflicting_unit_roles(self):
        auth_client = _FakeAuth(
            "staff-1",
            {"doctor": True, "pharmacy": True, "staff": True},
        )
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(auth_client, _UnexpectedDatabase()),
            ):
                response = self.client.get(
                    "/api/session",
                    headers={"Authorization": "Bearer test-token"},
                )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json()["unitRoles"], ["doctor", "pharmacy"])
        self.assertTrue(response.get_json()["roleConflict"])
        self.assertTrue(response.get_json()["staff"])

    def test_session_installs_configured_ict_admin_claim(self):
        auth_client = _FakeAuth("ict-owner")
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(auth_client, _UnexpectedDatabase()),
            ):
                response = self.client.get(
                    "/api/session",
                    headers={"Authorization": "Bearer test-token"},
                )
        self.assertEqual(response.status_code, 200)
        self.assertTrue(response.get_json()["ictAdmin"])
        self.assertTrue(response.get_json()["refreshToken"])
        self.assertEqual(auth_client.custom_claims, {"ict_admin": True})

    def test_session_requires_an_active_profile_for_doctor_access(self):
        database = _FakeAdminDatabase()
        database.collection("doctors").document("doctor-1").create(
            {"active": False}
        )
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(
                _FakeAuth("doctor-1", {"doctor": True}),
                database,
            ),
        ):
            response = self.client.get(
                "/api/session",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 200)
        self.assertFalse(response.get_json()["doctorActive"])

    def test_card_room_can_review_requests_without_ict_admin_uid(self):
        auth_client = _FakeAuth("card-room-user", {"card_room": True})
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(auth_client, _FakeAdminDatabase()),
        ):
            response = self.client.get(
                "/api/staff/consultation-requests",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.get_json(), {"requests": []})

    def test_private_patient_request_cannot_be_approved_before_payment(self):
        database = _FakeAdminDatabase()
        request_ref = database.collection("consultation_requests").document("private-1")
        request_ref.create(
            {
                "status": "pending",
                "category": "private_patient",
                "paymentReference": "REF-123",
                "paymentStatus": "pending",
            }
        )
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(_FakeAuth("ict-owner"), database),
            ):
                with patch.object(
                    consultation_api.firestore,
                    "transactional",
                    side_effect=lambda function: function,
                ):
                    response = self.client.patch(
                        "/api/ict/consultation-requests/private-1",
                        headers={"Authorization": "Bearer test-token"},
                        json={"status": "approved"},
                    )
        self.assertEqual(response.status_code, 409)
        self.assertEqual(response.get_json()["error"], "payment_not_verified")
        self.assertEqual(request_ref.data["status"], "pending")

    def test_finance_endpoint_returns_only_payment_fields(self):
        database = _FakeAdminDatabase()
        database.collection("consultation_requests").document("private-1").create(
            {
                "category": "private_patient",
                "paymentReference": "REF-123",
                "paymentStatus": "pending",
                "userName": "Patient name",
                "userEmail": "patient@example.com",
                "contactPhone": "123456789",
            }
        )
        database.collection("consultation_requests").document("other-1").create(
            {
                "category": "military_member",
                "paymentReference": "SHOULD-NOT-LEAK",
                "paymentStatus": "pending",
                "userName": "Other patient",
            }
        )
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("finance-1", {"finance": True}), database),
        ):
            response = self.client.get(
                "/api/finance/payment-verifications",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            response.get_json()["verifications"],
            [
                {
                    "requestId": "private-1",
                    "paymentReference": "REF-123",
                    "amount": None,
                    "status": "pending",
                }
            ],
        )

    def test_finance_route_rejects_non_finance_claims(self):
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("pharmacy-1", {"pharmacy": True}), _UnexpectedDatabase()),
        ):
            response = self.client.get(
                "/api/finance/payment-verifications",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 403)
        self.assertEqual(response.get_json()["error"], "finance_role_required")

    def test_unit_order_list_filters_assignee_and_private_fields(self):
        database = _FakeAdminDatabase()
        orders = database.collection("pharmacy_orders")
        orders.document("safe-1").create(
            {
                "orderId": "safe-1",
                "assignedUid": "pharmacy-1",
                "patientCode": "MC-1234ABCD",
                "medicine": "Example medicine",
                "dose": "1 tablet",
                "frequency": "daily",
                "quantity": 3,
                "instructions": "",
                "status": "pending",
            }
        )
        orders.document("unsafe-1").create(
            {
                "orderId": "unsafe-1",
                "assignedUid": "pharmacy-1",
                "patientCode": "MC-9999ABCD",
                "medicine": "Private",
                "userName": "Patient name",
                "status": "pending",
            }
        )
        orders.document("other-user").create(
            {
                "orderId": "other-user",
                "assignedUid": "another-pharmacy",
                "patientCode": "MC-0000ABCD",
                "medicine": "Other",
                "status": "pending",
            }
        )
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(
                _FakeAuth("pharmacy-1", {"pharmacy": True}),
                database,
            ),
        ):
            response = self.client.get(
                "/api/unit/orders?unit=pharmacy",
                headers={"Authorization": "Bearer test-token"},
            )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(len(response.get_json()["orders"]), 1)
        self.assertEqual(
            response.get_json()["orders"][0]["orderId"],
            "safe-1",
        )
        self.assertNotIn("userName", response.get_json()["orders"][0])

    def test_finance_can_record_verified_amount_from_receipt(self):
        database = _FakeAdminDatabase()
        request_ref = database.collection("consultation_requests").document("private-1")
        request_ref.create(
            {
                "category": "private_patient",
                "paymentReference": "REF-123",
                "paymentStatus": "pending",
                "status": "pending",
                "userName": "Patient name",
            }
        )
        with patch.object(
            consultation_api,
            "_firebase_services",
            return_value=(_FakeAuth("finance-1", {"finance": True}), database),
        ):
            with patch.object(
                consultation_api.firestore,
                "transactional",
                side_effect=lambda function: function,
            ):
                response = self.client.patch(
                    "/api/finance/payment-verifications/private-1",
                    headers={"Authorization": "Bearer test-token"},
                    json={"amount": 425.5, "status": "verified"},
                )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(request_ref.data["verifiedAmount"], 425.5)
        self.assertEqual(request_ref.data["paymentStatus"], "verified")
        self.assertEqual(request_ref.data["status"], "approved")
        self.assertEqual(request_ref.data["financeReviewerUid"], "finance-1")
        self.assertNotIn("userName", response.get_json())

    def test_ict_role_assignment_replaces_only_the_operational_role(self):
        auth_client = _FakeStaffAuth(
            "ict-owner",
            "clinician@example.com",
            {"ict_admin": True},
            account_claims={"staff": True, "pharmacy": True},
        )
        database = _FakeAdminDatabase()
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(auth_client, database),
            ):
                with patch.object(
                    consultation_api.auth,
                    "UserNotFoundError",
                    _FakeUserNotFound,
                ):
                    response = self.client.post(
                        "/api/ict/unit-roles",
                        headers={"Authorization": "Bearer test-token"},
                        json={
                            "email": "Clinician@example.com",
                            "role": "lab",
                            "enabled": True,
                            "password": "a-strong-password",
                        },
                    )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(
            auth_client.custom_claims,
            {"staff": True, "lab": True},
        )
        self.assertEqual(
            database.collection("unit_users")
            .document("staff-user")
            .data["role"],
            "lab",
        )
        self.assertEqual(auth_client.account.password, "a-strong-password")

    def test_ict_unit_role_assignment_provisions_missing_email_account(self):
        auth_client = _FakeStaffAuth(
            "ict-owner",
            "ict-owner@example.com",
            {"ict_admin": True},
        )
        database = _FakeAdminDatabase()
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(auth_client, database),
            ):
                with patch.object(
                    consultation_api.auth,
                    "UserNotFoundError",
                    _FakeUserNotFound,
                ):
                    response = self.client.post(
                        "/api/ict/unit-roles",
                        headers={"Authorization": "Bearer test-token"},
                        json={
                            "email": "new.lab@example.com",
                            "role": "lab",
                            "enabled": True,
                            "password": "a-strong-password",
                        },
                    )
        self.assertEqual(response.status_code, 200)
        self.assertEqual(auth_client.account.email, "new.lab@example.com")
        self.assertEqual(auth_client.account.password, "a-strong-password")
        self.assertEqual(auth_client.account.custom_claims, {"lab": True})
        self.assertEqual(
            database.collection("unit_users")
            .document("created-unit-user")
            .data["role"],
            "lab",
        )

    def test_ict_unit_role_assignment_requires_strong_password(self):
        auth_client = _FakeStaffAuth(
            "ict-owner",
            "ict-owner@example.com",
            {"ict_admin": True},
        )
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(auth_client, _FakeAdminDatabase()),
            ):
                response = self.client.post(
                    "/api/ict/unit-roles",
                    headers={"Authorization": "Bearer test-token"},
                    json={
                        "email": "new.lab@example.com",
                        "role": "lab",
                        "enabled": True,
                        "password": "short",
                    },
                )
        self.assertEqual(response.status_code, 400)
        self.assertEqual(
            response.get_json()["error"],
            "invalid_unit_role_assignment",
        )

    def test_ict_role_assignment_is_not_open_to_unit_users(self):
        with patch.dict(os.environ, {"ICT_ADMIN_UID": "ict-owner"}):
            with patch.object(
                consultation_api,
                "_firebase_services",
                return_value=(_FakeAuth("pharmacy-1", {"pharmacy": True}), _UnexpectedDatabase()),
            ):
                response = self.client.post(
                    "/api/ict/unit-roles",
                    headers={"Authorization": "Bearer test-token"},
                    json={
                        "email": "new@example.com",
                        "role": "lab",
                        "enabled": True,
                    },
                )
        self.assertEqual(response.status_code, 403)
        self.assertEqual(response.get_json()["error"], "ict_admin_required")


if __name__ == "__main__":
    unittest.main()
