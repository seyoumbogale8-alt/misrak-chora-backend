// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:east_command_hospital_ai/app_languages.dart';
import 'package:east_command_hospital_ai/main.dart';
import 'package:east_command_hospital_ai/offline_guide_expansions.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Misrak Chora chat screen starts with history and consultation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MisrakChoraApp());
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('የሕክምና አገልግሎት ቦታዎች'), findsOneWidget);
    expect(find.text('የውይይት ታሪክ'), findsOneWidget);
  });

  test('all handbook sections expand in all six languages', () {
    final supportedLanguages = AppLanguages.names.toSet();

    expect(offlineGuideExpansions.length, kOfflineMedicalTopics.length);
    for (final item in kOfflineMedicalTopics) {
      final topic = item as Map;
      final topicName = topic['name'].toString();
      final translations = offlineGuideExpansions[topicName];

      expect(translations, isNotNull, reason: topicName);
      expect(translations!.keys.toSet(), supportedLanguages, reason: topicName);

      for (final language in supportedLanguages) {
        final localizedGuide = language == 'አማርኛ'
            ? topic['guide'].toString()
            : ((topic['translations'] as Map)[language] as Map)['guide']
                  .toString();
        final originalSections = localizedGuide.split('\n\n');
        final expandedGuide = expandOfflineGuide(
          topicName: topicName,
          language: language,
          guide: localizedGuide,
        );
        final expandedSections = expandedGuide.split('\n\n');

        expect(
          originalSections.length,
          greaterThanOrEqualTo(5),
          reason: topicName,
        );
        expect(
          expandedSections.length,
          originalSections.length + 3,
          reason: topicName,
        );
        for (var section = 0; section < 5; section++) {
          expect(
            expandedSections[section].length,
            greaterThan(originalSections[section].length),
            reason: '$topicName/$language section ${section + 1}',
          );
        }
      }
    }
  });

  testWidgets('offline guide follows all supported languages', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const localizedContent = <String, List<String>>{
      'አማርኛ': [
        'ጤናማ ሳንባ',
        'በሲጋራ የተጎዳ ሳንባ',
        'ኤችአይቪ እና ኤድስ',
        'ኤችአይቪ የሰውነትን የመከላከያ ስርዓት',
        'ሳንባ ኦክስጅንን ወደ ደም ያስገባል',
        'ስለ ኤችአይቪ እና ኤድስ ግንዛቤና ድጋፍ',
        'ከተጋላጭነት በኋላ የሚደረግ ምርመራ',
      ],
      'English': [
        'Healthy lungs',
        'Smoking-damaged lungs',
        'HIV and AIDS',
        'HIV is a virus that attacks the immune system',
        'The lungs move oxygen into the blood',
        'HIV and AIDS awareness and support',
        'A test taken soon after exposure may need to be repeated',
      ],
      'ትግርኛ': [
        'ጥዑይ ሳንባ',
        'ብሽጋራ ዝተጎድአ ሳንባ',
        'ኤችኣይቪን ኤድስን',
        'ኤችኣይቪ ንስርዓት ምክልኻል',
        'ሳንቡእ ኦክስጅን ናብ ደም የእቱ',
        'ትምህርቲን ደገፍን ኤችኣይቪን ኤድስን',
        'ድሕሪ ምግላጽ ብቕልጡፍ ዝግበር ምርመራ',
      ],
      'Afaan Oromoo': [
        'Sombaa fayyaa qabu',
        'Sombaa aaraan sigaaraa miidhame',
        'HIV fi AIDS',
        'HIV vaayirasii sirna ittisa qaamaa',
        'Sombaan oksijiinii dhiiga keessa galcha',
        'Barnoota fi deeggarsa HIV fi AIDS',
        'Qorannoon saaxilamummaa booda yeroo gabaabaa keessatti',
      ],
      'Afar': [
        'Maqarroh Yan Rooli',
        'Sigaara Anni Biyakih Bayise Rooli',
        'HIV Kee AIDS',
        'HIV cawwi kinni',
        'Rooli oksijiini dhiig fanah gexsi',
        'HIV Kee AIDSih baritto kee qokol',
        'Gersi geyte way sissik madaali gey',
      ],
      'Somali': [
        'Sambab caafimaad qaba',
        'Sambab sigaarku waxyeelleeyay',
        'HIV iyo AIDS',
        'HIV waa fayras',
        'Sambabadu waxay ogsijiinta geliyaan dhiigga',
        'Wacyigelinta iyo taageerada HIV iyo AIDS',
        'Baaritaanka la sameeyo wax yar ka dib soo-gaadhista',
      ],
    };

    for (final entry in localizedContent.entries) {
      SharedPreferences.setMockInitialValues({
        'misrak_chora_language': entry.key,
      });

      await tester.pumpWidget(MisrakChoraApp(key: ValueKey(entry.key)));
      await tester.pumpAndSettle();
      await tester.tap(
        find.text(AppLanguages.label(entry.key, 'offline_guide')),
      );
      await tester.pumpAndSettle();

      expect(find.text(entry.value[0]), findsOneWidget);
      expect(find.text(entry.value[1]), findsOneWidget);
      expect(find.textContaining(entry.value[4]), findsOneWidget);
      if (entry.key != 'አማርኛ') {
        expect(find.text('ጤናማ ሳንባ'), findsNothing);
        expect(find.text('በሲጋራ የተጎዳ ሳንባ'), findsNothing);
      }

      await tester.tap(find.text(entry.value[2]));
      await tester.pumpAndSettle();
      expect(find.text(entry.value[2]), findsNWidgets(2));
      expect(find.textContaining(entry.value[3]), findsOneWidget);
      expect(find.text(entry.value[5]), findsOneWidget);
      expect(find.textContaining(entry.value[6]), findsOneWidget);
      expect(
        find.byWidgetPredicate((widget) {
          if (widget is Image) {
            final image = widget.image;
            return image is AssetImage &&
                image.assetName == 'assets/hiv_aids.png';
          }
          return false;
        }),
        findsOneWidget,
      );

      if (entry.key == 'አማርኛ') {
        for (final englishTerm in [
          'Lungs',
          'Respiratory Tract',
          'Liver',
          'Kidneys',
          'Smoking-Related Diseases',
          'Alcohol-Related Diseases',
          'HIV',
          'AIDS',
          'STIs',
          'Fever & Infection',
          'Hypertension',
          'Diabetes Mellitus',
          'Brain Bleed',
          'Cardiac Arrest',
        ]) {
          expect(find.textContaining(englishTerm), findsNothing);
        }
      } else {
        expect(find.textContaining('ኤችአይቪ የሰውነትን'), findsNothing);
      }
    }
  });

  testWidgets('app and handbook language preferences stay independent', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({'misrak_chora_language': 'አማርኛ'});

    await tester.pumpWidget(const MisrakChoraApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text(AppLanguages.label('አማርኛ', 'offline_guide')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('English').last);
    await tester.pumpAndSettle();

    expect(
      find.text(AppLanguages.label('አማርኛ', 'chat_history')),
      findsOneWidget,
    );
    expect(find.text('Healthy lungs'), findsOneWidget);

    final appLanguageDropdown = find.byWidgetPredicate(
      (widget) => widget is DropdownButton<String> && widget.value == 'አማርኛ',
    );
    await tester.tap(appLanguageDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Somali').last);
    await tester.pumpAndSettle();

    expect(
      find.text(AppLanguages.label('Somali', 'chat_history')),
      findsOneWidget,
    );
    expect(find.text('Healthy lungs'), findsOneWidget);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('misrak_chora_app_language'), 'Somali');
    expect(preferences.getString('misrak_chora_handbook_language'), 'English');

    await tester.pumpWidget(const MisrakChoraApp(key: ValueKey('restarted')));
    await tester.pumpAndSettle();
    expect(
      find.text(AppLanguages.label('Somali', 'chat_history')),
      findsOneWidget,
    );

    await tester.tap(find.text(AppLanguages.label('Somali', 'offline_guide')));
    await tester.pumpAndSettle();
    expect(find.text('Healthy lungs'), findsOneWidget);
  });
}
