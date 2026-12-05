import json
import os
import re

import firebase_admin
from firebase_admin import auth, credentials, exceptions, firestore
from flask import Blueprint, current_app, jsonify, request
from google.auth.exceptions import DefaultCredentialsError


doctor_consultations = Blueprint("doctor_consultations", __name__)
_USERNAME_PATTERN = re.compile(r"^[a-z][a-z0-9._-]{2,31}$")
_DOCTOR_EMAIL_DOMAIN = "doctors.misrakchora.invalid"
_OPEN_STATUSES = {"open", "in_progress", "appointment_requested", "scheduled"}


def _doctor_available(data):
    return data.get("active") is True and data.get("deactivationPending") is not True


def normalize_username(value):
    if not isinstance(value, str):
        return None
    username = value.strip().lower()
    return username if _USERNAME_PATTERN.fullmatch(username) else None


def doctor_login_email(username):
    return f"{username}@{_DOCTOR_EMAIL_DOMAIN}"


def _firebase_services():
    try:
        firebase_admin.get_app()
    except ValueError:
        service_account_json = os.environ.get("FIREBASE_SERVICE_ACCOUNT_JSON", "").strip()
        project_id = (
            os.environ.get("FIREBASE_PROJECT_ID", "").strip()
            or os.environ.get("GOOGLE_CLOUD_PROJECT", "").strip()
            or os.environ.get("GCLOUD_PROJECT", "").strip()
        )
        options = {"projectId": project_id} if project_id else None
        if service_account_json:
            credential_data = json.loads(service_account_json)
            if not isinstance(credential_data, dict):
                raise ValueError("FIREBASE_SERVICE_ACCOUNT_JSON must be a JSON object")
            firebase_admin.initialize_app(
                credentials.Certificate(credential_data),
                options=options,
            )
        else:
            firebase_admin.initialize_app(
                credentials.ApplicationDefault(),
                options=options,
            )
    return auth, firestore.client()


def _request_identity():
    header = request.headers.get("Authorization", "")
    if not header.startswith("Bearer "):
        return None, None, (jsonify({"error": "authentication_required"}), 401)

    try:
        auth_client, db = _firebase_services()
    except (ValueError, OSError, RuntimeError, DefaultCredentialsError):
        current_app.logger.exception("Firebase Admin SDK is not configured")
        return None, None, (
            jsonify({"error": "identity_service_unavailable"}),
            503,
        )

    try:
        claims = auth_client.verify_id_token(header[7:].strip(), check_revoked=True)
    except (
        auth_client.InvalidIdTokenError,
        auth_client.ExpiredIdTokenError,
        auth_client.RevokedIdTokenError,
        auth_client.UserDisabledError,
    ):
        return None, None, (jsonify({"error": "invalid_authentication"}), 401)
    except exceptions.FirebaseError:
        current_app.logger.exception("Firebase token verification failed")
        return None, None, (
            jsonify({"error": "identity_service_unavailable"}),
            503,
        )

    return (auth_client, db), claims, None


def _ict_authorized(claims):
    configured_uid = os.environ.get("ICT_ADMIN_UID", "").strip()
    if not configured_uid:
        return jsonify({"error": "ict_admin_not_configured"}), 503
    if claims.get("uid") != configured_uid:
        return jsonify({"error": "ict_admin_required"}), 403
    return None


def _json_object():
    body = request.get_json(silent=True)
    return body if isinstance(body, dict) else None


def _approved_patient(db, uid):
    requests = db.collection("consultation_requests").where("uid", "==", uid).stream()
    return any(document.to_dict().get("status") == "approved" for document in requests)


