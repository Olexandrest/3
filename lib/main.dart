import 'dart:async';
import 'package:flutter/material.dart';
import 'car_sound_master_controller.dart';
import 'sport_dashboard_widget.dart';

void main() => runApp(const MaterialApp(home: ExhaustAppScreen()));

class ExhaustAppScreen extends StatefulWidget {
  const ExhaustAppScreen({super.key});

  @override
  State<ExhaustAppScreen> createState() => _ExhaustAppScreenState();
}

class _ExhaustAppScreenState extends State<ExhaustAppScreen> {
  final CarSoundMasterController _controller = CarSoundMasterController();
  Timer? _ticker;
  double _throttle = 0.0;
  double _mockRpm = 900.0;

  @override
  void initState() {
    super.initState();
    _controller.init();
    
    // Эмуляция 60 FPS тикера
    _ticker = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (_throttle > 0) {
        _mockRpm = (_mockRpm + 60).clamp(900.0, 7500.0);
      } else {
        _mockRpm = (_mockRpm - 40).clamp(900.0, 7500.0);
      }
      _controller.onObdPacket(_mockRpm);
      _controller.updateTick(throttle: _throttle, dt: 0.016);
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Expanded(
                child: SportDashboardWidget(
                  rpm: _controller.currentRpm,
                  boostBar: (_throttle * 1.4) - 0.4,
                  throttle: _throttle,
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTapDown: (_) => setState(() => _throttle = 1.0),
                onTapUp: (_) => setState(() => _throttle = 0.0),
                onTapCancel: () => setState(() => _throttle = 0.0),
                child: Container(
                  height: 65,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _throttle > 0 ? Colors.redAccent : Colors.white12,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: const Text('ТЕСТОВЫЙ ГАЗ (ЗАЖАТЬ)', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}