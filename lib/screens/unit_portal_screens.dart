import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../services/doctor_consultations_api.dart';
import 'ict_admin_screens.dart';

const Map<String, String> _unitTitles = {
  'card_room': 'Card Room',
  'pharmacy': 'Pharmacy',
  'lab': 'Laboratory',
  'radiology': 'Radiology',
  'finance': 'Finance',
};

class UnitPortalScreen extends StatelessWidget {
  const UnitPortalScreen({
    super.key,
    required this.role,
    required this.languageCode,
  });

  final String role;
  final String languageCode;

  @override
  Widget build(BuildContext context) {
    final title = _unitTitles[role];
    if (title == null) {
      return const Scaffold(body: Center(child: Text('Unknown unit role.')));
    }
    if (role == 'card_room') {
      return IctRequestReviewScreen(
        languageCode: languageCode,
        staffReview: true,
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text('$title workspace'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: switch (role) {
        'pharmacy' || 'lab' || 'radiology' => _AssignedOrdersView(role: role),
        'finance' => const _FinanceVerificationView(),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

String _unitOrderCollection(String role) => switch (role) {
  'pharmacy' => 'pharmacy_orders',
  'lab' => 'lab_orders',
  'radiology' => 'radiology_orders',
  _ => throw StateError('Unsupported order role: $role'),
};

class _AssignedOrdersView extends StatefulWidget {
  const _AssignedOrdersView({required this.role});

  final String role;

  @override
  State<_AssignedOrdersView> createState() => _AssignedOrdersViewState();
}

class _AssignedOrdersViewState extends State<_AssignedOrdersView> {
  final _api = DoctorConsultationsApi();
  late Future<List<Map<String, dynamic>>> _orders;

  @override
  void initState() {
    super.initState();
    _orders = _load();
  }

  @override
  void dispose() {
    _api.close();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _load() async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) {
      throw StateError('Sign in with your assigned unit account.');
    }
    return _api.getAssignedUnitOrders(idToken: token, unit: widget.role);
  }

  Future<void> _refresh() async {
    setState(() => _orders = _load());
    await _orders;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _orders,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load assigned orders.'),
                TextButton(onPressed: _refresh, child: const Text('Retry')),
              ],
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final orders = snapshot.data!;
        return RefreshIndicator(
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: orders.isEmpty
                ? const [Center(child: Text('No assigned orders.'))]
                : [
                    for (final order in orders)
                      _AssignedOrderCard(
                        role: widget.role,
                        order: order,
                        onChanged: _refresh,
                      ),
                  ],
          ),
        );
      },
    );
  }
}

class _AssignedOrderCard extends StatefulWidget {
  const _AssignedOrderCard({
    required this.role,
    required this.order,
    required this.onChanged,
  });

  final String role;
  final Map<String, dynamic> order;
  final Future<void> Function() onChanged;

  @override
  State<_AssignedOrderCard> createState() => _AssignedOrderCardState();
}

class _AssignedOrderCardState extends State<_AssignedOrderCard> {
  bool _saving = false;

