import 'package:flutter/material.dart';
import '../../models/charging_models.dart';
import '../../models/vehicle_model.dart';
import '../../services/charging_api_service.dart';
import '../../services/mock_vehicle_service.dart';
import '../charging_screens/charging_screen.dart';

class StationDetailScreen extends StatefulWidget {
  final String stationId;

  const StationDetailScreen({
    super.key,
    required this.stationId,
  });

  @override
  State<StationDetailScreen> createState() => _StationDetailScreenState();
}

class _StationDetailScreenState extends State<StationDetailScreen> {
  final api = ChargingApiService();
  late Future<ChargingStation> futureStation;
  Connector? selectedConnector;

  Vehicle? defaultVehicle;
  bool showCompatibleOnly = false;
  double estimatedEnergy = 20;

  final vehicleService =
      MockVehicleService.instance;

  bool _isCompatible(
      Connector connector,
      ) {
    if (defaultVehicle == null) {
      return true;
    }

    return connector.type.toLowerCase() ==
        defaultVehicle!.connectorType.toLowerCase();
  }

  double _estimatedCost() {
    if (selectedConnector == null) {
      return 0;
    }

    return estimatedEnergy *
        selectedConnector!.pricePerKwh;
  }

  double _estimatedMinutes() {
    if (selectedConnector == null ||
        selectedConnector!.powerKw <= 0) {
      return 0;
    }

    final hours =
        estimatedEnergy / selectedConnector!.powerKw;

    return hours * 60;
  }


  @override
  void initState() {
    super.initState();
    futureStation = api.getStation(widget.stationId);

    _loadDefaultVehicle();
  }

  String _formatEstimatedTime() {
    final minutes = _estimatedMinutes().round();

    if (minutes < 60) {
      return '$minutes min';
    }

    final hours = minutes ~/ 60;
    final remaining = minutes % 60;

    if (remaining == 0) {
      return '$hours hr';
    }

    return '$hours hr $remaining min';
  }

