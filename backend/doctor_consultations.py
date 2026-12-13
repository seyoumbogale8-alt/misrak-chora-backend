import hashlib
import json
import math
import os
import re
import secrets
import uuid

import firebase_admin
from firebase_admin import auth, credentials, exceptions, firestore, messaging
from flask import Blueprint, current_app, jsonify, request
from google.auth.exceptions import DefaultCredentialsError


doctor_consultations = Blueprint("doctor_consultations", __name__)
_USERNAME_PATTERN = re.compile(r"^[a-z][a-z0-9._-]{2,31}$")
_DEPARTMENT_ID_PATTERN = re.compile(r"^[a-z0-9][a-z0-9_-]{1,63}$")
_DOCTOR_EMAIL_DOMAIN = "doctors.misrakchora.invalid"
_OPEN_STATUSES = {"open", "in_progress", "appointment_requested", "scheduled"}
_UNIT_ROLES = {"card_room", "pharmacy", "lab", "radiology", "finance"}
_ALL_UNIT_ROLES = _UNIT_ROLES | {"doctor"}
_ORDER_UNITS = {"pharmacy", "lab", "radiology"}
_UNIT_ORDER_FIELDS = {
    "pharmacy": {
        "orderId",
        "assignedUid",
        "patientCode",
        "medicine",
        "dose",
        "frequency",
        "quantity",
        "instructions",
        "status",
        "createdAt",
        "updatedAt",
    },
    "lab": {
        "orderId",
        "assignedUid",
        "patientCode",
        "testName",
        "specimen",
        "priority",
        "result",
        "status",
        "createdAt",
        "updatedAt",
    },
    "radiology": {
        "orderId",
        "assignedUid",
        "patientCode",
        "modality",
        "bodySite",
        "priority",
        "report",
        "status",
        "createdAt",
        "updatedAt",
    },
}
_DEPARTMENT_FIELDS = (
    "name_en",
    "name_am",
    "description_en",
    "description_am",
    "location_en",
    "location_am",
)
_PATIENT_CATEGORIES = {
    "private_patient",
    "military_member",
    "military_family",
    "civil_service_staff",
    "pension_board",
    "retiree",
    "board_member",
}
_PATIENT_LANGUAGE_FIELDS = {
    "fullName",
    "region",
    "zone",
    "woreda",
    "kebele",
    "rank",
    "corps",
    "division",
    "birthPlace",
    "cardIssue",
}
_PATIENT_REQUIRED_FIELDS = {
    "private_patient": {
        "fullName",
        "age",
        "gender",
        "region",
        "zone",
        "woreda",
        "kebele",
        "phone",
    },
    "military_member": {
        "membershipNumber",
        "fullName",
        "rank",
        "age",
        "corps",
        "division",
        "gender",
        "birthPlace",
        "phone",
    },
    "civil_service_staff": {
        "fullName",
        "age",
        "gender",
        "region",
        "zone",
        "woreda",
        "kebele",
        "phone",
    },
    "pension_board": {
        "cardIssue",
        "rank",
        "fullName",
        "age",
        "gender",
        "region",
        "zone",
        "woreda",
        "kebele",
        "phone",
    },
    "retiree": {
        "cardIssue",
        "rank",
        "fullName",
        "age",
        "gender",
        "region",
        "zone",
        "woreda",
        "kebele",
        "phone",
    },
    "board_member": {
        "cardIssue",
        "rank",
        "fullName",
        "age",
        "gender",
        "region",
        "zone",
        "woreda",
        "kebele",
        "phone",
    },
}
_DOCTOR_SPECIALTY_DEPARTMENT_CANDIDATES = {
    "general_practitioner": ("general_practitioner", "opd"),
    "internal_medicine": ("internal_medicine", "inpatient"),
    "pediatrics": ("pediatrics", "inpatient"),
    "surgery": ("surgery", "operation"),
    "ob_gyn": ("ob_gyn",),
    "emergency_medicine": ("emergency_medicine", "emergency"),
    "orthopedics": ("orthopedics", "operation"),
    "ophthalmology": ("ophthalmology", "opd"),
    "dermatology": ("dermatology", "opd"),
    "dental": ("dental", "opd"),
}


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


def _language_field_value(data, field, language):
    key = f"{field}{'Am' if language == 'am' else 'En'}"
    value = data.get(key)
    if not isinstance(value, str):
        return None
    value = value.strip()
    if not value:
        return None
    if language == "am":
        valid = bool(re.search(r"[ሀ-፼]", value)) and not re.search(
            r"[A-Za-z]", value
        )
    else:
        valid = bool(re.search(r"[A-Za-z]", value)) and not re.search(
            r"[ሀ-፼]", value
        )
    return value if valid else None


def _patient_form_values(body):
    if not isinstance(body, dict):
        return None
    category = body.get("category")
    form_language = body.get("formLanguage")
    data = body.get("patientData")
    if (
        category not in _PATIENT_CATEGORIES
        or category == "military_family"
        or form_language not in {"am", "en", "both"}
        or not isinstance(data, dict)
    ):
        return None

    required_fields = _PATIENT_REQUIRED_FIELDS.get(category)
    if required_fields is None:
        return None

    values = {"formLanguage": form_language}
    for field in required_fields:
        if field in _PATIENT_LANGUAGE_FIELDS:
            am_value = _language_field_value(data, field, "am")
            en_value = _language_field_value(data, field, "en")
            if form_language in {"am", "both"} and am_value is None:
                return None
            if form_language in {"en", "both"} and en_value is None:
                return None
            if (
                form_language == "am"
                and isinstance(data.get(f"{field}En"), str)
                and data.get(f"{field}En").strip()
            ):
                return None
            if (
                form_language == "en"
                and isinstance(data.get(f"{field}Am"), str)
                and data.get(f"{field}Am").strip()
            ):
                return None
            if form_language in {"am", "both"}:
                values[f"{field}Am"] = am_value
            if form_language in {"en", "both"}:
                values[f"{field}En"] = en_value
            continue

        value = data.get(field)
        if field == "age":
            if (
                isinstance(value, bool)
                or not isinstance(value, int)
                or value < 1
                or value > 120
            ):
                return None
            values[field] = value
        elif field == "gender":
            if value not in {"male", "female", "other"}:
                return None
            values[field] = value
        elif field == "phone":
            if (
                not isinstance(value, str)
                or not re.fullmatch(r"[0-9+() -]{7,25}", value.strip())
            ):
                return None
            values[field] = value.strip()
        else:
            if (
                not isinstance(value, str)
                or not value.strip()
                or len(value.strip()) > 80
            ):
                return None
            values[field] = value.strip()

    if category == "private_patient":
        payment_reference = body.get("paymentReference")
        if (
            not isinstance(payment_reference, str)
            or not payment_reference.strip()
            or len(payment_reference.strip()) > 100
        ):
            return None
        values["paymentReference"] = payment_reference.strip()

    return values