  Future<void> _update(Map<String, Object?> values) async {
    final orderId = widget.order['orderId']?.toString();
    if (orderId == null || orderId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order identifier is missing.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await FirebaseFirestore.instance
          .collection(_unitOrderCollection(widget.role))
          .doc(orderId)
          .update({...values, 'updatedAt': FieldValue.serverTimestamp()});
      await widget.onChanged();
    } on FirebaseException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update this order.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _enterResult(String field) async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          field == 'result' ? 'Enter laboratory result' : 'Enter report',
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 3,
          maxLines: 8,
          maxLength: field == 'result' ? 5000 : 10000,
          decoration: InputDecoration(labelText: field),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save result'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null || result.isEmpty) return;
    await _update({field: result, 'status': 'completed'});
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.order;
    final patientCode = (data['patientCode'] ?? '—').toString();
    final status = (data['status'] ?? 'pending').toString();
    final fields = switch (widget.role) {
      'pharmacy' => [
        'Medicine: ${data['medicine'] ?? ''}',
        'Dose: ${data['dose'] ?? ''}',
        'Frequency: ${data['frequency'] ?? ''}',
        'Quantity: ${data['quantity'] ?? ''}',
        if ((data['instructions'] ?? '').toString().isNotEmpty)
          'Instructions: ${data['instructions']}',
      ],
      'lab' => [
        'Test: ${data['testName'] ?? ''}',
        'Specimen: ${data['specimen'] ?? ''}',
        'Priority: ${data['priority'] ?? ''}',
        if ((data['result'] ?? '').toString().isNotEmpty)
          'Result: ${data['result']}',
      ],
      _ => [
        'Modality: ${data['modality'] ?? ''}',
        'Body site: ${data['bodySite'] ?? ''}',
        'Priority: ${data['priority'] ?? ''}',
        if ((data['report'] ?? '').toString().isNotEmpty)
          'Report: ${data['report']}',
      ],
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Patient code: $patientCode',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text('Status: $status'),
            const Divider(),
            for (final field in fields)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(field),
              ),
            const SizedBox(height: 8),
            if (widget.role == 'pharmacy' && status == 'pending')
              Wrap(
                spacing: 8,
                children: [
                  OutlinedButton(
                    onPressed: _saving
                        ? null
                        : () => _update({'status': 'dispensed'}),
                    child: const Text('Dispensed'),
                  ),
                  TextButton(
                    onPressed: _saving
                        ? null
                        : () => _update({'status': 'unavailable'}),
                    child: const Text('Unavailable'),
                  ),
                ],
              ),
            if (widget.role != 'pharmacy' && status != 'completed')
              Wrap(
                spacing: 8,
                children: [
                  if (status == 'pending')
                    OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => _update({'status': 'in_progress'}),
                      child: const Text('Start'),
                    ),
                  FilledButton(
                    onPressed: _saving
                        ? null
                        : () => _enterResult(
                            widget.role == 'lab' ? 'result' : 'report',
                          ),
                    child: const Text('Record result'),
                  ),
                ],
              ),
            if (_saving)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: LinearProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }
}

class _FinanceVerificationView extends StatefulWidget {
  const _FinanceVerificationView();

  @override
  State<_FinanceVerificationView> createState() =>
      _FinanceVerificationViewState();
}

class _FinanceVerificationViewState extends State<_FinanceVerificationView> {
  static const _webVapidKey =
      'BE80AMEZMW-esYPrVlTQKKjpc4mP0fe0y90FBvSE904ZK2XRFDN6MOqRIPZUknT5o4Qsd0e20KMHcBlMl70ivvc';

  final _api = DoctorConsultationsApi();
  final _knownPendingRequestIds = <String>{};
  late Future<List<Map<String, dynamic>>> _verifications;
  late final Timer _pollTimer;
  StreamSubscription<RemoteMessage>? _messageSubscription;
  StreamSubscription<RemoteMessage>? _openedMessageSubscription;
  StreamSubscription<String>? _registeredSubscription;
  Completer<String>? _registrationCompleter;
  String? _pushFid;
  String? _pushIdToken;
  bool _pushEnabled = false;
  bool _pushBusy = false;

