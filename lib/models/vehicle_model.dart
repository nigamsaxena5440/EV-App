class Vehicle {
  final String id;
  final String brand;
  final String model;
  final String registrationNumber;
  final double batteryCapacity;
  final String connectorType;
  final bool isDefault;

  const Vehicle({
    required this.id,
    required this.brand,
    required this.model,
    required this.registrationNumber,
    required this.batteryCapacity,
    required this.connectorType,
    required this.isDefault,
  });

  Vehicle copyWith({
    String? id,
    String? brand,
    String? model,
    String? registrationNumber,
    double? batteryCapacity,
    String? connectorType,
    bool? isDefault,
  }) {
    return Vehicle(
      id: id ?? this.id,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      registrationNumber:
      registrationNumber ?? this.registrationNumber,
      batteryCapacity:
      batteryCapacity ?? this.batteryCapacity,
      connectorType:
      connectorType ?? this.connectorType,
      isDefault:
      isDefault ?? this.isDefault,
    );
  }
}