def _approved_patient(db, uid):
    requests = db.collection("consultation_requests").where("uid", "==", uid).stream()
    return any(document.to_dict().get("status") == "approved" for document in requests)


def _patient_display_name(profile):
    form_language = profile.get("formLanguage")
    if form_language == "am":
        return profile.get("fullNameAm") or profile.get("fullNameEn") or ""
    if form_language == "en":
        return profile.get("fullNameEn") or profile.get("fullNameAm") or ""
    return profile.get("fullNameEn") or profile.get("fullNameAm") or ""


def _generate_patient_card(db):
    for _ in range(20):
        card_number = str(secrets.randbelow(90000000) + 10000000)
        if not db.collection("patient_profiles").document(card_number).get().exists:
            return card_number
    return None


def _create_patient_request(
    db,
    claims,
    category,
    card_number,
    profile,
    source,
    payment_reference=None,
    transaction=None,
    request_id=None,
):
    request_id = request_id or uuid.uuid4().hex
    status = "pending" if category == "private_patient" else "approved"
    request_data = {
        "uid": claims["uid"],
        "userEmail": claims.get("email", ""),
        "userName": _patient_display_name(profile),
        "contactPhone": profile.get("phone", ""),
        "category": category,
        "status": status,
        "createdAt": firestore.SERVER_TIMESTAMP,
        "patientCardNumber": card_number,
        "formLanguage": profile.get("formLanguage", "am"),
        "patientProfile": profile,
        "source": source,
    }
    if category == "private_patient":
        request_data.update(
            {
                "paymentReference": payment_reference,
                "paymentStatus": "pending",
            }
        )
    else:
        request_data["eligibilityCard"] = card_number
    request_ref = db.collection("consultation_requests").document(request_id)
    if transaction is None:
        request_ref.set(request_data)
    else:
        transaction.create(request_ref, request_data)
    return request_id, status


def _payment_reference_fingerprint(reference):
    normalized = "".join(reference.split()).casefold()
    return hashlib.sha256(normalized.encode("utf-8")).hexdigest()


def _legacy_payment_reference_exists(db, fingerprint):
    for document in (
        db.collection("consultation_requests")
        .where("category", "==", "private_patient")
        .stream()
    ):
        data = document.to_dict()
        reference = data.get("paymentReference")
        if (
            data.get("category") == "private_patient"
            and isinstance(reference, str)
            and _payment_reference_fingerprint(reference) == fingerprint
        ):
            return True
    return False


def _create_private_patient_registration(
    db,
    claims,
    card_number,
    profile,
    profile_data,
    payment_reference,
):
    request_id = uuid.uuid4().hex
    reference_fingerprint = _payment_reference_fingerprint(payment_reference)
    claim_ref = db.collection("payment_reference_claims").document(
        reference_fingerprint
    )
    profile_ref = db.collection("patient_profiles").document(card_number)
    transaction = db.transaction()

    @firestore.transactional
    def create_registration(transaction):
        claim_snapshot = transaction.get(claim_ref)
        profile_snapshot = transaction.get(profile_ref)
        if claim_snapshot.exists:
            return "payment_reference_already_used"
        if profile_snapshot.exists:
            return "patient_card_collision"

        transaction.create(
            claim_ref,
            {
                "requestId": request_id,
                "patientUid": claims["uid"],
                "createdAt": firestore.SERVER_TIMESTAMP,
            },
        )
        transaction.create(profile_ref, profile_data)
        _create_patient_request(
            db,
            claims,
            "private_patient",
            card_number,
            profile,
            "new_registration",
            payment_reference,
            transaction=transaction,
            request_id=request_id,
        )
        return "created"

    return create_registration(transaction), request_id


def _send_finance_payment_notification(db, request_id):
    try:
        fids = [
            document.to_dict().get("fid")
            for document in db.collection("finance_push_installations").stream()
            if isinstance(document.to_dict().get("fid"), str)
        ]
    except (exceptions.FirebaseError, ValueError):
        current_app.logger.exception(
            "Could not load Finance push devices for payment request %s",
            request_id,
        )
        return "failed"
    if not fids:
        current_app.logger.warning(
            "No Finance push devices registered for payment request %s",
            request_id,
        )
        return "no_registered_devices"

    succeeded = 0
    for offset in range(0, len(fids), 500):
        batch = fids[offset : offset + 500]
        try:
            result = messaging.send_each_for_multicast(
                messaging.MulticastMessage(
                    notification=messaging.Notification(
                        title="Payment verification needed",
                        body="A private-patient payment is waiting for review.",
                    ),
                    webpush=messaging.WebpushConfig(
                        fcm_options=messaging.WebpushFCMOptions(
                            link="https://ecl3h-ai.web.app/"
                        )
                    ),
                    data={
                        "type": "payment_verification",
                        "requestId": request_id,
                    },
                    fids=batch,
                )
            )
        except (exceptions.FirebaseError, ValueError):
            current_app.logger.exception(
                "Could not send Finance payment notification for request %s",
                request_id,
            )
            continue

        succeeded += result.success_count
        for fid, response in zip(batch, result.responses):
            if response.success or not isinstance(
                response.exception,
                (messaging.UnregisteredError, exceptions.InvalidArgumentError),
            ):
                continue
            installation_id = hashlib.sha256(fid.encode("utf-8")).hexdigest()
            try:
                db.collection("finance_push_installations").document(
                    installation_id
                ).delete()
            except exceptions.FirebaseError:
                current_app.logger.exception(
                    "Could not remove invalid Finance push token"
                )

    return "sent" if succeeded else "failed"


def _has_only_unit_role(claims, role):
    return (
        role in _ALL_UNIT_ROLES
        and claims.get(role) is True
        and sum(claims.get(candidate) is True for candidate in _ALL_UNIT_ROLES) == 1
    )


