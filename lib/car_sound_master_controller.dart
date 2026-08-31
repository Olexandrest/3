import 'dart:async';
import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'kalman_rpm_filter.dart';

class CarSoundMasterController {
  final AudioPlayer _playerLoad = AudioPlayer();
  final AudioPlayer _playerCoast = AudioPlayer();
  final KalmanRpmFilter _kalmanRpm = KalmanRpmFilter();

  bool _isInitialized = false;
  final double _baseRpm = 2000.0;
  DateTime _lastPacketTime = DateTime.now();

  Future<void> init() async {
    await _playerLoad.setReleaseMode(ReleaseMode.loop);
    await _playerCoast.setReleaseMode(ReleaseMode.loop);
    _isInitialized = true;
  }

  void onObdPacket(double rawRpm) {
    final now = DateTime.now();
    final double dt = now.difference(_lastPacketTime).inMicroseconds / 1000000.0;
    _lastPacketTime = now;
    _kalmanRpm.update(rawRpm, dt > 0 ? dt : 0.1);
  }

  void updateTick({required double throttle, required double dt}) {
    if (!_isInitialized) return;

    final double smoothRpm = _kalmanRpm.predict(dt);
    final double pitch = (smoothRpm / _baseRpm).clamp(0.4, 3.5);

    final double loadVol = sin(throttle * pi / 2);
    final double coastVol = cos(throttle * pi / 2);

    _playerLoad.setPlaybackRate(pitch);
    _playerCoast.setPlaybackRate(pitch);
    _playerLoad.setVolume(loadVol);
    _playerCoast.setVolume(coastVol);
  }

  double get currentRpm => _kalmanRpm.currentRpm;

  Future<void> dispose() async {
    _isInitialized = false;
    await _playerLoad.dispose();
    await _playerCoast.dispose();
  }
}