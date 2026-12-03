// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:east_command_hospital_ai/main.dart';

void main() {
  testWidgets(
    'Misrak Chora requires Google sign-in and keeps the call option',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MisrakChoraApp(authStateChanges: Stream<User?>.value(null)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Misrak Chora - የምስራቅ ጮራ'), findsOneWidget);
      expect(find.text('Continue with Google / በGoogle ይግቡ'), findsOneWidget);
      expect(find.text('Call 0252115095'), findsOneWidget);
    },
  );
}