def _is_patient_account(claims):
    return (
        claims.get("staff") is not True
        and claims.get("ict_admin") is not True
        and not any(claims.get(role) is True for role in _ALL_UNIT_ROLES)
    )


def _doctor_profile(db, uid):
    profile = db.collection("doctors").document(uid).get()
    return profile if profile.exists and profile.to_dict().get("active") is True else None


def _doctor_department_ids(db, specialty):
    if not isinstance(specialty, str):
        return None
    candidates = _DOCTOR_SPECIALTY_DEPARTMENT_CANDIDATES.get(specialty)
    if candidates is None:
        return None

    active_departments = []
    for document in db.collection("departments").stream():
        data = document.to_dict()
        if data.get("active") is False:
            continue
        active_departments.append(document.id)

    for candidate in candidates:
        for department_id in active_departments:
            if (
                department_id == candidate
                or department_id.startswith(candidate)
                or candidate in department_id
            ):
                return [department_id]
    return []


def _doctor_request_error(claims, db):
    uid = claims.get("uid")
    if not _has_only_unit_role(claims, "doctor") or not _doctor_profile(db, uid):
        return jsonify({"error": "doctor_account_required"}), 403
    return None


def _opd_department_kind(department_id, data):
    normalized = " ".join(
        [
            department_id.lower(),
            str(data.get("name_en", "")).lower(),
            str(data.get("name_am", "")),
        ]
    )
    if re.search(r"(?:^|[_ -])opd[_ -]?[123](?:$|[_ -])", normalized):
        match = re.search(r"opd[_ -]?([123])", normalized)
        return f"normal_{match.group(1)}" if match else None
    if re.search(r"dental|tooth|teeth|ጥርስ", normalized):
        return "dental"
    if re.search(r"ophthalm|eye|ዓይን", normalized):
        return "ophthalmology"
    if re.search(r"hypertension|diabetes|\\bdm\\b|ሃይፐርቴንሽን|ዲኤም", normalized):
        return "hypertension_dm"
    if re.search(r"psychiat|mental|ሳይካትሪ", normalized):
        return "psychiatry"
    return None


def _opd_option(department_id, data, doctors):
    kind = _opd_department_kind(department_id, data)
    if kind is None:
        return None
    active_doctors = [
        {
            "uid": doctor["uid"],
            "displayName": doctor["displayName"],
        }
        for doctor in doctors
        if department_id in doctor["departmentIds"]
    ]
    if not active_doctors:
        return None
    return {
        "id": department_id,
        "kind": kind,
        "name_en": data.get("name_en", department_id),
        "name_am": data.get("name_am", department_id),
        "doctors": active_doctors,
    }


def _unit_order_collection(unit):
    return {
        "pharmacy": "pharmacy_orders",
        "lab": "lab_orders",
        "radiology": "radiology_orders",
    }[unit]


def _unit_order_values(unit, details):
    if not isinstance(details, dict):
        return None
    if unit == "pharmacy":
        allowed = {"medicine", "dose", "frequency", "quantity", "instructions"}
        if set(details) - allowed:
            return None
        text_fields = {
            "medicine": (120, True),
            "dose": (120, True),
            "frequency": (120, True),
            "instructions": (1000, False),
        }
        values = {}
        for field, (limit, required) in text_fields.items():
            value = details.get(field, "")
            if not isinstance(value, str) or len(value.strip()) > limit:
                return None
            value = value.strip()
            if required and not value:
                return None
            values[field] = value
        quantity = details.get("quantity")
        if (
            isinstance(quantity, bool)
            or not isinstance(quantity, int)
            or not 1 <= quantity <= 10000
        ):
            return None
        values["quantity"] = quantity
        return values

    if unit == "lab":
        allowed = {"testName", "specimen", "priority"}
        if set(details) - allowed:
            return None
        test_name = details.get("testName")
        specimen = details.get("specimen", "")
        priority = details.get("priority", "routine")
        if (
            not isinstance(test_name, str)
            or not test_name.strip()
            or len(test_name.strip()) > 160
            or not isinstance(specimen, str)
            or len(specimen.strip()) > 120
            or not isinstance(priority, str)
            or priority not in {"routine", "urgent"}
        ):
            return None
        return {
            "testName": test_name.strip(),
            "specimen": specimen.strip(),
            "priority": priority,
        }

    if unit == "radiology":
        allowed = {"modality", "bodySite", "priority"}
        if set(details) - allowed:
            return None
        modality = details.get("modality")
        body_site = details.get("bodySite")
        priority = details.get("priority", "routine")
        if (
            not isinstance(modality, str)
            or modality not in {"x_ray", "ct", "mri", "ultrasound", "other"}
            or not isinstance(body_site, str)
            or not body_site.strip()
            or len(body_site.strip()) > 160
            or not isinstance(priority, str)
            or priority not in {"routine", "urgent"}
        ):
            return None
        return {
            "modality": modality,
            "bodySite": body_site.strip(),
            "priority": priority,
        }
    return None


def _department_values(body):
    if not isinstance(body, dict):
        return None
    if set(body) - {*_DEPARTMENT_FIELDS, "active"}:
        return None

    values = {}
    limits = {
        "name_en": 120,
        "name_am": 120,
        "description_en": 1000,
        "description_am": 1000,
        "location_en": 240,
        "location_am": 240,
    }
    for field in _DEPARTMENT_FIELDS:
        value = body.get(field, "")
        if not isinstance(value, str) or len(value.strip()) > limits[field]:
            return None
        value = value.strip()
        if field in {"name_en", "name_am", "location_en", "location_am"} and not value:
            return None
        values[field] = value
    active = body.get("active", True)
    if not isinstance(active, bool):
        return None
    values["active"] = active
    return values


