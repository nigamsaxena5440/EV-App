import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/charging_models.dart';
import 'mock_charging_api_service.dart';

class ChargingApiService {
  /// ============================================================
  /// CONFIGURATION
  /// ============================================================

  // Android Emulator:
  // http://10.0.2.2:5000
  //
  // Physical Android device:
  // http://YOUR-PC-IP:5000
  //
  // Example:
  // http://192.168.1.10:5000

  final String baseUrl;

  /// true  = Mock/Test API
  /// false = Real/Test Backend API
  final bool useMockApi;

  final MockChargingApiService _mockApi;

  ChargingApiService({
    this.baseUrl = 'http://10.0.2.2:5000',
    this.useMockApi = true,
    MockChargingApiService? mockApi,
  }) : _mockApi =
      mockApi ?? MockChargingApiService.instance;

  /// ============================================================
  /// GET CHARGING STATIONS
  /// ============================================================

  Future<List<ChargingStation>> getStations() async {
    // ------------------------------------------------------------
    // MOCK API
    // ------------------------------------------------------------

    if (useMockApi) {
      debugPrint('Using MOCK API -> getStations()');

      return _mockApi.getStations();
    }

    // ------------------------------------------------------------
    // REAL API
    // ------------------------------------------------------------

    final url = Uri.parse(
      '$baseUrl/api/charging-stations',
    );

    debugPrint('======================================');
    debugPrint('GET STATIONS API');
    debugPrint('URL: $url');

    try {
      final response = await http
          .get(url)
          .timeout(
        const Duration(seconds: 10),
      );

      debugPrint(
        'STATUS CODE: ${response.statusCode}',
      );

      debugPrint(
        'RESPONSE: ${response.body}',
      );

      _ensureSuccess(response);

      final body =
      jsonDecode(response.body) as Map<String, dynamic>;

      final list =
      (body['data'] as List<dynamic>? ?? []);

      return list
          .map(
            (e) => ChargingStation.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList();
    } catch (e, stackTrace) {
      debugPrint(
        'GET STATIONS ERROR: $e',
      );

      debugPrint(
        'STACK TRACE: $stackTrace',
      );

      rethrow;
    }
  }

  Future<ChargingSession?> getActiveSession() async {
    if (useMockApi) {
      return _mockApi.getActiveSession();
    }

    return null;
  }

  /// ============================================================
  /// GET STATION DETAILS
  /// ============================================================

  Future<ChargingStation> getStation(
      String stationId,
      ) async {
    // ------------------------------------------------------------
    // MOCK API
    // ------------------------------------------------------------

    if (useMockApi) {
      debugPrint(
        'Using MOCK API -> getStation($stationId)',
      );

      return _mockApi.getStationDetails(
        stationId,
      );
    }

    // ------------------------------------------------------------
    // REAL API
    // ------------------------------------------------------------

    final url = Uri.parse(
      '$baseUrl/api/charging-stations/$stationId',
    );

    debugPrint(
      'GET STATION DETAILS URL: $url',
    );

    try {
      final response = await http
          .get(url)
          .timeout(
        const Duration(seconds: 10),
      );

      debugPrint(
        'STATUS CODE: ${response.statusCode}',
      );

      debugPrint(
        'RESPONSE: ${response.body}',
      );

      _ensureSuccess(response);

      final body =
      jsonDecode(response.body) as Map<String, dynamic>;

      return ChargingStation.fromJson(
        Map<String, dynamic>.from(
          body['data'],
        ),
      );
    } catch (e, stackTrace) {
      debugPrint(
        'GET STATION ERROR: $e',
      );

      debugPrint(
        'STACK TRACE: $stackTrace',
      );

      rethrow;
    }
  }

  /// ============================================================
  /// START CHARGING
  /// ============================================================

  Future<String> startCharging({
    required String stationId,
    required String chargerId,
    required int connectorId,
    required String userId,
  }) async {
    // ------------------------------------------------------------
    // MOCK API
    // ------------------------------------------------------------

    if (useMockApi) {
      debugPrint(
        'Using MOCK API -> startCharging()',
      );

      return _mockApi.startCharging(
        stationId: stationId,
        chargerId: chargerId,
        connectorId: connectorId,
        userId: userId,
      );
    }

    // ------------------------------------------------------------
    // REAL API
    // ------------------------------------------------------------

    final url = Uri.parse(
      '$baseUrl/api/charging/start',
    );

    debugPrint(
      'START CHARGING URL: $url',
    );

    final requestBody = {
      'stationId': stationId,
      'chargerId': chargerId,
      'connectorId': connectorId,
      'userId': userId,
    };

    debugPrint(
      'START REQUEST: ${jsonEncode(requestBody)}',
    );

    try {
      final response = await http
          .post(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(
          requestBody,
        ),
      )
          .timeout(
        const Duration(seconds: 10),
      );

      debugPrint(
        'STATUS CODE: ${response.statusCode}',
      );

      debugPrint(
        'RESPONSE: ${response.body}',
      );

      _ensureSuccess(response);

      final body =
      jsonDecode(response.body) as Map<String, dynamic>;

      final data =
      Map<String, dynamic>.from(
        body['data'],
      );

      return data['sessionId'].toString();
    } catch (e, stackTrace) {
      debugPrint(
        'START CHARGING ERROR: $e',
      );

      debugPrint(
        'STACK TRACE: $stackTrace',
      );

      rethrow;
    }
  }

  /// ============================================================
  /// GET LIVE SESSION STATUS
  /// ============================================================

  Future<ChargingSession> getSessionStatus(
      String sessionId,
      ) async {
    // ------------------------------------------------------------
    // MOCK API
    // ------------------------------------------------------------

    if (useMockApi) {
      debugPrint(
        'Using MOCK API -> getSessionStatus($sessionId)',
      );

      return _mockApi.getSessionStatus(
        sessionId,
      );
    }

    // ------------------------------------------------------------
    // REAL API
    // ------------------------------------------------------------

    final url = Uri.parse(
      '$baseUrl/api/charging/$sessionId/status',
    );

    try {
      final response = await http
          .get(url)
          .timeout(
        const Duration(seconds: 10),
      );

      debugPrint(
        'SESSION STATUS CODE: ${response.statusCode}',
      );

      debugPrint(
        'SESSION RESPONSE: ${response.body}',
      );

      _ensureSuccess(response);

      final body =
      jsonDecode(response.body) as Map<String, dynamic>;

      return ChargingSession.fromJson(
        Map<String, dynamic>.from(
          body['data'],
        ),
      );
    } catch (e, stackTrace) {
      debugPrint(
        'SESSION STATUS ERROR: $e',
      );

      debugPrint(
        'STACK TRACE: $stackTrace',
      );

      rethrow;
    }
  }

  /// ============================================================
  /// STOP CHARGING
  /// ============================================================

  Future<void> stopCharging(
      String sessionId,
      ) async {
    // ------------------------------------------------------------
    // MOCK API
    // ------------------------------------------------------------

    if (useMockApi) {
      debugPrint(
        'Using MOCK API -> stopCharging($sessionId)',
      );

      return _mockApi.stopCharging(
        sessionId,
      );
    }

    // ------------------------------------------------------------
    // REAL API
    // ------------------------------------------------------------

    final url = Uri.parse(
      '$baseUrl/api/charging/$sessionId/stop',
    );

    debugPrint(
      'STOP CHARGING URL: $url',
    );

    try {
      final response = await http
          .post(url)
          .timeout(
        const Duration(seconds: 10),
      );

      debugPrint(
        'STOP STATUS CODE: ${response.statusCode}',
      );

      debugPrint(
        'STOP RESPONSE: ${response.body}',
      );

      _ensureSuccess(response);
    } catch (e, stackTrace) {
      debugPrint(
        'STOP CHARGING ERROR: $e',
      );

      debugPrint(
        'STACK TRACE: $stackTrace',
      );

      rethrow;
    }
  }

  /// ============================================================
  /// GET CHARGING HISTORY
  /// ============================================================

  Future<List<ChargingSession>> getChargingHistory() async {
    // ------------------------------------------------------------
    // MOCK API
    // ------------------------------------------------------------

    if (useMockApi) {
      debugPrint(
        'Using MOCK API -> getChargingHistory()',
      );

      return _mockApi.getChargingHistory();
    }

    // ------------------------------------------------------------
    // REAL API
    // ------------------------------------------------------------

    final url = Uri.parse(
      '$baseUrl/api/charging/history',
    );

    try {
      final response = await http
          .get(url)
          .timeout(
        const Duration(seconds: 10),
      );

      debugPrint(
        'HISTORY STATUS CODE: ${response.statusCode}',
      );

      debugPrint(
        'HISTORY RESPONSE: ${response.body}',
      );

      _ensureSuccess(response);

      final body =
      jsonDecode(response.body) as Map<String, dynamic>;

      final list =
      (body['data'] as List<dynamic>? ?? []);

      return list
          .map(
            (e) => ChargingSession.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList();
    } catch (e, stackTrace) {
      debugPrint(
        'HISTORY ERROR: $e',
      );

      debugPrint(
        'STACK TRACE: $stackTrace',
      );

      rethrow;
    }
  }

  Future<void> markSessionPaid({
    required String sessionId,
    required String paymentMethod,
    required String paymentId,
  }) async {
    if (useMockApi) {
      return _mockApi.markSessionPaid(
        sessionId: sessionId,
        paymentMethod: paymentMethod,
        paymentId: paymentId,
      );
    }

    // Real API later
  }

  /// ============================================================
  /// COMMON API RESPONSE VALIDATION
  /// ============================================================

  void _ensureSuccess(
      http.Response response,
      ) {
    if (response.statusCode < 200 ||
        response.statusCode >= 300) {
      throw Exception(
        'API Error ${response.statusCode}: '
            '${response.body}',
      );
    }
  }
}