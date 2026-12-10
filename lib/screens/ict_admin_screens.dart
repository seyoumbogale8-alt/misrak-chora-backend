import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../services/doctor_consultations_api.dart';

String _adminText(String languageCode, String key) {
  const english = {
    'departments': 'Departments and locations',
    'createDepartment': 'Add department',
    'departmentId': 'Department ID (lowercase, e.g. emergency)',
    'nameEn': 'Department name (English)',
    'nameAm': 'Department name (Amharic)',
    'descriptionEn': 'Description (English)',
    'descriptionAm': 'Description (Amharic)',
    'locationEn': 'Location (English)',
    'locationAm': 'Location (Amharic)',
    'save': 'Save',
    'refresh': 'Refresh',
    'active': 'Active',
    'missingLocation': 'Location needs both English and Amharic values.',
    'requests': 'Pending eligibility requests',
    'noRequests': 'There are no pending requests.',
    'approve': 'Approve',
    'reject': 'Reject',
    'category': 'Category',
    'reference': 'Submitted reference',
    'staff': 'Hospital staff access',
    'staffEmail': 'Staff member email',
    'grantStaff': 'Grant staff access',
    'revokeStaff': 'Revoke staff access',
    'staffNote': 'The staff member must already have signed in once. Ask them to sign out and back in after a claim change.',
    'complete': 'Request completed.',
    'error': 'Could not complete the request.',
    'confirmReview': 'Confirm request review',
    'confirmApprove': 'Approve this eligibility request?',
    'confirmReject': 'Reject this eligibility request?',
    'cancel': 'Cancel',
    'staffReview': 'Hospital staff request review',
    'patientLookup': 'Card Room · Patient lookup and eligibility requests',
    'lookupHint': 'Search by patient name, email, or phone',
    'allRequests': 'All statuses',
    'pending': 'Pending',
    'requestStatus': 'Request status',
    'staffSignIn': 'Sign in with Google',
    'staffDenied': 'This account does not have hospital staff access.',
  };
  const amharic = {
    'departments': 'የሕክምና ክፍሎችና ቦታዎች',
    'createDepartment': 'ክፍል ጨምር',
    'departmentId': 'የክፍል መለያ (ለምሳሌ emergency)',
    'nameEn': 'የክፍሉ ስም (English)',
    'nameAm': 'የክፍሉ ስም (አማርኛ)',
    'descriptionEn': 'መግለጫ (English)',
    'descriptionAm': 'መግለጫ (አማርኛ)',
    'locationEn': 'ቦታ (English)',
    'locationAm': 'ቦታ (አማርኛ)',
    'save': 'አስቀምጥ',
    'refresh': 'አድስ',
    'active': 'ንቁ',
    'missingLocation': 'ቦታው በEnglish እና በአማርኛ መሞላት አለበት።',
    'requests': 'የታካሚ ጥያቄዎች',
    'noRequests': 'በመጠባበቅ ላይ ያሉ ጥያቄዎች የሉም።',
    'approve': 'አጽድቅ',
    'reject': 'ውድቅ አድርግ',
    'category': 'ምድብ',
    'reference': 'የቀረበ ማስረጃ',
    'staff': 'የሆስፒታል ሰራተኛ ፈቃድ',
    'staffEmail': 'የሰራተኛ ኢሜይል',
    'grantStaff': 'የሰራተኛ ፈቃድ ስጥ',
    'revokeStaff': 'የሰራተኛ ፈቃድ አንሳ',
    'staffNote':
        'ሰራተኛው በመጀመሪያ በGoogle መግባት አለበት። ፈቃዱ ከተቀየረ በኋላ ወጥቶ እንደገና እንዲገባ አሳውቅ።',
    'complete': 'ጥያቄው ተጠናቋል።',
    'error': 'ጥያቄውን ማጠናቀቅ አልተቻለም።',
    'confirmReview': 'የጥያቄውን ምርመራ አረጋግጥ',
    'confirmApprove': 'ይህን የብቁነት ጥያቄ ማጽደቅ ትፈልጋለህ?',
    'confirmReject': 'ይህን የብቁነት ጥያቄ ውድቅ ማድረግ ትፈልጋለህ?',
    'cancel': 'ተወው',
    'staffReview': 'የሆስፒታል ሰራተኛ ጥያቄ ምርመራ',
    'patientLookup': 'ካርድ ክፍል · ታካሚ ፍለጋና ጥያቄዎች',
    'lookupHint': 'በታካሚ ስም፣ ኢሜይል ወይም ስልክ ይፈልጉ',
    'allRequests': 'ሁሉም ሁኔታዎች',
    'pending': 'በመጠባበቅ ላይ',
    'requestStatus': 'የጥያቄ ሁኔታ',
    'staffSignIn': 'በGoogle ግባ',
    'staffDenied': 'ይህ መለያ የሆስፒታል ሰራተኛ ፈቃድ የለውም።',
  };
  return (languageCode == 'am' ? amharic : english)[key] ?? key;
}