@doctor_consultations.route("/api/ict/doctors", methods=["GET", "POST"])
def manage_doctors():
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, db = identity
    admin_error = _ict_authorized(claims)
    if admin_error:
        return admin_error

    if request.method == "GET":
        doctors = []
        for document in db.collection("doctors").stream():
            data = document.to_dict()
            doctors.append(
                {
                    "uid": document.id,
                    "username": data.get("username", ""),
                    "displayName": data.get("displayName", ""),
                    "departmentIds": data.get("departmentIds", []),
                    "licenseNumber": data.get("licenseNumber", ""),
                    "active": data.get("active") is True,
                    "createdAt": data.get("createdAt").isoformat()
                    if data.get("createdAt")
                    else None,
                }
            )
        return jsonify({"doctors": doctors})

    body = _json_object()
    if body is None:
        return jsonify({"error": "invalid_request"}), 400

    username = normalize_username(body.get("username"))
    password = body.get("temporaryPassword")
    display_name = body.get("displayName")
    license_number = body.get("licenseNumber")
    department_ids = body.get("departmentIds")
    if (
        not username
        or not isinstance(password, str)
        or len(password) < 12
        or len(password) > 128
        or not isinstance(display_name, str)
        or not display_name.strip()
        or len(display_name.strip()) > 120
        or not isinstance(license_number, str)
        or not license_number.strip()
        or len(license_number.strip()) > 80
        or not isinstance(department_ids, list)
        or not department_ids
        or len(department_ids) > 5
        or any(not isinstance(item, str) or not item.strip() for item in department_ids)
        or len(set(department_ids)) != len(department_ids)
    ):
        return jsonify({"error": "invalid_doctor_details"}), 400

    department_refs = [
        db.collection("departments").document(department_id.strip())
        for department_id in department_ids
    ]
    department_snapshots = [reference.get() for reference in department_refs]
    if any(
        not snapshot.exists or snapshot.to_dict().get("active") is False
        for snapshot in department_snapshots
    ):
        return jsonify({"error": "invalid_department"}), 400

    username_ref = db.collection("doctor_usernames").document(username)
    if username_ref.get().exists:
        return jsonify({"error": "username_already_exists"}), 409

    try:
        user = auth_client.create_user(
            email=doctor_login_email(username),
            password=password,
            display_name=display_name.strip(),
        )
    except auth.EmailAlreadyExistsError:
        return jsonify({"error": "username_already_exists"}), 409
    except (ValueError, exceptions.FirebaseError):
        current_app.logger.exception("Doctor account creation failed")
        return jsonify({"error": "doctor_account_creation_failed"}), 400

    doctor_ref = db.collection("doctors").document(user.uid)
    try:
        auth_client.set_custom_user_claims(
            user.uid,
            {"doctor": True, "role": "doctor"},
        )
        transaction = db.transaction()
        transaction.create(
            username_ref,
            {"uid": user.uid, "createdAt": firestore.SERVER_TIMESTAMP},
        )
        transaction.set(
            doctor_ref,
            {
                "uid": user.uid,
                "username": username,
                "displayName": display_name.strip(),
                "licenseNumber": license_number.strip(),
                "departmentIds": [item.strip() for item in department_ids],
                "active": True,
                "mustChangePassword": True,
                "openConsultationCount": 0,
                "createdByUid": claims["uid"],
                "createdAt": firestore.SERVER_TIMESTAMP,
            },
        )
        transaction.commit()
    except Exception:
        current_app.logger.exception("Doctor profile creation failed; removing auth user")
        try:
            auth_client.delete_user(user.uid)
        except exceptions.FirebaseError:
            current_app.logger.exception("Could not remove incomplete doctor auth user")
        return jsonify({"error": "doctor_profile_creation_failed"}), 500

    return (
        jsonify(
            {
                "uid": user.uid,
                "username": username,
                "displayName": display_name.strip(),
                "departmentIds": [item.strip() for item in department_ids],
                "mustChangePassword": True,
            }
        ),
        201,
    )


