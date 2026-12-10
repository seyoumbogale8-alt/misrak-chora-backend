import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../services/doctor_consultations_api.dart';
import 'doctor_portal_screen.dart';
import 'ict_admin_screens.dart';
import 'unit_portal_screens.dart';

const Map<String, String> _portalUnitTitles = {
  'card_room': 'Card Room',
  'pharmacy': 'Pharmacy',
  'lab': 'Laboratory',
  'radiology': 'Radiology',
  'finance': 'Finance',
};

class PortalRouteGuard extends StatelessWidget {
  const PortalRouteGuard({
    super.key,
    required this.patientBuilder,
    this.expectedRole,
  });

  final Widget Function() patientBuilder;
  final String? expectedRole;

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty) {
      return expectedRole == null
          ? patientBuilder()
          : const _PortalDenied(
              message: 'Firebase authentication is not initialized.',
            );
    }
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.idTokenChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting &&
            !authSnapshot.hasData) {
          return const _PortalLoading();
        }
        final user = authSnapshot.data;
        if (user == null) return _loginPage();
        return FutureBuilder<Map<String, dynamic>>(
          key: ValueKey('${user.uid}:${user.refreshToken}'),
          future: _readAccess(user),
          builder: (context, accessSnapshot) {
            if (accessSnapshot.hasError) {
              return const _PortalDenied(
                message: 'Could not verify account access. Please retry or sign in again.',
              );
            }
            if (!accessSnapshot.hasData) return const _PortalLoading();
            final access = accessSnapshot.data!;
            final roles = (access['unitRoles'] as List<dynamic>)
                .whereType<String>()
                .toSet();
            if (access['roleConflict'] == true || roles.length > 1) {
              return const _PortalDenied(
                message: 'This account has conflicting unit roles. Contact ICT administration.',
              );
            }

            if (expectedRole != null) {
              return _expectedPage(access, roles);
            }
            if (access['ictAdmin'] == true) {
              return IctDoctorAdminScreen(languageCode: 'en');
            }
            if (roles.contains('doctor') && access['doctorActive'] != true) {
              return const _PortalDenied(
                message:
                    'This doctor account is inactive or not fully configured.',
              );
            }
            if (roles.isNotEmpty) return _unitPage(roles.single);
            if (access['staff'] == true) {
              return const HospitalStaffReviewScreen(languageCode: 'en');
            }
            if (access['ictAdminClaim'] == true) {
              return const _PortalDenied(
                message: 'ICT administrator access is no longer configured.',
              );
            }
            return patientBuilder();
          },
        );
      },
    );
  }

  Widget _loginPage() {
    switch (expectedRole) {
      case 'doctor':
        return const DoctorPortalScreen(languageCode: 'en');
      case 'ict_admin':
        return const IctDoctorAdminScreen(languageCode: 'en');
      case 'staff':
        return const HospitalStaffReviewScreen(languageCode: 'en');
      case 'card_room':
      case 'pharmacy':
      case 'lab':
      case 'radiology':
      case 'finance':
        return _UnitEmailPasswordSignIn(role: expectedRole!);
      default:
        return patientBuilder();
    }
  }

  Widget _expectedPage(Map<String, dynamic> access, Set<String> roles) {
    switch (expectedRole) {
      case 'ict_admin':
        return access['ictAdmin'] == true
            ? IctDoctorAdminScreen(languageCode: 'en')
            : const _PortalDenied(
                message: 'ICT administrator access is required.',
              );
      case 'staff':
        return access['staff'] == true
            ? const HospitalStaffReviewScreen(languageCode: 'en')
            : const _PortalDenied(
                message: 'Hospital staff access is required.',
              );
      case 'doctor':
        return roles.contains('doctor') && access['doctorActive'] == true
            ? const DoctorPortalScreen(languageCode: 'en')
            : const _PortalDenied(message: 'Active doctor access is required.');
      case 'card_room':
      case 'pharmacy':
      case 'lab':
      case 'radiology':
      case 'finance':
        return roles.contains(expectedRole)
            ? _unitPage(expectedRole!)
            : const _PortalDenied(
                message: 'This account is not assigned to this unit.',
              );
      default:
        return const _PortalDenied(message: 'Unknown portal route.');
    }
  }

  Widget _unitPage(String role) {
    if (role == 'doctor') return const DoctorPortalScreen(languageCode: 'en');
    return UnitPortalScreen(role: role, languageCode: 'en');
  }

  Future<Map<String, dynamic>> _readAccess(User user) async {
    final api = DoctorConsultationsApi();
    try {
      final token = await user.getIdToken();
      if (token == null) throw StateError('Missing Firebase ID token');
      final access = await api.getSession(idToken: token);
      if (access['refreshToken'] == true) {
        await user.getIdToken(true);
      }
      return access;
    } finally {
      api.close();
    }
  }
}

class _UnitEmailPasswordSignIn extends StatefulWidget {
  const _UnitEmailPasswordSignIn({required this.role});

  final String role;

  @override
  State<_UnitEmailPasswordSignIn> createState() =>
      _UnitEmailPasswordSignInState();
}

class _UnitEmailPasswordSignInState extends State<_UnitEmailPasswordSignIn> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signInWithEmail() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
    } on FirebaseAuthException {
      if (mounted) setState(() => _error = 'Email or password is incorrect.');
    } on Exception {
      if (mounted) setState(() => _error = 'Sign-in failed.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('${_portalUnitTitles[widget.role]} sign in')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Username / email',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _password,
                obscureText: true,
                onSubmitted: (_) => _signInWithEmail(),
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _busy ? null : _signInWithEmail,
                child: Text(_busy ? 'Signing in…' : 'Sign in'),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _PortalLoading extends StatelessWidget {
  const _PortalLoading();

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: CircularProgressIndicator()));
}

class _PortalDenied extends StatelessWidget {
  const _PortalDenied({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => FirebaseAuth.instance.signOut(),
              child: const Text('Sign out'),
            ),
          ],
        ),
      ),
    ),
  );
}
