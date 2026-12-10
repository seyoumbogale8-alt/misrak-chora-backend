import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../services/doctor_consultations_api.dart';
import 'consultation_conversation_screen.dart';
import 'ict_admin_profile_screen.dart';
import 'ict_admin_screens.dart';
import 'unit_portal_screens.dart';

const Map<String, Map<String, String>> _doctorCopy = {
  'am': {
    'portal': 'የሐኪም ፖርታል',
    'username': 'የተጠቃሚ ስም',
    'password': 'የይለፍ ቃል',
    'login': 'ግባ',
    'ict': 'የICT አስተዳደር',
    'staffReview': 'የሆስፒታል ሰራተኛ ጥያቄ ምርመራ',
    'signInGoogle': 'በGoogle ግባ',
    'invalid': 'የመግቢያ መረጃው ትክክል አይደለም።',
    'accessDenied': 'ይህ መለያ የሐኪም ፈቃድ የለውም።',
    'name': 'ሙሉ ስም',
    'license': 'የሙያ ፈቃድ ቁጥር',
    'departments': 'የሕክምና ክፍሎች',
    'create': 'የሐኪም መለያ ፍጠር',
    'temporaryPassword': 'ጊዜያዊ የይለፍ ቃል (12+ ቁምፊ)',
    'passwordShareNote':
        'ጊዜያዊ ቁልፉ በአንድ ጊዜ ይታያል፤ በደህና ያጋሩት። ዶክተሩ በመጀመሪያ ጊዜ ይቀይረዋል።',
    'copy': 'ኮፒ አድርግ',
    'copied': 'ተኮፒ ተደርጓል።',
    'departmentsRequired': 'ቢያንስ አንድ የሕክምና ክፍል ይምረጡ።',
    'doctors': 'የተመዘገቡ ሐኪሞች',
    'deactivate': 'መለያውን አግድ',
    'deactivateHelp': 'ክፍት ምክክሮች ለሌሎች ንቁ ዶክተሮች ይተላለፋሉ፤ የታካሚ ታሪክ አይጠፋም።',
    'usernameExists': 'ይህ የተጠቃሚ ስም አስቀድሞ ተይዟል።',
    'replacementRequired':
        'ክፍት ጉዳዮችን ለማስተላለፍ በእያንዳንዱ ተጎዳው ክፍል ንቁ ዶክተር መኖር አለበት።',
    'noDoctors': 'የተመዘገቡ ሐኪሞች የሉም።',
    'noDepartments': 'የሕክምና ክፍሎች አልተገኙም።',
    'inbox': 'የተመደቡ ጉዳዮች',
    'noConsultations': 'አሁን የተመደበ ምክክር የለም።',
    'textChat': 'የጽሑፍ ውይይት',
    'appointmentType': 'የቀጠሮ ጥያቄ',
    'changePassword': 'አዲስ የይለፍ ቃል',
    'confirmPassword': 'አዲሱን የይለፍ ቃል ድገም',
    'savePassword': 'የይለፍ ቃል ቀይር',
    'passwordMismatch': 'የይለፍ ቃሎቹ አይዛመዱም።',
    'adminOnly': 'ይህ ገጽ ለተፈቀደለት ICT ብቻ ነው።',
    'adminNotConfigured': 'ICT_ADMIN_UID በbackend አልተዋቀረም።',
    'error': 'ስራውን ማጠናቀቅ አልተቻለም።',
    'signOut': 'ውጣ',
    'adminEmail': 'የICT አስተዳዳሪ ኢሜይል',
    'adminPassword': 'የይለፍ ቃል',
    'linkAdminPassword': 'በGoogle በመጠቀም የይለፍ ቃል አዘጋጅ',
    'adminPasswordLength': 'የይለፍ ቃሉ ከ12 እስከ 128 ቁምፊ መሆን አለበት።',
    'adminPasswordLinked': 'የይለፍ ቃሉ ተዘጋጅቷል። አሁን በኢሜይልና በይለፍ ቃል ይግቡ።',
    'adminPasswordLinkError': 'የICT መለያ ማረጋገጥ ወይም የይለፍ ቃል ማዘጋጀት አልተቻለም።',
    'adminProfile': 'የICT መለያ እና የይለፍ ቃል አስተዳደር',
    'forgotAdminPassword': 'የይለፍ ቃล мартагдсан уу?',
    'adminResetSent': 'Reset холбоос имэйлээр явууллаа. Зөвхөн хамгийн сүүлийн холбоосыг нэг удаа хэрэглэ.',
    'invalidAdminEmail': 'Зөв ICT email оруул.',
    'adminResetFailed': 'Reset холбоос явуулж чадсангүй. Email/Password provider-ийг Firebase дээр шалга.',
  },
  'en': {
    'portal': 'Doctor portal',
    'username': 'Username',
    'password': 'Password',
    'login': 'Sign in',
    'ict': 'ICT administration',
    'signInGoogle': 'Sign in with Google',
    'invalid': 'The username or password is incorrect.',
    'accessDenied': 'This account does not have doctor access.',
    'name': 'Full name',
    'license': 'Professional license number',
    'departments': 'Departments',
    'create': 'Create doctor account',
    'temporaryPassword': 'Temporary password (12+ characters)',
    'passwordShareNote': 'A one-time temporary password will be generated. Share it securely; the doctor must change it at first sign-in.',
    'copy': 'Copy',
    'copied': 'Copied.',
    'departmentsRequired': 'Select at least one department.',
    'doctors': 'Registered doctors',
    'deactivate': 'Deactivate account',
    'deactivateHelp': 'Open consultations are reassigned to active doctors; patient history is retained.',
    'usernameExists': 'That username is already in use.',
    'replacementRequired': 'An active doctor is required in each affected department before open cases can be reassigned.',
    'noDoctors': 'No doctors have been registered.',
    'noDepartments': 'No departments were found.',
    'inbox': 'Assigned consultations',
    'noConsultations': 'No consultations are assigned to you yet.',
    'textChat': 'Text consultation',
    'appointmentType': 'Appointment request',
    'manageDepartments': 'Manage departments and locations',
    'reviewRequests': 'Review patient eligibility requests',
    'manageStaff': 'Manage hospital staff access',
    'repairDoctorClaim': 'Restore doctor access',
    'staffReview': 'Hospital staff request review',
    'changePassword': 'New password',
    'confirmPassword': 'Confirm new password',
    'savePassword': 'Change password',
    'passwordMismatch': 'The passwords do not match.',
    'adminOnly': 'This page is restricted to the authorized ICT administrator.',
    'adminNotConfigured': 'ICT_ADMIN_UID is not configured in the backend.',
    'error': 'Could not complete the action.',
    'signOut': 'Sign out',
    'adminEmail': 'ICT administrator email',
    'adminPassword': 'Password',
    'linkAdminPassword': 'Set password using existing Google account',
    'adminPasswordLength': 'Use a password between 12 and 128 characters.',
    'adminPasswordLinked':
        'Password set. You can now sign in with email and password.',
    'adminPasswordLinkError':
        'Could not verify the ICT account or set its password.',
    'adminProfile': 'ICT account profile and password',
    'forgotAdminPassword': 'Forgot password?',
    'adminResetSent': 'If email/password is enabled for this account, a reset link was sent. Use only the newest link once.',
    'invalidAdminEmail': 'Enter the ICT administrator email first.',
    'adminResetFailed': 'Could not send a reset link. Check the Firebase Email/Password provider.',
  },
  'ti': {
    'portal': 'ፖርታል ሓኪም',
    'username': 'ስም ተጠቃሚ',
    'password': 'መሕለፊ ቃል',
    'login': 'እቶ',
    'ict': 'ምምሕዳር ICT',
    'signInGoogle': 'ብGoogle እቶ',
    'invalid': 'ስም ተጠቃሚ ወይ መሕለፊ ቃል ትኽክል ኣይኮነን።',
    'accessDenied': 'እዚ መለለዪ ፍቓድ ሓኪም የብሉን።',
    'name': 'ምሉእ ስም',
    'license': 'ቁጽሪ ፍቓድ ሞያ',
    'departments': 'ክፍልታት ሕክምና',
    'create': 'ሕሳብ ሓኪም ፍጠር',
    'temporaryPassword': 'ግዝያዊ መሕለፊ ቃል (12+)',
    'passwordShareNote':
        'ግዝያዊ ቃል ሓደ ግዜ ጥራይ ክርአ እዩ፤ ብውሑስ ኣካፍል። ሓኪም ኣብ መጀመርታ ክቕይሮ እዩ።',
    'copy': 'ቅዳሕ',
    'copied': 'ተቐዲሑ።',
    'departmentsRequired': 'ቢያንስ ሓደ ክፍሊ ሕክምና ምረጽ።',
    'doctors': 'ዝተመዝገቡ ሓካይም',
    'deactivate': 'ሕሳብ ኣግድ',
    'deactivateHelp': 'ክፉት ምኽክራት ናብ ካልኦት ንጡፋት ሓካይም ይሰጋገሩ፤ ታሪኽ ሕሙም ኣይጠፍእን።',
    'usernameExists': 'እዚ ስም ተጠቃሚ ኣቐዲሙ ተወሲዱ ኣሎ።',
    'replacementRequired': 'ክፉት ጉዳያት ንምስግጋር፡ ኣብ ነፍሲ ወከፍ ክፍሊ ንጡፍ ሓኪም ክህሉ ኣለዎ።',
    'noDoctors': 'ዝተመዝገቡ ሓካይም የለዉን።',
    'noDepartments': 'ክፍልታት ኣይተረኽቡን።',
    'inbox': 'ዝተመደቡ ጉዳያት',
    'noConsultations': 'ሕጂ ዝተመደበ ምኽክር የለን።',
    'textChat': 'ብጽሑፍ ምኽክር',
    'appointmentType': 'ሕቶ ቆጸራ',
    'changePassword': 'ሓድሽ መሕለፊ ቃል',
    'confirmPassword': 'ሓድሽ መሕለፊ ቃል ኣረጋግጽ',
    'savePassword': 'መሕለፊ ቃል ቀይር',
    'passwordMismatch': 'መሕለፊ ቃላት ኣይሰማምዑን።',
    'adminOnly': 'እዚ ገጽ ንዝተፈቕደሉ ICT ጥራይ እዩ።',
    'adminNotConfigured': 'ICT_ADMIN_UID ኣብ backend ኣይተዳለወን።',
    'error': 'እቲ ስራሕ ምፍጻም ኣይተኻእለን።',
    'signOut': 'ውጻእ',
  },
  'om': {
    'portal': 'Poortaalii ogeessa fayyaa',
    'username': 'Maqaa fayyadamaa',
    'password': 'Jecha darbii',
    'login': 'Seeni',
    'ict': 'Bulchiinsa ICT',
    'signInGoogle': 'Google’n seeni',
    'invalid': 'Maqaan fayyadamaa ykn jechi darbii sirrii miti.',
    'accessDenied': 'Herregni kun hayyama ogeessa fayyaa hin qabu.',
    'name': 'Maqaa guutuu',
    'license': 'Lakkoofsa hayyama ogummaa',
    'departments': 'Kutaa fayyaa',
    'create': 'Herrega ogeessaa uumi',
    'temporaryPassword': 'Jecha darbii yeroo (qubee 12+)',
    'passwordShareNote': 'Jecha darbii yeroo tokko qofa mul’atu ni uumna. Nageenyaan qoodi; ogeessi yeroo jalqaba seenu ni jijjiira.',
    'copy': 'Garagalchi',
    'copied': 'Garagalfame.',
    'departmentsRequired': 'Yoo xiqqaate kutaa fayyaa tokko filadhu.',
    'doctors': 'Ogeessota galmaa’an',
    'deactivate': 'Herrega cufi',
    'deactivateHelp': 'Mariileen banaa ogeessota fayyaa biroof ni ramadamu; seenaa dhukkubsataa ni eegama.',
    'usernameExists': 'Maqaan fayyadamaa kun duraan jira.',
    'replacementRequired': 'Gaaffilee banaa dabarsuuf kutaa dhimmi ilaallatu hundatti ogeessi fayyaa jiraachuu qaba.',
    'noDoctors': 'Ogeessonni hin galmoofne.',
    'noDepartments': 'Kutaan fayyaa hin argamne.',
    'inbox': 'Gaaffilee ramadaman',
    'noConsultations': 'Amma mariin siif ramadame hin jiru.',
    'textChat': 'Marii barreeffamaa',
    'appointmentType': 'Gaaffii beellamaa',
    'changePassword': 'Jecha darbii haaraa',
    'confirmPassword': 'Jecha darbii haaraa mirkaneessi',
    'savePassword': 'Jecha darbii jijjiiri',
    'passwordMismatch': 'Jechoonni darbii wal hin siman.',
    'adminOnly': 'Fuulli kun ICT hayyamameef qofa.',
    'adminNotConfigured': 'ICT_ADMIN_UID backend keessatti hin qindaa’in.',
    'error': 'Gocha kana xumuruun hin danda’amne.',
    'signOut': 'Ba’i',
  },
  'aa': {
    'portal': 'Daktarih portal',
    'username': 'User migaq',
    'password': 'Password',
    'login': 'Gex',
    'ict': 'ICT maamul',
    'signInGoogle': 'Google gex',
    'invalid': 'User migaq hinnay password caddo ma.',
    'accessDenied': 'Tama account daktarih izin mali.',
    'name': 'Kulli migaq',
    'license': 'License numma',
    'departments': 'Daktarih qokolitte',
    'create': 'Daktarih account ab',
    'temporaryPassword': 'Wakti password (12+)',
    'passwordShareNote': 'Wakti password hal abte way yable; salamatih yeemeete. Daktari qimbisak baddala.',
    'copy': 'Copy',
    'copied': 'Copy abte.',
    'departmentsRequired': 'Qokolitteh inki daktari qokol ab.',
    'doctors': 'Daktariitte',
    'deactivate': 'Account xay',
    'deactivateHelp': 'Qokolitte kee daktariitte caddo fanah baddala; taariikhih taqabi hinnay.',
    'usernameExists': 'Tama user migaq kee le.',
    'replacementRequired':
        'Gurrusiyya wakti fanah departmentih addat kusa daktari hinnay.',
    'noDoctors': 'Daktariitte geytimam hinna.',
    'noDepartments': 'Department geytimam hinna.',
    'inbox': 'Yemeete qokolitte',
    'noConsultations': 'Qokol numma hinnay.',
    'textChat': 'Qafar kassa',
    'appointmentType': 'Waqti gurrusiyya',
    'changePassword': 'Kusa password',
    'confirmPassword': 'Kusa password xaqiiji',
    'savePassword': 'Password baddal',
    'passwordMismatch': 'Passworditte meqe ma.',
    'adminOnly': 'Tama gal ICT admin fanah kinni.',
    'adminNotConfigured': 'ICT_ADMIN_UID backend addat hinnay.',
    'error': 'Taamoomi fanah yemeete ma.',
    'signOut': 'Gex',
  },
  'so': {
    'portal': 'Bogga dhakhtarka',
    'username': 'Magaca isticmaalaha',
    'password': 'Furaha sirta',
    'login': 'Gal',
    'ict': 'Maamulka ICT',
    'signInGoogle': 'Google ku gal',
    'invalid': 'Magaca isticmaalaha ama furaha sirta waa khaldan yahay.',
    'accessDenied': 'Akoonkani ma laha oggolaanshaha dhakhtar.',
    'name': 'Magaca oo buuxa',
    'license': 'Lambarka ruqsadda xirfadeed',
    'departments': 'Waaxyaha caafimaadka',
    'create': 'Abuur akoon dhakhtar',
    'temporaryPassword': 'Furaha sirta ku-meel-gaarka ah (12+)',
    'passwordShareNote': 'Fure ku-meel-gaar ah oo hal mar muuqda ayaa la abuuri doonaa. Si ammaan ah ula wadaag; dhakhtarku wuu beddelayaa.',
    'copy': 'Nuqul',
    'copied': 'Waa la koobiyay.',
    'departmentsRequired': 'Dooro ugu yaraan hal waax caafimaad.',
    'doctors': 'Dhakhaatiirta diiwaangashan',
    'deactivate': 'Xannib akoonka',
    'deactivateHelp': 'La-tashiyada furan waxaa loo wareejinayaa dhakhaatiir firfircoon; taariikhda bukaanka waa la haynayaa.',
    'usernameExists': 'Magaca isticmaalahaas hore ayaa loo isticmaalay.',
    'replacementRequired': 'Dhakhtar firfircoon waa inuu ka jiraa waax kasta oo ay saameyso si kiisaska furan loo wareejiyo.',
    'noDoctors': 'Dhakhaatiir lama diiwaangelin.',
    'noDepartments': 'Waaxyo lama helin.',
    'inbox': 'La-tashiyada laguu qoondeeyay',
    'noConsultations': 'Weli la-tashi laguu qoondeeyay ma jiro.',
    'textChat': 'La-tashi qoraal ah',
    'appointmentType': 'Codsiga ballanta',
    'changePassword': 'Furaha sirta cusub',
    'confirmPassword': 'Xaqiiji furaha cusub',
    'savePassword': 'Beddel furaha sirta',
    'passwordMismatch': 'Furayaasha sirta isma laha.',
    'adminOnly': 'Boggan waxaa geli kara oo keliya ICT la oggolaaday.',
    'adminNotConfigured': 'ICT_ADMIN_UID laguma dejin backend-ka.',
    'error': 'Hawsha lama dhammaystiri karin.',
    'signOut': 'Ka bax',
  },
};

