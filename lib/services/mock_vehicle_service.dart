import '../models/vehicle_model.dart';

class MockVehicleService {
  MockVehicleService._internal();

  static final MockVehicleService instance =
  MockVehicleService._internal();

  final List<Vehicle> _vehicles = [
    const Vehicle(
      id: 'VEH001',
      brand: 'Tata',
      model: 'Nexon EV',
      registrationNumber: 'UP32AB1234',
      batteryCapacity: 40.5,
      connectorType: 'CCS2',
      isDefault: true,
    ),
  ];

  Future<List<Vehicle>> getVehicles() async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    return List.unmodifiable(_vehicles);
  }

  Future<void> addVehicle(Vehicle vehicle) async {
    await Future.delayed(
      const Duration(milliseconds: 500),
    );

    if (vehicle.isDefault) {
      for (var i = 0; i < _vehicles.length; i++) {
        _vehicles[i] =
            _vehicles[i].copyWith(isDefault: false);
      }
    }

    _vehicles.add(vehicle);
  }

  Future<void> deleteVehicle(String id) async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    _vehicles.removeWhere(
          (vehicle) => vehicle.id == id,
    );
  }

  Future<void> setDefaultVehicle(String id) async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    for (var i = 0; i < _vehicles.length; i++) {
      _vehicles[i] = _vehicles[i].copyWith(
        isDefault: _vehicles[i].id == id,
      );
    }
  }

  Future<Vehicle?> getDefaultVehicle() async {
    await Future.delayed(
      const Duration(milliseconds: 200),
    );

    for (final vehicle in _vehicles) {
      if (vehicle.isDefault) {
        return vehicle;
      }
    }

    return null;
  }
}