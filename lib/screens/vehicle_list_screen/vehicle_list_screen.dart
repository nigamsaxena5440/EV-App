import 'package:flutter/material.dart';

import '../../models/vehicle_model.dart';
import '../../services/mock_vehicle_service.dart';

class VehicleListScreen extends StatefulWidget {
  const VehicleListScreen({super.key});

  @override
  State<VehicleListScreen> createState() =>
      _VehicleListScreenState();
}

class _VehicleListScreenState
    extends State<VehicleListScreen> {
  final service = MockVehicleService.instance;

  List<Vehicle> vehicles = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    final result = await service.getVehicles();

    if (!mounted) return;

    setState(() {
      vehicles = result;
      loading = false;
    });
  }

  Future<void> _addVehicle() async {
    final brandController = TextEditingController();
    final modelController = TextEditingController();
    final numberController = TextEditingController();
    final batteryController = TextEditingController();

    String connectorType = 'CCS2';

    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Add Vehicle',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  children: [
                    TextField(
                      controller: brandController,
                      decoration: const InputDecoration(
                        labelText: 'Brand',
                      ),
                    ),
                    TextField(
                      controller: modelController,
                      decoration: const InputDecoration(
                        labelText: 'Model',
                      ),
                    ),
                    TextField(
                      controller: numberController,
                      decoration: const InputDecoration(
                        labelText: 'Registration Number',
                      ),
                    ),
                    TextField(
                      controller: batteryController,
                      keyboardType:
                      const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Battery Capacity (kWh)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: connectorType,
                      decoration: const InputDecoration(
                        labelText: 'Connector Type',
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'CCS2',
                          child: Text('CCS2'),
                        ),
                        DropdownMenuItem(
                          value: 'Type 2',
                          child: Text('Type 2'),
                        ),
                        DropdownMenuItem(
                          value: 'CHAdeMO',
                          child: Text('CHAdeMO'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value == null) return;

                        setDialogState(() {
                          connectorType = value;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context, true);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != true) {
      brandController.dispose();
      modelController.dispose();
      numberController.dispose();
      batteryController.dispose();
      return;
    }

    final vehicle = Vehicle(
      id: 'VEH-${DateTime.now().millisecondsSinceEpoch}',
      brand: brandController.text.trim(),
      model: modelController.text.trim(),
      registrationNumber:
      numberController.text.trim(),
      batteryCapacity:
      double.tryParse(
        batteryController.text.trim(),
      ) ??
          0,
      connectorType: connectorType,
      isDefault: vehicles.isEmpty,
    );

    await service.addVehicle(vehicle);

    brandController.dispose();
    modelController.dispose();
    numberController.dispose();
    batteryController.dispose();

    await _loadVehicles();
  }

  Future<void> _deleteVehicle(
      Vehicle vehicle,
      ) async {
    await service.deleteVehicle(
      vehicle.id,
    );

    await _loadVehicles();
  }

  Future<void> _setDefault(
      Vehicle vehicle,
      ) async {
    await service.setDefaultVehicle(
      vehicle.id,
    );

    await _loadVehicles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: const Text(
          'My Vehicles',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.black,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addVehicle,
        backgroundColor: const Color(0xFF0B6B57),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Vehicle'),
      ),
      body: loading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : vehicles.isEmpty
          ? _emptyState()
          : RefreshIndicator(
        onRefresh: _loadVehicles,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: vehicles.length,
          itemBuilder: (context, index) {
            final vehicle =
            vehicles[index];

            return _vehicleCard(vehicle);
          },
        ),
      ),
    );
  }

  Widget _vehicleCard(Vehicle vehicle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            offset: const Offset(0, 3),
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFE4F5EF),
                  borderRadius:
                  BorderRadius.circular(15),
                ),
                child: const Icon(
                  Icons.electric_car_rounded,
                  color: Color(0xFF0B6B57),
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${vehicle.brand} ${vehicle.model}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      vehicle.registrationNumber,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (vehicle.isDefault)
                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color:
                    const Color(0xFFE4F5EF),
                    borderRadius:
                    BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Default',
                    style: TextStyle(
                      color: Color(0xFF0B6B57),
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 15),

          Divider(
            color: Colors.grey.shade200,
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _detail(
                  'Battery',
                  '${vehicle.batteryCapacity} kWh',
                ),
              ),
              Expanded(
                child: _detail(
                  'Connector',
                  vehicle.connectorType,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              if (!vehicle.isDefault)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () =>
                        _setDefault(vehicle),
                    child: const Text(
                      'Set Default',
                    ),
                  ),
                ),

              if (!vehicle.isDefault)
                const SizedBox(width: 10),

              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      _deleteVehicle(vehicle),
                  style:
                  OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(
                      color: Colors.red,
                    ),
                  ),
                  child: const Text(
                    'Delete',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detail(
      String title,
      String value,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            Icon(
              Icons.electric_car_outlined,
              size: 70,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No vehicles added',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              'Add your EV to find compatible chargers.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}