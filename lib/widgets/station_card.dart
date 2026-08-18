import 'package:flutter/material.dart';

import '../models/charging_models.dart';

class StationCard extends StatelessWidget {
  final ChargingStation station;
  final VoidCallback onTap;

  const StationCard({
    super.key,
    required this.station,
    required this.onTap,
  });

  bool get isAvailable =>
      station.status.toLowerCase() == 'available';

  @override
  Widget build(BuildContext context) {
    final connector =
    station.connectors.isNotEmpty
        ? station.connectors.first
        : null;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              blurRadius: 12,
              offset: const Offset(0, 4),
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
                    color: const Color(0xFFE6F5F0),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.ev_station_rounded,
                    color: Color(0xFF0B6B57),
                    size: 28,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.stationName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        station.address,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusChip(),
              ],
            ),

            const SizedBox(height: 15),

            Divider(
              height: 1,
              color: Colors.grey.shade200,
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                _info(
                  Icons.power_rounded,
                  connector == null
                      ? '--'
                      : '${connector.powerKw.toStringAsFixed(0)} kW',
                ),
                _info(
                  Icons.ev_station_outlined,
                  connector?.type ?? '--',
                ),
                _info(
                  Icons.currency_rupee_rounded,
                  connector == null
                      ? '--'
                      : '₹${connector.pricePerKwh.toStringAsFixed(0)}/kWh',
                ),
                const Spacer(),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: Colors.grey,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: isAvailable
            ? const Color(0xFFE6F5F0)
            : const Color(0xFFF1F2F4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        station.status,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: isAvailable
              ? const Color(0xFF0B6B57)
              : Colors.grey.shade700,
        ),
      ),
    );
  }

  Widget _info(
      IconData icon,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Row(
        children: [
          Icon(
            icon,
            size: 17,
            color: const Color(0xFF0B6B57),
          ),
          const SizedBox(width: 5),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}