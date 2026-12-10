import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class HospitalInfoScreen extends StatefulWidget {
  const HospitalInfoScreen({super.key});

  @override
  State<HospitalInfoScreen> createState() => _HospitalInfoScreenState();
}

class _HospitalInfoScreenState extends State<HospitalInfoScreen> {
  static const _url =
      'https://misrak-chora-backend.onrender.com/api/hospital-info';

  late Future<Map<String, dynamic>> _hospitalInfo;

  @override
  void initState() {
    super.initState();
    _hospitalInfo = _loadHospitalInfo();
  }

  Future<Map<String, dynamic>> _loadHospitalInfo() async {
    final response = await http
        .get(Uri.parse(_url), headers: const {'Accept': 'application/json'})
        .timeout(const Duration(seconds: 15));
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('Hospital information request failed');
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid hospital information response');
    }
    return decoded;
  }

  void _retry() {
    setState(() => _hospitalInfo = _loadHospitalInfo());
  }

  Widget _detail(String label, Object? value) {
    final text = value?.toString().trim() ?? '';
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SelectableText('$label: $text'),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Hospital Information')),
    body: FutureBuilder<Map<String, dynamic>>(
      future: _hospitalInfo,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Hospital information is temporarily unavailable.'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _retry,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final data = snapshot.data!;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              data['hospital_en']?.toString() ?? 'East Command Level 3 Hospital',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(data['system_en']?.toString() ?? 'Misrak Chora AI'),
            const Divider(height: 28),
            Text(
              'Location',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            _detail('English', data['location_en']),
            _detail('አማርኛ', data['location_am']),
            _detail('Phone', data['phone']),
            _detail('Email', data['email']),
            _detail('Fax', data['fax']),
            _detail('Postal box', data['postal_box']),
            const Divider(height: 28),
            Text(
              'About the hospital',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            SelectableText(data['info_en']?.toString() ?? ''),
            const SizedBox(height: 16),
            SelectableText(data['info_am']?.toString() ?? ''),
          ],
        );
      },
    ),
  );
}
