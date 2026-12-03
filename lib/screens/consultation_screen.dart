import 'dart:convert';
import 'dart:typed_data';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ConsultationScreen extends StatefulWidget {
  final String apiBaseUrl;
  final http.Client? httpClient;

  const ConsultationScreen({
    super.key,
    required this.apiBaseUrl,
    this.httpClient,
  });

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  static const _hospitalPhone = '0252115095';
  static const _maxReceiptBytes = 5 * 1024 * 1024;
  static const _appCheckSiteKey = String.fromEnvironment(
    'FIREBASE_APP_CHECK_SITE_KEY',
  );
  static Future<void>? _appCheckActivation;
  static const _categories = <String, String>{
    'defense_member': 'የመከላከያ አባል / Defense Force Member',
    'military_family': 'የመከላከያ ቤተሰብ / Military Family',
    'civil_service_staff': 'ሲቪል ሰራተኛ / Civil Service Staff',
    'pension': 'ጡረተኛ / Pension',
    'private_wing': 'የግል ህክምና / Private Wing (Paid)',
  };

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _symptomsController = TextEditingController();
  final _verificationController = TextEditingController();
  final _familyCardController = TextEditingController();
  final _sponsorController = TextEditingController();
  final _relationshipController = TextEditingController();
  final _paymentReferenceController = TextEditingController();
  String _category = 'defense_member';
  String _preferredContact = 'phone';
  bool _useSponsorVerification = false;
  bool _consent = false;
  bool _loadingConfig = true;
  bool _submitting = false;
  bool _intakeEnabled = false;
  bool _privateWingEnabled = false;
  String _paymentInstructions = '';
  String? _configError;
  String? _submissionMessage;
  PlatformFile? _receipt;
  Uint8List? _receiptBytes;
  late final http.Client _httpClient = widget.httpClient ?? http.Client();

  String get _configUrl => '${widget.apiBaseUrl}/api/consultation-config';
  String get _submitUrl => '${widget.apiBaseUrl}/api/consultations';

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  @override
  void dispose() {
    if (widget.httpClient == null) _httpClient.close();
    _nameController.dispose();
    _phoneController.dispose();
    _symptomsController.dispose();
    _verificationController.dispose();
    _familyCardController.dispose();
    _sponsorController.dispose();
    _relationshipController.dispose();
    _paymentReferenceController.dispose();
    super.dispose();
  }

  Future<void> _loadConfig() async {
    try {
      final response = await _httpClient.get(Uri.parse(_configUrl));
      if (response.statusCode != 200) {
        throw const FormatException('Configuration is unavailable.');
      }
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is! Map<String, dynamic>) {
        throw const FormatException('Invalid configuration response.');
      }
      if (!mounted) return;
      setState(() {
        _intakeEnabled = data['intake_enabled'] == true;
        _privateWingEnabled = data['private_wing_enabled'] == true;
        _paymentInstructions = (data['payment_instructions'] ?? '').toString();
        _loadingConfig = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _configError =
            'የምክክር አገልግሎቱን ማግኘት አልተቻለም። / Consultation service is unavailable.';
        _loadingConfig = false;
      });
    }
  }

  Future<void> _callHospital() async {
    final launched = await launchUrl(Uri(scheme: 'tel', path: _hospitalPhone));
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Call 0252115095 for assistance.')),
      );
    }
  }

  Future<void> _activateAppCheck() async {
    if (!kIsWeb || _appCheckSiteKey.isEmpty) {
      throw StateError('Security verification is not configured for this app.');
    }
    _appCheckActivation ??= FirebaseAppCheck.instance.activate(
      providerWeb: ReCaptchaV3Provider(_appCheckSiteKey),
    );
    await _appCheckActivation;
  }

  Future<void> _pickReceipt() async {
    final selected = await FilePicker.pickFile(type: FileType.image);
    if (selected == null) return;
    final size = await selected.length();
    if (size == null || size > _maxReceiptBytes) {
      setState(() {
        _receipt = null;
        _receiptBytes = null;
        _submissionMessage =
            'Choose an image under 5 MB. / ከ5 ሜባ ያነሰ ምስል ይምረጡ።';
      });
      return;
    }
    final bytes = await selected.readAsBytes();
    setState(() {
      _receipt = selected;
      _receiptBytes = bytes;
      _submissionMessage = null;
    });
  }

  String? _requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required / ይህን መረጃ ያስገቡ።';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null ||
        !RegExp(r'^(?:\+251[79]\d{8}|0[79]\d{8})$').hasMatch(value.trim())) {
      return 'Enter a valid Ethiopian mobile number.';
    }
    return null;
  }

  String? _validateSymptoms(String? value) {
    final length = value?.trim().length ?? 0;
    if (length < 10 || length > 2000) {
      return 'Describe symptoms in 10 to 2,000 characters.';
    }
    return null;
  }

  Map<String, dynamic> _requestPayload() {
    final payload = <String, dynamic>{
      'name': _nameController.text.trim(),
      'phone': _phoneController.text.trim(),
      'symptoms': _symptomsController.text.trim(),
      'preferred_contact': _preferredContact,
      'patient_category': _category,
      'consent': _consent,
    };
    if (_category == 'military_family') {
      if (_useSponsorVerification) {
        payload['sponsor_id'] = _sponsorController.text.trim();
        payload['relationship_note'] = _relationshipController.text.trim();
      } else {
        payload['family_card_number'] = _familyCardController.text.trim();
      }
    } else if (_category == 'private_wing') {
      payload['payment_reference'] = _paymentReferenceController.text.trim();
    } else {
      payload['verification_id'] = _verificationController.text.trim();
    }
    return payload;
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_intakeEnabled || _submitting || !_formKey.currentState!.validate()) {
      return;
    }
    if (!_consent) {
      setState(() {
        _submissionMessage = 'Please provide consent before submitting. / ከመላክዎ በፊት ፈቃድዎን ያረጋግጡ።';
      });
      return;
    }
    if (_category == 'private_wing' && !_privateWingEnabled) {
      setState(() {
        _submissionMessage =
            'Private Wing payment is not configured. Please call the hospital.';
      });
      return;
    }

    setState(() {
      _submitting = true;
      _submissionMessage = null;
    });
    try {
      await _activateAppCheck();
      final appCheckToken = await FirebaseAppCheck.instance.getToken(true);
      if (appCheckToken == null || appCheckToken.isEmpty) {
        throw StateError('Security verification is not ready. Please reload.');
      }
      final request = http.MultipartRequest('POST', Uri.parse(_submitUrl))
        ..fields['payload'] = jsonEncode(_requestPayload())
        ..headers['X-Firebase-AppCheck'] = appCheckToken;
      if (_receipt != null && _receiptBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'receipt',
            _receiptBytes!,
            filename: _receipt!.name,
          ),
        );
      }
      final streamed = await _httpClient.send(request);
      final response = await http.Response.fromStream(streamed);
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (response.statusCode != 201) {
        final message = data is Map
            ? (data['error'] ?? 'Submission failed.').toString()
            : 'Submission failed.';
        throw StateError(message);
      }
      if (!mounted) return;
      final requestId = (data['request_id'] ?? '').toString();
      setState(() {
        _submissionMessage =
            'ጥያቄዎ ተልኳል። የማጣቀሻ ቁጥር: $requestId\n'
            'Your request was received and is pending staff verification.';
        _receipt = null;
        _receiptBytes = null;
        _consent = false;
        _formKey.currentState?.reset();
        _nameController.clear();
        _phoneController.clear();
        _symptomsController.clear();
        _verificationController.clear();
        _familyCardController.clear();
        _sponsorController.clear();
        _relationshipController.clear();
        _paymentReferenceController.clear();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _submissionMessage = error is StateError
            ? error.message.toString()
            : 'የጥያቄው ማስገባት አልተሳካም። እባክዎ እንደገና ይሞክሩ። '
                  '/ Could not submit. Please try again.';
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          alignLabelWithHint: maxLines > 1,
        ),
      ),
    );
  }

  Widget _verificationFields() {
    if (_category == 'private_wing') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _paymentInstructions.isEmpty
                ? 'Payment information is not available. Please call the hospital.'
                : _paymentInstructions,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          _textField(
            _paymentReferenceController,
            'Transaction ID / Reference Number',
          ),
          OutlinedButton.icon(
            onPressed: _pickReceipt,
            icon: const Icon(Icons.upload_file),
            label: Text(
              _receipt == null
                  ? 'Attach payment receipt (optional if reference entered)'
                  : _receipt!.name,
            ),
          ),
        ],
      );
    }
    if (_category == 'military_family') {
      return Column(
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Use sponsor ID + relationship instead of family card',
            ),
            value: _useSponsorVerification,
            onChanged: (value) =>
                setState(() => _useSponsorVerification = value),
          ),
          if (_useSponsorVerification) ...[
            _textField(
              _sponsorController,
              'Sponsor military ID / የደጋፊ መታወቂያ',
              validator: (value) => _requiredText(value, 'Sponsor ID'),
            ),
            _textField(
              _relationshipController,
              'Relationship to sponsor / ዝምድና',
              validator: (value) => _requiredText(value, 'Relationship'),
            ),
          ] else
            _textField(
              _familyCardController,
              'Family/dependent card number / የቤተሰብ ካርድ ቁጥር',
              validator: (value) => _requiredText(value, 'Family card number'),
            ),
        ],
      );
    }
    return _textField(
      _verificationController,
      'ID / Card Number (required)',
      validator: (value) => _requiredText(value, 'ID/card number'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF9FAFB),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ከሐኪም ጋር ያማክሩ / Consult a Doctor',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'ምልክቶችዎን በመላክ የምክክር ጥያቄ ያቅርቡ፣ ወይም ሆስፒታሉን በቀጥታ ይደውሉ።\n'
                        'Send your symptoms for follow-up, or call the hospital directly.',
                      ),
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        onPressed: _callHospital,
                        icon: const Icon(Icons.call),
                        label: const Text('Call 0252115095'),
                      ),
                    ],
                  ),
                ),
              ),
              if (_loadingConfig)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_configError != null || !_intakeEnabled)
                Card(
                  color: const Color(0xFFFFF7ED),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      _configError ??
                          'የጥያቄ ማስገባት ለጊዜው አልተከፈተም። በስልክ ያግኙን።\n'
                              'Online requests are not enabled yet. Please call the hospital.',
                    ),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _textField(
                            _nameController,
                            'ሙሉ ስም / Full name',
                            validator: (value) => _requiredText(value, 'Name'),
                          ),
                          _textField(
                            _phoneController,
                            'ስልክ ቁጥር / Phone number',
                            keyboardType: TextInputType.phone,
                            validator: _validatePhone,
                          ),
                          _textField(
                            _symptomsController,
                            'ምልክቶች እና መቼ እንደጀመሩ / Symptoms and when they began',
                            maxLines: 4,
                            validator: _validateSymptoms,
                          ),
                          DropdownButtonFormField<String>(
                            initialValue: _category,
                            decoration: const InputDecoration(
                              labelText: 'የታካሚ ምድብ / Patient category',
                              border: OutlineInputBorder(),
                            ),
                            items: _categories.entries
                                .where(
                                  (entry) =>
                                      entry.key != 'private_wing' ||
                                      _privateWingEnabled,
                                )
                                .map(
                                  (entry) => DropdownMenuItem(
                                    value: entry.key,
                                    child: Text(entry.value),
                                  ),
                                )
                                .toList(),
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _category = value);
                              }
                            },
                          ),
                          const SizedBox(height: 14),
                          _verificationFields(),
                          DropdownButtonFormField<String>(
                            initialValue: _preferredContact,
                            decoration: const InputDecoration(
                              labelText:
                                  'የሚመርጡት የመገናኛ መንገድ / Preferred contact',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'phone',
                                child: Text('Phone call'),
                              ),
                              DropdownMenuItem(
                                value: 'sms',
                                child: Text('SMS'),
                              ),
                              DropdownMenuItem(
                                value: 'whatsapp',
                                child: Text('WhatsApp'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _preferredContact = value);
                              }
                            },
                          ),
                          const SizedBox(height: 8),
                          if (!_privateWingEnabled)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 8),
                              child: Text(
                                'Private Wing payment is not available until hospital payment details are configured.',
                                style: TextStyle(color: Colors.black54),
                              ),
                            ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: _consent,
                            controlAffinity: ListTileControlAffinity.leading,
                            onChanged: (value) =>
                                setState(() => _consent = value == true),
                            title: const Text(
                              'ይህን መረጃ ለሕክምና ክትትል እንዲጠቀሙበት እፈቅዳለሁ። '
                              'ጥያቄው በ90 ቀናት ውስጥ ይሰረዛል።\n'
                              'I consent to use of these details for care follow-up. '
                              'The request is scheduled for deletion after 90 days.',
                            ),
                          ),
                          if (_submissionMessage != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: SelectableText(_submissionMessage!),
                            ),
                          FilledButton.icon(
                            onPressed: _submitting ? null : _submit,
                            icon: _submitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.send),
                            label: const Text('ጥያቄ ላክ / Submit request'),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Eligible IDs and payment are checked manually by authorized hospital staff. '
                            'This form does not provide an immediate diagnosis.',
                            style: TextStyle(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
