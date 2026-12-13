import 'dart:convert';

import 'package:http/http.dart' as http;

class ConsultationApiException implements Exception {
  const ConsultationApiException(this.code, [this.statusCode]);

  final String code;
  final int? statusCode;

  @override
  String toString() =>
      'ConsultationApiException($code${statusCode == null ? '' : ', HTTP $statusCode'})';
}

class DoctorConsultationsApi {
  DoctorConsultationsApi({http.Client? client})
    : _client = client ?? http.Client();

  static const String _baseUrl = String.fromEnvironment(
    'CONSULTATION_API_BASE_URL',
    defaultValue: 'https://misrak-chora-backend.onrender.com',
  );

  final http.Client _client;

  void close() => _client.close();

  Future<Map<String, dynamic>> createConsultation({
    required String idToken,
    required String departmentId,
    required String type,
    required String message,
    String preferredTime = '',
  }) => _send(
    'POST',
    '/api/consultations',
    idToken: idToken,
    body: {
      'departmentId': departmentId,
      'type': type,
      'message': message,
      'preferredTime': preferredTime,
    },
  );

  Future<Map<String, dynamic>> submitPatientEligibility({
    required String idToken,
    required String category,
    required String formLanguage,
    required Map<String, Object?> patientData,
    String? paymentReference,
  }) => _send(
    'POST',
    '/api/patient/eligibility',
    idToken: idToken,
    body: {
      'category': category,
      'formLanguage': formLanguage,
      'patientData': patientData,
      'paymentReference': ?paymentReference,
    },
  );

  Future<Map<String, dynamic>> lookupPatientCard({
    required String idToken,
    required String category,
    required String cardNumber,
  }) => _send(
    'POST',
    '/api/patient/card-lookup',
    idToken: idToken,
    body: {'category': category, 'cardNumber': cardNumber},
  );

  Future<Map<String, dynamic>> getPatientEligibilityStatus({
    required String idToken,
  }) => _send('GET', '/api/patient/eligibility/status', idToken: idToken);