Future<String> _adminIdToken() async {
  final token = await FirebaseAuth.instance.currentUser?.getIdToken();
  if (token == null) throw StateError('Sign in before using ICT tools');
  return token;
}

String _adminFailure(String fallback, Object error) =>
    error is ConsultationApiException ? '$fallback (${error.code})' : fallback;

class IctDepartmentAdminScreen extends StatefulWidget {
  const IctDepartmentAdminScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<IctDepartmentAdminScreen> createState() =>
      _IctDepartmentAdminScreenState();
}

class _IctDepartmentAdminScreenState extends State<IctDepartmentAdminScreen> {
  final _api = DoctorConsultationsApi();
  final _formKey = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _nameEn = TextEditingController();
  final _nameAm = TextEditingController();
  final _descriptionEn = TextEditingController();
  final _descriptionAm = TextEditingController();
  final _locationEn = TextEditingController();
  final _locationAm = TextEditingController();
  List<Map<String, dynamic>> _departments = [];
  bool _loading = false;
  String? _error;

  String _text(String key) => _adminText(widget.languageCode, key);

  @override
  void initState() {
    super.initState();
    _loadDepartments();
  }

  @override
  void dispose() {
    _api.close();
    _id.dispose();
    _nameEn.dispose();
    _nameAm.dispose();
    _descriptionEn.dispose();
    _descriptionAm.dispose();
    _locationEn.dispose();
    _locationAm.dispose();
    super.dispose();
  }

