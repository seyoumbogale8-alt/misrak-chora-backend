import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/doctor_consultations_api.dart';
import 'consultation_conversation_screen.dart';
import 'patient_eligibility_form.dart';

class ConsultationAccessScreen extends StatefulWidget {
  const ConsultationAccessScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<ConsultationAccessScreen> createState() =>
      _ConsultationAccessScreenState();
}

class _ConsultationAccessScreenState extends State<ConsultationAccessScreen> {
  static const Map<String, Map<String, String>> _copy = {
    'am': {
      'title': 'ከሐኪም ጋር ምክክር',
      'intro': 'በGoogle ይግቡ፤ ማንነትና ክፍያ እስኪረጋገጥ ድረስ ጥያቄዎ በግምገማ ላይ ይቆያል።',
      'google': 'በGoogle ግባ',
      'email': 'ኢሜይል',
      'password': 'የይለፍ ቃል',
      'emailSignIn': 'በኢሜይል ግባ',
      'createEmailAccount': 'አዲስ የሙከራ ኢሜይል መለያ ፍጠር',
      'createAccount': 'መለያ ፍጠር',
      'or': 'ወይም',
      'invalidEmail': 'ትክክለኛ email አስገባ።',
      'passwordShort': 'Password ቢያንስ 6 ቁምፊ መሆን አለበት።',
      'emailInUse': 'ይህ email መለያ አስቀድሞ አለው።',
      'wrongCredentials': 'Email ወይም password ትክክል አይደለም።',
      'emailAuthDisabled': 'Email/Password sign-in በFirebase አልተነቃም።',
      'tooManyAttempts': 'በጣም ብዙ ሙከራዎች። ትንሽ ቆይተው ይሞክሩ።',
      'authFailed': 'Sign-in አልተሳካም። ይሞክሩ።',
      'networkError': 'server አልተገኘም። የኢንተርኔት ግንኙነትዎን ያረጋግጡና ይሞክሩ።',
      'category': 'የተጠቃሚ ምድብ',
      'private': 'የግል ታካሚ (በክፍያ)',
      'military': 'ወታደር',
      'family': 'የወታደር ቤተሰብ',
      'civil': 'የሲቪል ሰራተኛ',
      'retired': 'ጡረተኛ',
      'board': 'የቦርድ አባል',
      'transaction': 'የክፍያ ትራንዛክሽን ቁጥር',
      'card': 'የካርድ ቁጥር',
      'familyCard': 'የወታደሩ ካርድ ቁጥር',
      'phone': 'ስልክ ቁጥር',
      'callUnavailable': 'ስልክ መተግበሪያው አልተከፈተም። እባክዎ 0252115095 ላይ ይደውሉ።',
      'consent': 'ያስገባሁት መረጃ ለሆስፒታሉ ሰራተኞች እንዲታይ እስማማለሁ።',
      'submit': 'ለማረጋገጥ ላክ',
      'approved': 'መረጃዎ ተረጋግጧል። ከታች የሕክምና ክፍልን ይምረጡ።',
      'paymentPending':
          'የክፍያ ማረጋገጫ ለFinance ተልኳል። ማረጋገጫው እስኪጠናቀቅ ድረስ ይጠብቁ፤ ሁኔታው በራሱ ይዘምናል።',
      'requestPending': 'ጥያቄዎ በግምገማ ላይ ነው። እባክዎ ይጠብቁ፤ ሁኔታው በራሱ ይዘምናል።',
      'rejected': 'ጥያቄዎ አልተፈቀደም። እባክዎ ሆስፒታሉን ያነጋግሩ።',
      'signOut': 'ውጣ',
      'required': 'ይህን መረጃ ያስገቡ።',
      'error': 'ጥያቄውን ማስገባት አልተቻለም። እባክዎ ቆይተው ይሞክሩ።',
      'department': 'የሕክምና ክፍል',
      'selectDepartment': 'ክፍል ይምረጡ',
      'type': 'የምክክር አይነት',
      'chat': 'የጽሑፍ ውይይት',
      'appointment': 'ቀጠሮ ይጠይቁ',
      'message': 'የምክክር ጥያቄዎን ይጻፉ',
      'preferredTime': 'የሚመርጡት የቀጠሮ ጊዜ',
      'startConsultation': 'ምክክሩን ጀምር',
      'currentConsultations': 'ያሉ ምክክሮች',
      'noDepartments': 'የሕክምና ክፍሎች አልተገኙም።',
      'noDoctor': 'በዚህ ክፍል አሁን ንቁ ሐኪም የለም። ቆይተው ይሞክሩ።',
      'appointmentRequired': 'የቀጠሮ ጊዜዎን ያስገቡ።',
      'status': 'ሁኔታ',
    },
    'en': {
      'title': 'Consult a clinician',
      'intro': 'Sign in with Google. Your request stays pending until staff verifies your eligibility or payment.',
      'google': 'Continue with Google',
      'email': 'Email',
      'password': 'Password',
      'emailSignIn': 'Sign in with email',
      'createEmailAccount': 'Create a new demo/test email account',
      'createAccount': 'Create account',
      'or': 'or',
      'invalidEmail': 'Enter a valid email address.',
      'passwordShort': 'Password must be at least 6 characters.',
      'emailInUse': 'This email already has an account.',
      'wrongCredentials': 'Email or password is incorrect.',
      'emailAuthDisabled': 'Email/Password sign-in is not enabled in Firebase.',
      'tooManyAttempts': 'Too many attempts. Please try again later.',
      'authFailed': 'Sign-in failed. Please try again.',
      'networkError':
          'Could not reach the server. Check your connection and try again.',
      'category': 'Patient category',
      'private': 'Private patient (paid)',
      'military': 'Military member',
      'family': 'Military family member',
      'civil': 'Civil service employee',
      'retired': 'Retiree',
      'board': 'Board member',
      'transaction': 'Payment transaction reference',
      'card': 'Eligibility card number',
      'familyCard': 'Military member or sponsor card number',
      'phone': 'Phone number',
      'callUnavailable':
          'Could not open the phone app. Please call 0252115095.',
      'consent': 'I agree to share this contact and verification information with authorized hospital staff.',
      'submit': 'Submit for verification',
      'approved': 'Your eligibility is verified. Choose a department below.',
      'paymentPending': 'Your payment is with Finance for verification. Please wait here; this page will update automatically.',
      'requestPending': 'Your request is under review. Please wait here; this page will update automatically.',
      'rejected': 'Your request was not approved. Please contact the hospital.',
      'signOut': 'Sign out',
      'required': 'This field is required.',
      'error':
          'Could not reach the server. Check your connection and try again.',
      'department': 'Medical department',
      'selectDepartment': 'Select a department',
      'type': 'Consultation type',
      'chat': 'Text consultation',
      'appointment': 'Request an appointment',
      'message': 'Describe what you need help with',
      'preferredTime': 'Preferred appointment time',
      'startConsultation': 'Send consultation request',
      'currentConsultations': 'Your consultations',
      'noDepartments': 'No departments are currently available.',
      'noDoctor': 'No active doctor is available in this department yet.',
      'appointmentRequired': 'Enter your preferred appointment time.',
      'status': 'Status',
    },
    'ti': {
      'title': 'ምኽክር ምስ ሓኪም',
      'intro': 'ብGoogle እቶ። ሰራሕተኛ ክሳብ ዝረጋግጽ ሕቶኻ ኣብ ግምገማ ይጸንሕ።',
      'google': 'ብGoogle እቶ',
      'category': 'ምድብ ሕሙም',
      'private': 'ብሕታዊ ሕሙም (ብኽፍሊት)',
      'military': 'ወታሃደራዊ ኣባል',
      'family': 'ስድራ ወታሃደር',
      'civil': 'ሰራሕተኛ ሲቪል',
      'retired': 'ጡረተኛ',
      'board': 'ኣባል ቦርድ',
      'transaction': 'ቁጽሪ ትራንዛክሽን ክፍሊት',
      'card': 'ቁጽሪ ካርድ መለለዪ',
      'familyCard': 'ቁጽሪ ካርድ ወታሃደር',
      'phone': 'ቁጽሪ ስልኪ',
      'callUnavailable': 'መተግበሪ ስልኪ ኣይተኸፍተን። ናብ 0252115095 ደውሉ።',
      'consent': 'እዚ ሓበሬታ ንሰራሕተኛታት ሆስፒታል ክርአ እሰማማዕ።',
      'submit': 'ንምርግጋጽ ስደድ',
      'pending': 'ሕቶኻ ተላኢኹ። ሰራሕተኛ ክሳብ ዝረጋግጽ ተጸበ፤ እቲ ኣገልግሎት ገና ኣይተኸፍተን።',
      'approved': 'መሰል ኣገልግሎትካ ተረጋጊጹ። ካብ ታሕቲ ክፍሊ ሕረ።',
      'rejected': 'ሕቶኻ ኣይተፈቕደን። ንሆስፒታል ተወከስ።',
      'signOut': 'ውጻእ',
      'required': 'እዚ ሓበሬታ ኣእቱ።',
      'error': 'ሕቶኻ ክለኣኽ ኣይከኣለን። ደጊምካ ፈትን።',
      'department': 'ክፍሊ ሕክምና',
      'selectDepartment': 'ክፍሊ ምረጽ',
      'type': 'ዓይነት ምኽክር',
      'chat': 'ብጽሑፍ ምኽክር',
      'appointment': 'ቆጸራ ሕተት',
      'message': 'ሓገዝ ዘድልየካ ጉዳይ ጸሓፍ',
      'preferredTime': 'ዝመረጽካዮ ግዜ ቆጸራ',
      'startConsultation': 'ሕቶ ምኽክር ስደድ',
      'currentConsultations': 'ምኽክራትካ',
      'noDepartments': 'ክፍልታት ሕክምና ኣይተረኽቡን።',
      'noDoctor': 'ኣብዚ ክፍሊ ሓኪም ኣይርከብን።',
      'appointmentRequired': 'ዝመረጽካዮ ግዜ ኣእቱ።',
      'status': 'ኩነታት',
    },
    'om': {
      'title': 'Mari’adhu ogeessa fayyaa waliin',
      'intro': 'Google’n seeni. Hojjetaan hospitaalaa hanga mirkaneessutti gaaffiin kee eegaa jira.',
      'google': 'Google’n seeni',
      'category': 'Gosa dhukkubsataa',
      'private': 'Dhukkubsataa dhuunfaa (kaffaltii)',
      'military': 'Miseensa waraanaa',
      'family': 'Maatii miseensa waraanaa',
      'civil': 'Hojjetaa mootummaa',
      'retired': 'Lammii soorama ba’e',
      'board': 'Miseensa boordii',
      'transaction': 'Lakkoofsa kaffaltii',
      'card': 'Lakkoofsa kaardii',
      'familyCard': 'Lakkoofsa kaardii miseensa waraanaa',
      'phone': 'Lakkoofsa bilbilaa',
      'callUnavailable':
          'Appiin bilbilaa hin banamne. Maaloo 0252115095 bilbili.',
      'consent':
          'Odeeffannoo kana hojjettoota hospitaalaaf qooduu nan eeyyama.',
      'submit': 'Mirkaneessuuf ergi',
      'pending': 'Gaaffiin kee ergameera. Hanga hojjetaan mirkaneessutti eegi; tajaajilli hin banamne.',
      'approved': 'Mirgi tajaajila kee mirkanaa’eera. Kutaa fayyaa armaan gadii filadhu.',
      'rejected': 'Gaaffiin kee hin raggaasifamne. Maaloo hospitaala qunnami.',
      'signOut': 'Ba’i',
      'required': 'Odeeffannoo kana guuti.',
      'error': 'Gaaffii erguun hin danda’amne. Maaloo irra deebi’i yaali.',
      'department': 'Kutaa fayyaa',
      'selectDepartment': 'Kutaa filadhu',
      'type': 'Gosa marii',
      'chat': 'Marii barreeffamaa',
      'appointment': 'Beellama gaafadhu',
      'message': 'Rakkoo kee ibsi',
      'preferredTime': 'Yeroo beellamaa filatte',
      'startConsultation': 'Gaaffii marii ergi',
      'currentConsultations': 'Mariilee kee',
      'noDepartments': 'Kutaan fayyaa hin argamne.',
      'noDoctor': 'Kutaa kana keessatti ogeessi fayyaa hin jiru.',
      'appointmentRequired': 'Yeroo beellamaa galchi.',
      'status': 'Haala',
    },
    'aa': {
      'title': 'Daktarih qokol',
      'intro':
          'Google gex. Taamoomi kee kaadu, taamoomi xayyoowta gexak geytimta.',
      'google': 'Google gex',
      'category': 'Taamoomih qokol',
      'private': 'Dumaak taamoomi (qad)',
      'military': 'Militari mabbal',
      'family': 'Militari qoys',
      'civil': 'Sibila taamah mabbal',
      'retired': 'Retiree',
      'board': 'Board mabbal',
      'transaction': 'Qad transaction numma',
      'card': 'Card numma',
      'familyCard': 'Military card numma',
      'phone': 'Telefon numma',
      'callUnavailable': 'Phone app ma fan. Call 0252115095.',
      'consent': 'Taamoomi taqab hospital taamoomi fanah yemeetelem.',
      'submit': 'Xayyow fanah yemeete',
      'pending':
          'Gurrusiyya yemeete. Taamoomi xayyoowta gexak geytimta; xiqsi hinne.',
      'approved': 'Taqab xayyowte. Daktarih department doori.',
      'rejected': 'Gurrusiyya xayyowte ma. Hospital fanah gex.',
      'signOut': 'Gex',
      'required': 'Taqab gex.',
      'error': 'Gurrusiyya ma yemeete. Lakal fanah gex.',
      'department': 'Daktarih department',
      'selectDepartment': 'Department doori',
      'type': 'Qokol numma',
      'chat': 'Qafar kassa',
      'appointment': 'Waqti gurrus',
      'message': 'Qokol faxxa gex',
      'preferredTime': 'Waqti doorite',
      'startConsultation': 'Qokol gurrus',
      'currentConsultations': 'Nabsi qokolitte',
      'noDepartments': 'Department hinnay.',
      'noDoctor': 'Tama department daktari hinnay.',
      'appointmentRequired': 'Waqti doorite gex.',
      'status': 'Yan',
    },
    'so': {
      'title': 'La-tashi dhakhtar',
      'intro': 'Ku gal Google. Codsigaagu wuxuu sugayaa xaqiijin shaqaale.',
      'google': 'Ku gal Google',
      'category': 'Qaybta bukaanka',
      'private': 'Bukaan gaar ah (lacag leh)',
      'military': 'Xubin ciidan',
      'family': 'Qoyska askari',
      'civil': 'Shaqaale rayid',
      'retired': 'Shaqaale hawlgab ah',
      'board': 'Xubin guddi',
      'transaction': 'Tixraaca macaamilka lacagta',
      'card': 'Lambarka kaarka xaqa adeegga',
      'familyCard': 'Lambarka kaarka askariga',
      'phone': 'Lambarka telefoonka',
      'callUnavailable':
          'App-ka telefoonka lama furi karin. Fadlan wac 0252115095.',
      'consent': 'Waxaan oggolahay in xogtan lala wadaago shaqaalaha isbitaalka ee loo oggolaaday.',
      'submit': 'U dir xaqiijin',
      'pending': 'Codsiga waa la diray. Sug xaqiijinta shaqaalaha; adeegga weli ma furna.',
      'approved':
          'Xaqa adeegga waa la xaqiijiyay. Hoos ka dooro waaxda caafimaadka.',
      'rejected': 'Codsiga lama oggolaan. Fadlan la xiriir isbitaalka.',
      'signOut': 'Ka bax',
      'required': 'Fadlan buuxi xogtan.',
      'error': 'Codsiga lama diri karin. Fadlan mar kale isku day.',
      'department': 'Waaxda caafimaadka',
      'selectDepartment': 'Dooro waax',
      'type': 'Nooca la-tashiga',
      'chat': 'La-tashi qoraal ah',
      'appointment': 'Codso ballan',
      'message': 'Sharax waxa aad caawimo uga baahan tahay',
      'preferredTime': 'Waqtiga ballanta aad doorbidayso',
      'startConsultation': 'Dir codsiga la-tashiga',
      'currentConsultations': 'La-tashiyadaada',
      'noDepartments': 'Waaxyo lama helin.',
      'noDoctor': 'Weli dhakhtar firfircoon kama jiro waaxdan.',
      'appointmentRequired': 'Geli waqtiga ballanta aad doorbidayso.',
      'status': 'Xaalad',
    },
  };