  Future<List<Map<String, dynamic>>> getOpdOptions({
    required String idToken,
  }) async {
    final result = await _send(
      'GET',
      '/api/patient/opd-options',
      idToken: idToken,
    );
    final options = result['options'];
    if (options is! List) {
      throw const FormatException('Invalid OPD options response');
    }
    return options.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> getSession({required String idToken}) =>
      _send('GET', '/api/session', idToken: idToken);

  Future<Map<String, dynamic>> changeDoctorPassword({
    required String idToken,
    required String newPassword,
  }) => _send(
    'POST',
    '/api/doctor/change-password',
    idToken: idToken,
    body: {'newPassword': newPassword},
  );

  Future<Map<String, dynamic>> updateConsultationStatus({
    required String idToken,
    required String consultationId,
    required String status,
    String scheduledFor = '',
  }) => _send(
    'PATCH',
    '/api/doctor/consultations/$consultationId/status',
    idToken: idToken,
    body: {'status': status, 'scheduledFor': scheduledFor},
  );

  Future<List<Map<String, dynamic>>> getDoctors({
    required String idToken,
  }) async {
    final result = await _send('GET', '/api/ict/doctors', idToken: idToken);
    final doctors = result['doctors'];
    if (doctors is! List) {
      throw const FormatException('Invalid doctors response');
    }
    return doctors.whereType<Map<String, dynamic>>().toList();
  }

  Future<void> refreshDoctorClaims({
    required String idToken,
    required String doctorUid,
  }) async {
    await _send(
      'POST',
      '/api/ict/doctors/${Uri.encodeComponent(doctorUid)}/refresh-claims',
      idToken: idToken,
      body: const {},
    );
  }

  Future<Map<String, dynamic>> createDoctor({
    required String idToken,
    required String username,
    required String temporaryPassword,
    required String displayName,
    required String licenseNumber,
    required String specialty,
  }) => _send(
    'POST',
    '/api/ict/doctors',
    idToken: idToken,
    body: {
      'username': username,
      'temporaryPassword': temporaryPassword,
      'displayName': displayName,
      'licenseNumber': licenseNumber,
      'specialty': specialty,
    },
  );

  Future<List<Map<String, dynamic>>> getDepartments({
    required String idToken,
  }) async {
    final result = await _send('GET', '/api/ict/departments', idToken: idToken);
    final departments = result['departments'];
    if (departments is! List) {
      throw const FormatException('Invalid departments response');
    }
    return departments.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createDepartment({
    required String idToken,
    required String id,
    required String nameEn,
    required String nameAm,
    required String descriptionEn,
    required String descriptionAm,
    required String locationEn,
    required String locationAm,
  }) => _send(
    'POST',
    '/api/ict/departments',
    idToken: idToken,
    body: {
      'id': id,
      'name_en': nameEn,
      'name_am': nameAm,
      'description_en': descriptionEn,
      'description_am': descriptionAm,
      'location_en': locationEn,
      'location_am': locationAm,
      'active': true,
    },
  );

  Future<Map<String, dynamic>> updateDepartment({
    required String idToken,
    required String id,
    required String nameEn,
    required String nameAm,
    required String descriptionEn,
    required String descriptionAm,
    required String locationEn,
    required String locationAm,
    required bool active,
  }) => _send(
    'PATCH',
    '/api/ict/departments/${Uri.encodeComponent(id)}',
    idToken: idToken,
    body: {
      'name_en': nameEn,
      'name_am': nameAm,
      'description_en': descriptionEn,
      'description_am': descriptionAm,
      'location_en': locationEn,
      'location_am': locationAm,
      'active': active,
    },
  );

  Future<List<Map<String, dynamic>>> getConsultationRequests({
    required String idToken,
    String status = 'pending',
    bool staffReview = false,
  }) async {
    final result = await _send(
      'GET',
      '${staffReview ? '/api/staff' : '/api/ict'}/consultation-requests'
          '?status=${Uri.encodeQueryComponent(status)}',
      idToken: idToken,
    );
    final requests = result['requests'];
    if (requests is! List) {
      throw const FormatException('Invalid consultation requests response');
    }
    return requests.whereType<Map<String, dynamic>>().toList();
  }

  Future<void> reviewConsultationRequest({
    required String idToken,
    required String requestId,
    required String status,
    bool staffReview = false,
  }) async {
    await _send(
      'PATCH',
      '${staffReview ? '/api/staff' : '/api/ict'}/consultation-requests/'
          '${Uri.encodeComponent(requestId)}',
      idToken: idToken,
      body: {'status': status},
    );
  }

  Future<List<Map<String, dynamic>>> getUnitUsers({
    required String idToken,
    required String role,
  }) async {
    final result = await _send(
      'GET',
      '/api/ict/unit-roles?role=${Uri.encodeQueryComponent(role)}',
      idToken: idToken,
    );
    final users = result['users'];
    if (users is! List) {
      throw const FormatException('Invalid unit users response');
    }
    return users.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> setUnitRole({
    required String idToken,
    required String email,
    required String role,
    required bool enabled,
    String? password,
  }) => _send(
    'POST',
    '/api/ict/unit-roles',
    idToken: idToken,
    body: {
      'email': email,
      'role': role,
      'enabled': enabled,
      'password': ?password,
    },
  );

  Future<List<Map<String, dynamic>>> getOrderAssignees({
    required String idToken,
    required String unit,
  }) async {
    final result = await _send(
      'GET',
      '/api/doctor/unit-users?unit=${Uri.encodeQueryComponent(unit)}',
      idToken: idToken,
    );
    final users = result['users'];
    if (users is! List) {
      throw const FormatException('Invalid order assignees response');
    }
    return users.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> createUnitOrder({
    required String idToken,
    required String consultationId,
    required String unit,
    required String assignedUid,
    required Map<String, Object?> details,
  }) => _send(
    'POST',
    '/api/doctor/unit-orders',
    idToken: idToken,
    body: {
      'consultationId': consultationId,
      'unit': unit,
      'assignedUid': assignedUid,
      'details': details,
    },
  );

  Future<List<Map<String, dynamic>>> getDoctorUnitOrders({
    required String idToken,
    required String consultationId,
  }) async {
    final result = await _send(
      'GET',
      '/api/doctor/unit-orders'
          '?consultationId=${Uri.encodeQueryComponent(consultationId)}',
      idToken: idToken,
    );
    final orders = result['orders'];
    if (orders is! List) {
      throw const FormatException('Invalid doctor unit orders response');
    }
    return orders.whereType<Map<String, dynamic>>().toList();
  }

  Future<List<Map<String, dynamic>>> getPaymentVerifications({
    required String idToken,
  }) async {
    final result = await _send(
      'GET',
      '/api/finance/payment-verifications',
      idToken: idToken,
    );
    final verifications = result['verifications'];
    if (verifications is! List) {
      throw const FormatException('Invalid payment verifications response');
    }
    return verifications.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> reviewPaymentVerification({
    required String idToken,
    required String requestId,
    required num? amount,
    required String status,
  }) => _send(
    'PATCH',
    '/api/finance/payment-verifications/'
        '${Uri.encodeComponent(requestId)}',
    idToken: idToken,
    body: {'amount': amount, 'status': status},
  );

  Future<void> registerFinanceInstallation({
    required String idToken,
    required String fid,
  }) async {
    await _send(
      'POST',
      '/api/finance/notifications/installation',
      idToken: idToken,
      body: {'fid': fid},
    );
  }

  Future<void> unregisterFinanceInstallation({
    required String idToken,
    required String fid,
  }) async {
    await _send(
      'DELETE',
      '/api/finance/notifications/installation',
      idToken: idToken,
      body: {'fid': fid},
    );
  }

  Future<List<Map<String, dynamic>>> getAssignedUnitOrders({
    required String idToken,
    required String unit,
  }) async {
    final result = await _send(
      'GET',
      '/api/unit/orders?unit=${Uri.encodeQueryComponent(unit)}',
      idToken: idToken,
    );
    final orders = result['orders'];
    if (orders is! List) {
      throw const FormatException('Invalid assigned orders response');
    }
    return orders.whereType<Map<String, dynamic>>().toList();
  }

  Future<Map<String, dynamic>> setStaffClaim({
    required String idToken,
    required String email,
    required bool enabled,
  }) => _send(
    'POST',
    '/api/ict/staff-claims',
    idToken: idToken,
    body: {'email': email, 'enabled': enabled},
  );

  Future<void> deactivateDoctor({
    required String idToken,
    required String doctorUid,
  }) async {
    await _send(
      'POST',
      '/api/ict/doctors/$doctorUid/deactivate',
      idToken: idToken,
      body: const {},
    );
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    required String idToken,
    Map<String, Object?>? body,
  }) async {
    final uri = Uri.parse('$_baseUrl$path');
    final headers = <String, String>{
      'Authorization': 'Bearer $idToken',
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
    };
    final response = switch (method) {
      'GET' => await _client.get(uri, headers: headers),
      'POST' => await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      ),
      'DELETE' => await _client.delete(
        uri,
        headers: headers,
        body: jsonEncode(body),
      ),
      'PATCH' => await _client.patch(
        uri,
        headers: headers,
        body: jsonEncode(body),
      ),
      _ => throw ArgumentError.value(method, 'method'),
    };

    Map<String, dynamic> decoded;
    try {
      final json = jsonDecode(response.body);
      if (json is! Map<String, dynamic>) {
        throw const FormatException('Invalid consultation API response');
      }
      decoded = json;
    } on FormatException {
      throw ConsultationApiException(
        'invalid_api_response',
        response.statusCode,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final code = decoded['error'];
      throw ConsultationApiException(
        code is String ? code : 'consultation_api_error',
        response.statusCode,
      );
    }
    return decoded;
  }
}
