class ChargingStation {
  final String stationId;
  final String stationName;
  final String address;
  final double latitude;
  final double longitude;
  final String status;
  final List<Connector> connectors;

  const ChargingStation({
    required this.stationId,
    required this.stationName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.status,
    required this.connectors,
  });

  factory ChargingStation.fromJson(Map<String, dynamic> json) {
    return ChargingStation(
      stationId: json['stationId']?.toString() ?? '',
      stationName: json['stationName']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0,
      status: json['status']?.toString() ?? 'Unknown',
      connectors: (json['connectors'] as List<dynamic>? ?? [])
          .map((e) => Connector.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

class Connector {
  final int connectorId;
  final String type;
  final double powerKw;
  final double pricePerKwh;
  final String status;

  const Connector({
    required this.connectorId,
    required this.type,
    required this.powerKw,
    required this.pricePerKwh,
    required this.status,
  });

  factory Connector.fromJson(Map<String, dynamic> json) {
    return Connector(
      connectorId: (json['connectorId'] as num?)?.toInt() ?? 0,
      type: json['type']?.toString() ?? '',
      powerKw: (json['powerKw'] as num?)?.toDouble() ?? 0,
      pricePerKwh: (json['pricePerKwh'] as num?)?.toDouble() ?? 0,
      status: json['status']?.toString() ?? 'Unknown',
    );
  }
}

class ChargingSession {
  final String sessionId;
  final String stationId;
  final String stationName;
  final String chargerId;
  final int connectorId;
  final String connectorType;
  final int transactionId;
  final String status;
  final double energyKwh;
  final double powerKw;
  final double voltage;
  final double current;
  final double pricePerKwh;
  final double amount;
  final DateTime? startedAtUtc;
  final DateTime? stoppedAtUtc;
  final String paymentStatus;
  final String paymentMethod;
  final String paymentId;

  const ChargingSession({
    required this.sessionId,
    required this.stationId,
    required this.stationName,
    required this.chargerId,
    required this.connectorId,
    required this.connectorType,
    required this.transactionId,
    required this.status,
    required this.energyKwh,
    required this.powerKw,
    required this.voltage,
    required this.current,
    required this.pricePerKwh,
    required this.amount,
    required this.startedAtUtc,
    required this.stoppedAtUtc,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.paymentId,
  });

  factory ChargingSession.fromJson(Map<String, dynamic> json) {
    return ChargingSession(
      sessionId: json['sessionId']?.toString() ?? '',
      stationId: json['stationId']?.toString() ?? '',
      stationName:
      json['stationName']?.toString() ?? '',
      chargerId: json['chargerId']?.toString() ?? '',
      connectorId: (json['connectorId'] as num?)?.toInt() ?? 0,
      connectorType:
      json['connectorType']?.toString() ?? '',
      transactionId: (json['transactionId'] as num?)?.toInt() ?? 0,
      status: json['status']?.toString() ?? 'Unknown',
      energyKwh: (json['energyKwh'] as num?)?.toDouble() ?? 0,
      powerKw: (json['powerKw'] as num?)?.toDouble() ?? 0,
      voltage: (json['voltage'] as num?)?.toDouble() ?? 0,
      current: (json['current'] as num?)?.toDouble() ?? 0,
      pricePerKwh: (json['pricePerKwh'] as num?)?.toDouble() ?? 0,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      startedAtUtc: DateTime.tryParse(json['startedAtUtc']?.toString() ?? ''),
      stoppedAtUtc: DateTime.tryParse(json['stoppedAtUtc']?.toString() ?? ''),
      paymentStatus:
      json['paymentStatus']?.toString() ?? 'UNPAID',

      paymentMethod:
      json['paymentMethod']?.toString() ?? '',

      paymentId:
      json['paymentId']?.toString() ?? '',
    );
  }
}
