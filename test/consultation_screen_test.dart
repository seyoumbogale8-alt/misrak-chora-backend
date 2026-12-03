import 'dart:convert';

import 'package:east_command_hospital_ai/screens/consultation_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  testWidgets('keeps submissions unavailable when backend intake is disabled', (
    tester,
  ) async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'intake_enabled': false,
          'private_wing_enabled': false,
          'payment_instructions': '',
          'hospital_phone': '0252115095',
        }),
        200,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ConsultationScreen(
          apiBaseUrl: 'https://example.test',
          httpClient: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Call 0252115095'), findsOneWidget);
    expect(
      find.textContaining('Online requests are not enabled yet'),
      findsOneWidget,
    );
    expect(find.text('ጥያቄ ላክ / Submit request'), findsNothing);
  });

  testWidgets('shows the request form when backend intake is enabled', (
    tester,
  ) async {
    final client = MockClient(
      (_) async => http.Response(
        jsonEncode({
          'intake_enabled': true,
          'private_wing_enabled': false,
          'payment_instructions': '',
          'hospital_phone': '0252115095',
        }),
        200,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ConsultationScreen(
          apiBaseUrl: 'https://example.test',
          httpClient: client,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('ሙሉ ስም / Full name'), findsOneWidget);
    expect(find.text('ID / Card Number (required)'), findsOneWidget);
    expect(find.text('ጥያቄ ላክ / Submit request'), findsOneWidget);
  });
}
