import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'dart:ui' as ui;
import '../../models/charging_models.dart';
import '../../services/charging_api_service.dart';
import '../station_details/station_detail_screen.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

class MapScreen extends StatefulWidget {
  final ChargingApiService api;

  const MapScreen({
    super.key,
    required this.api,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {

  LatLng? _currentLocation;
  bool _locationLoading = false;
  late Future<List<ChargingStation>> futureStations;

  final MapController _mapController = MapController();

  final LatLng _defaultLocation = const LatLng(
    28.6139,
    77.2090,
  );

  final TextEditingController _searchController =
  TextEditingController();

  String _searchText = '';
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();

    futureStations = widget.api.getStations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ChargingStation> _filterStations(
      List<ChargingStation> stations,
      ) {
    return stations.where((station) {
      final query = _searchText.trim().toLowerCase();

      final matchesSearch =
          query.isEmpty ||
              station.stationName
                  .toLowerCase()
                  .contains(query) ||
              station.address
                  .toLowerCase()
                  .contains(query);

      if (!matchesSearch) {
        return false;
      }

      if (_selectedFilter == 'All') {
        return true;
      }

      if (_selectedFilter == 'Available') {
        return station.status.toLowerCase() ==
            'available';
      }

      if (_selectedFilter == 'DC Fast') {
        return station.connectors.any(
              (connector) => connector.powerKw >= 40,
        );
      }

      if (_selectedFilter == 'AC') {
        return station.connectors.any(
              (connector) => connector.powerKw < 40,
        );
      }

      return true;
    }).toList();
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _locationLoading = true;
    });

    try {
      bool serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception(
          'Please enable location service.',
        );
      }

      LocationPermission permission =
      await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission =
        await Geolocator.requestPermission();
      }

      if (permission ==
          LocationPermission.denied ||
          permission ==
              LocationPermission.deniedForever) {
        throw Exception(
          'Location permission denied.',
        );
      }

      final position =
      await Geolocator.getCurrentPosition(
        locationSettings:
        const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final location = LatLng(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _currentLocation = location;
      });

      _mapController.move(
        location,
        14,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _locationLoading = false;
        });
      }
    }
  }

  Future<void> _navigateToStation(
      ChargingStation station,
      ) async {
    final url = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
          '&destination=${station.latitude},${station.longitude}',
    );

    if (!await launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    )) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to open navigation.',
          ),
        ),
      );
    }
  }

  double _distanceInKm(
      double lat1,
      double lon1,
      double lat2,
      double lon2,
      ) {
    final meters = Geolocator.distanceBetween(
      lat1,
      lon1,
      lat2,
      lon2,
    );

    return meters / 1000;
  }

  String _getStationDistanceText(
      ChargingStation station,
      ) {
    if (_currentLocation == null) {
      return '-- km';
    }

    final distance = _distanceInKm(
      _currentLocation!.latitude,
      _currentLocation!.longitude,
      station.latitude,
      station.longitude,
    );

    return '${distance.toStringAsFixed(1)} km';
  }

  Color _markerColor(String status) {
    switch (status.toLowerCase()) {
      case 'available':
        return const Color(0xFF0B6B57);

      case 'charging':
        return Colors.orange;

      case 'offline':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  void _openStation(ChargingStation station) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StationDetailScreen(
          stationId: station.stationId,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: const Text(
          'Find Chargers',
          style: TextStyle(
            fontWeight: FontWeight.w700,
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
      body: FutureBuilder<List<ChargingStation>>(
        future: futureStations,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString(),
                textAlign: TextAlign.center,
              ),
            );
          }

          final stations = snapshot.data ?? [];

          final filteredStations =
          _filterStations(stations);

          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: _defaultLocation,
                  initialZoom: 11.5,
                  minZoom: 5,
                  maxZoom: 18,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName:
                    'com.example.ev_charging',
                  ),

                  MarkerLayer(
                    markers: [
                      ...filteredStations.map(
                            (station) {
                          return Marker(
                            point: LatLng(
                              station.latitude,
                              station.longitude,
                            ),
                            width: 70,
                            height: 80,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                debugPrint(
                                  'MARKER TAPPED: ${station.stationName}',
                                );

                                _showStationBottomSheet(station);
                              },
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(7),
                                      boxShadow: [
                                        BoxShadow(
                                          blurRadius: 6,
                                          color: Colors.black.withOpacity(0.15),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      _getStationDistanceText(station),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  Container(
                                    width: 46,
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: _markerColor(station.status),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                          color: Colors.black.withOpacity(0.25),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.ev_station_rounded,
                                      color: Colors.white,
                                      size: 25,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      if (_currentLocation != null)
                        Marker(
                          point: _currentLocation!,
                          width: 45,
                          height: 45,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 4,
                              ),
                            ),
                            child: const Icon(
                              Icons.navigation_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),

              /// SEARCH
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Container(
                  height: 52,
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 12,
                        offset:
                        const Offset(0, 3),
                        color: Colors.black
                            .withOpacity(0.10),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchText = value;
                      });
                    },
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search charging station',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                top: 78,
                left: 16,
                right: 16,
                child: SizedBox(
                  height: 38,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _mapFilterChip('All'),
                      _mapFilterChip('Available'),
                      _mapFilterChip('DC Fast'),
                      _mapFilterChip('AC'),
                    ],
                  ),
                ),
              ),

              /// LEGEND
              Positioned(
                left: 16,
                bottom: 20,
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        blurRadius: 10,
                        color: Colors.black
                            .withOpacity(0.10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _legend(
                        const Color(0xFF0B6B57),
                        'Available',
                      ),
                      const SizedBox(width: 12),
                      _legend(
                        Colors.orange,
                        'Charging',
                      ),
                      const SizedBox(width: 12),
                      _legend(
                        Colors.red,
                        'Offline',
                      ),
                    ],
                  ),
                ),
              ),

              /// MY LOCATION BUTTON
              Positioned(
                right: 16,
                bottom: 78,
                child: FloatingActionButton(
                  heroTag: 'location',
                  backgroundColor: Colors.white,
                  foregroundColor:
                  const Color(0xFF0B6B57),
                  onPressed: _locationLoading
                      ? null
                      : _getCurrentLocation,
                  child: _locationLoading
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(
                    Icons.my_location_rounded,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _mapFilterChip(
      String value,
      ) {
    final selected = _selectedFilter == value;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(value),
        selected: selected,
        onSelected: (_) {
          setState(() {
            _selectedFilter = value;
          });
        },
        selectedColor: const Color(0xFF0B6B57),
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: selected
              ? Colors.white
              : Colors.black87,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _legend(
      Color color,
      String text,
      ) {
    return Row(
      children: [
        Container(
          height: 9,
          width: 9,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  void _showStationBottomSheet(
      ChargingStation station,
      ) {
    final connector =
    station.connectors.isNotEmpty
        ? station.connectors.first
        : null;

    final distance = _currentLocation == null
        ? null
        : _distanceInKm(
      _currentLocation!.latitude,
      _currentLocation!.longitude,
      station.latitude,
      station.longitude,
    );

    showModalBottomSheet(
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
              20,
              20,
              28,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Container(
                      height: 52,
                      width: 52,
                      decoration: BoxDecoration(
                        color:
                        const Color(0xFFE4F5EF),
                        borderRadius:
                        BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons
                            .ev_station_rounded,
                        color:
                        Color(0xFF0B6B57),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            station.stationName,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight:
                              FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            station.address,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors
                                  .grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: _bottomInfo(
                        'Status',
                        station.status,
                      ),
                    ),

                    Expanded(
                      child: _bottomInfo(
                        'Distance',
                        distance == null
                            ? '--'
                            : '${distance.toStringAsFixed(1)} km',
                      ),
                    ),

                    Expanded(
                      child: _bottomInfo(
                        'Connector',
                        connector?.type ?? '--',
                      ),
                    ),

                    Expanded(
                      child: _bottomInfo(
                        'Power',
                        connector == null
                            ? '--'
                            : '${connector.powerKw.toStringAsFixed(0)} kW',
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);

                      _navigateToStation(station);
                    },
                    icon: const Icon(
                      Icons.navigation_rounded,
                    ),
                    label: const Text(
                      'Navigate',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);

                      _openStation(station);
                    },
                    child: const Text(
                      'View Station Details',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _bottomInfo(
      String title,
      String value,
      ) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _MarkerArrowPainter extends CustomPainter {
  final Color color;

  _MarkerArrowPainter({
    required this.color,
  });

  @override
  void paint(
      Canvas canvas,
      Size size,
      ) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = ui.Path();

    path.moveTo(0, 0);

    path.lineTo(
      size.width / 2,
      size.height,
    );

    path.lineTo(
      size.width,
      0,
    );

    path.close();

    canvas.drawPath(
      path,
      paint,
    );
  }

  @override
  bool shouldRepaint(
      covariant _MarkerArrowPainter oldDelegate,
      ) {
    return oldDelegate.color != color;
  }
}