@doctor_consultations.route("/api/session", methods=["GET"])
def get_session_access():
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, db = identity
    configured_admin_uid = os.environ.get("ICT_ADMIN_UID", "").strip()
    is_ict_admin = bool(configured_admin_uid) and claims.get("uid") == configured_admin_uid
    refresh_token = False
    if is_ict_admin and claims.get("ict_admin") is not True:
        try:
            user = auth_client.get_user(claims["uid"])
            custom_claims = dict(user.custom_claims or {})
            custom_claims["ict_admin"] = True
            auth_client.set_custom_user_claims(user.uid, custom_claims)
            refresh_token = True
        except (ValueError, exceptions.FirebaseError):
            current_app.logger.exception("Could not configure ICT admin claim")
            return jsonify({"error": "ict_admin_claim_update_failed"}), 503
    doctor_active = False
    if _has_only_unit_role(claims, "doctor"):
        try:
            doctor_active = bool(_doctor_profile(db, claims["uid"]))
        except exceptions.FirebaseError:
            current_app.logger.exception("Could not verify active doctor profile")
            return jsonify({"error": "doctor_profile_unavailable"}), 503
    roles = sorted(
        role for role in _ALL_UNIT_ROLES if claims.get(role) is True
    )
    return jsonify(
        {
            "unitRoles": roles,
            "staff": claims.get("staff") is True,
            "ictAdmin": is_ict_admin,
            "ictAdminClaim": claims.get("ict_admin") is True,
            "doctorActive": doctor_active,
            "refreshToken": refresh_token,
            "roleConflict": len(roles) > 1,
        }
    )


@doctor_consultations.route("/api/ict/unit-roles", methods=["GET", "POST"])
def manage_unit_roles():
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, db = identity
    admin_error = _ict_authorized(claims)
    if admin_error:
        return admin_error

    if request.method == "GET":
        role = request.args.get("role", "")
        if role not in _UNIT_ROLES:
            return jsonify({"error": "invalid_unit_role"}), 400
        try:
            users = []
            for document in (
                db.collection("unit_users")
                .where("role", "==", role)
                .stream()
            ):
                user_data = document.to_dict()
                if user_data.get("active") is not True:
                    continue
                try:
                    user = auth_client.get_user(document.id)
                except auth.UserNotFoundError:
                    continue
                if not _has_only_unit_role(user.custom_claims or {}, role):
                    continue
                users.append(
                    {
                        "uid": document.id,
                        "displayName": user_data.get("displayName", ""),
                        "email": user.email or "",
                        "role": role,
                    }
                )
            return jsonify({"users": users})
        except (ValueError, exceptions.FirebaseError):
            current_app.logger.exception("Could not list unit users")
            return jsonify({"error": "unit_user_store_unavailable"}), 503

    body = _json_object()
    email = body.get("email") if body else None
    role = body.get("role") if body else None
    enabled = body.get("enabled") if body else None
    password = body.get("password") if body else None
    if (
        not isinstance(email, str)
        or not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email.strip())
        or not isinstance(role, str)
        or role not in _UNIT_ROLES
        or not isinstance(enabled, bool)
        or (
            enabled
            and (
                not isinstance(password, str)
                or len(password) < 12
                or len(password) > 128
            )
        )
    ):
        return jsonify({"error": "invalid_unit_role_assignment"}), 400

    try:
        normalized_email = email.strip().lower()
        created = False
        try:
            user = auth_client.get_user_by_email(normalized_email)
        except auth.UserNotFoundError:
            if not enabled:
                return jsonify({"error": "unit_user_account_not_found"}), 404
            user = auth_client.create_user(
                email=normalized_email,
                password=password,
            )
            created = True
        if (user.custom_claims or {}).get("doctor") is True:
            return jsonify({"error": "doctor_role_managed_separately"}), 409
        if (
            user.uid == os.environ.get("ICT_ADMIN_UID", "").strip()
            or (user.custom_claims or {}).get("ict_admin") is True
        ):
            return jsonify({"error": "ict_admin_role_managed_separately"}), 409
        had_finance_role = (user.custom_claims or {}).get("finance") is True
        if enabled and not created:
            auth_client.update_user(user.uid, password=password)
        custom_claims = dict(user.custom_claims or {})
        for unit_role in _UNIT_ROLES:
            custom_claims.pop(unit_role, None)
        if enabled:
            custom_claims[role] = True
        auth_client.set_custom_user_claims(user.uid, custom_claims)
        unit_user_ref = db.collection("unit_users").document(user.uid)
        if enabled:
            unit_user_ref.set(
                {
                    "uid": user.uid,
                    "role": role,
                    "displayName": user.display_name or "",
                    "active": True,
                    "updatedAt": firestore.SERVER_TIMESTAMP,
                }
            )
        elif unit_user_ref.get().exists:
            unit_user_ref.delete()
        if had_finance_role and (not enabled or role != "finance"):
            installations = db.collection("finance_push_installations")
            for document in installations.stream():
                if document.to_dict().get("uid") == user.uid:
                    installations.document(document.id).delete()
    except auth.UserNotFoundError:
        return jsonify({"error": "unit_user_account_not_found"}), 404
    except (ValueError, exceptions.FirebaseError):
        current_app.logger.exception("Could not update unit role assignment")
        return jsonify({"error": "unit_role_update_failed"}), 500
    return jsonify({"uid": user.uid, "role": role, "enabled": enabled})


@doctor_consultations.route("/api/patient/eligibility", methods=["POST"])
def create_patient_eligibility():
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, db = identity
    if not _is_patient_account(claims):
        return jsonify({"error": "patient_account_required"}), 403

    body = _json_object()
    values = _patient_form_values(body)
    if values is None:
        return jsonify({"error": "invalid_patient_details"}), 400
    category = body["category"]
    profile = dict(values)
    payment_reference = profile.pop("paymentReference", None)
    if category == "private_patient":
        fingerprint = _payment_reference_fingerprint(payment_reference)
        try:
            if _legacy_payment_reference_exists(db, fingerprint):
                return jsonify({"error": "payment_reference_already_used"}), 409
        except exceptions.FirebaseError:
            current_app.logger.exception(
                "Could not check payment reference reuse"
            )
            return jsonify({"error": "payment_store_unavailable"}), 503

    card_number = _generate_patient_card(db)
    if card_number is None:
        return jsonify({"error": "patient_card_generation_failed"}), 503

    profile_data = {
        "uid": claims["uid"],
        "category": category,
        "cardNumber": card_number,
        "formLanguage": profile["formLanguage"],
        "profile": profile,
        "createdAt": firestore.SERVER_TIMESTAMP,
    }
    try:
        if category == "private_patient":
            result, request_id = _create_private_patient_registration(
                db,
                claims,
                card_number,
                profile,
                profile_data,
                payment_reference,
            )
            if result == "payment_reference_already_used":
                return jsonify({"error": result}), 409
            if result != "created":
                return jsonify({"error": "patient_card_generation_failed"}), 503
            status = "pending"
            notification_status = _send_finance_payment_notification(
                db, request_id
            )
        else:
            db.collection("patient_profiles").document(card_number).set(
                profile_data
            )
            request_id, status = _create_patient_request(
                db,
                claims,
                category,
                card_number,
                profile,
                "new_registration",
                payment_reference,
            )
            notification_status = None
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not create patient eligibility request")
        return jsonify({"error": "patient_registration_failed"}), 500
    return (
        jsonify(
            {
                "requestId": request_id,
                "cardNumber": card_number,
                "status": status,
                "category": category,
                **(
                    {"financeNotificationStatus": notification_status}
                    if notification_status is not None
                    else {}
                ),
            }
        ),
        201,
    )


