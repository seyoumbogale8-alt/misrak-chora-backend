import 'dart:convert';

import 'package:east_command_hospital_ai/services/doctor_consultations_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('patient eligibility preserves backend error and HTTP status', () async {
    final api = DoctorConsultationsApi(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'error': 'patient_registration_failed'}),
          500,
        ),
      ),
    );

    await expectLater(
      api.submitPatientEligibility(
        idToken: 'test-token',
        category: 'private_patient',
        formLanguage: 'am',
        patientData: const {},
        paymentReference: 'TX-123',
      ),
      throwsA(
        isA<ConsultationApiException>()
            .having(
              (error) => error.code,
              'code',
              'patient_registration_failed',
            )
            .having((error) => error.statusCode, 'statusCode', 500),
      ),
    );
  });

  test(
    'patient eligibility reports invalid server responses with status',
    () async {
      final api = DoctorConsultationsApi(
        client: MockClient(
          (_) async => http.Response('<html>Bad gateway</html>', 502),
        ),
      );

      await expectLater(
        api.submitPatientEligibility(
          idToken: 'test-token',
          category: 'private_patient',
          formLanguage: 'am',
          patientData: const {},
          paymentReference: 'TX-123',
        ),
        throwsA(
          isA<ConsultationApiException>()
              .having((error) => error.code, 'code', 'invalid_api_response')
              .having((error) => error.statusCode, 'statusCode', 502),
        ),
      );
    },
  );
}