@doctor_consultations.route(
    "/api/ict/doctors/<doctor_uid>/deactivate",
    methods=["POST"],
)
def deactivate_doctor(doctor_uid):
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, db = identity
    admin_error = _ict_authorized(claims)
    if admin_error:
        return admin_error

    doctor_ref = db.collection("doctors").document(doctor_uid)
    doctor_snapshot = doctor_ref.get()
    if not doctor_snapshot.exists:
        return jsonify({"error": "doctor_not_found"}), 404

    try:
        doctor_ref.update({"deactivationPending": True})
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not begin doctor deactivation")
        return jsonify({"error": "doctor_deactivation_failed"}), 500

    open_consultations = [
        document
        for document in db.collection("consultations")
        .where("doctorUid", "==", doctor_uid)
        .stream()
        if document.to_dict().get("status") in _OPEN_STATUSES
    ]
    other_doctors = [
        document
        for document in db.collection("doctors").stream()
        if document.id != doctor_uid and _doctor_available(document.to_dict())
    ]
    replacement_refs_by_consultation = {}
    for consultation in open_consultations:
        department_id = consultation.to_dict().get("departmentId")
        replacements = [
            document
            for document in other_doctors
            if department_id in document.to_dict().get("departmentIds", [])
        ]
        if not replacements:
            try:
                doctor_ref.update({"deactivationPending": False})
            except exceptions.FirebaseError:
                current_app.logger.exception(
                    "Could not cancel doctor deactivation without replacements"
                )
                return jsonify({"error": "doctor_deactivation_failed"}), 500
            return jsonify(
                {
                    "error": "create_a_replacement_doctor_before_deactivation",
                    "consultationId": consultation.id,
                }
            ), 409
        replacement_refs_by_consultation[consultation.id] = [
            document.reference for document in replacements
        ]

    reassigned = 0
    for consultation in open_consultations:
        consultation_ref = consultation.reference
        replacement_refs = replacement_refs_by_consultation[consultation.id]
        transaction = db.transaction()

        @firestore.transactional
        def reassign(transaction):
            live_consultation = transaction.get(consultation_ref)
            old_doctor = transaction.get(doctor_ref)
            if (
                not live_consultation.exists
                or live_consultation.to_dict().get("doctorUid") != doctor_uid
                or live_consultation.to_dict().get("status") not in _OPEN_STATUSES
            ):
                return "already_moved"

            available = []
            for replacement_ref in replacement_refs:
                replacement = transaction.get(replacement_ref)
                if replacement.exists and _doctor_available(replacement.to_dict()):
                    count = replacement.to_dict().get("openConsultationCount", 0)
                    if not isinstance(count, int) or count < 0:
                        count = 0
                    available.append((count, replacement_ref.id, replacement))
            if not available:
                return "no_replacement"

            count, replacement_uid, replacement = min(
                available,
                key=lambda item: (item[0], item[1]),
            )
            transaction.update(
                consultation_ref,
                {
                    "doctorUid": replacement_uid,
                    "doctorName": replacement.to_dict().get("displayName", ""),
                    "updatedAt": firestore.SERVER_TIMESTAMP,
                },
            )
            transaction.update(
                replacement.reference,
                {"openConsultationCount": count + 1},
            )
            if old_doctor.exists:
                old_count = old_doctor.to_dict().get("openConsultationCount", 0)
                if not isinstance(old_count, int) or old_count < 1:
                    old_count = 1
                transaction.update(
                    doctor_ref,
                    {"openConsultationCount": old_count - 1},
                )
            return "reassigned"

        try:
            result = reassign(transaction)
        except exceptions.FirebaseError:
            current_app.logger.exception(
                "Could not reassign consultation %s during doctor deactivation",
                consultation.id,
            )
            return jsonify(
                {
                    "error": "consultation_reassignment_failed",
                    "consultationId": consultation.id,
                    "doctorActive": True,
                }
            ), 500
        if result == "no_replacement":
            return jsonify(
                {
                    "error": "consultation_reassignment_failed",
                    "consultationId": consultation.id,
                    "doctorActive": True,
                }
            ), 409
        if result == "reassigned":
            reassigned += 1

    try:
        doctor_ref.update(
            {
                "active": False,
                "deactivationPending": False,
                "deactivatedByUid": claims["uid"],
                "deactivatedAt": firestore.SERVER_TIMESTAMP,
            }
        )
        auth_client.update_user(doctor_uid, disabled=True)
        auth_client.revoke_refresh_tokens(doctor_uid)
    except auth.UserNotFoundError:
        current_app.logger.warning(
            "Doctor auth user %s was missing during account deactivation",
            doctor_uid,
        )
    except exceptions.FirebaseError:
        current_app.logger.exception("Doctor deactivation failed")
        return jsonify({"error": "doctor_deactivation_failed"}), 500

    return jsonify(
        {
            "uid": doctor_uid,
            "active": False,
            "reassignedConsultations": reassigned,
        }
    )


