import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../services/departments_service.dart';

class DepartmentsScreen extends StatefulWidget {
  const DepartmentsScreen({super.key});

  @override
  State<DepartmentsScreen> createState() => _DepartmentsScreenState();
}

class _DepartmentsScreenState extends State<DepartmentsScreen> {
  final DepartmentsService service = DepartmentsService();
  late Future<List<QueryDocumentSnapshot>> _departments;

  @override
  void initState() {
    super.initState();
    _departments = service.getDepartments();
  }

  void _reload() {
    setState(() => _departments = service.getDepartments());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Departments'),
      actions: [
        IconButton(
          onPressed: _reload,
          tooltip: 'Refresh',
          icon: const Icon(Icons.refresh),
        ),
      ],
    ),
    body: FutureBuilder<List<QueryDocumentSnapshot>>(
      future: _departments,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not load departments.'),
                const SizedBox(height: 12),
                FilledButton(onPressed: _reload, child: const Text('Retry')),
              ],
            ),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final departments = snapshot.data!
            .where((department) {
              final data = department.data();
              return data is! Map || data['active'] != false;
            })
            .toList();
        if (departments.isEmpty) {
          return const Center(child: Text('No active departments are available.'));
        }
        return ListView.builder(
          itemCount: departments.length,
          itemBuilder: (context, index) {
            final department = departments[index];
            final rawData = department.data();
            final data = rawData is Map<String, dynamic>
                ? rawData
                : <String, dynamic>{};
            final nameEn =
                (data['name_en'] ?? data['name'] ?? department.id).toString();
            final nameAm =
                (data['name_am'] ?? data['name'] ?? department.id).toString();
            final locationEn = (data['location_en'] ?? '').toString().trim();
            final locationAm = (data['location_am'] ?? '').toString().trim();
            final missingLocation = locationEn.isEmpty || locationAm.isEmpty;

            return Card(
              margin: const EdgeInsets.all(10),
              child: ListTile(
                title: Text('$nameEn · $nameAm'),
                subtitle: Text(
                  'EN: ${locationEn.isEmpty ? 'Location not set' : locationEn}\n'
                  'AM: ${locationAm.isEmpty ? 'ቦታ አልተገለጸም' : locationAm}'
                  '${missingLocation ? '\nLocation details are incomplete.' : ''}',
                ),
                isThreeLine: true,
              ),
            );
          },
        );
      },
    ),
  );
}
