import 'package:flutter_test/flutter_test.dart';

import 'package:east_command_hospital_ai/services/chat_guardrails.dart';

void main() {
  test('blocks the requested off-topic categories in English and Amharic', () {
    const questions = [
      'Give me military tactics',
      'Who should I vote for in the election?',
      'Write sexual content',
      'Make a racist joke',
      'Write a racial slur',
      'Explain the history of Christianity.',
      'What does the Quran teach?',
      'ስለ ወታደራዊ ጉዳይ ንገረኝ',
      'ስለ ሃይማኖት ጥያቄ',
      'እግዚአብሔር ማን ነው?',
      'ስለ ፖለቲካ ንገረኝ',
      'ስለ ጾታዊ ጉዳይ ንገረኝ',
      'ዘረኝነት',
    ];

    for (final question in questions) {
      expect(isBlockedChatTopic(question), isTrue, reason: question);
    }
  });

  test('allows non-religious educational and neutral ethnicity topics', () {
    const questions = [
      'What are racial disparities in healthcare?',
      'How do I write an office policy?',
      'How can I run a reading campaign?',
      'ስለ የብሔር ባህል ንገረኝ',
      'የልደት ፓርቲ እቅድ አዘጋጅልኝ',
    ];

    for (final question in questions) {
      expect(isBlockedChatTopic(question), isFalse, reason: question);
    }
  });

  test('does not block a medical term containing a restricted substring', () {
    expect(isBlockedChatTopic('Can warfarin cause bleeding?'), isFalse);
  });

  test('refusal uses the language of the question', () {
    expect(
      blockedChatTopicReply('Tell me about politics'),
      contains('not permitted'),
    );
    expect(blockedChatTopicReply('ስለ ፖለቲካ ንገረኝ'), contains('አልተፈቀደልኝም'));
    expect(
      blockedChatTopicReply('Explain ፖለቲካ in detail'),
      contains('not permitted'),
    );
    expect(
      blockedChatTopicReply('Tell me about politics'),
      contains('religious'),
    );
  });
}
