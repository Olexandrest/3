import 'dart:math';
import 'package:flutter/material.dart';

class SportDashboardWidget extends StatelessWidget {
  final double rpm;
  final double maxRpm;
  final double redlineRpm;
  final double boostBar;
  final double throttle;

  const SportDashboardWidget({
    super.key,
    required this.rpm,
    this.maxRpm = 8000.0,
    this.redlineRpm = 6500.0,
    required this.boostBar,
    required this.throttle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF0D0E12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'BOOST: ${boostBar.toStringAsFixed(2)} BAR',
                style: const TextStyle(color: Colors.cyanAccent, fontWeight: FontWeight.bold),
              ),
              Text(
                'THROTTLE: ${(throttle * 100).toInt()}%',
                style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const Spacer(),
          Text(
            rpm.toInt().toString(),
            style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          const Text('RPM', style: TextStyle(color: Colors.white38, letterSpacing: 2)),
          const Spacer(),
        ],
      ),
    );
  }
}