@doctor_consultations.route("/api/doctor/change-password", methods=["POST"])
def change_doctor_password():
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, db = identity
    uid = claims.get("uid")
    profile_ref = db.collection("doctors").document(uid)
    profile_snapshot = profile_ref.get()
    if (
        claims.get("doctor") is not True
        or not profile_snapshot.exists
        or profile_snapshot.to_dict().get("active") is not True
        or profile_snapshot.to_dict().get("mustChangePassword") is not True
    ):
        return jsonify({"error": "password_change_not_allowed"}), 403

    body = _json_object()
    new_password = body.get("newPassword") if body else None
    if not isinstance(new_password, str) or len(new_password) < 12 or len(new_password) > 128:
        return jsonify({"error": "password_must_be_at_least_12_characters"}), 400

    try:
        auth_client.update_user(uid, password=new_password)
        profile_ref.update(
            {
                "mustChangePassword": False,
                "passwordChangedAt": firestore.SERVER_TIMESTAMP,
            }
        )
    except exceptions.FirebaseError:
        current_app.logger.exception("Doctor password change failed")
        return jsonify({"error": "password_change_failed"}), 500

    return jsonify({"passwordChanged": True})


@doctor_consultations.route("/api/consultations", methods=["POST"])
def create_consultation():
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    patient_uid = claims.get("uid")
    if claims.get("doctor") is True:
        return jsonify({"error": "patient_account_required"}), 403

    body = _json_object()
    if body is None:
        return jsonify({"error": "invalid_request"}), 400
    department_id = body.get("departmentId")
    consultation_type = body.get("type")
    message = body.get("message")
    preferred_time = body.get("preferredTime", "")
    if (
        not isinstance(department_id, str)
        or not department_id.strip()
        or consultation_type not in {"text_chat", "appointment"}
        or not isinstance(message, str)
        or not message.strip()
        or len(message.strip()) > 2000
        or not isinstance(preferred_time, str)
        or len(preferred_time.strip()) > 160
        or (consultation_type == "appointment" and not preferred_time.strip())
    ):
        return jsonify({"error": "invalid_consultation_details"}), 400

    if not _approved_patient(db, patient_uid):
        return jsonify({"error": "consultation_access_not_approved"}), 403

    department_ref = db.collection("departments").document(department_id.strip())
    department_snapshot = department_ref.get()
    if (
        not department_snapshot.exists
        or department_snapshot.to_dict().get("active") is False
    ):
        return jsonify({"error": "department_not_available"}), 404

    department = department_snapshot.to_dict()
    department_name = (
        department.get("name_en")
        or department.get("name_am")
        or department.get("name")
        or department_id.strip()
    )
    candidate_snapshots = [
        snapshot
        for snapshot in db.collection("doctors").stream()
        if _doctor_available(snapshot.to_dict())
        and department_id.strip() in snapshot.to_dict().get("departmentIds", [])
    ]
    if not candidate_snapshots:
        return jsonify({"error": "no_doctor_available"}), 409

    consultation_ref = db.collection("consultations").document()
    message_ref = consultation_ref.collection("messages").document()
    status = "open" if consultation_type == "text_chat" else "appointment_requested"
    transaction = db.transaction()

    @firestore.transactional
    def assign_to_least_busy(transaction):
        live_candidates = []
        for candidate in candidate_snapshots:
            live = transaction.get(candidate.reference)
            if live.exists and _doctor_available(live.to_dict()):
                count = live.to_dict().get("openConsultationCount", 0)
                if not isinstance(count, int) or count < 0:
                    count = 0
                live_candidates.append((count, candidate.id, live))
        if not live_candidates:
            return None

        count, doctor_uid, doctor_snapshot = min(
            live_candidates,
            key=lambda item: (item[0], item[1]),
        )
        doctor_data = doctor_snapshot.to_dict()
        transaction.set(
            consultation_ref,
            {
                "patientUid": patient_uid,
                "patientName": claims.get("name", "")[:120],
                "doctorUid": doctor_uid,
                "doctorName": doctor_data.get("displayName", ""),
                "departmentId": department_id.strip(),
                "departmentName": department_name,
                "type": consultation_type,
                "status": status,
                "preferredTime": preferred_time.strip(),
                "messagePreview": message.strip()[:160],
                "createdAt": firestore.SERVER_TIMESTAMP,
                "updatedAt": firestore.SERVER_TIMESTAMP,
            },
        )
        transaction.update(
            doctor_snapshot.reference,
            {"openConsultationCount": count + 1},
        )
        transaction.set(
            message_ref,
            {
                "senderUid": patient_uid,
                "senderRole": "patient",
                "text": message.strip(),
                "createdAt": firestore.SERVER_TIMESTAMP,
            },
        )
        return doctor_uid, doctor_data.get("displayName", "")

    try:
        assignment = assign_to_least_busy(transaction)
    except exceptions.FirebaseError:
        current_app.logger.exception("Consultation assignment failed")
        return jsonify({"error": "consultation_assignment_failed"}), 500
    if assignment is None:
        return jsonify({"error": "no_doctor_available"}), 409

    return (
        jsonify(
            {
                "consultationId": consultation_ref.id,
                "doctorUid": assignment[0],
                "doctorName": assignment[1],
                "departmentId": department_id.strip(),
                "type": consultation_type,
                "status": status,
            }
        ),
        201,
    )