  Future<void> _loadDepartments() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _departments = await _api.getDepartments(idToken: await _adminIdToken());
    } on Exception catch (error) {
      _error = _adminFailure(_text('error'), error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createDepartment() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _api.createDepartment(
        idToken: await _adminIdToken(),
        id: _id.text.trim().toLowerCase(),
        nameEn: _nameEn.text.trim(),
        nameAm: _nameAm.text.trim(),
        descriptionEn: _descriptionEn.text.trim(),
        descriptionAm: _descriptionAm.text.trim(),
        locationEn: _locationEn.text.trim(),
        locationAm: _locationAm.text.trim(),
      );
      _id.clear();
      _nameEn.clear();
      _nameAm.clear();
      _descriptionEn.clear();
      _descriptionAm.clear();
      _locationEn.clear();
      _locationAm.clear();
      await _loadDepartments();
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _error = _adminFailure(_text('error'), error));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _editDepartment(Map<String, dynamic> department) async {
    final id = department['id'].toString();
    final nameEn = TextEditingController(text: department['name_en'] ?? '');
    final nameAm = TextEditingController(text: department['name_am'] ?? '');
    final descriptionEn = TextEditingController(
      text: department['description_en'] ?? '',
    );
    final descriptionAm = TextEditingController(
      text: department['description_am'] ?? '',
    );
    final locationEn = TextEditingController(
      text: department['location_en'] ?? '',
    );
    final locationAm = TextEditingController(
      text: department['location_am'] ?? '',
    );

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        var active = department['active'] != false;
        var saving = false;
        String? dialogError;
        return StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: Text(id),
            content: SizedBox(
              width: 520,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _input(nameEn, _text('nameEn')),
                    _input(nameAm, _text('nameAm')),
                    _input(descriptionEn, _text('descriptionEn')),
                    _input(descriptionAm, _text('descriptionAm')),
                    _input(locationEn, _text('locationEn')),
                    _input(locationAm, _text('locationAm')),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(_text('active')),
                      value: active,
                      onChanged: (value) =>
                          setDialogState(() => active = value),
                    ),
                    if (dialogError != null)
                      Text(
                        dialogError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving
                    ? null
                    : () => Navigator.pop(dialogContext, false),
                child: Text(_text('cancel')),
              ),
              FilledButton(
                onPressed: saving
                    ? null
                    : () async {
                        setDialogState(() {
                          saving = true;
                          dialogError = null;
                        });
                        try {
                          await _api.updateDepartment(
                            idToken: await _adminIdToken(),
                            id: id,
                            nameEn: nameEn.text.trim(),
                            nameAm: nameAm.text.trim(),
                            descriptionEn: descriptionEn.text.trim(),
                            descriptionAm: descriptionAm.text.trim(),
                            locationEn: locationEn.text.trim(),
                            locationAm: locationAm.text.trim(),
                            active: active,
                          );
                          if (dialogContext.mounted) {
                            Navigator.pop(dialogContext, true);
                          }
                        } on Exception catch (error) {
                          setDialogState(
                            () => dialogError = _adminFailure(
                              _text('error'),
                              error,
                            ),
                          );
                        } finally {
                          if (dialogContext.mounted) {
                            setDialogState(() => saving = false);
                          }
                        }
                      },
                child: Text(_text('save')),
              ),
            ],
          ),
        );
      },
    );
    nameEn.dispose();
    nameAm.dispose();
    descriptionEn.dispose();
    descriptionAm.dispose();
    locationEn.dispose();
    locationAm.dispose();
    if (saved == true) await _loadDepartments();
  }

  Widget _input(TextEditingController controller, String label) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label),
      minLines:
          label == _text('descriptionEn') || label == _text('descriptionAm')
          ? 2
          : 1,
      maxLines:
          label == _text('descriptionEn') || label == _text('descriptionAm')
          ? 3
          : 1,
    ),
  );

  Widget _requiredInput(TextEditingController controller, String label) =>
      TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label),
        validator: (value) =>
            value == null || value.trim().isEmpty ? _text('error') : null,
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_text('departments')),
      actions: [
        IconButton(
          onPressed: _loading ? null : _loadDepartments,
          tooltip: _text('refresh'),
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    _text('createDepartment'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  _requiredInput(_id, _text('departmentId')),
                  _requiredInput(_nameEn, _text('nameEn')),
                  _requiredInput(_nameAm, _text('nameAm')),
                  _input(_descriptionEn, _text('descriptionEn')),
                  _input(_descriptionAm, _text('descriptionAm')),
                  _requiredInput(_locationEn, _text('locationEn')),
                  _requiredInput(_locationAm, _text('locationAm')),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _loading ? null : _createDepartment,
                    child: _loading
                        ? const CircularProgressIndicator()
                        : Text(_text('createDepartment')),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (_loading && _departments.isEmpty)
          const Center(child: CircularProgressIndicator()),
        for (final department in _departments)
          Card(
            child: ListTile(
              title: Text(
                '${department['name_en'] ?? department['id']}'
                '${department['active'] == false ? ' · inactive' : ''}',
              ),
              subtitle: Text(
                '${department['name_am'] ?? ''}\n'
                'EN: ${department['location_en'] ?? 'MISSING'}\n'
                'AM: ${department['location_am'] ?? 'MISSING'}'
                '${(department['location_en'] is! String || department['location_en'].toString().trim().isEmpty || department['location_am'] is! String || department['location_am'].toString().trim().isEmpty) ? '\n${_text('missingLocation')}' : ''}',
              ),
              isThreeLine: true,
              trailing: IconButton(
                tooltip: _text('save'),
                onPressed: _loading ? null : () => _editDepartment(department),
                icon: const Icon(Icons.edit_outlined),
              ),
            ),
          ),
      ],
    ),
  );
}

class IctRequestReviewScreen extends StatefulWidget {
  const IctRequestReviewScreen({
    super.key,
    required this.languageCode,
    this.staffReview = false,
  });

  final String languageCode;
  final bool staffReview;

  @override
  State<IctRequestReviewScreen> createState() => _IctRequestReviewScreenState();
}

class _IctRequestReviewScreenState extends State<IctRequestReviewScreen> {
  final _api = DoctorConsultationsApi();
  final _search = TextEditingController();
  List<Map<String, dynamic>> _requests = [];
  String _statusFilter = 'pending';
  bool _loading = false;
  String? _error;