String _doctorText(String languageCode, String key) =>
    (_doctorCopy[languageCode] ?? _doctorCopy['en']!)[key] ?? key;

class DoctorPortalScreen extends StatefulWidget {
  const DoctorPortalScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<DoctorPortalScreen> createState() => _DoctorPortalScreenState();
}

class _DoctorPortalScreenState extends State<DoctorPortalScreen> {
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;
  String? _error;

  String _text(String key) => _doctorText(widget.languageCode, key);

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final username = _usernameController.text.trim().toLowerCase();
    if (username.isEmpty || _passwordController.text.isEmpty) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: '$username@doctors.misrakchora.invalid',
        password: _passwordController.text,
      );
      final user = credential.user;
      if (user == null) throw StateError('Firebase returned no user');
      final tokenResult = await user.getIdTokenResult(true);
      if (tokenResult.claims?['doctor'] != true) {
        await FirebaseAuth.instance.signOut();
        setState(() => _error = _text('accessDenied'));
        return;
      }

      final profile = await FirebaseFirestore.instance
          .collection('doctors')
          .doc(user.uid)
          .get();
      if (!profile.exists || profile.data()?['active'] != true) {
        await FirebaseAuth.instance.signOut();
        setState(() => _error = _text('accessDenied'));
        return;
      }
      if (!mounted) return;
      final mustChangePassword = profile.data()?['mustChangePassword'] == true;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => mustChangePassword
              ? DoctorChangePasswordScreen(languageCode: widget.languageCode)
              : DoctorDashboardScreen(languageCode: widget.languageCode),
        ),
      );
    } on FirebaseAuthException {
      if (mounted) setState(() => _error = _text('invalid'));
    } on FirebaseException {
      if (mounted) setState(() => _error = _text('error'));
    } on Exception {
      if (mounted) setState(() => _error = _text('error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_text('portal'))),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(24),
          children: [
            TextField(
              controller: _usernameController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: _text('username')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              onSubmitted: (_) => _signIn(),
              decoration: InputDecoration(labelText: _text('password')),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _signIn,
              child: _busy
                  ? const CircularProgressIndicator()
                  : Text(_text('login')),
            ),
          ],
        ),
      ),
    ),
  );
}