  @override
  void initState() {
    super.initState();
    _verifications = _load();
    _pollTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => unawaited(_poll()),
    );
    _messageSubscription = FirebaseMessaging.onMessage.listen(
      _handlePushMessage,
    );
    _openedMessageSubscription = FirebaseMessaging.onMessageOpenedApp.listen(
      _handlePushMessage,
    );
    _registeredSubscription = FirebaseMessaging.instance.onRegistered.listen(
      _handleRegisteredInstallation,
      onError: _showPushError,
    );
    unawaited(_restorePushRegistration());
  }

  @override
  void dispose() {
    _pollTimer.cancel();
    _messageSubscription?.cancel();
    _openedMessageSubscription?.cancel();
    _registeredSubscription?.cancel();
    final pushFid = _pushFid;
    final idToken = _pushIdToken;
    if (pushFid != null && idToken != null) {
      final cleanupApi = DoctorConsultationsApi();
      unawaited(
        cleanupApi
            .unregisterFinanceInstallation(idToken: idToken, fid: pushFid)
            .catchError((Object error) {
              debugPrint('Could not unregister Finance push token: $error');
            })
            .whenComplete(cleanupApi.close),
      );
    }
    _api.close();
    super.dispose();
  }

  Future<List<Map<String, dynamic>>> _load({
    bool announceNewPayments = false,
  }) async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) throw StateError('Sign in to continue.');
    final items = await _api.getPaymentVerifications(idToken: token);
    var hasNewPayment = false;
    for (final item in items) {
      final requestId = item['requestId'];
      if (item['status'] == 'pending' &&
          requestId is String &&
          _knownPendingRequestIds.add(requestId)) {
        hasNewPayment = true;
      }
    }
    if (announceNewPayments && hasNewPayment && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A new payment is waiting for review.')),
      );
    }
    return items;
  }

  Future<void> _refresh() async {
    setState(() => _verifications = _load(announceNewPayments: true));
    await _verifications;
  }

  Future<void> _poll() async {
    try {
      final items = await _load(announceNewPayments: true);
      if (mounted) setState(() => _verifications = Future.value(items));
    } on Exception catch (error) {
      debugPrint('Could not poll Finance payment requests: $error');
    }
  }

  Future<void> _restorePushRegistration() async {
    try {
      final settings = await FirebaseMessaging.instance
          .getNotificationSettings();
      if (!_notificationsAllowed(settings.authorizationStatus)) return;
      await _requestFcmRegistration();
    } on Exception catch (error) {
      _showPushError(error);
    }
  }

  bool _notificationsAllowed(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;

  Future<String> _requestFcmRegistration() async {
    final completer = Completer<String>();
    _registrationCompleter = completer;
    try {
      await FirebaseMessaging.instance.register(
        vapidKey: kIsWeb ? _webVapidKey : null,
        serviceWorkerScriptPath: kIsWeb ? '/firebase-messaging-sw.js' : null,
      );
      return await completer.future.timeout(const Duration(seconds: 30));
    } finally {
      if (identical(_registrationCompleter, completer)) {
        _registrationCompleter = null;
      }
    }
  }

  Future<void> _enablePushNotifications() async {
    setState(() => _pushBusy = true);
    try {
      final settings = await FirebaseMessaging.instance.requestPermission();
      if (!_notificationsAllowed(settings.authorizationStatus)) {
        throw StateError('Notification permission was not granted.');
      }
      await _requestFcmRegistration();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Finance notifications are enabled.')),
        );
      }
    } on Exception catch (error) {
      _showPushError(error);
    } finally {
      if (mounted) setState(() => _pushBusy = false);
    }
  }

  void _handleRegisteredInstallation(String fid) {
    final completer = _registrationCompleter;
    final registration = _registerPushInstallation(fid);
    if (completer == null) {
      unawaited(registration.catchError(_showPushError));
      return;
    }
    unawaited(
      registration
          .then((_) {
            if (!completer.isCompleted) completer.complete(fid);
          })
          .catchError((Object error, StackTrace stackTrace) {
            if (!completer.isCompleted) {
              completer.completeError(error, stackTrace);
            }
            _showPushError(error);
          }),
    );
  }

  Future<void> _registerPushInstallation(String fid) async {
    final idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (idToken == null) throw StateError('Sign in to continue.');
    await _api.registerFinanceInstallation(idToken: idToken, fid: fid);
    _pushFid = fid;
    _pushIdToken = idToken;
    if (mounted) setState(() => _pushEnabled = true);
  }

  void _handlePushMessage(RemoteMessage message) {
    if (message.data['type'] != 'payment_verification') return;
    final requestId = message.data['requestId'];
    if (requestId is String) _knownPendingRequestIds.add(requestId);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('A new payment is waiting for review.')),
      );
    }
    unawaited(_refresh().catchError(_showRefreshError));
  }

  void _showRefreshError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not refresh payment requests: $error')),
    );
  }

  void _showPushError(Object error) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not enable Finance notifications: $error')),
    );
  }

  @override
  Widget build(BuildContext context) =>
      FutureBuilder<List<Map<String, dynamic>>>(
        future: _verifications,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Could not load payment references.'),
                  TextButton(onPressed: _refresh, child: const Text('Retry')),
                ],
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final items = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (!_pushEnabled)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Enable payment alerts'),
                      subtitle: const Text(
                        'Receive a push notification when a patient submits a payment reference.',
                      ),
                      trailing: FilledButton(
                        onPressed: _pushBusy ? null : _enablePushNotifications,
                        child: _pushBusy
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Enable'),
                      ),
                    ),
                  ),
                if (items.isEmpty)
                  const ListTile(title: Text('No pending payment references.')),
                for (final item in items)
                  _FinanceVerificationCard(item: item, onReviewed: _refresh),
              ],
            ),
          );
        },
      );
}

class _FinanceVerificationCard extends StatefulWidget {
  const _FinanceVerificationCard({
    required this.item,
    required this.onReviewed,
  });

  final Map<String, dynamic> item;
  final Future<void> Function() onReviewed;

  @override
  State<_FinanceVerificationCard> createState() =>
      _FinanceVerificationCardState();
}