  String _text(String key) => _adminText(widget.languageCode, key);

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  @override
  void dispose() {
    _api.close();
    _search.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _requests = await _api.getConsultationRequests(
        idToken: await _adminIdToken(),
        status: widget.staffReview ? _statusFilter : 'pending',
        staffReview: widget.staffReview,
      );
    } on Exception catch (error) {
      _error = _adminFailure(_text('error'), error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _review(Map<String, dynamic> request, String status) async {
    final approved = status == 'approved';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_text('confirmReview')),
        content: Text(_text(approved ? 'confirmApprove' : 'confirmReject')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(_text('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(_text(approved ? 'approve' : 'reject')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _api.reviewConsultationRequest(
        idToken: await _adminIdToken(),
        requestId: request['requestId'].toString(),
        status: status,
        staffReview: widget.staffReview,
      );
      await _loadRequests();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_text('complete'))));
      }
    } on Exception catch (error) {
      if (mounted) {
        setState(() => _error = _adminFailure(_text('error'), error));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final search = _search.text.trim().toLowerCase();
    final requests = _requests.where((request) {
      if (search.isEmpty) return true;
      return [
        request['userName'],
        request['userEmail'],
        request['contactPhone'],
      ].any((value) => (value ?? '').toString().toLowerCase().contains(search));
    }).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.staffReview ? _text('patientLookup') : _text('requests'),
        ),
        actions: [
          IconButton(
            onPressed: _loading ? null : _loadRequests,
            tooltip: _text('refresh'),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading && _requests.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (widget.staffReview) ...[
                  TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      labelText: _text('lookupHint'),
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _statusFilter,
                    decoration: InputDecoration(
                      labelText: _text('requestStatus'),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'pending',
                        child: Text(_text('pending')),
                      ),
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(_text('allRequests')),
                      ),
                    ],
                    onChanged: _loading
                        ? null
                        : (value) async {
                            if (value == null) return;
                            setState(() => _statusFilter = value);
                            await _loadRequests();
                          },
                  ),
                  const SizedBox(height: 8),
                ],
                if (_error != null)
                  Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                if (requests.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        _error ?? _text('noRequests'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                for (final request in requests)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${request['userName'] ?? ''} · ${request['userEmail'] ?? ''}',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            '${_text('category')}: ${request['category'] ?? ''}',
                          ),
                          Text('Phone: ${request['contactPhone'] ?? ''}'),
                          Text(
                            '${_text('reference')}: '
                            '${request['paymentReference'] ?? request['eligibilityCard'] ?? ''}',
                          ),
                          if (request['category'] == 'private_patient')
                            Text(
                              'Payment verification: '
                              '${request['paymentStatus'] ?? 'pending'}',
                            ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            children: [
                              if (request['status'] == 'pending') ...[
                                FilledButton(
                                  onPressed:
                                      _loading ||
                                          (request['category'] ==
                                                  'private_patient' &&
                                              request['paymentStatus'] !=
                                                  'verified')
                                      ? null
                                      : () => _review(request, 'approved'),
                                  child: Text(_text('approve')),
                                ),
                                OutlinedButton(
                                  onPressed: _loading
                                      ? null
                                      : () => _review(request, 'rejected'),
                                  child: Text(_text('reject')),
                                ),
                              ] else
                                Text('Status: ${request['status'] ?? ''}'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class IctStaffClaimsScreen extends StatefulWidget {
  const IctStaffClaimsScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<IctStaffClaimsScreen> createState() => _IctStaffClaimsScreenState();
}

class _IctStaffClaimsScreenState extends State<IctStaffClaimsScreen> {
  final _api = DoctorConsultationsApi();
  final _email = TextEditingController();
  bool _loading = false;
  String? _message;
  bool _messageIsError = false;

  String _text(String key) => _adminText(widget.languageCode, key);

  @override
  void dispose() {
    _api.close();
    _email.dispose();
    super.dispose();
  }

  Future<void> _setClaim(bool enabled) async {
    final email = _email.text.trim();
    if (email.isEmpty) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    try {
      await _api.setStaffClaim(
        idToken: await _adminIdToken(),
        email: email,
        enabled: enabled,
      );
      _message = _text('complete');
      _messageIsError = false;
    } on ConsultationApiException catch (error) {
      _message = error.code == 'staff_account_not_found'
          ? _text('staffNote')
          : _text('error');
      _messageIsError = true;
    } on Exception {
      _message = _text('error');
      _messageIsError = true;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_text('staff'))),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: _text('staffEmail')),
            ),
            const SizedBox(height: 12),
            Text(_text('staffNote')),
            if (_message != null) ...[
              const SizedBox(height: 12),
              Text(
                _message!,
                style: TextStyle(
                  color: _messageIsError
                      ? Theme.of(context).colorScheme.error
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loading ? null : () => _setClaim(true),
              child: _loading
                  ? const CircularProgressIndicator()
                  : Text(_text('grantStaff')),
            ),
            OutlinedButton(
              onPressed: _loading ? null : () => _setClaim(false),
              child: Text(_text('revokeStaff')),
            ),
          ],
        ),
      ),
    ),
  );
}

