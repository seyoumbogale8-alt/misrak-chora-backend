import json
import os
import re
import threading
import time
import uuid
from datetime import datetime, timedelta, timezone

from flask import jsonify, request


HOSPITAL_PHONE = "0252115095"
RETENTION_DAYS = 90
MAX_SUBMISSION_BYTES = 32 * 1024
ALLOWED_CATEGORIES = {
    "defense_member",
    "military_family",
    "civil_service_staff",
    "pension",
    "private_wing",
}
_RATE_LIMIT_WINDOW_SECONDS = 60 * 60
_RATE_LIMIT_MAX_REQUESTS = 5
_RATE_LIMITS = {}
_RATE_LIMIT_LOCK = threading.Lock()
_FIREBASE_APP = None
_FIREBASE_APP_LOCK = threading.Lock()


def _service_account_info():
    raw = os.environ.get("FIREBASE_SERVICE_ACCOUNT_JSON", "")
    try:
        info = json.loads(raw)
    except (TypeError, ValueError):
        return None
    if not isinstance(info, dict) or not info.get("project_id"):
        return None
    return info


def _submission_enabled():
    return (
        os.environ.get("CONSULTATION_ENABLED", "").lower() == "true"
        and os.environ.get("FIRESTORE_TTL_ENABLED", "").lower() == "true"
        and _service_account_info() is not None
        and bool(os.environ.get("FIREBASE_APP_CHECK_SITE_KEY", "").strip())
    )


def _firebase_credentials(info):
    from google.oauth2 import service_account

    return service_account.Credentials.from_service_account_info(info)


def _firestore_client():
    from google.cloud import firestore

    info = _service_account_info()
    if info is None:
        raise RuntimeError("Consultation storage is not configured")
    return firestore.Client(
        project=info["project_id"],
        credentials=_firebase_credentials(info),
    )


def _verify_app_check(token):
    if not token:
        return False
    info = _service_account_info()
    if info is None:
        return False
    try:
        import firebase_admin
        from firebase_admin import app_check, credentials

        global _FIREBASE_APP
        with _FIREBASE_APP_LOCK:
            if _FIREBASE_APP is None:
                try:
                    _FIREBASE_APP = firebase_admin.get_app("consultations")
                except ValueError:
                    _FIREBASE_APP = firebase_admin.initialize_app(
                        credentials.Certificate(info),
                        options={"projectId": info["project_id"]},
                        name="consultations",
                    )
        app_check.verify_token(token, app=_FIREBASE_APP)
        return True
    except Exception as exc:
        print(f"Consultation App Check failed ({type(exc).__name__}).")
        return False


def _allowed_origin(origin):
    if not origin:
        return True
    allowed = {
        value.strip()
        for value in os.environ.get(
            "CONSULTATION_ALLOWED_ORIGINS",
            "https://ecl3h-ai.web.app,https://ecl3h-ai.firebaseapp.com,"
            "http://localhost:5000,http://localhost:8080",
        ).split(",")
        if value.strip()
    }
    return origin in allowed


def _rate_limited(client_key):
    now = time.monotonic()
    with _RATE_LIMIT_LOCK:
        recent = [
            timestamp
            for timestamp in _RATE_LIMITS.get(client_key, [])
            if now - timestamp < _RATE_LIMIT_WINDOW_SECONDS
        ]
        if len(recent) >= _RATE_LIMIT_MAX_REQUESTS:
            _RATE_LIMITS[client_key] = recent
            return True
        recent.append(now)
        _RATE_LIMITS[client_key] = recent
        return False


def _clean_text(value):
    if not isinstance(value, str):
        return ""
    return re.sub(r"[\x00-\x1f\x7f]", " ", value).strip()