@doctor_consultations.route("/api/patient/card-lookup", methods=["POST"])
def lookup_patient_card():
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    if not _is_patient_account(claims):
        return jsonify({"error": "patient_account_required"}), 403

    body = _json_object()
    card_number = body.get("cardNumber") if body else None
    category = body.get("category") if body else None
    if (
        not isinstance(card_number, str)
        or not re.fullmatch(r"[A-Za-z0-9-]{2,100}", card_number.strip())
        or category not in _PATIENT_CATEGORIES
    ):
        return jsonify({"error": "invalid_patient_card_lookup"}), 400
    card_number = card_number.strip().upper()
    try:
        profile_snapshot = (
            db.collection("patient_profiles").document(card_number).get()
        )
        if not profile_snapshot.exists:
            return jsonify({"error": "patient_card_not_found"}), 404
        profile_data = profile_snapshot.to_dict()
        profile_category = profile_data.get("category")
        valid_category = (
            profile_category == category
            or (
                category == "military_family"
                and profile_category == "military_member"
            )
            or (
                category == "pension_board"
                and profile_category in {"retiree", "board_member"}
            )
        )
        if not valid_category:
            return jsonify({"error": "patient_card_category_mismatch"}), 409
        profile = profile_data.get("profile")
        if not isinstance(profile, dict):
            return jsonify({"error": "patient_card_profile_invalid"}), 409
        request_id, status = _create_patient_request(
            db,
            claims,
            category,
            card_number,
            profile,
            "card_lookup",
        )
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not look up patient card")
        return jsonify({"error": "patient_card_lookup_failed"}), 500
    return jsonify(
        {
            "requestId": request_id,
            "cardNumber": card_number,
            "status": status,
            "category": category,
        }
    )


@doctor_consultations.route("/api/patient/eligibility/status", methods=["GET"])
def get_patient_eligibility_status():
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    if not _is_patient_account(claims):
        return jsonify({"error": "patient_account_required"}), 403

    try:
        latest = None
        for document in (
            db.collection("consultation_requests")
            .where("uid", "==", claims["uid"])
            .stream()
        ):
            data = document.to_dict()
            if latest is None or (
                data.get("createdAt") is not None
                and (
                    latest.get("createdAt") is None
                    or data.get("createdAt") > latest.get("createdAt")
                )
            ):
                latest = data
        if latest is None:
            return jsonify({"status": "none"})
        return jsonify(
            {
                "status": latest.get("status", "pending"),
                "category": latest.get("category"),
                "cardNumber": latest.get("patientCardNumber"),
                "paymentStatus": latest.get("paymentStatus"),
            }
        )
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not read patient eligibility status")
        return jsonify({"error": "patient_status_unavailable"}), 503


@doctor_consultations.route("/api/ict/departments", methods=["GET", "POST"])
def manage_departments():
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    admin_error = _ict_authorized(claims)
    if admin_error:
        return admin_error

    department_collection = db.collection("departments")
    if request.method == "GET":
        try:
            departments = []
            for document in department_collection.stream():
                data = document.to_dict()
                departments.append({"id": document.id, **data})
            return jsonify({"departments": departments})
        except exceptions.FirebaseError:
            current_app.logger.exception("Could not list hospital departments")
            return jsonify({"error": "department_store_unavailable"}), 503

    body = _json_object()
    department_id = body.get("id") if body else None
    values = _department_values(
        {key: value for key, value in body.items() if key != "id"}
        if body
        else None
    )
    if (
        not isinstance(department_id, str)
        or not _DEPARTMENT_ID_PATTERN.fullmatch(department_id.strip())
        or values is None
    ):
        return jsonify({"error": "invalid_department_details"}), 400

    department_ref = department_collection.document(department_id.strip())
    try:
        if department_ref.get().exists:
            return jsonify({"error": "department_already_exists"}), 409
        department_ref.create(values)
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not create hospital department")
        return jsonify({"error": "department_save_failed"}), 500
    return jsonify({"id": department_id.strip(), **values}), 201


@doctor_consultations.route(
    "/api/ict/departments/<department_id>",
    methods=["PATCH"],
)
def update_department(department_id):
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    admin_error = _ict_authorized(claims)
    if admin_error:
        return admin_error

    values = _department_values(_json_object())
    if not _DEPARTMENT_ID_PATTERN.fullmatch(department_id) or values is None:
        return jsonify({"error": "invalid_department_details"}), 400

    department_ref = db.collection("departments").document(department_id)
    try:
        if not department_ref.get().exists:
            return jsonify({"error": "department_not_found"}), 404
        department_ref.update(values)
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not update hospital department")
        return jsonify({"error": "department_save_failed"}), 500
    return jsonify({"id": department_id, **values})


@doctor_consultations.route("/api/ict/consultation-requests", methods=["GET"])
@doctor_consultations.route("/api/staff/consultation-requests", methods=["GET"])
def list_consultation_requests():
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    if request.path.startswith("/api/staff/"):
        if not (claims.get("staff") is True or _has_only_unit_role(claims, "card_room")):
            return jsonify({"error": "request_review_role_required"}), 403
    else:
        admin_error = _ict_authorized(claims)
        if admin_error:
            return admin_error

    status_filter = request.args.get("status", "pending")
    if status_filter not in {"pending", "approved", "rejected", "all"}:
        return jsonify({"error": "invalid_status_filter"}), 400
    try:
        query = db.collection("consultation_requests")
        if status_filter != "all":
            query = query.where("status", "==", status_filter)
        requests_list = []
        for document in query.stream():
            data = document.to_dict()
            for field in ("createdAt", "reviewedAt"):
                value = data.get(field)
                if value is not None and hasattr(value, "isoformat"):
                    data[field] = value.isoformat()
            requests_list.append({"requestId": document.id, **data})
        return jsonify({"requests": requests_list})
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not list consultation requests")
        return jsonify({"error": "request_store_unavailable"}), 503


