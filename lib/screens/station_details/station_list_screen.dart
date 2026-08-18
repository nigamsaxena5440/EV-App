import 'package:flutter/material.dart';
import '../../models/charging_models.dart';
import '../../services/charging_api_service.dart';
import '../charging_screens/charging_history_screen.dart';
import 'station_detail_screen.dart';

class StationListScreen extends StatefulWidget {
  const StationListScreen({super.key});

  @override
  State<StationListScreen> createState() => _StationListScreenState();
}

class _StationListScreenState extends State<StationListScreen> {
  final api = ChargingApiService();
  late Future<List<ChargingStation>> futureStations;

  @override
  void initState() {
    super.initState();
    futureStations = api.getStations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EV Charging Stations'),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.history_rounded,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChargingHistoryScreen(
                    api: ChargingApiService(
                      useMockApi: true,
                    ),
                  ),
                ),
              );
            },
          )
        ],
      ),
      body: FutureBuilder<List<ChargingStation>>(
        future: futureStations,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          futureStations = api.getStations();
                        });
                      },
                      child: const Text('Retry'),
                    )
                  ],
                ),
              ),
            );
          }

          final stations = snapshot.data ?? [];

          if (stations.isEmpty) {
            return const Center(child: Text('No charging stations found.'));
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                futureStations = api.getStations();
              });
              await futureStations;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: stations.length,
              itemBuilder: (context, index) {
                final station = stations[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      child: Icon(
                        Icons.ev_station,
                        color: station.status == 'Available'
                            ? Colors.green
                            : Colors.grey,
                      ),
                    ),
                    title: Text(
                      station.stationName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${station.status} • ${station.connectors.length} connector(s)',
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => StationDetailScreen(
                            stationId: station.stationId,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