def _validate_payload(payload, private_wing_enabled):
    if not isinstance(payload, dict):
        return None, "Invalid request data."

    name = _clean_text(payload.get("name"))
    phone = _clean_text(payload.get("phone"))
    symptoms = _clean_text(payload.get("symptoms"))
    preferred_contact = _clean_text(payload.get("preferred_contact"))
    category = _clean_text(payload.get("patient_category"))
    if not 2 <= len(name) <= 100:
        return None, "Enter a name between 2 and 100 characters."
    if not re.fullmatch(r"(?:\+251[79]\d{8}|0[79]\d{8})", phone):
        return None, "Enter a valid Ethiopian mobile number."
    if not 10 <= len(symptoms) <= 2000:
        return None, "Describe the symptoms in 10 to 2,000 characters."
    if preferred_contact not in {"phone", "sms", "whatsapp"}:
        return None, "Choose a valid preferred contact method."
    if category not in ALLOWED_CATEGORIES:
        return None, "Choose a valid patient category."
    if payload.get("consent") is not True:
        return None, "Consent is required before submitting."
    record = {
        "name": name,
        "phone": phone,
        "symptoms": symptoms,
        "preferred_contact": preferred_contact,
        "patient_category": category,
        "consent": True,
        "created_at": datetime.now(timezone.utc),
        "expires_at": datetime.now(timezone.utc) + timedelta(days=RETENTION_DAYS),
        "retention_days": RETENTION_DAYS,
    }

    if category == "military_family":
        family_card = _clean_text(payload.get("family_card_number"))
        sponsor_id = _clean_text(payload.get("sponsor_id"))
        relationship = _clean_text(payload.get("relationship_note"))
        if family_card and 2 <= len(family_card) <= 80:
            record["family_card_number"] = family_card
        elif (
            2 <= len(sponsor_id) <= 80
            and 2 <= len(relationship) <= 120
        ):
            record["sponsor_id"] = sponsor_id
            record["relationship_note"] = relationship
        else:
            return None, (
                "Enter a family/dependent card number, or a sponsor ID and "
                "relationship."
            )
        record["verification_status"] = "pending_manual_verification"
    elif category == "private_wing":
        if not private_wing_enabled:
            return None, "Private consultation payment instructions are not configured."
        payment_reference = _clean_text(payload.get("payment_reference"))
        if not 3 <= len(payment_reference) <= 100:
            return None, "Enter a valid payment transaction reference."
        record["payment_reference"] = payment_reference
        record["payment_status"] = "pending_manual_verification"
    else:
        verification_id = _clean_text(payload.get("verification_id"))
        if not 2 <= len(verification_id) <= 80:
            return None, "Enter your required ID/card number."
        record["verification_id"] = verification_id
        record["verification_status"] = "pending_manual_verification"

    return record, None


def register_consultation_routes(app):
    @app.get("/api/consultation-config")
    def consultation_config():
        private_wing_enabled = bool(
            _submission_enabled()
            and os.environ.get("CONSULTATION_PAYMENT_INSTRUCTIONS", "").strip()
        )
        return jsonify(
            {
                "intake_enabled": _submission_enabled(),
                "private_wing_enabled": private_wing_enabled,
                "app_check_required": True,
                "payment_instructions": (
                    os.environ.get("CONSULTATION_PAYMENT_INSTRUCTIONS", "").strip()
                    if private_wing_enabled
                    else ""
                ),
                "hospital_phone": HOSPITAL_PHONE,
            }
        )

    @app.post("/api/consultations")
    def create_consultation():
        if not _allowed_origin(request.headers.get("Origin", "")):
            return jsonify({"error": "This origin is not allowed."}), 403
        if _rate_limited(request.remote_addr or "unknown"):
            return jsonify({"error": "Too many requests. Please try again later."}), 429
        if not _submission_enabled():
            return jsonify(
                {"error": "Consultation requests are temporarily unavailable."}
            ), 503
        if not _verify_app_check(
            request.headers.get("X-Firebase-AppCheck", "").strip()
        ):
            return jsonify(
                {"error": "Security verification failed. Please reload and try again."}
            ), 401

        if request.content_length and request.content_length > MAX_SUBMISSION_BYTES:
            return jsonify({"error": "The submission is too large."}), 413
        if request.mimetype != "application/json":
            return jsonify(
                {"error": "Submit a JSON request. Receipt uploads are disabled."}
            ), 415
        payload = request.get_json(silent=True)

        private_wing_enabled = bool(
            os.environ.get("CONSULTATION_PAYMENT_INSTRUCTIONS", "").strip()
        )
        record, validation_error = _validate_payload(payload, private_wing_enabled)
        if validation_error:
            return jsonify({"error": validation_error}), 400

        request_id = str(uuid.uuid4())
        try:
            _firestore_client().collection("consultation_requests").document(
                request_id
            ).create(record)
        except Exception as exc:
            print(f"Consultation storage failed ({type(exc).__name__}).")
            return jsonify(
                {"error": "The request could not be saved. Please try again later."}
            ), 503

        return jsonify(
            {
                "request_id": request_id,
                "status": "pending_manual_verification",
            }
        ), 201
