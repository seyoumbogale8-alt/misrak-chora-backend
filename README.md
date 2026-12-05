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

## Language and AI setup

The app's selectable languages are Amharic, English, Tigrinya, Afaan Oromoo,
Afar, and Somali. Offline handbook translations are bundled with the app.
Online medical chat sends the selected language to the backend.

To enable Gemini answers, configure `GEMINI_API_KEY` in the backend hosting
environment. `GEMINI_MODEL` is optional and defaults to `gemini-2.5-flash`.
Do not put the key in Flutter code or commit it. The app asks the user before
sending their question and recent chat context to Google Gemini. Without this
key, online answers remain limited to the existing Amharic and English
responses; the other selected languages are reported as unavailable instead
of being silently answered in the wrong language.

## Google sign-in and consultation requests

Enable Google as a Firebase Authentication provider and configure the OAuth
client for each deployed platform. Also enable Email/Password authentication
for doctor accounts. The consultation screen creates a Firebase account on
first Google sign-in and submits an eligibility or payment reference for staff
review.

Patient eligibility requests remain pending until authorized hospital staff
verify the payment reference or membership card. An approved request is
required before the backend accepts a consultation request.

## Doctor portal and department consultations

Patients choose a department and submit either a text consultation or an
appointment request. The backend verifies the Firebase ID token and approved
eligibility, then assigns the request to the active doctor in that department
with the fewest open consultations. Text messages and appointment details are
stored in Firestore; Firebase Storage is not used. Appointment times are
requests for the doctor to confirm, not automatic calendar bookings.

Doctors use a separate username/password sign-in. ICT creates accounts through
the doctor administration page; public doctor registration is not available.
The page generates a strong one-time temporary password and shows it only
after successful creation; ICT should copy and share it with the doctor through
a secure channel. The first login requires the doctor to change that password.
Usernames are mapped to internal Firebase Auth email aliases and are not
contact email addresses.

The backend must be deployed with Firebase Admin SDK credentials and these
environment variables:

- `FIREBASE_PROJECT_ID=ecl3h-ai`
- `FIREBASE_SERVICE_ACCOUNT_JSON` containing the server-side service account
  JSON, or Application Default Credentials configured on the backend host
- `ICT_ADMIN_UID` set to the Firebase Auth UID of the single ICT administrator

The ICT administrator signs in with Google in the doctor administration page.
If the backend reports that `ICT_ADMIN_UID` is not configured, copy the UID
shown there into the backend host's environment settings and redeploy the
backend. Never place service account credentials in Flutter code or commit
them. Grant the backend service account only the Firebase Auth and Firestore
permissions it needs.

When a doctor leaves, deactivate the account in the ICT page rather than
deleting its medical history. The backend disables sign-in, revokes refresh
tokens, and reassigns open consultations to other active doctors in the same
department. The doctor is excluded from new assignments while reassignment is
in progress. If no replacement is available, create a doctor in that
department and retry deactivation. New doctors must use unique usernames.

For local development, set
`--dart-define=CONSULTATION_API_BASE_URL=http://127.0.0.1:8000` when the Flask
backend runs locally. The default Flutter API URL points to the deployed
backend, which must be updated before these new endpoints can be used there.

Deploy the Firestore rules with `firebase deploy --only firestore:rules`.
Only authenticated users can create and read their own eligibility requests;
consultation records and messages are limited to the patient and assigned,
active doctor. The application does not implement a payment-provider API or
audio/video calls.
