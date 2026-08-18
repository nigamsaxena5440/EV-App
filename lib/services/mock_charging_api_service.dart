import 'package:flutter/cupertino.dart';

import '../models/charging_models.dart';

class MockChargingApiService {
  MockChargingApiService._internal();

  static final MockChargingApiService instance =
  MockChargingApiService._internal();

  factory MockChargingApiService() {
    return instance;
  }

  String _chargingStatus = 'Available';
  bool _charging = false;
  String? _activeSessionId;
  String _activeStationName = '';

  double _energyKwh = 0;

  int _activeConnectorId = 0;
  String _activeStationId = '';
  String _activeConnectorType = '';
  double _activePricePerKwh = 18;
  double _activePowerKw = 0;

  final double _powerKw = 42.6;
  final double _voltage = 398;
  final double _current = 107;
  final double _pricePerKwh = 18;

  final List<ChargingSession> _history = [];

  String _getConnectorStatus(
      String stationId,
      int connectorId,
      String defaultStatus,
      ) {
    if (stationId == _activeStationId &&
        connectorId == _activeConnectorId) {
      switch (_chargingStatus) {
        case 'Preparing':
          return 'Preparing';

        case 'Charging':
          return 'Charging';

        case 'Finishing':
          return 'Finishing';

        case 'Available':
          return 'Available';
      }
    }

    return defaultStatus;
  }


  // ============================================================
  // GET STATIONS
  // ============================================================

  Future<List<ChargingStation>> getStations() async {
    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    return [
      _station(
        id: 'ST001',
        name: 'City Center EV Hub',
        address: 'Connaught Place, Delhi',
        status: 'Available',
        latitude: 28.6315,
        longitude: 77.2167,
        connectors: [
          Connector(
            connectorId: 1,
            type: 'CCS2',
            powerKw: 60,
            pricePerKwh: 18,
            status: 'Available',
          ),
          Connector(
            connectorId: 2,
            type: 'CCS2',
            powerKw: 120,
            pricePerKwh: 20,
            status: 'Busy',
          ),
          Connector(
            connectorId: 3,
            type: 'Type 2',
            powerKw: 22,
            pricePerKwh: 12,
            status: 'Available',
          ),
        ],
      ),

      _station(
        id: 'ST002',
        name: 'Metro Mall Charging',
        address: 'Saket, Delhi',
        status: 'Charging',
        latitude: 28.5244,
        longitude: 77.2066,
        connectors: [
          Connector(
            connectorId: 1,
            type: 'CCS2',
            powerKw: 120,
            pricePerKwh: 20,
            status: 'Charging',
          ),
          Connector(
            connectorId: 2,
            type: 'CCS2',
            powerKw: 60,
            pricePerKwh: 18,
            status: 'Available',
          ),
        ],
      ),

      _station(
        id: 'ST003',
        name: 'Green Park EV Point',
        address: 'Green Park, Delhi',
        status: 'Available',
        latitude: 28.5587,
        longitude: 77.2066,
        connectors: [
          Connector(
            connectorId: 1,
            type: 'Type 2',
            powerKw: 22,
            pricePerKwh: 12,
            status: 'Available',
          ),
        ],
      ),

      _station(
        id: 'ST004',
        name: 'Highway Fast Charge',
        address: 'Gurgaon Expressway',
        status: 'Offline',
        latitude: 28.4595,
        longitude: 77.0266,
        connectors: [
          Connector(
            connectorId: 1,
            type: 'CCS2',
            powerKw: 60,
            pricePerKwh: 19,
            status: 'Unavailable',
          ),
          Connector(
            connectorId: 2,
            type: 'CCS2',
            powerKw: 120,
            pricePerKwh: 22,
            status: 'Unavailable',
          ),
        ],
      ),

      _station(
        id: 'ST005',
        name: 'Airport EV Station',
        address: 'IGI Airport, Delhi',
        status: 'Available',
        latitude: 28.5562,
        longitude: 77.1000,
        connectors: [
          Connector(
            connectorId: 1,
            type: 'CCS2',
            powerKw: 30,
            pricePerKwh: 16,
            status: 'Available',
          ),
          Connector(
            connectorId: 2,
            type: 'Type 2',
            powerKw: 22,
            pricePerKwh: 12,
            status: 'Busy',
          ),
        ],
      ),

      _station(
        id: 'ST006',
        name: 'City Walk EV Point',
        address: 'Rajouri Garden, Delhi',
        status: 'Available',
        latitude: 28.6415,
        longitude: 77.1226,
        connectors: [
          Connector(
            connectorId: 1,
            type: 'Type 2',
            powerKw: 11,
            pricePerKwh: 10,
            status: 'Available',
          ),
        ],
      ),

      _station(
        id: 'ST007',
        name: 'Super Fast EV Hub',
        address: 'Noida Sector 18',
        status: 'Charging',
        latitude: 28.5708,
        longitude: 77.3260,
        connectors: [
          Connector(
            connectorId: 1,
            type: 'CCS2',
            powerKw: 180,
            pricePerKwh: 24,
            status: 'Charging',
          ),
          Connector(
            connectorId: 2,
            type: 'CCS2',
            powerKw: 120,
            pricePerKwh: 22,
            status: 'Available',
          ),
          Connector(
            connectorId: 3,
            type: 'CCS2',
            powerKw: 60,
            pricePerKwh: 18,
            status: 'Busy',
          ),
        ],
      ),

      _station(
        id: 'ST008',
        name: 'Express EV Station',
        address: 'Dwarka, Delhi',
        status: 'Available',
        latitude: 28.5921,
        longitude: 77.0460,
        connectors: [
          Connector(
            connectorId: 1,
            type: 'CCS2',
            powerKw: 50,
            pricePerKwh: 17,
            status: 'Available',
          ),
          Connector(
            connectorId: 2,
            type: 'Type 2',
            powerKw: 22,
            pricePerKwh: 12,
            status: 'Available',
          ),
        ],
      ),
    ];
  }