class DoctorChangePasswordScreen extends StatefulWidget {
  const DoctorChangePasswordScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<DoctorChangePasswordScreen> createState() =>
      _DoctorChangePasswordScreenState();
}

class _DoctorChangePasswordScreenState
    extends State<DoctorChangePasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _api = DoctorConsultationsApi();
  bool _busy = false;
  String? _error;

  String _text(String key) => _doctorText(widget.languageCode, key);

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    _api.close();
    super.dispose();
  }

  Future<void> _changePassword() async {
    final password = _passwordController.text;
    if (password.length < 12 || password != _confirmController.text) {
      setState(
        () => _error = password != _confirmController.text
            ? _text('passwordMismatch')
            : _text('error'),
      );
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _error = _text('error'));
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final token = await user.getIdToken();
      if (token == null) throw StateError('Missing Firebase ID token');
      await _api.changeDoctorPassword(idToken: token, newPassword: password);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) =>
              DoctorDashboardScreen(languageCode: widget.languageCode),
        ),
      );
    } on Exception {
      if (mounted) setState(() => _error = _text('error'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_text('changePassword'))),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(24),
          children: [
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: _text('changePassword')),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _confirmController,
              obscureText: true,
              decoration: InputDecoration(labelText: _text('confirmPassword')),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy ? null : _changePassword,
              child: _busy
                  ? const CircularProgressIndicator()
                  : Text(_text('savePassword')),
            ),
          ],
        ),
      ),
    ),
  );
}

