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

## Public patient experience and consultation requests

Enable Google as a Firebase Authentication provider and configure the OAuth
client for each deployed platform. The patient app is available without signing
in for health information and hospital locations. Sign-in is requested only
when a patient opens online consultation; the consultation screen creates a
Firebase account on first Google sign-in and submits an eligibility or payment
reference for staff review.

Patient eligibility requests remain pending until authorized hospital staff
verify the payment reference or membership card. An approved request is
required before the backend accepts a consultation request.

After Google sign-in, the patient eligibility form supports existing-card
lookup or new registration. The form language may be Amharic only, English
only, or both complete language sets; mixed-language fields are rejected.
New private patients submit a payment transaction reference to Finance.
Finance verification automatically approves the request and advances the
patient to OPD selection. Existing cards and non-private categories are
approved through their card lookup. The OPD step lists only active
doctor-assigned OPD 1, 2, 3, Dental, Eye, Hypertension/DM, and Psychiatry
options returned by the backend.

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

Open the dedicated `/doctor` route to sign in as a doctor. Open `/ict-admin`
for ICT administration of doctors, departments, locations, and pending
eligibility requests. The Create doctor account form asks for the doctor's
specialty, not a hospital department list. Supported specialties are General
Practitioner, Internal Medicine, Pediatrics, Surgery, OB/GYN, Emergency
Medicine, Orthopedics, Ophthalmology, Dermatology, and Dental. The backend
maps each specialty to the matching active hospital department for consultation
assignment. New doctors receive the `doctor: true` custom claim and an active
`/doctors/{uid}` profile. Existing active doctor profiles can have their claim
repaired from the doctor list. Department creation and updates require both
`location_en` and `location_am`; the admin page also flags records where either
value is missing.

To grant hospital staff access, the person must first sign in to the app with
their Google account so the Firebase Auth user exists. In ICT administration,
open **Manage hospital staff access**, enter that account's email, and grant
the staff claim. The user must sign out and back in to refresh their ID token.
Staff can then use **Hospital staff request review** to approve or reject
pending patient requests. ICT can review requests directly in the admin page
as well. The review endpoint only changes pending requests and records the
reviewer UID and review timestamp.

## Isolated hospital-unit portals

Each account may have only one operational unit claim: `doctor`, `card_room`,
`pharmacy`, `lab`, `radiology`, or `finance`. The separate `staff` claim permits
eligibility-request review only. The ICT administrator is identified by
`ICT_ADMIN_UID`; the backend installs an `ict_admin` claim when the account
first loads `/api/session`. ICT administration does not grant unit-data access.

The public patient experience does not display provider portal links. Open or
bookmark the provider's dedicated route on each hospital workstation. The
routes are `/doctor` and `/doctor-login`,
`/card-room`, `/pharmacy`, `/laboratory`, `/radiology`, `/finance`,
`/staff-review`, and `/ict-admin`. The app checks `/api/session` before opening
a portal and sends conflicting or mismatched roles to an access-denied screen.
Backend endpoints and Firestore rules independently enforce the same access
boundaries; a frontend route is not an authorization boundary by itself.

Provider accounts sign in with email/password; Google sign-in is not offered
for unit logins. In the ICT administration page, **Manage unit roles** creates
an Email/Password account for a new unit email, or sets/resets the password on
an existing Firebase account, and assigns Card Room, Pharmacy, Laboratory,
Radiology, or Finance access. Passwords must be 12-128 characters. Share
temporary passwords through a secure channel. A role change replaces the
account's existing operational unit role; the user must refresh their ID token
(signing out and back in is the simplest way). Doctor accounts are created and
managed separately by the doctor tools. Only `staff` and `card_room` can review eligibility requests.
Private-patient requests cannot be approved until Finance marks their payment
reference verified.

Doctors create and assign medication, laboratory, and imaging orders from an
assigned consultation. Unit collections contain an opaque patient code and
only the fields needed by that unit; the patient/consultation mapping is kept
in a separate doctor-only collection. Pharmacy may update dispensing status,
Laboratory may record results, and Radiology may record reports, only on orders
assigned to that user. Finance receives only a private-patient request ID
(needed for the review action), payment reference, payment status, and
Finance-entered verified amount; it receives no patient identity or clinical
fields.

Hospital location and contact details are returned by `/api/hospital-info`.
The app's Hospital Information view uses that endpoint, while the Departments
view reads public department names and locations from Firestore. Department
documents are public information; all department writes remain restricted to
the ICT-authorized backend routes.

The backend must be deployed with Firebase Admin SDK credentials and these
environment variables:

- `FIREBASE_PROJECT_ID=ecl3h-ai`
- `FIREBASE_SERVICE_ACCOUNT_JSON` containing the server-side service account
  JSON, or Application Default Credentials configured on the backend host
- `ICT_ADMIN_UID` set to the Firebase Auth UID of the single ICT administrator

The ICT administrator signs in with email/password at `/ict-admin`. If the
existing ICT administrator account is Google-only, use **Set password using
existing Google account** on that page once; this verifies the UID with the
backend and links Email/Password to the same Firebase account. Thereafter use
email/password. Once signed in, **ICT account profile and password** lets the
administrator update the display name, add/change a password, or request an
email change. If Google is linked, sensitive changes reauthenticate with that
Google account instead of requiring the old password. Email changes take
effect after verification; the UID remains the same, so `ICT_ADMIN_UID` does
not need updating. If the backend reports
that `ICT_ADMIN_UID` is not configured, copy the UID shown there into the
backend host's environment settings and redeploy the backend. Never place
service account credentials in Flutter code or commit them. Grant the backend
service account only the Firebase Auth and Firestore permissions it needs.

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
Eligibility requests are readable by their owner and authorized reviewers;
consultations and messages are limited to the patient and assigned, active
doctor. Unit orders are restricted to their assigned account and sanitized
unit-specific fields. The application does not implement a payment-provider
API or audio/video calls.

After updating the app or backend, deploy the latest backend source to Render,
then rebuild/redeploy the Flutter client. The Firestore rule change makes
department metadata readable so the app can query all departments and filter
inactive ones client-side; no client can write department records.