  // ============================================================
  // GET STATION DETAILS
  // ============================================================

  Future<ChargingStation> getStationDetails(
      String stationId,
      ) async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    final stations = await getStations();

    return stations.firstWhere(
          (station) => station.stationId == stationId,
      orElse: () => stations.first,
    );
  }

  // ============================================================
  // STATION
  // ============================================================

  ChargingStation _station({
    required String id,
    required String name,
    required String address,
    required String status,
    required double latitude,
    required double longitude,
    required List<Connector> connectors,
  }) {
    final dynamicStationStatus =
    id == _activeStationId
        ? _chargingStatus
        : status;

    return ChargingStation(
      stationId: id,
      stationName: name,
      address: address,
      latitude: latitude,
      longitude: longitude,
      status: dynamicStationStatus,
      connectors: connectors.map((connector) {
        return Connector(
          connectorId: connector.connectorId,
          type: connector.type,
          powerKw: connector.powerKw,
          pricePerKwh: connector.pricePerKwh,
          status: _getConnectorStatus(
            id,
            connector.connectorId,
            connector.status,
          ),
        );
      }).toList(),
    );
  }

  // ============================================================
  // START CHARGING
  // ============================================================

  Future<String> startCharging({
    required String stationId,
    required String chargerId,
    required int connectorId,
    required String userId,
  }) async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    final stations = await getStations();

    final station = stations.firstWhere(
          (s) => s.stationId == stationId,
      orElse: () => stations.first,
    );

    final connector = station.connectors.firstWhere(
          (c) => c.connectorId == connectorId,
      orElse: () => station.connectors.first,
    );

    _activeConnectorId = connector.connectorId;
    _activeStationId = station.stationId;
    _activeStationName = station.stationName;
    _activeConnectorType = connector.type;
    _activePricePerKwh = connector.pricePerKwh;
    _activePowerKw = connector.powerKw;

    _energyKwh = 0;

    // OCPP-like state
    _chargingStatus = 'Preparing';

    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    _chargingStatus = 'Charging';

    // return 'MOCK-SESSION-${DateTime.now().millisecondsSinceEpoch}';

    final sessionId =
        'MOCK-SESSION-${DateTime.now().millisecondsSinceEpoch}';

    _activeSessionId = sessionId;

    return sessionId;
  }


  // ============================================================
  // LIVE SESSION
  // ============================================================

  Future<ChargingSession> getSessionStatus(
      String sessionId,
      ) async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    if (_chargingStatus == 'Charging') {
      _energyKwh += 0.25;
    }

    final amount =
        _energyKwh * _activePricePerKwh;

    return ChargingSession(
      sessionId: sessionId,
      stationId: _activeStationId,
      stationName:
      _activeStationName,
      chargerId: 'TEST-CHARGER-001',
      connectorId: _activeConnectorId,
      connectorType: _activeConnectorType,
      transactionId: 1001,
      status: _chargingStatus,
      energyKwh: _energyKwh,
      powerKw: _activePowerKw,
      voltage: _voltage,
      current: _current,
      pricePerKwh: _activePricePerKwh,
      amount: amount,
      startedAtUtc: DateTime.now().subtract(
        const Duration(minutes: 5),
      ),
      stoppedAtUtc:
      _chargingStatus == 'Completed'
          ? DateTime.now()
          : null,
      paymentStatus: 'UNPAID',
      paymentMethod: '',
      paymentId: '',
    );
  }

  // ============================================================
  // STOP CHARGING
  // ============================================================

  Future<void> stopCharging(
      String sessionId,
      ) async {
    // Immediately show Finishing state
    _chargingStatus = 'Finishing';

    // Give the UI time to receive Finishing status
    await Future.delayed(
      const Duration(seconds: 2),
    );

    final finalAmount =
        _energyKwh * _activePricePerKwh;

    final session = ChargingSession(
      sessionId: sessionId,
      stationId: _activeStationId,
      stationName: _activeStationName,
      chargerId: 'TEST-CHARGER-001',
      connectorId: _activeConnectorId,
      connectorType: _activeConnectorType,
      transactionId: 1001,
      status: 'Completed',
      energyKwh: _energyKwh,
      powerKw: _activePowerKw,
      voltage: _voltage,
      current: _current,
      pricePerKwh: _activePricePerKwh,
      amount: finalAmount,
      startedAtUtc: DateTime.now().subtract(
        const Duration(minutes: 5),
      ),
      stoppedAtUtc: DateTime.now(),
      paymentStatus: 'UNPAID',
      paymentMethod: '',
      paymentId: '',
    );

    _history.add(session);

    _chargingStatus = 'Completed';

    _activeSessionId = null;

    print(
      'Connector $_activeConnectorId returned to Available',
    );

    print(
      'HISTORY COUNT: ${_history.length}',
    );
  }

  // ============================================================
  // HISTORY
  // ============================================================

  Future<ChargingSession?> getActiveSession() async {
    if (_activeSessionId == null) {
      return null;
    }

    final session = await getSessionStatus(
      _activeSessionId!,
    );

    if (session.status == 'Completed') {
      _activeSessionId = null;
      return null;
    }

    return session;
  }

  Future<List<ChargingSession>> getChargingHistory() async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    print(
      'HISTORY COUNT ON LOAD: ${_history.length}',
    );

    return List<ChargingSession>.from(
      _history.reversed,
    );
  }

  Future<void> markSessionPaid({
    required String sessionId,
    required String paymentMethod,
    required String paymentId,
  }) async {
    final index = _history.indexWhere(
          (session) => session.sessionId == sessionId,
    );

    if (index == -1) {
      return;
    }

    final oldSession = _history[index];

    _history[index] = ChargingSession(
      sessionId: oldSession.sessionId,
      stationId: oldSession.stationId,
      stationName: oldSession.stationName,
      chargerId: oldSession.chargerId,
      connectorId: oldSession.connectorId,
      connectorType: oldSession.connectorType,
      transactionId: oldSession.transactionId,
      status: oldSession.status,
      energyKwh: oldSession.energyKwh,
      powerKw: oldSession.powerKw,
      voltage: oldSession.voltage,
      current: oldSession.current,
      pricePerKwh: oldSession.pricePerKwh,
      amount: oldSession.amount,
      startedAtUtc: oldSession.startedAtUtc,
      stoppedAtUtc: oldSession.stoppedAtUtc,
      paymentStatus: 'PAID',
      paymentMethod: paymentMethod,
      paymentId: paymentId,
    );

    debugPrint(
      'PAYMENT UPDATED: ${_history[index].sessionId} -> PAID',
    );
  }
}