  Future<void> _confirmStartCharging(
      ChargingStation station,
      ) async {
    if (selectedConnector == null) {
      return;
    }

    final connector = selectedConnector!;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              16,
              20,
              24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius:
                      BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                const Text(
                  'Confirm Charging',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),

                const SizedBox(height: 18),

                if (defaultVehicle != null)
                  _confirmRow(
                    'Vehicle',
                    '${defaultVehicle!.brand} '
                        '${defaultVehicle!.model}',
                  ),

                _confirmRow(
                  'Connector',
                  connector.type,
                ),

                _confirmRow(
                  'Power',
                  '${connector.powerKw.toStringAsFixed(0)} kW',
                ),

                _confirmRow(
                  'Energy',
                  '${estimatedEnergy.toStringAsFixed(1)} kWh',
                ),

                _confirmRow(
                  'Rate',
                  '₹${connector.pricePerKwh.toStringAsFixed(2)}/kWh',
                ),

                _confirmRow(
                  'Estimated Time',
                  _formatEstimatedTime(),
                ),

                const SizedBox(height: 8),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5F1),
                    borderRadius:
                    BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Estimated Cost',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '₹${_estimatedCost().toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0B6B57),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(
                            context,
                            false,
                          );
                        },
                        child: const Text(
                          'Cancel',
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.pop(
                            context,
                            true,
                          );
                        },
                        child: const Text(
                          'Start Now',
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !mounted) {
      return;
    }

    try {
      final sessionId =
      await api.startCharging(
        stationId: station.stationId,
        chargerId: 'TEST-CHARGER-001',
        connectorId:
        selectedConnector!.connectorId,
        userId: 'TEST-USER-001',
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChargingScreen(
            sessionId: sessionId,
            api: api,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  Future<void> _loadDefaultVehicle() async {
    final vehicle =
    await vehicleService.getDefaultVehicle();

    if (!mounted) return;

    setState(() {
      defaultVehicle = vehicle;
    });
  }

  Future<void> _showVehicleSelector() async {
    final vehicles =
    await vehicleService.getVehicles();

    if (!mounted) return;

    if (vehicles.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please add a vehicle first.',
          ),
        ),
      );
      return;
    }

    final selected = await showModalBottomSheet<Vehicle>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(
              16,
              18,
              16,
              24,
            ),
            children: [
              const Text(
                'Select Vehicle',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),

              ...vehicles.map(
                    (vehicle) {
                  final isSelected =
                      defaultVehicle?.id ==
                          vehicle.id;

                  return ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    leading: const CircleAvatar(
                      backgroundColor:
                      Color(0xFFE4F5EF),
                      child: Icon(
                        Icons.electric_car_rounded,
                        color: Color(0xFF0B6B57),
                      ),
                    ),
                    title: Text(
                      '${vehicle.brand} ${vehicle.model}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '${vehicle.registrationNumber} • '
                          '${vehicle.connectorType}',
                    ),
                    trailing: isSelected
                        ? const Icon(
                      Icons.check_circle,
                      color:
                      Color(0xFF0B6B57),
                    )
                        : null,
                    onTap: () {
                      Navigator.pop(
                        context,
                        vehicle,
                      );
                    },
                  );
                },
              ),
            ],
          ),
        );
      },
    );

    if (selected == null || !mounted) {
      return;
    }

    setState(() {
      defaultVehicle = selected;
      selectedConnector = null;
    });
  }

  Widget _estimateItem(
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

  Widget _confirmRow(
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(
        bottom: 12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Station Details')),
      body: FutureBuilder<ChargingStation>(
        future: futureStation,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final station = snapshot.data!;

          final filteredConnectors = station.connectors
              .where(
                (connector) =>
            !showCompatibleOnly ||
                _isCompatible(connector),
          )
              .toList();

          // selectedConnector ??= station.connectors.first;

          final canStart =
              selectedConnector != null &&
                  selectedConnector!.status.toLowerCase() ==
                      'available' &&
                  _isCompatible(selectedConnector!);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                station.stationName,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(station.address),
              const SizedBox(height: 16),
              Chip(
                label: Text(station.status),
                avatar: Icon(
                  station.status == 'Available'
                      ? Icons.check_circle
                      : Icons.info,
                ),
              ),
              const SizedBox(height: 16),

              if (defaultVehicle != null)
                Container(
                  margin: const EdgeInsets.only(
                    bottom: 16,
                  ),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5F1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.electric_car_rounded,
                        color: Color(0xFF0B6B57),
                      ),

                      const SizedBox(width: 10),

                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your Vehicle',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              '${defaultVehicle!.brand} '
                                  '${defaultVehicle!.model}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),

                            const SizedBox(height: 3),

                            Text(
                              'Connector: '
                                  '${defaultVehicle!.connectorType}',
                              style: const TextStyle(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 8),

                      IconButton(
                        onPressed: () {
                          _showVehicleSelector();
                        },
                        icon: const Icon(
                          Icons.swap_horiz_rounded,
                          color: Color(0xFF0B6B57),
                        ),
                      ),

                    ],
                  ),
                ),

              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Compatible chargers only',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Show chargers compatible with your vehicle',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: showCompatibleOnly,
                    activeColor: const Color(0xFF0B6B57),
                    onChanged: defaultVehicle == null
                        ? null
                        : (value) {
                      setState(() {
                        showCompatibleOnly = value;
                        selectedConnector = null;
                      });
                    },
                  ),
                ],
              ),

              const SizedBox(height: 16),

              if (filteredConnectors.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.ev_station_outlined,
                        size: 45,
                        color: Colors.grey,
                      ),

                      SizedBox(height: 10),

                      Text(
                        'No compatible charger available',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                        ),
                      ),

                      SizedBox(height: 4),

                      Text(
                        'Try another station or vehicle.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...filteredConnectors.map(
                      (connector) {
                    final isSelected =
                        selectedConnector?.connectorId ==
                            connector.connectorId;

                    final isAvailable =
                        connector.status.toLowerCase() ==
                            'available';

                    final isCompatible =
                    _isCompatible(connector);

                    return GestureDetector(
                      onTap: isAvailable && isCompatible
                          ? () {
                        setState(() {
                          selectedConnector =
                              connector;
                        });
                      }
                          : null,
                      child: Container(
                        margin: const EdgeInsets.only(
                          bottom: 12,
                        ),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFFE4F5EF)
                              : Colors.white,
                          borderRadius:
                          BorderRadius.circular(16),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF0B6B57)
                                : Colors.grey.shade200,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 44,
                              width: 44,
                              decoration: BoxDecoration(
                                color:
                                const Color(0xFFEAF5F1),
                                borderRadius:
                                BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.ev_station_rounded,
                                color: Color(0xFF0B6B57),
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    connector.type,
                                    style: const TextStyle(
                                      fontWeight:
                                      FontWeight.w700,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Text(
                                    '${connector.powerKw.toStringAsFixed(0)} kW • '
                                        '₹${connector.pricePerKwh.toStringAsFixed(0)}/kWh',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color:
                                      Colors.grey.shade600,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.end,
                              children: [
                                Text(
                                  connector.status,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight:
                                    FontWeight.w700,
                                    color: isAvailable
                                        ? const Color(
                                      0xFF0B6B57,
                                    )
                                        : Colors.orange,
                                  ),
                                ),

                                const SizedBox(height: 4),

                                Text(
                                  isCompatible
                                      ? 'Compatible'
                                      : 'Not Compatible',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight.w600,
                                    color: isCompatible
                                        ? const Color(
                                      0xFF0B6B57,
                                    )
                                        : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

              if (selectedConnector != null) ...[
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.grey.shade200,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Charging Estimate',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),

                      const SizedBox(height: 14),

                      Row(
                        children: [
                          Expanded(
                            child: _estimateItem(
                              'Connector',
                              selectedConnector!.type,
                            ),
                          ),
                          Expanded(
                            child: _estimateItem(
                              'Power',
                              '${selectedConnector!.powerKw.toStringAsFixed(0)} kW',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: _estimateItem(
                              'Energy',
                              '${estimatedEnergy.toStringAsFixed(1)} kWh',
                            ),
                          ),
                          Expanded(
                            child: _estimateItem(
                              'Rate',
                              '₹${selectedConnector!.pricePerKwh.toStringAsFixed(2)}/kWh',
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Slider(
                        value: estimatedEnergy,
                        min: 5,
                        max: 60,
                        divisions: 11,
                        activeColor: const Color(0xFF0B6B57),
                        label:
                        '${estimatedEnergy.toStringAsFixed(0)} kWh',
                        onChanged: (value) {
                          setState(() {
                            estimatedEnergy = value;
                          });
                        },
                      ),

                      const Divider(height: 24),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Estimated Time',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            _formatEstimatedTime(),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Estimated Cost',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '₹${_estimatedCost().toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF0B6B57),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: !canStart
                      ? null
                      : () {
                    _confirmStartCharging(station);
                  },
                  child: Text(
                    canStart
                        ? 'Start Charging'
                        : 'Connector Not Available',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
