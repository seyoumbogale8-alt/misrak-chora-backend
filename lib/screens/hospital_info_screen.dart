import 'package:flutter/material.dart';

import '../services/firestore_service.dart';

class HospitalInfoScreen extends StatefulWidget {
  const HospitalInfoScreen({super.key});

  @override
  State<HospitalInfoScreen> createState() => _HospitalInfoScreenState();
}

class _HospitalInfoScreenState extends State<HospitalInfoScreen> {
  final FirestoreService service = FirestoreService();

  Map<String, dynamic>? data;

  static const Map<String, dynamic> _offlineHospitalInfo = {
    'name': 'ምስራቅ ዕዝ ደረጃ 3 ሆስፒታል',
    'description':
        'ስርዓት: የምስራቅ ጮራ AI (የክሊኒካል ድጋፍ እና የጤና መረጃ ስርዓት)\n'
        'ፈጣሪ: አስር አለቃ ስዩም ቦጋለ (የአይ ሲቲ ሙያተኛ)\n'
        'የሆስፒታሉ አገልግሎት: የተለያዩ የጤና ሁኔታዎችን፣ የሕክምና ምድቦችን እና የሆስፒታል መረጃዎችን ማቅረብ።\n'
        'ይህ መረጃ ከኢንተርኔት ውጭም ይገኛል።\n'
        'ማሳሰቢያ: ከባድ ወይም አጣዳፊ ምልክቶች ሲኖሩ ወዲያውኑ ወደ ሆስፒታል ወይም ወደ ጤና ባለሙያ ይመልሱ።',
  };

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final result = await service.getHospitalInfo();
      if (!mounted) return;
      setState(() {
        data = result ?? _offlineHospitalInfo;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        data = _offlineHospitalInfo;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hospital Information')),
      body: data == null
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: ListView(
                children: [
                  Text(
                    data!['name'] ?? '',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    data!['description'] ?? '',
                    style: const TextStyle(fontSize: 15, height: 1.6),
                  ),
                ],
              ),
            ),
    );
  }
}