class HospitalStaffReviewScreen extends StatefulWidget {
  const HospitalStaffReviewScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<HospitalStaffReviewScreen> createState() =>
      _HospitalStaffReviewScreenState();
}

class _HospitalStaffReviewScreenState extends State<HospitalStaffReviewScreen> {
  bool _checking = false;
  bool _authorized = false;
  String? _error;

  String _text(String key) => _adminText(widget.languageCode, key);

  @override
  void initState() {
    super.initState();
    _checkStaffClaim();
  }

  Future<void> _signIn() async {
    setState(() {
      _checking = true;
      _error = null;
    });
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
      await _checkStaffClaim();
    } on FirebaseAuthException {
      if (mounted) setState(() => _error = _text('error'));
    } on Exception {
      if (mounted) setState(() => _error = _text('error'));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _checkStaffClaim() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      if (mounted) setState(() => _authorized = false);
      return;
    }
    setState(() {
      _checking = true;
      _error = null;
    });
    try {
      final token = await user.getIdTokenResult(true);
      if (mounted) {
        setState(() => _authorized = token.claims?['staff'] == true);
      }
    } on FirebaseAuthException {
      if (mounted) setState(() => _error = _text('error'));
    } on Exception {
      if (mounted) setState(() => _error = _text('error'));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    await GoogleSignIn().signOut();
    if (mounted) setState(() => _authorized = false);
  }

  Future<void> _review(
    QueryDocumentSnapshot<Map<String, dynamic>> request,
    String status,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || !_authorized) return;
    try {
      await request.reference.update({
        'status': status,
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewerUid': user.uid,
      });
    } on FirebaseException {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(_text('error'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(_text('staffReview')),
      actions: [
        if (FirebaseAuth.instance.currentUser != null)
          IconButton(
            onPressed: _signOut,
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
          ),
      ],
    ),
    body: _checking
        ? const Center(child: CircularProgressIndicator())
        : FirebaseAuth.instance.currentUser == null
        ? Center(
            child: FilledButton.icon(
              onPressed: _signIn,
              icon: const Icon(Icons.login),
              label: Text(_text('staffSignIn')),
            ),
          )
        : !_authorized
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                _error ?? _text('staffDenied'),
                textAlign: TextAlign.center,
              ),
            ),
          )
        : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('consultation_requests')
                .where('status', isEqualTo: 'pending')
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(child: Text(_text('error')));
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final requests = snapshot.data!.docs;
              if (requests.isEmpty) {
                return Center(child: Text(_text('noRequests')));
              }
              return ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  for (final request in requests)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${request.data()['userName'] ?? ''} · '
                              '${request.data()['userEmail'] ?? ''}',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${_text('category')}: '
                              '${request.data()['category'] ?? ''}',
                            ),
                            Text(
                              'Phone: ${request.data()['contactPhone'] ?? ''}',
                            ),
                            Text(
                              '${_text('reference')}: '
                              '${request.data()['paymentReference'] ?? request.data()['eligibilityCard'] ?? ''}',
                            ),
                            if (request.data()['category'] == 'private_patient')
                              Text(
                                'Payment verification: '
                                '${request.data()['paymentStatus'] ?? 'pending'}',
                              ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: [
                                FilledButton(
                                  onPressed:
                                      request.data()['category'] ==
                                              'private_patient' &&
                                          request.data()['paymentStatus'] !=
                                              'verified'
                                      ? null
                                      : () => _review(request, 'approved'),
                                  child: Text(_text('approve')),
                                ),
                                OutlinedButton(
                                  onPressed: () => _review(request, 'rejected'),
                                  child: Text(_text('reject')),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
  );
}
