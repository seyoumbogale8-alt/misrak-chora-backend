import 'package:flutter_test/flutter_test.dart';

import 'package:east_command_hospital_ai/services/offline_hospital_info.dart';

void main() {
  test('recognizes English hospital information requests', () {
    expect(
      isHospitalInfoQuestion('Tell me about East Command Level 3 Hospital'),
      isTrue,
    );
    expect(
      hospitalInfoOfflineAnswer('Tell me about East Command Level 3 Hospital'),
      contains('offline medical handbook'),
    );
    expect(
      hospitalInfoOfflineAnswer('Tell me about East Command Level 3 Hospital'),
      isNot(contains('Creator:')),
    );
    expect(
      hospitalInfoOfflineAnswer('Is the hospital located in Harar?'),
      contains('Koba Camp, Dire Dawa'),
    );
    expect(
      hospitalInfoOfflineAnswer('Is the hospital located in Harar?'),
      isNot(contains('Harar')),
    );
    expect(
      hospitalInfoOfflineAnswer('Tell me about የሆስፒታሉ'),
      contains('East Command Level 3 Hospital'),
    );
  });

  test('recognizes Amharic hospital information requests', () {
    const query = 'የሆስፒታሉ መረጃ ምንድነው?';

    expect(isHospitalInfoQuestion(query), isTrue);
    expect(hospitalInfoOfflineAnswer(query), contains('ከኢንተርኔት ውጭ'));
    expect(hospitalInfoOfflineAnswer(query), isNot(contains('ስም፦')));
    expect(hospitalInfoOfflineAnswer(query), isNot(contains('ፈጣሪ፦')));
    expect(
      hospitalInfoOfflineAnswer('ሆስፒታሉ ሐረር ነው?'),
      contains('ድሬዳዋ ከተማ፣ ኩባ ካምፕ'),
    );
  });

  test('does not intercept general medical questions mentioning hospitals', () {
    expect(
      isHospitalInfoQuestion('Should I go to a hospital for chest pain?'),
      isFalse,
    );
    expect(
      isHospitalInfoQuestion('What should I do at the hospital for a cough?'),
      isFalse,
    );
  });

  test(
    'recommends the local hospital for Dire Dawa care questions offline',
    () {
      const amharicQuestion = 'ድሬዳዋ ነው ያለሁት የት ሆስፒታል ብሄድ ጥሩ ህክምና አገኛለው';
      const englishQuestion =
          "I'm in Dire Dawa. Which hospital should I go to for treatment?";

      expect(isHospitalInfoQuestion(amharicQuestion), isTrue);
      final amharicAnswer = hospitalInfoOfflineAnswer(amharicQuestion);
      expect(amharicAnswer, contains('ኩባ ካምፕ'));
      expect(amharicAnswer, contains('ሆስፒታል ጥሩ አማራጭ ነው'));
      expect(amharicAnswer, contains('ይጠይቁኝ፤ ያለኝን መረጃ በደስታ'));
      expect(amharicAnswer, isNot(contains('ስም፦')));
      expect(amharicAnswer, isNot(contains('ፈጣሪ፦')));
      expect(amharicAnswer, isNot(contains('ዝርዝሩ በአፑ ውስጥ')));
      expect(amharicAnswer, contains('0252115095'));
      final englishAnswer = hospitalInfoOfflineAnswer(englishQuestion);
      expect(englishAnswer, contains('Koba Camp'));
      expect(englishAnswer, contains('good local option'));
      expect(englishAnswer, contains('feel free to ask me'));
      expect(englishAnswer, isNot(contains('full hospital service list')));
      expect(
        hospitalInfoOfflineAnswer(
          "I'm in Dire Dawa (ድሬዳዋ). Which hospital should I visit?",
        ),
        contains('local option'),
      );
    },
  );

  test('answers service questions without inventing hospital departments', () {
    final answer = hospitalInfoOfflineAnswer(
      'What services does East Command Hospital offer?',
    );

    expect(answer, contains("don't have the hospital's complete department"));
    expect(answer, contains('0252115095'));
    expect(answer, isNot(contains('surgery')));
  });
}
