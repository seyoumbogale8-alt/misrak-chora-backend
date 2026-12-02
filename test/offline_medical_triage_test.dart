import 'package:flutter_test/flutter_test.dart';

import 'package:east_command_hospital_ai/services/offline_medical_triage.dart';

void main() {
  test('recognizes the reported Amharic emergency symptom combination', () {
    const query = 'አየር ወደ ውስጥ ሲገባ ነው የሚያመው እና ደም ትክ ትክ የሚል ሳል አለው';

    expect(isBloodyCoughWithBreathingPain(query), isTrue);
    final answer = offlineBloodyCoughWithBreathingPainAnswer(query);
    expect(answer, contains('አስቸኳይ ምርመራ'));
    expect(answer, contains('ኩባ ካምፕ'));
    expect(answer, contains('0252115095'));
  });

  test(
    'recognizes English symptoms but does not overmatch unrelated symptoms',
    () {
      expect(
        isBloodyCoughWithBreathingPain(
          'I have pain when inhaling and a blood-streaked cough.',
        ),
        isTrue,
      );
      expect(
        isBloodyCoughWithBreathingPain('I have a cough and chest pain.'),
        isFalse,
      );
      expect(
        isBloodyCoughWithBreathingPain(
          'I have a mild dry cough and no pain when breathing.',
        ),
        isFalse,
      );
    },
  );
}