@doctor_consultations.route("/api/patient/opd-options", methods=["GET"])
def list_patient_opd_options():
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    if not _is_patient_account(claims):
        return jsonify({"error": "patient_account_required"}), 403
    if not _approved_patient(db, claims["uid"]):
        return jsonify({"error": "consultation_access_not_approved"}), 403

    try:
        doctors = []
        for document in db.collection("doctors").stream():
            data = document.to_dict()
            if data.get("active") is not True:
                continue
            department_ids = data.get("departmentIds")
            if not isinstance(department_ids, list):
                continue
            doctors.append(
                {
                    "uid": document.id,
                    "displayName": data.get("displayName", ""),
                    "departmentIds": [
                        item for item in department_ids if isinstance(item, str)
                    ],
                }
            )

        options = []
        for document in db.collection("departments").stream():
            data = document.to_dict()
            if data.get("active") is False:
                continue
            option = _opd_option(document.id, data, doctors)
            if option is not None:
                options.append(option)
        order = {
            "normal_1": 0,
            "normal_2": 1,
            "normal_3": 2,
            "dental": 3,
            "ophthalmology": 4,
            "hypertension_dm": 5,
            "psychiatry": 6,
        }
        options.sort(key=lambda item: order.get(item["kind"], 99))
        return jsonify({"options": options})
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not load patient OPD options")
        return jsonify({"error": "opd_options_unavailable"}), 503


@doctor_consultations.route(
    "/api/ict/consultation-requests/<request_id>",
    methods=["PATCH"],
)
@doctor_consultations.route(
    "/api/staff/consultation-requests/<request_id>",
    methods=["PATCH"],
)
def review_consultation_request(request_id):
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    if request.path.startswith("/api/staff/"):
        if not (claims.get("staff") is True or _has_only_unit_role(claims, "card_room")):
            return jsonify({"error": "request_review_role_required"}), 403
    else:
        admin_error = _ict_authorized(claims)
        if admin_error:
            return admin_error

    body = _json_object()
    status = body.get("status") if body else None
    if not isinstance(status, str) or status not in {"approved", "rejected"}:
        return jsonify({"error": "invalid_review_status"}), 400

    request_ref = db.collection("consultation_requests").document(request_id)
    transaction = db.transaction()

    @firestore.transactional
    def update_request(transaction):
        request_snapshot = transaction.get(request_ref)
        if not request_snapshot.exists:
            return "not_found"
        request_data = request_snapshot.to_dict()
        if request_data.get("status") != "pending":
            return "already_reviewed"
        if (
            status == "approved"
            and request_data.get("category") == "private_patient"
            and request_data.get("paymentStatus") != "verified"
        ):
            return "payment_not_verified"
        transaction.update(
            request_ref,
            {
                "status": status,
                "reviewedAt": firestore.SERVER_TIMESTAMP,
                "reviewerUid": claims["uid"],
            },
        )
        return "updated"

    try:
        result = update_request(transaction)
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not review consultation request")
        return jsonify({"error": "request_review_failed"}), 500

    if result == "not_found":
        return jsonify({"error": "request_not_found"}), 404
    if result == "already_reviewed":
        return jsonify({"error": "request_already_reviewed"}), 409
    if result == "payment_not_verified":
        return jsonify({"error": "payment_not_verified"}), 409
    return jsonify({"requestId": request_id, "status": status})


@doctor_consultations.route("/api/ict/staff-claims", methods=["POST"])
def set_staff_claim():
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, _ = identity
    admin_error = _ict_authorized(claims)
    if admin_error:
        return admin_error

    body = _json_object()
    email = body.get("email") if body else None
    enabled = body.get("enabled") if body else None
    if (
        not isinstance(email, str)
        or not re.fullmatch(r"[^@\s]+@[^@\s]+\.[^@\s]+", email.strip())
        or not isinstance(enabled, bool)
    ):
        return jsonify({"error": "invalid_staff_details"}), 400
    email = email.strip().lower()

    try:
        user = auth_client.get_user_by_email(email)
        custom_claims = dict(user.custom_claims or {})
        if enabled:
            custom_claims["staff"] = True
        else:
            custom_claims.pop("staff", None)
        auth_client.set_custom_user_claims(user.uid, custom_claims)
    except auth.UserNotFoundError:
        return jsonify({"error": "staff_account_not_found"}), 404
    except (ValueError, exceptions.FirebaseError):
        current_app.logger.exception("Could not update staff custom claims")
        return jsonify({"error": "staff_claim_update_failed"}), 500
    return jsonify({"uid": user.uid, "email": user.email, "staff": enabled})


@doctor_consultations.route("/api/doctor/unit-users", methods=["GET"])
def list_order_assignees():
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, db = identity
    doctor_error = _doctor_request_error(claims, db)
    if doctor_error:
        return doctor_error

    unit = request.args.get("unit", "")
    if unit not in _ORDER_UNITS:
        return jsonify({"error": "invalid_order_unit"}), 400
    try:
        users = []
        for document in (
            db.collection("unit_users")
            .where("role", "==", unit)
            .stream()
        ):
            if document.to_dict().get("active") is not True:
                continue
            try:
                user = auth_client.get_user(document.id)
            except auth.UserNotFoundError:
                continue
            if not _has_only_unit_role(user.custom_claims or {}, unit):
                continue
            users.append(
                {
                    "uid": document.id,
                    "displayName": document.to_dict().get("displayName", ""),
                }
            )
        return jsonify({"users": users})
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not list order assignees")
        return jsonify({"error": "unit_user_store_unavailable"}), 503


