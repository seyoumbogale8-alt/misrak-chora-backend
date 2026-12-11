import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/doctor_consultations_api.dart';
import 'consultation_conversation_screen.dart';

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
      'pending': 'ጥያቄዎ ተልኳል፤ ሰራተኛ እስኪያረጋግጥ ይጠብቁ። ገና የምክክር መዳረሻ አልተከፈተም።',
      'approved': 'መረጃዎ ተረጋግጧል። ከታች የሕክምና ክፍልን ይምረጡ።',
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
      'pending': 'Request submitted. Wait for staff verification; consultation access is not enabled yet.',
      'approved': 'Your eligibility is verified. Choose a department below.',
      'rejected': 'Your request was not approved. Please contact the hospital.',
      'signOut': 'Sign out',
      'required': 'This field is required.',
      'error': 'Could not submit the request. Please try again later.',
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

  final _formKey = GlobalKey<FormState>();
  final _referenceController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  final _preferredTimeController = TextEditingController();
  final _api = DoctorConsultationsApi();
  String _category = 'private_patient';
  String? _departmentId;
  String _consultationType = 'text_chat';
  bool _hasConsented = false;
  bool _signingIn = false;
  bool _submitting = false;

  String _text(String key) =>
      (_copy[widget.languageCode] ?? _copy['en']!)[key] ?? key;

  @override
  void dispose() {
    _referenceController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    _preferredTimeController.dispose();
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

  Future<void> _submitRequest(User user) async {
    if (!_formKey.currentState!.validate() || !_hasConsented) return;

    setState(() => _submitting = true);
    try {
      final request = <String, Object?>{
        'uid': user.uid,
        'userEmail': user.email ?? '',
        'userName': user.displayName ?? '',
        'contactPhone': _phoneController.text.trim(),
        'category': _category,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      };
      final reference = _referenceController.text.trim();
      if (_category == 'private_patient') {
        request['paymentReference'] = reference;
      } else {
        request['eligibilityCard'] = reference;
      }

      await FirebaseFirestore.instance
          .collection('consultation_requests')
          .add(request);
    } on FirebaseException {
      _showError();
    } on Exception {
      _showError();
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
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
    final message = code == null
        ? _text('error')
        : '${_text('error')} ($code)';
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

  Widget _buildEligibilityForm(User user) {
    final isPrivate = _category == 'private_patient';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              Text(_text('intro')),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: _callHospitalButton(),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(labelText: _text('category')),
                items: _categories(),
                onChanged: (value) {
                  if (value != null) setState(() => _category = value);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _referenceController,
                decoration: InputDecoration(
                  labelText: isPrivate
                      ? _text('transaction')
                      : _category == 'military_family'
                      ? _text('familyCard')
                      : _text('card'),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? _text('required')
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: _text('phone')),
                validator: (value) => value == null || value.trim().isEmpty
                    ? _text('required')
                    : null,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _hasConsented,
                onChanged: (value) =>
                    setState(() => _hasConsented = value ?? false),
                title: Text(_text('consent')),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _submitting || !_hasConsented
                    ? null
                    : () => _submitRequest(user),
                child: _submitting
                    ? const CircularProgressIndicator()
                    : Text(_text('submit')),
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
          ),
        ),
      ),
    );
  }

  Widget _buildConsultationComposer(User user) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('departments').snapshots(),
      builder: (context, departmentSnapshot) {
        if (departmentSnapshot.hasError) {
          return Center(child: Text(_text('error')));
        }
        if (!departmentSnapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final departments = departmentSnapshot.data!.docs
            .where((doc) => doc.data()['active'] != false)
            .toList();
        final selectedId = departments.any((doc) => doc.id == _departmentId)
            ? _departmentId
            : null;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(_text('approved')),
            const SizedBox(height: 16),
            if (departments.isEmpty)
              Text(_text('noDepartments'))
            else
              DropdownButtonFormField<String>(
                initialValue: selectedId,
                decoration: InputDecoration(labelText: _text('department')),
                hint: Text(_text('selectDepartment')),
                items: [
                  for (final department in departments)
                    DropdownMenuItem(
                      value: department.id,
                      child: Text(
                        (department.data()['name_${widget.languageCode}'] ??
                                department.data()['name_en'] ??
                                department.data()['name_am'] ??
                                department.id)
                            .toString(),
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

  List<DropdownMenuItem<String>> _categories() => [
    DropdownMenuItem(value: 'private_patient', child: Text(_text('private'))),
    DropdownMenuItem(value: 'military_member', child: Text(_text('military'))),
    DropdownMenuItem(value: 'military_family', child: Text(_text('family'))),
    DropdownMenuItem(value: 'civil_service_staff', child: Text(_text('civil'))),
    DropdownMenuItem(value: 'retiree', child: Text(_text('retired'))),
    DropdownMenuItem(value: 'board_member', child: Text(_text('board'))),
  ];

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

          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('consultation_requests')
                .where('uid', isEqualTo: user.uid)
                .snapshots(),
            builder: (context, requestsSnapshot) {
              if (requestsSnapshot.hasError) {
                return Center(child: Text(_text('error')));
              }
              if (!requestsSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final requests = requestsSnapshot.data!.docs;
              final approved = requests.any(
                (request) => request.data()['status'] == 'approved',
              );
              if (approved) return _buildConsultationComposer(user);

              final pending = requests.any(
                (request) => request.data()['status'] == 'pending',
              );
              if (pending) {
                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.hourglass_top, size: 52),
                          const SizedBox(height: 16),
                          Text(_text('pending'), textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          _callHospitalButton(),
                        ],
                      ),
                    ),
                  ),
                );
              }

              final rejected = requests.any(
                (request) => request.data()['status'] == 'rejected',
              );
              return Column(
                children: [
                  if (rejected)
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
