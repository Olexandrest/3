class KalmanRpmFilter {
  double _rpm = 1000.0;
  double _rpmVelocity = 0.0;
  double _p00 = 1.0;
  double _p01 = 0.0;
  double _p10 = 0.0;
  double _p11 = 1.0;

  final double qProcessNoise;
  final double rMeasurementNoise;

  KalmanRpmFilter({
    this.qProcessNoise = 400.0,
    this.rMeasurementNoise = 50.0,
  });

  double predict(double dt) {
    _rpm += _rpmVelocity * dt;
    _p00 += dt * (_p10 + _p01 + dt * _p11) + (qProcessNoise * dt);
    _p01 += dt * _p11;
    _p10 += dt * _p11;
    _p11 += qProcessNoise * dt;
    _rpm = _rpm.clamp(0.0, 10000.0);
    return _rpm;
  }

  void update(double measuredRpm, double dt) {
    if (dt <= 0) return;
    final double y = measuredRpm - _rpm;
    final double s = _p00 + rMeasurementNoise;
    final double k0 = _p00 / s;
    final double k1 = _p10 / s;

    _rpm += k0 * y;
    _rpmVelocity += k1 * y;

    final double p00Temp = _p00;
    final double p01Temp = _p01;

    _p00 -= k0 * p00Temp;
    _p01 -= k0 * p01Temp;
    _p10 -= k1 * p00Temp;
    _p11 -= k1 * p01Temp;
  }

  double get currentRpm => _rpm;
  double get rpmVelocity => _rpmVelocity;
}