  final _messageController = TextEditingController();
  final _preferredTimeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _api = DoctorConsultationsApi();
  String? _departmentId;
  String _consultationType = 'text_chat';
  bool _signingIn = false;
  bool _createEmailAccount = false;
  bool _submitting = false;
  Future<Map<String, dynamic>>? _eligibilityStatusFuture;
  String? _eligibilityStatusUid;
  Timer? _eligibilityPollTimer;
  Future<List<Map<String, dynamic>>>? _opdOptionsFuture;
  String? _opdOptionsUid;

  String _text(String key) =>
      (_copy[widget.languageCode] ?? _copy['en']!)[key] ??
      _copy['en']![key] ??
      key;

  @override
  void dispose() {
    _eligibilityPollTimer?.cancel();
    _messageController.dispose();
    _preferredTimeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _api.close();
    super.dispose();
  }

  Future<void> _signIn() async {
    setState(() => _signingIn = true);
    try {
      if (kIsWeb) {
        await FirebaseAuth.instance.signInWithPopup(GoogleAuthProvider());
      } else {
        final googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) return;
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        await FirebaseAuth.instance.signInWithCredential(credential);
      }
    } on FirebaseAuthException catch (error) {
      _showError(error.code);
    } on Exception {
      _showError();
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  Future<void> _signInWithEmail() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      _showEmailAuthError('invalid-email');
      return;
    }
    if (password.length < 6) {
      _showEmailAuthError('weak-password');
      return;
    }

