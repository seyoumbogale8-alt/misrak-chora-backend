import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class IctAdminProfileScreen extends StatefulWidget {
  const IctAdminProfileScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<IctAdminProfileScreen> createState() => _IctAdminProfileScreenState();
}

class _IctAdminProfileScreenState extends State<IctAdminProfileScreen> {
  final _displayName = TextEditingController();
  final _currentPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  final _newEmail = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _message;

  bool get _hasPasswordProvider =>
      FirebaseAuth.instance.currentUser?.providerData.any(
        (provider) => provider.providerId == 'password',
      ) ??
      false;

  bool get _hasGoogleProvider =>
      FirebaseAuth.instance.currentUser?.providerData.any(
        (provider) => provider.providerId == 'google.com',
      ) ??
      false;

  String _text(String key) {
    final copy = widget.languageCode == 'am' ? _am : _en;
    return copy[key] ?? _en[key] ?? key;
  }

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    _displayName.text = user?.displayName ?? '';
  }

  @override
  void dispose() {
    _displayName.dispose();
    _currentPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    _newEmail.dispose();
    super.dispose();
  }

  Future<void> _saveDisplayName() async {
    final user = FirebaseAuth.instance.currentUser;
    final name = _displayName.text.trim();
    if (user == null || name.isEmpty || name.length > 120) {
      _showError(_text('invalidName'));
      return;
    }
    await _run(() async {
      await user.updateDisplayName(name);
      await user.reload();
      _message = _text('profileSaved');
    });
  }

  Future<void> _savePassword() async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    final password = _newPassword.text;
    if (user == null || email == null) {
      _showError(_text('noAccount'));
      return;
    }
    if (password.length < 12 || password.length > 128) {
      _showError(_text('passwordLength'));
      return;
    }
    if (password != _confirmPassword.text) {
      _showError(_text('passwordMismatch'));
      return;
    }

    await _run(() async {
      await _reauthenticate(user);
      if (_hasPasswordProvider) {
        await user.updatePassword(password);
      } else {
        await user.linkWithCredential(
          EmailAuthProvider.credential(email: email, password: password),
        );
      }
      await FirebaseAuth.instance.currentUser?.reload();
      _currentPassword.clear();
      _newPassword.clear();
      _confirmPassword.clear();
      _message = _hasPasswordProvider
          ? _text('passwordUpdated')
          : _text('passwordAdded');
    });
  }

  Future<void> _requestEmailChange() async {
    final user = FirebaseAuth.instance.currentUser;
    final email = user?.email;
    final requestedEmail = _newEmail.text.trim();
    if (user == null || email == null) {
      _showError(_text('noAccount'));
      return;
    }
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(requestedEmail)) {
      _showError(_text('invalidEmail'));
      return;
    }
    if (requestedEmail.toLowerCase() == email.toLowerCase()) {
      _showError(_text('sameEmail'));
      return;
    }
    await _run(() async {
      await _reauthenticate(user);
      await user.verifyBeforeUpdateEmail(requestedEmail);
      _currentPassword.clear();
      _message = _text('emailVerificationSent');
    });
  }

  Future<void> _reauthenticate(User user) async {
    final hasGoogle = user.providerData.any(
      (provider) => provider.providerId == 'google.com',
    );
    if (hasGoogle) {
      final provider = GoogleAuthProvider();
      if (kIsWeb) {
        await user.reauthenticateWithPopup(provider);
      } else {
        await user.reauthenticateWithProvider(provider);
      }
      return;
    }

    final email = user.email;
    final currentPassword = _currentPassword.text;
    if (!_hasPasswordProvider || email == null || currentPassword.isEmpty) {
      throw _ProfileActionException(_text('currentPasswordRequired'));
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: currentPassword),
    );
  }

  Future<void> _sendPasswordReset() async {
    final email = FirebaseAuth.instance.currentUser?.email;
    if (email == null) {
      _showError(_text('noAccount'));
      return;
    }
    await _run(() async {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      _message = _text('resetSent');
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
      _message = null;
    });
    try {
      await action();
    } on FirebaseAuthException catch (error) {
      if (mounted) setState(() => _error = _authError(error.code));
    } on _ProfileActionException catch (error) {
      if (mounted) setState(() => _error = error.message);
    } on Exception {
      if (mounted) setState(() => _error = _text('actionFailed'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showError(String message) {
    setState(() {
      _error = message;
      _message = null;
    });
  }

  String _authError(String code) => switch (code) {
    'wrong-password' || 'invalid-credential' => _text('wrongCurrentPassword'),
    'user-mismatch' => _text('wrongGoogleAccount'),
    'popup-closed-by-user' => _text('googleAuthCancelled'),
    'email-already-in-use' => _text('emailInUse'),
    'invalid-email' => _text('invalidEmail'),
    'requires-recent-login' => _text('signInAgain'),
    'operation-not-allowed' => _text('emailPasswordDisabled'),
    'provider-already-linked' => _text('passwordAlreadySet'),
    'weak-password' => _text('passwordLength'),
    _ => _text('actionFailed'),
  };

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final hasPassword = _hasPasswordProvider;
    final hasGoogle = _hasGoogleProvider;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(_text('title'))),
        body: Center(child: Text(_text('noAccount'))),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_text('title'))),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(_text('uidNote')),
          const SizedBox(height: 16),
          _section(
            title: _text('profileSection'),
            children: [
              TextFormField(
                initialValue: user.email ?? '',
                readOnly: true,
                decoration: InputDecoration(labelText: _text('currentEmail')),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _displayName,
                maxLength: 120,
                decoration: InputDecoration(labelText: _text('displayName')),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _busy ? null : _saveDisplayName,
                  child: Text(_text('saveProfile')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _section(
            title: _text('passwordSection'),
            children: [
              if (hasPassword && !hasGoogle) ...[
                TextField(
                  controller: _currentPassword,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: _text('currentPassword'),
                  ),
                ),
                const SizedBox(height: 8),
              ] else ...[
                Text(
                  hasGoogle
                      ? _text('googleConfirmNote')
                      : _text('noReauthProvider'),
                ),
                const SizedBox(height: 8),
              ],
              TextField(
                controller: _newPassword,
                obscureText: true,
                decoration: InputDecoration(labelText: _text('newPassword')),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _confirmPassword,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: _text('confirmPassword'),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton(
                  onPressed: _busy || (!hasGoogle && !hasPassword)
                      ? null
                      : _savePassword,
                  child: Text(
                    hasPassword
                        ? _text('changePassword')
                        : _text('setPassword'),
                  ),
                ),
              ),
              if (hasPassword)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _busy ? null : _sendPasswordReset,
                    child: Text(_text('forgotCurrentPassword')),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          _section(
            title: _text('emailSection'),
            children: [
              TextField(
                controller: _newEmail,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: _text('newEmail')),
              ),
              const SizedBox(height: 8),
              if (hasGoogle)
                Text(_text('googleConfirmNote'))
              else if (hasPassword)
                Text(_text('currentPasswordForEmail'))
              else
                Text(_text('noReauthProvider')),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonal(
                  onPressed: _busy || (!hasGoogle && !hasPassword)
                      ? null
                      : _requestEmailChange,
                  child: Text(_text('changeEmail')),
                ),
              ),
            ],
          ),
          if (_busy)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          if (_message != null) ...[
            const SizedBox(height: 12),
            Text(
              _message!,
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ],
        ],
      ),
    );
  }

  Widget _section({required String title, required List<Widget> children}) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      );

  static const _en = {
    'title': 'ICT account profile',
    'uidNote': 'These changes apply to your signed-in ICT account. Its administrator UID stays the same.',
    'profileSection': 'Profile',
    'currentEmail': 'Current email',
    'displayName': 'Display name',
    'saveProfile': 'Save profile',
    'passwordSection': 'Password',
    'passwordNotSet': 'No email/password login is linked yet. Set one for this same ICT account.',
    'currentPassword': 'Current password',
    'newPassword': 'New password (12-128 characters)',
    'confirmPassword': 'Confirm new password',
    'changePassword': 'Change password',
    'setPassword': 'Set password',
    'forgotCurrentPassword': 'Forgot current password? Send reset email',
    'resetSent': 'If email/password is enabled for this account, a fresh reset link was sent. Use only the newest link once.',
    'emailSection': 'Email',
    'newEmail': 'New email',
    'changeEmail': 'Send email change verification',
    'profileSaved': 'Profile updated.',
    'passwordAdded': 'Password added to this ICT account.',
    'passwordUpdated': 'Password changed.',
    'emailVerificationSent':
        'Verification sent. The email changes only after you confirm it.',
    'invalidName': 'Enter a display name up to 120 characters.',
    'passwordLength': 'Password must be 12 to 128 characters.',
    'passwordMismatch': 'The new passwords do not match.',
    'currentPasswordRequired': 'Enter your current password first.',
    'setPasswordFirst': 'Set a password before changing the email.',
    'invalidEmail': 'Enter a valid email address.',
    'sameEmail': 'That is already the current email address.',
    'emailInUse': 'That email is already used by another account.',
    'wrongCurrentPassword': 'The current password is incorrect.',
    'signInAgain': 'Sign in again, then retry this change.',
    'emailPasswordDisabled':
        'Enable Email/Password in Firebase Authentication first.',
    'passwordAlreadySet': 'This account already has an email/password login.',
    'noAccount': 'No signed-in ICT account was found.',
    'googleConfirmNote': 'Use the linked Google account when prompted. The old password is not needed.',
    'currentPasswordForEmail':
        'Enter your current password above to confirm the email change.',
    'noReauthProvider':
        'No Google or Email/Password sign-in is linked to this account.',
    'wrongGoogleAccount': 'Choose the Google account linked to this ICT login.',
    'googleAuthCancelled': 'Google verification was cancelled; try again.',
    'actionFailed': 'Could not complete the profile change. Try again.',
  };

  static const _am = {
    'title': 'የICT መለያ መገለጫ',
    'uidNote': 'ለገባኸው ICT መለያ ብቻ ይተገበራል፤ administrator UID አይቀየርም።',
    'profileSection': 'መገለጫ',
    'currentEmail': 'የአሁኑ email',
    'displayName': 'የሚታይ ስም',
    'saveProfile': 'መገለጫ አስቀምጥ',
    'passwordSection': 'የይለፍ ቃል',
    'googleConfirmNote': 'ከተጠየቀ ከዚህ ICT account ጋር የተገናኘውን Google account ምረጥ፤ የቆየ password አያስፈልግም።',
    'currentPasswordForEmail': 'Email ለመቀየር ከላይ የአሁኑን password አስገባ።',
    'noReauthProvider':
        'Google ወይም Email/Password መግቢያ ከዚህ account ጋር አልተገናኘም።',
    'wrongGoogleAccount': 'ከዚህ ICT account ጋር የተገናኘውን Google account ምረጥ።',
    'googleAuthCancelled': 'የGoogle ማረጋገጫው ተቋርጧል፤ እንደገና ሞክር።',
    'passwordNotSet': 'Email/password ገና አልተገናኘም። ለዚህው ICT መለያ ይፍጠር።',
    'currentPassword': 'የአሁኑ የይለፍ ቃል',
    'newPassword': 'አዲስ password (12-128 ቁምፊ)',
    'confirmPassword': 'አዲሱን password ድገም',
    'changePassword': 'Password ቀይር',
    'setPassword': 'Password አዘጋጅ',
    'forgotCurrentPassword': 'የአሁኑ password ረሳህ? Reset email ላክ',
    'resetSent': 'አዲስ reset አገናኝ ተልኳል። የመጨረሻውን አገናኝ አንድ ጊዜ ብቻ ተጠቀም።',
    'emailSection': 'Email',
    'newEmail': 'አዲስ email',
    'changeEmail': 'የemail ማረጋገጫ ላክ',
    'profileSaved': 'መገለጫው ተቀይሯል።',
    'passwordAdded': 'Password ከዚህ ICT መለያ ጋር ተገናኝቷል።',
    'passwordUpdated': 'Password ተቀይሯል።',
    'emailVerificationSent': 'ማረጋገጫ ተልኳል፤ email የሚቀየረው ካረጋገጥክ በኋላ ነው።',
    'invalidName': 'እስከ 120 ቁምፊ ያለውን ስም አስገባ።',
    'passwordLength': 'Password ከ12 እስከ 128 ቁምፊ መሆን አለበት።',
    'passwordMismatch': 'አዲሶቹ password-ዎች አይዛመዱም።',
    'currentPasswordRequired': 'መጀመሪያ የአሁኑን password አስገባ።',
    'setPasswordFirst': 'Email ከመቀየርህ በፊት password አዘጋጅ።',
    'invalidEmail': 'ትክክለኛ email አስገባ።',
    'sameEmail': 'ይህ አሁን ያለው email ነው።',
    'emailInUse': 'ይህ email በሌላ መለያ ላይ አለ።',
    'wrongCurrentPassword': 'የአሁኑ password ትክክል አይደለም።',
    'signInAgain': 'እንደገና ግባና ለውጡን ድገም።',
    'emailPasswordDisabled': 'በFirebase Authentication ውስጥ Email/Password አንቃ።',
    'passwordAlreadySet': 'ይህ መለያ Email/Password አስቀድሞ አለው።',
    'noAccount': 'የገባ ICT መለያ አልተገኘም።',
    'actionFailed': 'የመገለጫ ለውጡ አልተሳካም፤ እንደገና ሞክር።',
  };
}

class _ProfileActionException implements Exception {
  const _ProfileActionException(this.message);

  final String message;
}
