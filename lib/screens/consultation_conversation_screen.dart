import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/doctor_consultations_api.dart';

class ConsultationConversationScreen extends StatefulWidget {
  const ConsultationConversationScreen({
    super.key,
    required this.consultationId,
    required this.languageCode,
    required this.isDoctor,
    required this.initialStatus,
    required this.consultationType,
  });

  final String consultationId;
  final String languageCode;
  final bool isDoctor;
  final String initialStatus;
  final String consultationType;

  @override
  State<ConsultationConversationScreen> createState() =>
      _ConsultationConversationScreenState();
}

class _ConsultationConversationScreenState
    extends State<ConsultationConversationScreen> {
  static const Map<String, Map<String, String>> _copy = {
    'am': {
      'title': 'የምክክር ውይይት',
      'message': 'መልዕክት ይጻፉ',
      'send': 'ላክ',
      'empty': 'ገና መልዕክት የለም።',
      'start': 'ምክክሩን ጀምር',
      'complete': 'ምክክሩን ጨርስ',
      'schedule': 'ቀጠሮ አስቀምጥ',
      'scheduledFor': 'የቀጠሮ ጊዜ',
      'status': 'ሁኔታ',
      'open': 'ክፍት',
      'in_progress': 'በሂደት ላይ',
      'appointment_requested': 'ቀጠሮ ተጠይቋል',
      'scheduled': 'ቀጠሮ ተይዟል',
      'completed': 'ተጠናቋል',
      'error': 'ለጊዜው ማስኬድ አልተቻለም።',
    },
    'en': {
      'title': 'Consultation conversation',
      'message': 'Write a message',
      'send': 'Send',
      'empty': 'No messages yet.',
      'start': 'Start consultation',
      'complete': 'Complete consultation',
      'schedule': 'Schedule appointment',
      'scheduledFor': 'Appointment time',
      'status': 'Status',
      'open': 'Open',
      'in_progress': 'In progress',
      'appointment_requested': 'Appointment requested',
      'scheduled': 'Scheduled',
      'completed': 'Completed',
      'error': 'Could not complete the action. Please try again.',
    },
    'ti': {
      'title': 'ዝርርብ ምኽክር',
      'message': 'መልእኽቲ ጸሓፍ',
      'send': 'ስደድ',
      'empty': 'ገና መልእኽቲ የለን።',
      'start': 'ምኽክር ጀምር',
      'complete': 'ምኽክር ዛዝም',
      'schedule': 'ቆጸራ ሓዝ',
      'scheduledFor': 'ግዜ ቆጸራ',
      'status': 'ኩነታት',
      'open': 'ክፉት',
      'in_progress': 'ኣብ ምክያድ',
      'appointment_requested': 'ቆጸራ ተሓቲቱ',
      'scheduled': 'ቆጸራ ተሓዚኡ',
      'completed': 'ተዛዚሙ',
      'error': 'እዚ ስራሕ ሕጂ ኣይተኻእለን።',
    },
    'om': {
      'title': 'Mariin ogeessa fayyaa',
      'message': 'Ergaa barreessi',
      'send': 'Ergi',
      'empty': 'Ergaan ammaaf hin jiru.',
      'start': 'Mariicha jalqabi',
      'complete': 'Mariicha xumuri',
      'schedule': 'Beellama qindeessi',
      'scheduledFor': 'Yeroo beellamaa',
      'status': 'Haala',
      'open': 'Banaa',
      'in_progress': 'Adeemsa irra',
      'appointment_requested': 'Beellamni gaafatame',
      'scheduled': 'Beellamni qindaa’e',
      'completed': 'Xumurame',
      'error': 'Hojii kana raawwachuun hin danda’amne.',
    },
    'aa': {
      'title': 'Daktarih qokol kassa',
      'message': 'Qafar gex',
      'send': 'Yemeete',
      'empty': 'Qafar hinnay.',
      'start': 'Qokol qimbis',
      'complete': 'Qokol gaba',
      'schedule': 'Waqti xayyoow',
      'scheduledFor': 'Waqti',
      'status': 'Yan',
      'open': 'Fakimta',
      'in_progress': 'Taamoomi fanah',
      'appointment_requested': 'Waqti gurrusiyya',
      'scheduled': 'Waqti xayyoowte',
      'completed': 'Gaba',
      'error': 'Taamoomi hinna.',
    },
    'so': {
      'title': 'Wadahadalka la-tashiga',
      'message': 'Qor fariin',
      'send': 'Dir',
      'empty': 'Weli farriimo ma jiraan.',
      'start': 'Bilow la-tashiga',
      'complete': 'Dhammee la-tashiga',
      'schedule': 'Jadwal ballan',
      'scheduledFor': 'Waqtiga ballanta',
      'status': 'Xaalad',
      'open': 'Furan',
      'in_progress': 'Socda',
      'appointment_requested': 'Ballan la codsaday',
      'scheduled': 'La jadwaleeyay',
      'completed': 'Dhammaaday',
      'error': 'Tallaabada lama dhammaystiri karin.',
    },
  };

  final _messageController = TextEditingController();
  final _api = DoctorConsultationsApi();
  final Map<String, TextEditingController> _orderFields = {
    'medicine': TextEditingController(),
    'dose': TextEditingController(),
    'frequency': TextEditingController(),
    'quantity': TextEditingController(text: '1'),
    'instructions': TextEditingController(),
    'testName': TextEditingController(),
    'specimen': TextEditingController(),
    'bodySite': TextEditingController(),
  };
  String _status = '';
  String _orderUnit = 'pharmacy';
  String _orderPriority = 'routine';
  String _radiologyModality = 'x_ray';
  String? _assignedUid;
  List<Map<String, dynamic>> _assignees = [];
  Future<List<Map<String, dynamic>>>? _ordersFuture;
  bool _sending = false;
  bool _updatingStatus = false;
  bool _loadingOrderData = false;
  bool _creatingOrder = false;

  String _text(String key) =>
      (_copy[widget.languageCode] ?? _copy['en']!)[key] ?? key;

  @override
  void initState() {
    super.initState();
    _status = widget.initialStatus;
  }

  @override
  void dispose() {
    _messageController.dispose();
    for (final controller in _orderFields.values) {
      controller.dispose();
    }
    _api.close();
    super.dispose();
  }

  Future<void> _sendMessage() async {
    final user = FirebaseAuth.instance.currentUser;
    final text = _messageController.text.trim();
    if (_sending || user == null || text.isEmpty || text.length > 2000) return;

    setState(() => _sending = true);
    try {
      await FirebaseFirestore.instance
          .collection('consultations')
          .doc(widget.consultationId)
          .collection('messages')
          .add({
            'senderUid': user.uid,
            'senderRole': widget.isDoctor ? 'doctor' : 'patient',
            'text': text,
            'createdAt': FieldValue.serverTimestamp(),
          });
      _messageController.clear();
    } on FirebaseException {
      _showError();
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _updateStatus(String status, {String scheduledFor = ''}) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _updatingStatus) return;
    setState(() => _updatingStatus = true);
    try {
      final token = await user.getIdToken();
      if (token == null) throw StateError('Missing Firebase ID token');
      await _api.updateConsultationStatus(
        idToken: token,
        consultationId: widget.consultationId,
        status: status,
        scheduledFor: scheduledFor,
      );
      if (mounted) setState(() => _status = status);
    } on Exception {
      _showError();
    } finally {
      if (mounted) setState(() => _updatingStatus = false);
    }
  }

  Future<void> _scheduleAppointment() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_text('schedule')),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: _text('scheduledFor')),
          maxLength: 160,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: Text(_text('schedule')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && result.isNotEmpty) {
      await _updateStatus('scheduled', scheduledFor: result);
    }
  }

  void _showError() {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(_text('error'))));
  }

  Widget _doctorActions() {
    if (!widget.isDoctor || _status == 'completed') {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (_status == 'open' ||
              _status == 'appointment_requested' ||
              _status == 'scheduled')
            OutlinedButton(
              onPressed: _updatingStatus
                  ? null
                  : () => _updateStatus('in_progress'),
              child: Text(_text('start')),
            ),
          if (widget.consultationType == 'appointment' &&
              _status != 'scheduled')
            OutlinedButton(
              onPressed: _updatingStatus ? null : _scheduleAppointment,
              child: Text(_text('schedule')),
            ),
          FilledButton(
            onPressed: _updatingStatus
                ? null
                : () => _updateStatus('completed'),
            child: Text(_text('complete')),
          ),
        ],
      ),
    );
  }

  Future<void> _loadOrderAssignees() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    setState(() => _loadingOrderData = true);
    try {
      final token = await user.getIdToken();
      if (token == null) throw StateError('Missing Firebase ID token');
      final assignees = await _api.getOrderAssignees(
        idToken: token,
        unit: _orderUnit,
      );
      final orders = await _api.getDoctorUnitOrders(
        idToken: token,
        consultationId: widget.consultationId,
      );
      if (!mounted) return;
      setState(() {
        _assignees = assignees;
        _assignedUid = assignees.any((user) => user['uid'] == _assignedUid)
            ? _assignedUid
            : null;
        _ordersFuture = Future.value(orders);
      });
    } on Exception {
      _showError();
    } finally {
      if (mounted) setState(() => _loadingOrderData = false);
    }
  }

  Future<void> _changeOrderUnit(String? unit) async {
    if (unit == null || unit == _orderUnit) return;
    setState(() {
      _orderUnit = unit;
      _assignedUid = null;
      _assignees = [];
      _orderPriority = 'routine';
    });
    await _loadOrderAssignees();
  }

  Future<void> _createUnitOrder() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _assignedUid == null || _creatingOrder) {
      _showError();
      return;
    }
    final Map<String, Object?> details;
    if (_orderUnit == 'pharmacy') {
      final quantity = int.tryParse(_orderFields['quantity']!.text.trim());
      if (quantity == null) {
        _showError();
        return;
      }
      details = {
        'medicine': _orderFields['medicine']!.text.trim(),
        'dose': _orderFields['dose']!.text.trim(),
        'frequency': _orderFields['frequency']!.text.trim(),
        'quantity': quantity,
        'instructions': _orderFields['instructions']!.text.trim(),
      };
    } else if (_orderUnit == 'lab') {
      details = {
        'testName': _orderFields['testName']!.text.trim(),
        'specimen': _orderFields['specimen']!.text.trim(),
        'priority': _orderPriority,
      };
    } else {
      details = {
        'modality': _radiologyModality,
        'bodySite': _orderFields['bodySite']!.text.trim(),
        'priority': _orderPriority,
      };
    }

    setState(() => _creatingOrder = true);
    try {
      final token = await user.getIdToken();
      if (token == null) throw StateError('Missing Firebase ID token');
      await _api.createUnitOrder(
        idToken: token,
        consultationId: widget.consultationId,
        unit: _orderUnit,
        assignedUid: _assignedUid!,
        details: details,
      );
      _ordersFuture = _api.getDoctorUnitOrders(
        idToken: token,
        consultationId: widget.consultationId,
      );
      if (mounted) setState(() {});
    } on Exception {
      _showError();
    } finally {
      if (mounted) setState(() => _creatingOrder = false);
    }
  }

  Widget _orderTextField(String key, String label, {int maxLines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(top: 8),
        child: TextField(
          controller: _orderFields[key],
          maxLength: key == 'instructions' ? 1000 : 160,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label,
            counterText: '',
            border: const OutlineInputBorder(),
          ),
        ),
      );

  Widget _doctorUnitOrders() {
    if (!widget.isDoctor || _status == 'completed') {
      return const SizedBox.shrink();
    }
    final assigneeItems = [
      for (final user in _assignees)
        DropdownMenuItem<String>(
          value: user['uid'] as String,
          child: Text(
            (user['displayName'] ?? '').toString().isEmpty
                ? 'Unit staff member'
                : user['displayName'].toString(),
          ),
        ),
    ];
    return ExpansionTile(
      title: const Text('Create unit order'),
      onExpansionChanged: (expanded) {
        if (expanded) _loadOrderAssignees();
      },
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        DropdownButtonFormField<String>(
          initialValue: _orderUnit,
          decoration: const InputDecoration(labelText: 'Assign to unit'),
          items: const [
            DropdownMenuItem(value: 'pharmacy', child: Text('Pharmacy')),
            DropdownMenuItem(value: 'lab', child: Text('Laboratory')),
            DropdownMenuItem(value: 'radiology', child: Text('Radiology')),
          ],
          onChanged: _creatingOrder ? null : _changeOrderUnit,
        ),
        if (_orderUnit == 'pharmacy') ...[
          _orderTextField('medicine', 'Medicine'),
          _orderTextField('dose', 'Dose'),
          _orderTextField('frequency', 'Frequency'),
          _orderTextField('quantity', 'Quantity'),
          _orderTextField('instructions', 'Instructions', maxLines: 2),
        ] else if (_orderUnit == 'lab') ...[
          _orderTextField('testName', 'Test name'),
          _orderTextField('specimen', 'Specimen'),
          DropdownButtonFormField<String>(
            initialValue: _orderPriority,
            decoration: const InputDecoration(labelText: 'Priority'),
            items: const [
              DropdownMenuItem(value: 'routine', child: Text('Routine')),
              DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _orderPriority = value);
            },
          ),
        ] else ...[
          DropdownButtonFormField<String>(
            initialValue: _radiologyModality,
            decoration: const InputDecoration(labelText: 'Modality'),
            items: const [
              DropdownMenuItem(value: 'x_ray', child: Text('X-ray')),
              DropdownMenuItem(value: 'ct', child: Text('CT')),
              DropdownMenuItem(value: 'mri', child: Text('MRI')),
              DropdownMenuItem(value: 'ultrasound', child: Text('Ultrasound')),
              DropdownMenuItem(value: 'other', child: Text('Other')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _radiologyModality = value);
            },
          ),
          _orderTextField('bodySite', 'Body site'),
          DropdownButtonFormField<String>(
            initialValue: _orderPriority,
            decoration: const InputDecoration(labelText: 'Priority'),
            items: const [
              DropdownMenuItem(value: 'routine', child: Text('Routine')),
              DropdownMenuItem(value: 'urgent', child: Text('Urgent')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _orderPriority = value);
            },
          ),
        ],
        const SizedBox(height: 8),
        if (_loadingOrderData)
          const LinearProgressIndicator()
        else if (_assignees.isEmpty)
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('No active staff accounts are assigned to this unit.'),
          )
        else
          DropdownButtonFormField<String>(
            initialValue: _assignedUid,
            decoration: const InputDecoration(
              labelText: 'Assigned staff member',
            ),
            items: assigneeItems,
            onChanged: (value) => setState(() => _assignedUid = value),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: FilledButton(
            onPressed: _creatingOrder || _loadingOrderData || _assignees.isEmpty
                ? null
                : _createUnitOrder,
            child: Text(_creatingOrder ? 'Creating…' : 'Create and assign'),
          ),
        ),
        if (_ordersFuture != null)
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _ordersFuture,
            builder: (context, snapshot) {
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const SizedBox.shrink();
              }
              return Column(
                children: [
                  const Divider(),
                  for (final order in snapshot.data!)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${order['unit']} · ${order['patientCode']} · '
                        '${order['status']}',
                      ),
                      subtitle: Text(
                        (order['result'] ?? order['report'] ?? '').toString(),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final messageQuery = FirebaseFirestore.instance
        .collection('consultations')
        .doc(widget.consultationId)
        .collection('messages')
        .orderBy('createdAt');

    return Scaffold(
      appBar: AppBar(
        title: Text(_text('title')),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Text('${_text('status')}: ${_text(_status)}'),
          ),
        ],
      ),
      body: Column(
        children: [
          StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('consultations')
                .doc(widget.consultationId)
                .snapshots(),
            builder: (context, snapshot) {
              final scheduledFor =
                  snapshot.data?.data()?['scheduledFor']?.toString() ?? '';
              if (scheduledFor.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Text('${_text('scheduledFor')}: $scheduledFor'),
              );
            },
          ),
          _doctorActions(),
          _doctorUnitOrders(),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: messageQuery.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text(_text('error')));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final messages = snapshot.data!.docs;
                if (messages.isEmpty) {
                  return Center(child: Text(_text('empty')));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data = messages[index].data();
                    final isMine =
                        data['senderUid'] ==
                        FirebaseAuth.instance.currentUser?.uid;
                    return Align(
                      alignment: isMine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 520),
                        margin: const EdgeInsets.symmetric(vertical: 5),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isMine
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text((data['text'] ?? '').toString()),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      maxLength: 2000,
                      minLines: 1,
                      maxLines: 4,
                      decoration: InputDecoration(
                        labelText: _text('message'),
                        counterText: '',
                        border: const OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _sendMessage,
                    icon: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send),
                    tooltip: _text('send'),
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