@doctor_consultations.route("/api/doctor/unit-orders", methods=["GET", "POST"])
def manage_doctor_unit_orders():
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, db = identity
    doctor_error = _doctor_request_error(claims, db)
    if doctor_error:
        return doctor_error
    doctor_uid = claims["uid"]

    if request.method == "GET":
        consultation_id = request.args.get("consultationId", "").strip()
        if not consultation_id:
            return jsonify({"error": "consultation_id_required"}), 400
        consultation = (
            db.collection("consultations")
            .document(consultation_id)
            .get()
        )
        if not consultation.exists or consultation.to_dict().get("doctorUid") != doctor_uid:
            return jsonify({"error": "consultation_not_found"}), 404
        try:
            orders = []
            for document in (
                db.collection("doctor_unit_orders")
                .where("consultationId", "==", consultation_id)
                .stream()
            ):
                private_order = document.to_dict()
                if private_order.get("doctorUid") != doctor_uid:
                    continue
                public_order = (
                    db.collection(_unit_order_collection(private_order["unit"]))
                    .document(document.id)
                    .get()
                )
                if public_order.exists:
                    orders.append(
                        {
                            "orderId": document.id,
                            "unit": private_order["unit"],
                            "patientCode": private_order["patientCode"],
                            **public_order.to_dict(),
                        }
                    )
            return jsonify({"orders": orders})
        except (KeyError, exceptions.FirebaseError):
            current_app.logger.exception("Could not list doctor unit orders")
            return jsonify({"error": "unit_order_store_unavailable"}), 503

    body = _json_object()
    consultation_id = body.get("consultationId") if body else None
    unit = body.get("unit") if body else None
    assigned_uid = body.get("assignedUid") if body else None
    details = body.get("details") if body else None
    valid_unit = isinstance(unit, str) and unit in _ORDER_UNITS
    values = _unit_order_values(unit, details) if valid_unit else None
    if (
        set(body or {}) != {"consultationId", "unit", "assignedUid", "details"}
        or not isinstance(consultation_id, str)
        or not consultation_id.strip()
        or not valid_unit
        or not isinstance(assigned_uid, str)
        or not assigned_uid.strip()
        or values is None
    ):
        return jsonify({"error": "invalid_unit_order"}), 400

    consultation = (
        db.collection("consultations")
        .document(consultation_id.strip())
        .get()
    )
    if (
        not consultation.exists
        or consultation.to_dict().get("doctorUid") != doctor_uid
        or consultation.to_dict().get("status") == "completed"
    ):
        return jsonify({"error": "consultation_not_found"}), 404

    try:
        assignee = auth_client.get_user(assigned_uid.strip())
    except auth.UserNotFoundError:
        return jsonify({"error": "unit_assignee_not_found"}), 404
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not verify unit order assignee")
        return jsonify({"error": "unit_assignee_lookup_failed"}), 503
    if not _has_only_unit_role(assignee.custom_claims or {}, unit):
        return jsonify({"error": "unit_assignee_role_required"}), 403

    order_id = uuid.uuid4().hex
    patient_code = f"MC-{secrets.token_hex(4).upper()}"
    public_collection = _unit_order_collection(unit)
    public_order = {
        "orderId": order_id,
        "assignedUid": assignee.uid,
        "patientCode": patient_code,
        **values,
        "status": "pending",
        "createdAt": firestore.SERVER_TIMESTAMP,
    }
    if unit == "lab":
        public_order["result"] = ""
    elif unit == "radiology":
        public_order["report"] = ""
    private_order = {
        "consultationId": consultation_id.strip(),
        "patientUid": consultation.to_dict().get("patientUid"),
        "doctorUid": doctor_uid,
        "unit": unit,
        "assignedUid": assignee.uid,
        "patientCode": patient_code,
        "createdAt": firestore.SERVER_TIMESTAMP,
    }
    transaction = db.transaction()

    @firestore.transactional
    def create_order(transaction):
        transaction.create(
            db.collection("doctor_unit_orders").document(order_id),
            private_order,
        )
        transaction.create(
            db.collection(public_collection).document(order_id),
            public_order,
        )

    try:
        create_order(transaction)
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not create assigned unit order")
        return jsonify({"error": "unit_order_create_failed"}), 500
    return (
        jsonify(
            {
                "orderId": order_id,
                "unit": unit,
                "patientCode": patient_code,
                "status": "pending",
            }
        ),
        201,
    )


@doctor_consultations.route("/api/unit/orders", methods=["GET"])
def list_assigned_unit_orders():
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    unit = request.args.get("unit", "")
    if unit not in _ORDER_UNITS:
        return jsonify({"error": "invalid_order_unit"}), 400
    if not _has_only_unit_role(claims, unit):
        return jsonify({"error": "unit_role_required"}), 403

    try:
        orders = []
        for document in (
            db.collection(_unit_order_collection(unit))
            .where("assignedUid", "==", claims["uid"])
            .stream()
        ):
            data = document.to_dict()
            if (
                not isinstance(data, dict)
                or data.get("assignedUid") != claims["uid"]
                or set(data) - _UNIT_ORDER_FIELDS[unit]
            ):
                continue
            safe_data = {
                field: value
                for field, value in data.items()
                if field in _UNIT_ORDER_FIELDS[unit]
            }
            for field, value in list(safe_data.items()):
                if hasattr(value, "isoformat"):
                    safe_data[field] = value.isoformat()
            orders.append({**safe_data, "orderId": document.id})
        return jsonify({"orders": orders})
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not list assigned unit orders")
        return jsonify({"error": "unit_order_store_unavailable"}), 503


@doctor_consultations.route("/api/finance/payment-verifications", methods=["GET"])
def list_payment_verifications():
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    if not _has_only_unit_role(claims, "finance"):
        return jsonify({"error": "finance_role_required"}), 403

    try:
        verifications = []
        for document in (
            db.collection("consultation_requests")
            .where("category", "==", "private_patient")
            .stream()
        ):
            data = document.to_dict()
            if data.get("category") != "private_patient":
                continue
            reference = data.get("paymentReference")
            if not isinstance(reference, str) or not reference.strip():
                continue
            verifications.append(
                {
                    "requestId": document.id,
                    "paymentReference": reference,
                    "amount": data.get("verifiedAmount"),
                    "status": data.get("paymentStatus", "pending"),
                }
            )
        return jsonify({"verifications": verifications})
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not list payment verifications")
        return jsonify({"error": "payment_store_unavailable"}), 503