class DoctorDashboardScreen extends StatefulWidget {
  const DoctorDashboardScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<DoctorDashboardScreen> createState() => _DoctorDashboardScreenState();
}

class _DoctorDashboardScreenState extends State<DoctorDashboardScreen> {
  String _text(String key) => _doctorText(widget.languageCode, key);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return DoctorPortalScreen(languageCode: widget.languageCode);
    }
    final consultations = FirebaseFirestore.instance
        .collection('consultations')
        .where('doctorUid', isEqualTo: user.uid);
    return Scaffold(
      appBar: AppBar(
        title: Text(_text('portal')),
        actions: [
          IconButton(
            tooltip: _text('signOut'),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) =>
                        DoctorPortalScreen(languageCode: widget.languageCode),
                  ),
                );
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: consultations.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(_text('error')));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = [...snapshot.data!.docs]
            ..sort((left, right) {
              final leftTime = left.data()['createdAt'];
              final rightTime = right.data()['createdAt'];
              final leftMillis = leftTime is Timestamp
                  ? leftTime.millisecondsSinceEpoch
                  : 0;
              final rightMillis = rightTime is Timestamp
                  ? rightTime.millisecondsSinceEpoch
                  : 0;
              return rightMillis.compareTo(leftMillis);
            });
          final openDocs = docs
              .where((doc) => doc.data()['status'] != 'completed')
              .toList();
          if (openDocs.isEmpty) {
            return Center(child: Text(_text('noConsultations')));
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Text(
                  _text('inbox'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final doc in openDocs)
                Card(
                  child: ListTile(
                    title: Text(
                      '${doc.data()['patientName'] ?? ''} — ${doc.data()['departmentName'] ?? ''}',
                    ),
                    subtitle: Text(
                      '${doc.data()['type'] == 'appointment' ? _text('appointmentType') : _text('textChat')} · ${_doctorText(widget.languageCode, (doc.data()['status'] ?? 'open').toString())}\n${doc.data()['preferredTime'] ?? ''}',
                    ),
                    isThreeLine: true,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ConsultationConversationScreen(
                          consultationId: doc.id,
                          languageCode: widget.languageCode,
                          isDoctor: true,
                          initialStatus: (doc.data()['status'] ?? 'open')
                              .toString(),
                          consultationType: (doc.data()['type'] ?? 'text_chat')
                              .toString(),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class IctDoctorAdminScreen extends StatefulWidget {
  const IctDoctorAdminScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<IctDoctorAdminScreen> createState() => _IctDoctorAdminScreenState();
}

class _IctDoctorAdminScreenState extends State<IctDoctorAdminScreen> {
  final _api = DoctorConsultationsApi();
  final _formKey = GlobalKey<FormState>();
  final _adminEmail = TextEditingController();
  final _adminPassword = TextEditingController();
  final _username = TextEditingController();
  final _displayName = TextEditingController();
  final _license = TextEditingController();
  final Set<String> _selectedDepartments = {};
  late Future<List<QueryDocumentSnapshot<Map<String, dynamic>>>> _departments;
  List<Map<String, dynamic>> _doctors = [];
  bool _loading = false;
  bool _adminAuthorized = false;
  String? _error;
  String? _success;
  String? _oneTimePassword;

  String _text(String key) => _doctorText(widget.languageCode, key);

  @override
  void initState() {
    super.initState();
    _departments = FirebaseFirestore.instance
        .collection('departments')
        .get()
        .then((snapshot) => snapshot.docs);
    if (FirebaseAuth.instance.currentUser != null) {
      _loadDoctors();
    }
  }

  @override
  void dispose() {
    _api.close();
    _adminEmail.dispose();
    _adminPassword.dispose();
    _username.dispose();
    _displayName.dispose();
    _license.dispose();
    _oneTimePassword = null;
    super.dispose();
  }

  Future<void> _adminSignIn() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _adminEmail.text.trim(),
        password: _adminPassword.text,
      );
      final user = FirebaseAuth.instance.currentUser;
      final token = await user?.getIdToken();
      if (user == null || token == null) {
        throw Exception('Missing Firebase account session.');
      }
      final access = await _api.getSession(idToken: token);
      if (access['ictAdmin'] != true) {
        throw Exception('ICT administrator access is required.');
      }
      if (access['refreshToken'] == true) {
        await user.getIdToken(true);
      }
      await _loadDoctors();
    } on FirebaseAuthException {
      if (mounted) setState(() => _error = _text('error'));
    } on Exception {
      if (mounted) setState(() => _error = _text('error'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _sendAdminPasswordReset() async {
    final email = _adminEmail.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      setState(() {
        _error = _text('invalidAdminEmail');
        _success = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) setState(() => _success = _text('adminResetSent'));
    } on FirebaseAuthException {
      if (mounted) setState(() => _error = _text('adminResetFailed'));
    } on Exception {
      if (mounted) setState(() => _error = _text('adminResetFailed'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _linkAdminPassword() async {
    final password = _adminPassword.text;
    if (password.length < 12 || password.length > 128) {
      setState(() {
        _error = _text('adminPasswordLength');
        _success = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      UserCredential credential;
      if (kIsWeb) {
        credential = await FirebaseAuth.instance.signInWithPopup(
          GoogleAuthProvider(),
        );
      } else {
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) return;
        final googleAuth = await googleUser.authentication;
        credential = await FirebaseAuth.instance.signInWithCredential(
          GoogleAuthProvider.credential(
            accessToken: googleAuth.accessToken,
            idToken: googleAuth.idToken,
          ),
        );
      }
      final user = credential.user;
      final email = user?.email;
      if (user == null || email == null) {
        throw Exception('The Google account has no email address.');
      }
      if (_adminEmail.text.trim().toLowerCase() != email.toLowerCase()) {
        await FirebaseAuth.instance.signOut();
        throw Exception('Use the configured ICT administrator account.');
      }
      final token = await user.getIdToken(true);
      if (token == null) throw Exception('Missing Firebase ID token.');
      final access = await _api.getSession(idToken: token);
      if (access['ictAdmin'] != true) {
        await FirebaseAuth.instance.signOut();
        throw Exception('ICT administrator access is required.');
      }
      await user.linkWithCredential(
        EmailAuthProvider.credential(email: email, password: password),
      );
      await FirebaseAuth.instance.signOut();
      if (mounted) setState(() => _success = _text('adminPasswordLinked'));
    } on FirebaseAuthException {
      if (mounted) setState(() => _error = _text('adminPasswordLinkError'));
    } on Exception {
      if (mounted) setState(() => _error = _text('adminPasswordLinkError'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        setState(() {
          _error = null;
          _adminAuthorized = false;
        });
      }
    } on Exception {
      if (mounted) setState(() => _error = _text('error'));
    }
  }

  Future<String?> _idToken() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    return user.getIdToken();
  }

  Future<void> _loadDoctors() async {
    final token = await _idToken();
    if (token == null) return;
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
    });
    try {
      final doctors = await _api.getDoctors(idToken: token);
      if (mounted) {
        setState(() {
          _doctors = doctors;
          _adminAuthorized = true;
        });
      }
    } on ConsultationApiException catch (error) {
      if (!mounted) return;
      final user = FirebaseAuth.instance.currentUser;
      final message = switch (error.code) {
        'ict_admin_not_configured' =>
          '${_text('adminNotConfigured')} UID: ${user?.uid ?? ''}',
        'ict_admin_required' => _text('adminOnly'),
        _ => _text('error'),
      };
      setState(() {
        _error = message;
        _adminAuthorized = false;
        _doctors = [];
      });
    } on Exception {
      if (mounted) {
        setState(() {
          _error = _text('error');
          _adminAuthorized = false;
          _doctors = [];
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createDoctor() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDepartments.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_text('departmentsRequired'))));
      return;
    }
    final token = await _idToken();
    if (token == null) {
      setState(() => _error = _text('adminOnly'));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
      _success = null;
      _oneTimePassword = null;
    });
    final temporaryPassword = _generateTemporaryPassword();
    try {
      final result = await _api.createDoctor(
        idToken: token,
        username: _username.text.trim().toLowerCase(),
        temporaryPassword: temporaryPassword,
        displayName: _displayName.text.trim(),
        licenseNumber: _license.text.trim(),
        departmentIds: _selectedDepartments.toList(),
      );
      _username.clear();
      _displayName.clear();
      _license.clear();
      _selectedDepartments.clear();
      await _loadDoctors();
      if (mounted) {
        setState(() {
          _success = '${result['username']} — ${_text('create')}';
          _oneTimePassword = temporaryPassword;
        });
      }
    } on ConsultationApiException catch (error) {
      if (mounted) {
        final message = switch (error.code) {
          'username_already_exists' => _text('usernameExists'),
          'create_a_replacement_doctor_before_deactivation' => _text(
            'replacementRequired',
          ),
          'ict_admin_required' => _text('adminOnly'),
          _ => _text('error'),
        };
        setState(() => _error = message);
      }
    } on Exception {
      if (mounted) setState(() => _error = _text('error'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _generateTemporaryPassword() {
    const lowercase = 'abcdefghijkmnopqrstuvwxyz';
    const uppercase = 'ABCDEFGHJKLMNPQRSTUVWXYZ';
    const digits = '23456789';
    const symbols = '!@#%+=';
    const characters = '$lowercase$uppercase$digits$symbols';
    final random = Random.secure();
    final password = <String>[
      lowercase[random.nextInt(lowercase.length)],
      uppercase[random.nextInt(uppercase.length)],
      digits[random.nextInt(digits.length)],
      symbols[random.nextInt(symbols.length)],
      ...List.generate(
        20,
        (_) => characters[random.nextInt(characters.length)],
      ),
    ]..shuffle(random);
    return password.join();
  }

  Future<void> _deactivateDoctor(String uid) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_text('deactivate')),
        content: Text(_text('deactivateHelp')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_text('deactivate')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final token = await _idToken();
    if (token == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _api.deactivateDoctor(idToken: token, doctorUid: uid);
      await _loadDoctors();
    } on ConsultationApiException catch (error) {
      if (mounted) {
        final message =
            error.code == 'create_a_replacement_doctor_before_deactivation'
            ? _text('replacementRequired')
            : _text('error');
        setState(() => _error = message);
      }
    } on Exception {
      if (mounted) setState(() => _error = _text('error'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refreshDoctorClaims(String uid) async {
    final token = await _idToken();
    if (token == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _api.refreshDoctorClaims(idToken: token, doctorUid: uid);
      await _loadDoctors();
    } on ConsultationApiException {
      if (mounted) setState(() => _error = _text('error'));
    } on Exception {
      if (mounted) setState(() => _error = _text('error'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _departmentName(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    final localized = data['name_${widget.languageCode}'];
    return (localized ?? data['name_en'] ?? data['name_am'] ?? doc.id)
        .toString();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: Text(_text('ict'))),
      body: user == null
          ? Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(24),
                  children: [
                    TextField(
                      controller: _adminEmail,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: _text('adminEmail'),
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _adminPassword,
                      obscureText: true,
                      onSubmitted: (_) => _adminSignIn(),
                      decoration: InputDecoration(
                        labelText: _text('adminPassword'),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    if (_success != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _success!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: _loading ? null : _adminSignIn,
                      child: _loading
                          ? const CircularProgressIndicator()
                          : Text(_text('login')),
                    ),
                    TextButton(
                      onPressed: _loading ? null : _linkAdminPassword,
                      child: Text(_text('linkAdminPassword')),
                    ),
                    TextButton(
                      onPressed: _loading ? null : _sendAdminPasswordReset,
                      child: Text(_text('forgotAdminPassword')),
                    ),
                  ],
                ),
              ),
            )
          : !_adminAuthorized
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            _error!,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.error,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        TextButton(
                          onPressed: _signOut,
                          child: Text(_text('signOut')),
                        ),
                      ],
                    ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _adminToolTile(
                  context,
                  icon: Icons.manage_accounts_outlined,
                  title: _text('adminProfile'),
                  builder: () =>
                      IctAdminProfileScreen(languageCode: widget.languageCode),
                ),
                _adminToolTile(
                  context,
                  icon: Icons.business_outlined,
                  title: _text('manageDepartments'),
                  builder: () => IctDepartmentAdminScreen(
                    languageCode: widget.languageCode,
                  ),
                ),
                _adminToolTile(
                  context,
                  icon: Icons.fact_check_outlined,
                  title: _text('reviewRequests'),
                  builder: () =>
                      IctRequestReviewScreen(languageCode: widget.languageCode),
                ),
                _adminToolTile(
                  context,
                  icon: Icons.badge_outlined,
                  title: _text('manageStaff'),
                  builder: () =>
                      IctStaffClaimsScreen(languageCode: widget.languageCode),
                ),
                _adminToolTile(
                  context,
                  icon: Icons.admin_panel_settings_outlined,
                  title: 'Manage unit roles',
                  builder: () => const IctUnitRoleAdminScreen(),
                ),
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (_success != null)
                  Text(
                    _success!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                if (_oneTimePassword != null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_text('passwordShareNote')),
                          const SizedBox(height: 8),
                          SelectableText(_oneTimePassword!),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () async {
                                final messenger = ScaffoldMessenger.of(context);
                                final copiedMessage = _text('copied');
                                await Clipboard.setData(
                                  ClipboardData(text: _oneTimePassword!),
                                );
                                if (!mounted) return;
                                messenger.showSnackBar(
                                  SnackBar(content: Text(copiedMessage)),
                                );
                              },
                              icon: const Icon(Icons.copy),
                              label: Text(_text('copy')),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _username,
                        decoration: InputDecoration(
                          labelText: _text('username'),
                        ),
                        validator: (value) =>
                            value == null || value.trim().length < 3
                            ? _text('error')
                            : null,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          '${_text('temporaryPassword')}: ${_text('passwordShareNote')}',
                        ),
                      ),
                      TextFormField(
                        controller: _displayName,
                        decoration: InputDecoration(labelText: _text('name')),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? _text('error')
                            : null,
                      ),
                      TextFormField(
                        controller: _license,
                        decoration: InputDecoration(
                          labelText: _text('license'),
                        ),
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                            ? _text('error')
                            : null,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _text('departments'),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      FutureBuilder<
                        List<QueryDocumentSnapshot<Map<String, dynamic>>>
                      >(
                        future: _departments,
                        builder: (context, snapshot) {
                          if (snapshot.hasError) {
                            return Text(_text('error'));
                          }
                          if (!snapshot.hasData) {
                            return const LinearProgressIndicator();
                          }
                          final departments = snapshot.data!
                              .where(
                                (department) =>
                                    department.data()['active'] != false,
                              )
                              .toList();
                          if (departments.isEmpty) {
                            return Text(_text('noDepartments'));
                          }
                          return Column(
                            children: [
                              for (final department in departments)
                                CheckboxListTile(
                                  contentPadding: EdgeInsets.zero,
                                  value: _selectedDepartments.contains(
                                    department.id,
                                  ),
                                  title: Text(_departmentName(department)),
                                  onChanged: _loading
                                      ? null
                                      : (selected) => setState(() {
                                          if (selected == true) {
                                            _selectedDepartments.add(
                                              department.id,
                                            );
                                          } else {
                                            _selectedDepartments.remove(
                                              department.id,
                                            );
                                          }
                                        }),
                                ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _loading ? null : _createDoctor,
                        child: _loading
                            ? const CircularProgressIndicator()
                            : Text(_text('create')),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 32),
                Text(
                  _text('doctors'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (_doctors.isEmpty) Text(_text('noDoctors')),
                for (final doctor in _doctors)
                  Card(
                    child: ListTile(
                      title: Text(
                        '${doctor['displayName'] ?? ''} (${doctor['username'] ?? ''})',
                      ),
                      subtitle: Text(
                        (doctor['departmentIds'] as List? ?? const []).join(
                          ', ',
                        ),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (doctor['doctorClaim'] != true)
                            IconButton(
                              tooltip: _text('repairDoctorClaim'),
                              onPressed: _loading
                                  ? null
                                  : () => _refreshDoctorClaims(
                                      doctor['uid'].toString(),
                                    ),
                              icon: const Icon(Icons.sync_problem_outlined),
                            ),
                          if (doctor['active'] == true)
                            IconButton(
                              tooltip: _text('deactivate'),
                              onPressed: _loading
                                  ? null
                                  : () => _deactivateDoctor(
                                      doctor['uid'].toString(),
                                    ),
                              icon: const Icon(Icons.person_off_outlined),
                            )
                          else
                            const Icon(Icons.block_outlined),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  Widget _adminToolTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required Widget Function() builder,
  }) => Card(
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: _loading
          ? null
          : () =>
                Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => builder())),
    ),
  );
}