    setState(() => _signingIn = true);
    try {
      if (_createEmailAccount) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      }
    } on FirebaseAuthException catch (error) {
      _showEmailAuthError(error.code);
    } on Exception {
      _showError();
    } finally {
      if (mounted) setState(() => _signingIn = false);
    }
  }

  void _showEmailAuthError(String code) {
    if (!mounted) return;
    final message = switch (code) {
      'invalid-email' => _text('invalidEmail'),
      'weak-password' => _text('passwordShort'),
      'email-already-in-use' => _text('emailInUse'),
      'wrong-password' ||
      'user-not-found' ||
      'invalid-credential' => _text('wrongCredentials'),
      'operation-not-allowed' => _text('emailAuthDisabled'),
      'too-many-requests' => _text('tooManyAttempts'),
      'network-request-failed' => _text('networkError'),
      _ => _text('authFailed'),
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _callHospital() async {
    try {
      final launched = await launchUrl(Uri(scheme: 'tel', path: '0252115095'));
      if (!launched) _showCallError();
    } on PlatformException {
      _showCallError();
    }
  }

  void _showCallError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(_text('callUnavailable'))));
  }

  Widget _callHospitalButton() => OutlinedButton.icon(
    onPressed: _callHospital,
    icon: const Icon(Icons.call_outlined),
    label: const Text('0252115095'),
  );

  void _showError([String? code]) {
    if (!mounted) return;
    final message = code == null ? _text('error') : '${_text('error')} ($code)';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void _showApiError(String code) {
    if (!mounted) return;
    final message = switch (code) {
      'consultation_access_not_approved' => _text('pending'),
      'no_doctor_available' => _text('noDoctor'),
      _ => _text('error'),
    };
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submitConsultation(User user) async {
    final message = _messageController.text.trim();
    final preferredTime = _preferredTimeController.text.trim();
    if (_departmentId == null) return;
    if (message.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_text('required'))));
      return;
    }

    if (_consultationType == 'appointment' && preferredTime.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_text('appointmentRequired'))));
      return;
    }

    setState(() => _submitting = true);
    try {
      final token = await user.getIdToken();
      if (token == null) throw StateError('Missing Firebase ID token');
      final result = await _api.createConsultation(
        idToken: token,
        departmentId: _departmentId!,
        type: _consultationType,
        message: message,
        preferredTime: preferredTime,
      );
      _messageController.clear();
      _preferredTimeController.clear();
      final consultationId = result['consultationId'];
      final status = result['status'];
      if (consultationId is! String || status is! String) {
        throw const FormatException('Invalid consultation response');
      }
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ConsultationConversationScreen(
            consultationId: consultationId,
            languageCode: widget.languageCode,
            isDoctor: false,
            initialStatus: status,
            consultationType: _consultationType,
          ),
        ),
      );
    } on ConsultationApiException catch (error) {
      _showApiError(error.code);
    } on Exception {
      _showError();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Future<List<Map<String, dynamic>>> _opdOptions(User user) {
    if (_opdOptionsUid != user.uid || _opdOptionsFuture == null) {
      _opdOptionsUid = user.uid;
      _opdOptionsFuture = _loadOpdOptions(user);
    }
    return _opdOptionsFuture!;
  }

  Future<List<Map<String, dynamic>>> _loadOpdOptions(User user) async {
    final token = await user.getIdToken();
    if (token == null) throw StateError('Missing Firebase ID token');
    return _api.getOpdOptions(idToken: token);
  }

  Widget _buildEligibilityForm(User user) => PatientEligibilityForm(
    user: user,
    languageCode: widget.languageCode,
    onSubmitted: _refreshEligibilityStatus,
  );

  void _refreshEligibilityStatus() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() {
      _eligibilityStatusUid = null;
      _eligibilityStatusFuture = null;
    });
  }

  void _startEligibilityStatusPolling(User user) {
    if (_eligibilityPollTimer != null) return;
    _eligibilityPollTimer = Timer.periodic(const Duration(seconds: 10), (_) {
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != user.uid) {
        return;
      }
      setState(() {
        _eligibilityStatusUid = null;
        _eligibilityStatusFuture = null;
      });
    });
  }

  void _stopEligibilityStatusPolling() {
    _eligibilityPollTimer?.cancel();
    _eligibilityPollTimer = null;
  }

  Future<Map<String, dynamic>> _eligibilityStatus(User user) {
    if (_eligibilityStatusUid != user.uid || _eligibilityStatusFuture == null) {
      _eligibilityStatusUid = user.uid;
      _eligibilityStatusFuture = _loadEligibilityStatus(user);
    }
    return _eligibilityStatusFuture!;
  }

  Future<Map<String, dynamic>> _loadEligibilityStatus(User user) async {
    final token = await user.getIdToken();
    if (token == null) throw StateError('Missing Firebase ID token');
    return _api.getPatientEligibilityStatus(idToken: token);
  }

  Widget _buildConsultationComposer(User user) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _opdOptions(user),
      builder: (context, optionsSnapshot) {
        if (optionsSnapshot.hasError) {
          return Center(child: Text(_text('error')));
        }
        if (!optionsSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final options = optionsSnapshot.data!;
        final selectedId =
            options.any((option) => option['id'] == _departmentId)
            ? _departmentId
            : null;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(_text('approved')),
            const SizedBox(height: 16),
            if (options.isEmpty)
              Text(_text('noDepartments'))
            else
              DropdownButtonFormField<String>(
                initialValue: selectedId,
                decoration: InputDecoration(labelText: _text('department')),
                hint: Text(_text('selectDepartment')),
                items: [
                  for (final option in options)
                    DropdownMenuItem(
                      value: option['id'].toString(),
                      child: Text(
                        '${option['name_${widget.languageCode}'] ?? option['name_en'] ?? option['name_am'] ?? option['id']} — ${(option['doctors'] as List<dynamic>).map((doctor) => doctor['displayName']).join(', ')}',
                      ),
                    ),
                ],
                onChanged: (value) => setState(() => _departmentId = value),
              ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _consultationType,
              decoration: InputDecoration(labelText: _text('type')),
              items: [
                DropdownMenuItem(
                  value: 'text_chat',
                  child: Text(_text('chat')),
                ),
                DropdownMenuItem(
                  value: 'appointment',
                  child: Text(_text('appointment')),
                ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _consultationType = value);
              },
            ),
            if (_consultationType == 'appointment') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _preferredTimeController,
                decoration: InputDecoration(labelText: _text('preferredTime')),
                maxLength: 160,
              ),
            ],
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              decoration: InputDecoration(labelText: _text('message')),
              minLines: 3,
              maxLines: 6,
              maxLength: 2000,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _submitting || selectedId == null
                  ? null
                  : () => _submitConsultation(user),
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send),
              label: Text(_text('startConsultation')),
            ),
            const Divider(height: 32),
            Text(
              _text('currentConsultations'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('consultations')
                  .where('patientUid', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, consultationSnapshot) {
                if (consultationSnapshot.hasError) {
                  return Text(_text('error'));
                }
                if (!consultationSnapshot.hasData) {
                  return const LinearProgressIndicator();
                }
                final consultations = consultationSnapshot.data!.docs;
                if (consultations.isEmpty) return const SizedBox.shrink();
                return Column(
                  children: [
                    for (final consultation in consultations)
                      Card(
                        child: ListTile(
                          title: Text(
                            '${consultation.data()['departmentName'] ?? ''} — ${consultation.data()['doctorName'] ?? ''}',
                          ),
                          subtitle: Text(
                            '${_text('status')}: ${consultation.data()['status'] ?? ''}',
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ConsultationConversationScreen(
                                consultationId: consultation.id,
                                languageCode: widget.languageCode,
                                isDoctor: false,
                                initialStatus:
                                    (consultation.data()['status'] ?? 'open')
                                        .toString(),
                                consultationType:
                                    (consultation.data()['type'] ?? 'text_chat')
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
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () async {
                  await GoogleSignIn().signOut();
                  await FirebaseAuth.instance.signOut();
                },
                child: Text(_text('signOut')),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_text('title')),
        backgroundColor: const Color(0xFF1D4ED8),
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          final user = snapshot.data;
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(_text('error')));
          }
          if (user == null) {
            return Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: 0.12,
                    child: Image.asset('assets/logo.jpg', fit: BoxFit.cover),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          const Color(0xFF1D4ED8).withValues(alpha: 0.88),
                          Colors.white.withValues(alpha: 0.94),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 480),
                    child: Card(
                      margin: const EdgeInsets.all(24),
                      elevation: 8,
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Image.asset(
                              'assets/logo.jpg',
                              height: 96,
                              fit: BoxFit.contain,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              _text('intro'),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF1E3A8A),
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 24),
                            TextField(
                              controller: _emailController,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: _text('email'),
                              ),
                              autofillHints: const [AutofillHints.email],
                            ),
                            const SizedBox(height: 12),
                            TextField(
                              controller: _passwordController,
                              obscureText: true,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _signInWithEmail(),
                              decoration: InputDecoration(
                                labelText: _text('password'),
                              ),
                              autofillHints: const [AutofillHints.password],
                            ),
                            SwitchListTile(
                              contentPadding: EdgeInsets.zero,
                              value: _createEmailAccount,
                              onChanged: _signingIn
                                  ? null
                                  : (value) => setState(
                                      () => _createEmailAccount = value,
                                    ),
                              title: Text(_text('createEmailAccount')),
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: _signingIn ? null : _signInWithEmail,
                                child: Text(
                                  _createEmailAccount
                                      ? _text('createAccount')
                                      : _text('emailSignIn'),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(_text('or'), textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF1D4ED8),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                                onPressed: _signingIn ? null : _signIn,
                                icon: _signingIn
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(Icons.login),
                                label: Text(_text('google')),
                              ),
                            ),
                            const SizedBox(height: 12),
                            _callHospitalButton(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return FutureBuilder<Map<String, dynamic>>(
            future: _eligibilityStatus(user),
            builder: (context, statusSnapshot) {
              if (statusSnapshot.hasError) {
                return Center(child: Text(_text('error')));
              }
              if (!statusSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final status = statusSnapshot.data!['status'];
              if (status == 'approved') {
                _stopEligibilityStatusPolling();
                return _buildConsultationComposer(user);
              }
              if (status == 'pending') {
                _startEligibilityStatusPolling(user);
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 16),
                        Text(
                          _text(
                            statusSnapshot.data!['paymentStatus'] == 'pending'
                                ? 'paymentPending'
                                : 'requestPending',
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }
              _stopEligibilityStatusPolling();
              return Column(
                children: [
                  if (status == 'rejected')
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Text(
                        _text('rejected'),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  Expanded(child: _buildEligibilityForm(user)),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