@doctor_consultations.route(
    "/api/finance/notifications/installation",
    methods=["POST", "DELETE"],
)
def manage_finance_notification_installation():
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    if not _has_only_unit_role(claims, "finance"):
        return jsonify({"error": "finance_role_required"}), 403

    body = _json_object()
    fid = body.get("fid") if body else None
    if (
        set(body or {}) != {"fid"}
        or not isinstance(fid, str)
        or not 10 <= len(fid) <= 200
    ):
        return jsonify({"error": "invalid_notification_installation"}), 400

    installation_id = hashlib.sha256(fid.encode("utf-8")).hexdigest()
    installation_ref = db.collection("finance_push_installations").document(
        installation_id
    )
    try:
        if request.method == "DELETE":
            installation_ref.delete()
            return jsonify({"registered": False})
        installation_ref.set(
            {
                "uid": claims["uid"],
                "fid": fid,
                "updatedAt": firestore.SERVER_TIMESTAMP,
            }
        )
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not save Finance push installation")
        return jsonify({"error": "notification_registration_failed"}), 503
    return jsonify({"registered": True})


@doctor_consultations.route(
    "/api/finance/payment-verifications/<request_id>",
    methods=["PATCH"],
)
def review_payment_verification(request_id):
    identity, claims, error = _request_identity()
    if error:
        return error
    _, db = identity
    if not _has_only_unit_role(claims, "finance"):
        return jsonify({"error": "finance_role_required"}), 403

    body = _json_object()
    amount = body.get("amount") if body else None
    status = body.get("status") if body else None
    valid_amount = (
        amount is None
        or (
            not isinstance(amount, bool)
            and isinstance(amount, (int, float))
            and 0 < amount <= 1000000000
            and math.isfinite(amount)
        )
    )
    if (
        set(body or {}) != {"amount", "status"}
        or not valid_amount
        or not isinstance(status, str)
        or status not in {"verified", "rejected"}
        or (status == "verified" and amount is None)
    ):
        return jsonify({"error": "invalid_payment_verification"}), 400

    request_ref = db.collection("consultation_requests").document(request_id)
    transaction = db.transaction()

    @firestore.transactional
    def update_payment(transaction):
        request_snapshot = transaction.get(request_ref)
        if not request_snapshot.exists:
            return "not_found"
        request_data = request_snapshot.to_dict()
        if (
            request_data.get("category") != "private_patient"
            or not isinstance(request_data.get("paymentReference"), str)
        ):
            return "not_payment_request"
        if request_data.get("paymentStatus", "pending") != "pending":
            return "already_reviewed"
        transaction.update(
            request_ref,
            {
                "paymentStatus": status,
                "verifiedAmount": float(amount) if amount is not None else None,
                "financeReviewedAt": firestore.SERVER_TIMESTAMP,
                "financeReviewerUid": claims["uid"],
                "status": "approved" if status == "verified" else "rejected",
            },
        )
        return "updated"

    try:
        result = update_payment(transaction)
    except exceptions.FirebaseError:
        current_app.logger.exception("Could not review payment reference")
        return jsonify({"error": "payment_verification_failed"}), 500
    if result == "not_found":
        return jsonify({"error": "payment_request_not_found"}), 404
    if result == "not_payment_request":
        return jsonify({"error": "payment_reference_required"}), 400
    if result == "already_reviewed":
        return jsonify({"error": "payment_already_reviewed"}), 409
    return jsonify({"requestId": request_id, "status": status, "amount": amount})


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
            try:
                doctor_claim = (
                    auth_client.get_user(document.id).custom_claims or {}
                ).get("doctor") is True
            except auth.UserNotFoundError:
                doctor_claim = False
            except exceptions.FirebaseError:
                current_app.logger.exception(
                    "Could not verify doctor claim for %s",
                    document.id,
                )
                return jsonify({"error": "doctor_claim_lookup_failed"}), 503
            doctors.append(
                {
                    "uid": document.id,
                    "username": data.get("username", ""),
                    "displayName": data.get("displayName", ""),
                    "departmentIds": data.get("departmentIds", []),
                    "specialty": data.get("specialty", ""),
                    "licenseNumber": data.get("licenseNumber", ""),
                    "active": data.get("active") is True,
                    "doctorClaim": doctor_claim,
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
    specialty = body.get("specialty")
    department_ids = _doctor_department_ids(db, specialty)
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
        or department_ids is None
    ):
        return jsonify({"error": "invalid_doctor_details"}), 400
    if not department_ids:
        return jsonify({"error": "specialty_department_unavailable"}), 409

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
                "specialty": specialty,
                "departmentIds": department_ids,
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
                "specialty": specialty,
                "departmentIds": department_ids,
                "mustChangePassword": True,
            }
        ),
        201,
    )


@doctor_consultations.route(
    "/api/ict/doctors/<doctor_uid>/refresh-claims",
    methods=["POST"],
)
def refresh_doctor_claims(doctor_uid):
    identity, claims, error = _request_identity()
    if error:
        return error
    auth_client, db = identity
    admin_error = _ict_authorized(claims)
    if admin_error:
        return admin_error

    doctor_snapshot = db.collection("doctors").document(doctor_uid).get()
    if not doctor_snapshot.exists or doctor_snapshot.to_dict().get("active") is not True:
        return jsonify({"error": "active_doctor_not_found"}), 404

    try:
        user = auth_client.get_user(doctor_uid)
        custom_claims = dict(user.custom_claims or {})
        custom_claims.update({"doctor": True, "role": "doctor"})
        auth_client.set_custom_user_claims(doctor_uid, custom_claims)
    except auth.UserNotFoundError:
        return jsonify({"error": "doctor_auth_account_not_found"}), 404
    except (ValueError, exceptions.FirebaseError):
        current_app.logger.exception(
            "Could not refresh doctor custom claims for %s",
            doctor_uid,
        )
        return jsonify({"error": "doctor_claim_update_failed"}), 500
    return jsonify({"uid": doctor_uid, "doctor": True})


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
        not _has_only_unit_role(claims, "doctor")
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
    if not _is_patient_account(claims):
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
    doctor_error = _doctor_request_error(claims, db)
    if doctor_error:
        return doctor_error

    body = _json_object()
    new_status = body.get("status") if body else None
    scheduled_for = body.get("scheduledFor", "") if body else ""
    if not isinstance(new_status, str) or new_status not in {
        "in_progress",
        "scheduled",
        "completed",
    }:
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
