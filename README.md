# east_command_hospital_ai

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Doctor consultation deployment

Consultation intake is disabled by default. Before enabling it:

1. Deploy Firestore and Storage rules with `firebase deploy --only firestore:rules,storage --project ecl3h-ai`. These keep consultation records and receipt images private while preserving read-only access to the app's public hospital and department data.
2. Configure Firestore TTL on the `expires_at` field for the `consultation_requests` collection group (90-day expiry). For example: `gcloud firestore fields ttls update expires_at --collection-group=consultation_requests --enable-ttl --project=ecl3h-ai`.
3. Configure Render environment variables from `backend/.env.example`. The service account needs Firestore document create access and access to write/delete objects in the private receipt bucket. Keep the JSON private; never commit it.
4. Configure Firebase App Check for the web app with a reCAPTCHA v3 site key. Set that public site key in Render and build Hosting with `--dart-define=FIREBASE_APP_CHECK_SITE_KEY=<site-key>`. The API verifies App Check tokens before accepting patient data.
5. Set `CONSULTATION_PAYMENT_INSTRUCTIONS` only to payment details approved by the hospital. Leave it empty to keep Private Wing submissions disabled.
6. After verifying the rules, bucket privacy, TTL, App Check, and payment details, set `CONSULTATION_ENABLED=true` and `FIRESTORE_TTL_ENABLED=true`.

The public API only creates requests; it has no patient-record listing or read endpoint. Submitted eligibility IDs and payment references are marked for manual staff verification. Staff access is managed through Firebase project IAM.