class _FinanceVerificationCardState extends State<_FinanceVerificationCard> {
  final _amount = TextEditingController();
  final _api = DoctorConsultationsApi();
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _api.close();
    super.dispose();
  }

  Future<void> _review(String status) async {
    final amount = num.tryParse(_amount.text.trim());
    if ((status == 'verified' && (amount == null || amount <= 0)) ||
        (amount != null && amount <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid receipt amount.')),
      );
      return;
    }
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) return;
    setState(() => _saving = true);
    try {
      await _api.reviewPaymentVerification(
        idToken: token,
        requestId: widget.item['requestId'].toString(),
        amount: amount,
        status: status,
      );
      await widget.onReviewed();
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not record payment verification.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final status = (item['status'] ?? 'pending').toString();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment reference: ${item['paymentReference'] ?? ''}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text('Status: $status'),
            if (item['amount'] != null)
              Text('Verified amount: ${item['amount']}'),
            if (status == 'pending') ...[
              const SizedBox(height: 12),
              TextField(
                controller: _amount,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Amount verified from receipt',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  FilledButton(
                    onPressed: _saving ? null : () => _review('verified'),
                    child: const Text('Verify payment'),
                  ),
                  OutlinedButton(
                    onPressed: _saving ? null : () => _review('rejected'),
                    child: const Text('Reject reference'),
                  ),
                ],
              ),
            ],
            if (_saving) const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class IctUnitRoleAdminScreen extends StatefulWidget {
  const IctUnitRoleAdminScreen({super.key});

  @override
  State<IctUnitRoleAdminScreen> createState() => _IctUnitRoleAdminScreenState();
}

class _IctUnitRoleAdminScreenState extends State<IctUnitRoleAdminScreen> {
  static const _roles = [
    'card_room',
    'pharmacy',
    'lab',
    'radiology',
    'finance',
  ];
  final _api = DoctorConsultationsApi();
  final _email = TextEditingController();
  final _password = TextEditingController();
  String _role = _roles.first;
  List<Map<String, dynamic>> _users = [];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void dispose() {
    _api.close();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<String> _token() async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null) throw StateError('Sign in as ICT administrator.');
    return token;
  }

  Future<void> _loadUsers() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      _users = await _api.getUnitUsers(idToken: await _token(), role: _role);
    } on Exception {
      _error = 'Could not load role assignments.';
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _assign(bool enabled) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await _api.setUnitRole(
        idToken: await _token(),
        email: _email.text.trim(),
        role: _role,
        enabled: enabled,
        password: enabled ? _password.text : null,
      );
      _email.clear();
      _password.clear();
      await _loadUsers();
    } on ConsultationApiException catch (error) {
      if (mounted) {
        setState(() {
          _error = switch (error.code) {
            'invalid_unit_role_assignment' =>
              'Use a password of 12 to 128 characters.',
            'doctor_role_managed_separately' =>
              'Doctor accounts are managed in Doctor Administration.',
            'ict_admin_role_managed_separately' =>
              'The ICT administrator account cannot be assigned to a unit.',
            'unit_user_account_not_found' =>
              'No Firebase account exists to revoke for this email.',
            _ => 'Could not update this role assignment.',
          };
        });
      }
    } on Exception {
      if (mounted) {
        setState(() => _error = 'Could not update this role assignment.');
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Unit role assignments'),
      actions: [
        IconButton(
          onPressed: _loading ? null : _loadUsers,
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Assigning a new email creates a password account. For an existing '
          'account, this sets or resets its password. Use at least 12 characters. '
          'A unit role replaces any other operational unit role.',
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: _role,
          decoration: const InputDecoration(labelText: 'Hospital unit'),
          items: [
            for (final role in _roles)
              DropdownMenuItem(value: role, child: Text(_unitTitles[role]!)),
          ],
          onChanged: _loading
              ? null
              : (role) async {
                  if (role == null) return;
                  setState(() => _role = role);
                  await _loadUsers();
                },
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Username / email'),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Set password (at least 12 characters)',
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(
              onPressed: _loading ? null : () => _assign(true),
              child: const Text('Assign role'),
            ),
            OutlinedButton(
              onPressed: _loading ? null : () => _assign(false),
              child: const Text('Revoke unit role'),
            ),
          ],
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const Divider(height: 32),
        Text(
          'Active ${_unitTitles[_role]} accounts',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (_loading && _users.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_users.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('No active accounts in this unit.'),
          )
        else
          for (final user in _users)
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(
                (user['displayName'] ?? '').toString().isEmpty
                    ? 'Unnamed account'
                    : user['displayName'].toString(),
              ),
              subtitle: Text((user['email'] ?? '').toString()),
            ),
      ],
    ),
  );
}
