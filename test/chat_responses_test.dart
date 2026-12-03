import 'package:east_command_hospital_ai/services/chat_responses.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('symptom service fallback stays helpful and offers doctor contact', () {
    final english = chatServiceUnavailableReply(
      'I have chest pain and difficulty breathing',
    );
    final amharic = chatServiceUnavailableReply('ትኩሳት እና ራስ ምታት አለኝ');

    expect(english, contains('0252115095'));
    expect(english, contains('Consult a Doctor'));
    expect(amharic, contains('0252115095'));
    expect(amharic, contains('ከሐኪም ጋር ያማክሩ'));
    expect(amharic, isNot(contains('የኦፍላይን የሕክምና መጽሐፉን')));
  });

  test('general fallback stays in the user language', () {
    expect(
      chatServiceUnavailableReply('ሰላም'),
      isNot(contains('Please try again')),
    );
    expect(chatServiceUnavailableReply('Hello'), contains('Please try again'));
  });
}