@doctor_consultations.route(
    "/api/doctor/consultations/<consultation_id>/status",
    methods=["PATCH"],
)
def update_consultation_status(consultation_id):
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    doctor_uid = claims.get("uid")
    if claims.get("doctor") is not True:
        return jsonify({"error": "doctor_account_required"}), 403

    body = _json_object()
    new_status = body.get("status") if body else None
    scheduled_for = body.get("scheduledFor", "") if body else ""
    if new_status not in {"in_progress", "scheduled", "completed"}:
        return jsonify({"error": "invalid_status"}), 400
    if not isinstance(scheduled_for, str) or len(scheduled_for.strip()) > 160:
        return jsonify({"error": "invalid_schedule"}), 400

    consultation_ref = db.collection("consultations").document(consultation_id)
    doctor_ref = db.collection("doctors").document(doctor_uid)
    transaction = db.transaction()

    @firestore.transactional
    def update_status(transaction):
        consultation_snapshot = transaction.get(consultation_ref)
        doctor_snapshot = transaction.get(doctor_ref)
        if (
            not consultation_snapshot.exists
            or consultation_snapshot.to_dict().get("doctorUid") != doctor_uid
            or not doctor_snapshot.exists
            or doctor_snapshot.to_dict().get("active") is not True
        ):
            return "not_found"

        consultation = consultation_snapshot.to_dict()
        previous_status = consultation.get("status")
        if previous_status not in _OPEN_STATUSES:
            return "already_closed"
        if new_status == "scheduled" and consultation.get("type") != "appointment":
            return "not_appointment"
        if new_status == "scheduled" and not scheduled_for.strip():
            return "schedule_required"

        updates = {
            "status": new_status,
            "updatedAt": firestore.SERVER_TIMESTAMP,
        }
        if new_status == "scheduled":
            updates["scheduledFor"] = scheduled_for.strip()
        transaction.update(consultation_ref, updates)

        if new_status == "completed":
            current_count = doctor_snapshot.to_dict().get("openConsultationCount", 0)
            if not isinstance(current_count, int) or current_count < 1:
                current_count = 1
            transaction.update(
                doctor_ref,
                {"openConsultationCount": current_count - 1},
            )
        return "updated"

    try:
        result = update_status(transaction)
    except exceptions.FirebaseError:
        current_app.logger.exception("Consultation status update failed")
        return jsonify({"error": "consultation_update_failed"}), 500

    if result == "not_found":
        return jsonify({"error": "consultation_not_found"}), 404
    if result == "already_closed":
        return jsonify({"error": "consultation_already_closed"}), 409
    if result == "not_appointment":
        return jsonify({"error": "appointment_only_status"}), 400
    if result == "schedule_required":
        return jsonify({"error": "scheduled_time_required"}), 400
    return jsonify({"consultationId": consultation_id, "status": new_status})
