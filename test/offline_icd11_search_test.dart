import 'package:flutter_test/flutter_test.dart';
import 'package:east_command_hospital_ai/app_languages.dart';
import 'package:east_command_hospital_ai/services/offline_icd11_search.dart';

void main() {
  const items = [
    {
      'code': '1A02',
      'name': 'Intestinal infections due to Shigella',
      'synonyms': 'Shigellosis',
      'chapter': 'Certain infectious or parasitic diseases',
      'definition': 'A Shigella infection.',
      'extra': '',
    },
    {
      'code': '1A00',
      'name': 'Cholera',
      'synonyms': 'Cholera',
      'chapter': 'Certain infectious or parasitic diseases',
      'definition': 'An acute diarrhoeal infection.',
      'extra': '',
    },
  ];

  test(
    'only exact code and disease-name matches return one detailed record',
    () {
      final byCode = OfflineIcd11Search.search(
        items: items,
        query: '1A02',
        languageCode: 'en',
        dataLoaded: true,
      );
      final byName = OfflineIcd11Search.search(
        items: items,
        query: '  shigellosis ',
        languageCode: 'en',
        dataLoaded: true,
      );

      expect(byCode, contains('A Shigella infection.'));
      expect(byCode, isNot(contains('Cholera')));
      expect(byName, contains('Intestinal infections due to Shigella'));
      expect(byName, isNot(contains('Cholera')));
    },
  );

  test('partial matches show candidates rather than unrelated definitions', () {
    final result = OfflineIcd11Search.search(
      items: items,
      query: 'infection',
      languageCode: 'en',
      dataLoaded: true,
    );

    expect(result, contains('Intestinal infections due to Shigella'));
    expect(result, isNot(contains('A Shigella infection.')));
  });

  test('the language catalog contains only the six confirmed languages', () {
    expect(AppLanguages.names, hasLength(6));
    expect(AppLanguages.codeForName('ትግርኛ'), 'ti');
    expect(() => AppLanguages.codeForName('Sidaamu'), throwsArgumentError);
  });
}
