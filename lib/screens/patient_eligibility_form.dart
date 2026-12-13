import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/doctor_consultations_api.dart';

class PatientEligibilityForm extends StatefulWidget {
  const PatientEligibilityForm({
    super.key,
    required this.user,
    required this.languageCode,
    required this.onSubmitted,
  });

  final User user;
  final String languageCode;
  final VoidCallback onSubmitted;

  @override
  State<PatientEligibilityForm> createState() => _PatientEligibilityFormState();
}

class _PatientEligibilityFormState extends State<PatientEligibilityForm> {
  final _formKey = GlobalKey<FormState>();
  final _api = DoctorConsultationsApi();
  final Map<String, TextEditingController> _controllers = {};
  String _category = 'private_patient';
  String _patientMode = 'existing';
  String _formLanguage = 'am';
  String _gender = 'male';
  bool _hasConsented = false;
  bool _busy = false;
  String? _error;

  TextEditingController _controller(String key) =>
      _controllers.putIfAbsent(key, TextEditingController.new);

  @override
  void initState() {
    super.initState();
    _formLanguage = widget.languageCode == 'en' ? 'en' : 'am';
  }

  @override
  void dispose() {
    _api.close();
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _lookupCard() async {
    if (!_formKey.currentState!.validate()) return;
    await _run(() async {
      final token = await widget.user.getIdToken();
      if (token == null) throw StateError('Missing Firebase ID token');
      final result = await _api.lookupPatientCard(
        idToken: token,
        category: _category,
        cardNumber: _controller('cardNumber').text.trim(),
      );
      _showSubmissionResult(result);
      widget.onSubmitted();
    });
  }

  Future<void> _submitNewPatient() async {
    if (!_formKey.currentState!.validate() || !_hasConsented) return;
    await _run(() async {
      final token = await widget.user.getIdToken();
      if (token == null) throw StateError('Missing Firebase ID token');
      final patientData = _patientData();
      final result = await _api.submitPatientEligibility(
        idToken: token,
        category: _category,
        formLanguage: _formLanguage,
        patientData: patientData,
        paymentReference: _category == 'private_patient'
            ? _controller('paymentReference').text.trim()
            : null,
      );
      _showSubmissionResult(result);
      widget.onSubmitted();
    });
  }

  Map<String, Object?> _patientData() {
    final data = <String, Object?>{
      'age': int.parse(_controller('age').text.trim()),
      'gender': _gender,
      'phone': _controller('phone').text.trim(),
    };
    for (final field in _languageFields()) {
      if (_formLanguage == 'am' || _formLanguage == 'both') {
        data['${field}Am'] = _controller('${field}Am').text.trim();
      }
      if (_formLanguage == 'en' || _formLanguage == 'both') {
        data['${field}En'] = _controller('${field}En').text.trim();
      }
    }
    if (_category == 'military_member') {
      data['membershipNumber'] = _controller('membershipNumber').text.trim();
    }
    return data;
  }

  List<String> _languageFields() {
    switch (_category) {
      case 'private_patient':
      case 'civil_service_staff':
        return ['fullName', 'region', 'zone', 'woreda', 'kebele'];
      case 'military_member':
        return ['fullName', 'rank', 'corps', 'division', 'birthPlace'];
      case 'pension_board':
        return [
          'cardIssue',
          'fullName',
          'rank',
          'region',
          'zone',
          'woreda',
          'kebele',
        ];
      default:
        return [];
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on ConsultationApiException catch (error) {
      if (mounted) {
        setState(() => _error = _apiError(error.code, error.statusCode));
      }
    } on Exception {
      if (mounted) setState(() => _error = _text('networkError'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _apiError(String code, int? statusCode) => switch (code) {
    'patient_card_not_found' => _text('cardNotFound'),
    'patient_card_category_mismatch' => _text('cardCategoryMismatch'),
    'invalid_patient_details' => _text('invalidDetails'),
    'identity_service_unavailable' => _text('identityUnavailable'),
    'payment_reference_already_used' => _text('paymentReferenceUsed'),
    'patient_registration_failed' => _text('registrationFailed'),
    'patient_card_lookup_failed' => _text('lookupFailed'),
    'invalid_api_response' =>
      '${_text('serverResponseError')} (HTTP $statusCode)',
    _ =>
      '${_text('serverError')} ($code${statusCode == null ? '' : ', HTTP $statusCode'})',
  };

  void _showSubmissionResult(Map<String, dynamic> result) {
    if (!mounted) return;
    final cardNumber = result['cardNumber'];
    final status = result['status'];
    if (cardNumber is! String) return;
    final message = status == 'approved'
        ? '${_text('registrationApproved')} $cardNumber'
        : _category == 'private_patient'
        ? '${_text('paymentSentToFinance')} $cardNumber'
        : '${_text('cardCreated')}: $cardNumber';
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _text(String key) {
    final copy = widget.languageCode == 'am' ? _am : _en;
    return copy[key] ?? _en[key] ?? key;
  }

  String _label(String field) => switch (field) {
    'fullName' => _text('fullName'),
    'region' => _text('region'),
    'zone' => _text('zone'),
    'woreda' => _text('woreda'),
    'kebele' => _text('kebele'),
    'rank' => _text('rank'),
    'corps' => _text('corps'),
    'division' => _text('division'),
    'birthPlace' => _text('birthPlace'),
    'cardIssue' => _text('cardIssue'),
    _ => field,
  };

  Widget _languageField(String field) {
    final fields = <Widget>[
      if (_formLanguage == 'am' || _formLanguage == 'both')
        TextFormField(
          controller: _controller('${field}Am'),
          decoration: InputDecoration(
            labelText: '${_label(field)} (${_text('amharic')})',
          ),
          validator: (value) =>
              _languageValidator(value, 'am', _text('required')),
        ),
      if (_formLanguage == 'en' || _formLanguage == 'both')
        TextFormField(
          controller: _controller('${field}En'),
          decoration: InputDecoration(
            labelText: '${_label(field)} (${_text('english')})',
          ),
          validator: (value) =>
              _languageValidator(value, 'en', _text('required')),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final fieldWidget in fields) ...[
          const SizedBox(height: 12),
          fieldWidget,
        ],
      ],
    );
  }

  String? _languageValidator(String? value, String language, String required) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return required;
    final hasAmharic = RegExp(r'[ሀ-፼]').hasMatch(text);
    final hasEnglish = RegExp(r'[A-Za-z]').hasMatch(text);
    if (language == 'am' && (!hasAmharic || hasEnglish)) return required;
    if (language == 'en' && (!hasEnglish || hasAmharic)) return required;
    return null;
  }

  Widget _simpleField(
    String key,
    String label, {
    TextInputType? keyboardType,
    int? maxLength,
  }) => TextFormField(
    controller: _controller(key),
    keyboardType: keyboardType,
    maxLength: maxLength,
    decoration: InputDecoration(labelText: label),
    validator: (value) =>
        value == null || value.trim().isEmpty ? _text('required') : null,
  );

  Widget _ageField() => TextFormField(
    controller: _controller('age'),
    keyboardType: TextInputType.number,
    decoration: InputDecoration(labelText: _text('age')),
    validator: (value) {
      final age = int.tryParse(value?.trim() ?? '');
      if (age == null || age < 1 || age > 120) return _text('invalidAge');
      return null;
    },
  );

  Widget _genderField() => DropdownButtonFormField<String>(
    initialValue: _gender,
    decoration: InputDecoration(labelText: _text('gender')),
    items: [
      DropdownMenuItem(value: 'male', child: Text(_text('male'))),
      DropdownMenuItem(value: 'female', child: Text(_text('female'))),
      DropdownMenuItem(value: 'other', child: Text(_text('other'))),
    ],
    onChanged: (value) => setState(() => _gender = value ?? 'male'),
  );

  Widget _existingCardForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _simpleField('cardNumber', _text('cardNumber'), maxLength: 100),
      const SizedBox(height: 16),
      FilledButton(
        onPressed: _busy ? null : _lookupCard,
        child: _busy
            ? const CircularProgressIndicator()
            : Text(_text('continue')),
      ),
    ],
  );

  Widget _newPatientForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DropdownButtonFormField<String>(
        initialValue: _formLanguage,
        decoration: InputDecoration(labelText: _text('formLanguage')),
        items: [
          DropdownMenuItem(value: 'am', child: Text(_text('amharicOnly'))),
          DropdownMenuItem(value: 'en', child: Text(_text('englishOnly'))),
          DropdownMenuItem(value: 'both', child: Text(_text('bothLanguages'))),
        ],
        onChanged: (value) => setState(() => _formLanguage = value ?? 'am'),
      ),
      const SizedBox(height: 8),
      Text(_text('languageRule'), style: Theme.of(context).textTheme.bodySmall),
      if (_category == 'military_member') ...[
        _simpleField(
          'membershipNumber',
          _text('membershipNumber'),
          maxLength: 80,
        ),
      ],
      for (final field in _languageFields()) _languageField(field),
      if (_category == 'military_member') ...[
        _ageField(),
        const SizedBox(height: 12),
        _genderField(),
      ] else ...[
        _ageField(),
        const SizedBox(height: 12),
        _genderField(),
      ],
      const SizedBox(height: 12),
      _simpleField(
        'phone',
        _text('phone'),
        keyboardType: TextInputType.phone,
        maxLength: 25,
      ),
      if (_category == 'private_patient') ...[
        const SizedBox(height: 12),
        _simpleField(
          'paymentReference',
          _text('paymentReference'),
          maxLength: 100,
        ),
      ],
      const SizedBox(height: 12),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _hasConsented,
        onChanged: (value) => setState(() => _hasConsented = value ?? false),
        title: Text(_text('consent')),
        controlAffinity: ListTileControlAffinity.leading,
      ),
      const SizedBox(height: 12),
      FilledButton(
        onPressed: _busy || !_hasConsented ? null : _submitNewPatient,
        child: _busy ? const CircularProgressIndicator() : Text(_text('send')),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final militaryFamily = _category == 'military_family';
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            shrinkWrap: true,
            children: [
              Text(_text('intro')),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () =>
                    launchUrl(Uri(scheme: 'tel', path: '0252115095')),
                icon: const Icon(Icons.call_outlined),
                label: const Text('0252115095'),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: InputDecoration(labelText: _text('category')),
                items: [
                  DropdownMenuItem(
                    value: 'private_patient',
                    child: Text(_text('private')),
                  ),
                  DropdownMenuItem(
                    value: 'military_member',
                    child: Text(_text('military')),
                  ),
                  DropdownMenuItem(
                    value: 'military_family',
                    child: Text(_text('militaryFamily')),
                  ),
                  DropdownMenuItem(
                    value: 'civil_service_staff',
                    child: Text(_text('civil')),
                  ),
                  DropdownMenuItem(
                    value: 'pension_board',
                    child: Text(_text('pensionBoard')),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    _category = value;
                    _patientMode = value == 'military_family'
                        ? 'existing'
                        : _patientMode;
                  });
                },
              ),
              const SizedBox(height: 12),
              if (!militaryFamily)
                DropdownButtonFormField<String>(
                  initialValue: _patientMode,
                  decoration: InputDecoration(labelText: _text('patientType')),
                  items: [
                    DropdownMenuItem(
                      value: 'existing',
                      child: Text(_text('existingPatient')),
                    ),
                    DropdownMenuItem(
                      value: 'new',
                      child: Text(_text('newPatient')),
                    ),
                  ],
                  onChanged: (value) =>
                      setState(() => _patientMode = value ?? 'existing'),
                ),
              const SizedBox(height: 16),
              if (_patientMode == 'existing' || militaryFamily)
                _existingCardForm()
              else
                _newPatientForm(),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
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

  static const _en = {
    'intro': 'Choose the patient category and enter the required details.',
    'category': 'Patient category',
    'private': 'Private patient',
    'military': 'Military member',
    'militaryFamily': 'Military family',
    'civil': 'Civil service employee',
    'pensionBoard': 'Pension & Board',
    'patientType': 'Patient status',
    'existingPatient': 'Existing patient - card number',
    'newPatient': 'New patient - registration',
    'cardNumber': 'Patient card number',
    'continue': 'Continue',
    'formLanguage': 'Form language',
    'amharicOnly': 'Amharic only',
    'englishOnly': 'English only',
    'bothLanguages': 'Amharic and English',
    'languageRule': 'Use one complete language, or complete both language fields. Do not mix Amharic and English within the form.',
    'fullName': 'Full name',
    'region': 'Region',
    'zone': 'Zone',
    'woreda': 'Woreda',
    'kebele': 'Kebele',
    'rank': 'Rank',
    'corps': 'Corps',
    'division': 'Division',
    'birthPlace': 'Birth place',
    'cardIssue': 'Card issue / registration number',
    'membershipNumber': 'Military membership number',
    'age': 'Age',
    'gender': 'Gender',
    'male': 'Male',
    'female': 'Female',
    'other': 'Other',
    'phone': 'Phone number',
    'paymentReference': 'Payment transaction reference',
    'consent': 'I authorize the hospital to verify this information.',
    'send': 'Send',
    'signOut': 'Sign out',
    'required': 'This field is required.',
    'invalidAge': 'Enter an age from 1 to 120.',
    'amharic': 'Amharic',
    'english': 'English',
    'cardCreated': 'Patient card number',
    'registrationApproved':
        'Registration approved. The OPD selection will open now.',
    'paymentSentToFinance':
        'Payment reference sent to Finance for verification. Card number:',
    'paymentReferenceUsed': 'This payment transaction reference has already been submitted and cannot be reused.',
    'cardNotFound': 'No patient profile was found for this card number.',
    'cardCategoryMismatch':
        'This card number does not belong to the selected category.',
    'invalidDetails':
        'Complete the form in one language or both languages; do not mix them.',
    'identityUnavailable':
        'Firebase authentication service is unavailable. Please try again.',
    'registrationFailed':
        'The patient registration could not be saved. Please try again.',
    'lookupFailed': 'The card lookup service is unavailable. Please try again.',
    'serverResponseError':
        'The server returned an invalid response. Please try again.',
    'serverError': 'Server error',
    'networkError':
        'Could not reach the server. Check your connection and try again.',
    'error': 'Could not complete the request. Please try again.',
  };

  static const _am = {
    'intro': 'የታካሚውን ምድብ ምረጥና አስፈላጊውን መረጃ ሙላ።',
    'category': 'የታካሚ ምድብ',
    'private': 'የግል ታካሚ',
    'military': 'ወታደር',
    'militaryFamily': 'የወታደር ቤተሰብ',
    'civil': 'የሲቪል ሰራተኛ',
    'pensionBoard': 'ጡረታ እና ቦርድ',
    'patientType': 'የታካሚ ሁኔታ',
    'existingPatient': 'ካርድ ያለው ታካሚ',
    'newPatient': 'አዲስ ታካሚ',
    'cardNumber': 'የታካሚ ካርድ ቁጥር',
    'continue': 'ቀጥል',
    'formLanguage': 'የፎርም ቋንቋ',
    'amharicOnly': 'በአማርኛ ብቻ',
    'englishOnly': 'በእንግሊዝኛ ብቻ',
    'bothLanguages': 'በአማርኛ እና በእንግሊዝኛ',
    'languageRule':
        'ፎርሙን በአንድ ቋንቋ ሙሉ ያሙሉ፣ ወይም በሁለቱም ቋንቋዎች ሙሉ ያሙሉ። አማርኛንና እንግሊዝኛን አያዋህዱ።',
    'fullName': 'ሙሉ ስም',
    'region': 'ክልል',
    'zone': 'ዞን',
    'woreda': 'ወረዳ',
    'kebele': 'ቀበሌ',
    'rank': 'ማዕረግ',
    'corps': 'ኮር',
    'division': 'ክ/ጦር',
    'birthPlace': 'የትውልድ ቦታ',
    'cardIssue': 'የካርድ ማውጫ / ምዝገባ ቁጥር',
    'membershipNumber': 'የወታደር መ/ቁጥር',
    'age': 'ዕድሜ',
    'gender': 'ፆታ',
    'male': 'ወንድ',
    'female': 'ሴት',
    'other': 'ሌላ',
    'phone': 'ስልክ ቁጥር',
    'paymentReference': 'የክፍያ ትራንዛክሽን ቁጥር',
    'consent': 'ይህን መረጃ ሆስፒታሉ እንዲያረጋግጥ እስማማለሁ።',
    'send': 'ላክ',
    'signOut': 'ውጣ',
    'required': 'ይህን መረጃ ያስገቡ።',
    'invalidAge': 'ከ1 እስከ 120 ያለውን ዕድሜ ያስገቡ።',
    'amharic': 'አማርኛ',
    'english': 'እንግሊዝኛ',
    'cardCreated': 'የታካሚ ካርድ ቁጥር',
    'registrationApproved': 'ምዝገባው ተፈቅዷል። የOPD ምርጫ አሁን ይከፈታል።',
    'paymentSentToFinance': 'የክፍያ ትራንዛክሽን ለFinance ማረጋገጫ ተልኳል። የካርድ ቁጥር:',
    'paymentReferenceUsed':
        'ይህ የክፍያ ትራንዛክሽን ቁጥር ከዚህ በፊት ገብቷል፤ እንደገና መጠቀም አይቻልም።',
    'cardNotFound': 'ለዚህ ካርድ ቁጥር የታካሚ መረጃ አልተገኘም።',
    'cardCategoryMismatch': 'ይህ ካርድ ከተመረጠው ምድብ ጋር አይዛመድም።',
    'invalidDetails': 'ፎርሙን በአንድ ቋንቋ ሙሉ ያሙሉ፣ ወይም በሁለቱም ቋንቋዎች ሙሉ ያሙሉ፤ አያዋህዱ።',
    'identityUnavailable': 'የFirebase ማረጋገጫ አገልግሎት አይገኝም። እባክዎ ይሞክሩ።',
    'registrationFailed': 'የታካሚ ምዝገባ አልተቀመጠም። እባክዎ ይሞክሩ።',
    'lookupFailed': 'የካርድ ማውጫ አገልግሎት አይገኝም። እባክዎ ይሞክሩ።',
    'serverResponseError': 'server ትክክለኛ ምላሽ አልሰጠም። እባክዎ ይሞክሩ።',
    'serverError': 'የserver ስህተት',
    'networkError': 'server አልተገኘም። የኢንተርኔት ግንኙነትዎን ያረጋግጡና ይሞክሩ።',
    'error': 'ጥያቄውን ማስገባት አልተቻለም። እባክዎ ይሞክሩ።',
  };
}
