class SensorReading {
  final DateTime timestamp;
  final double value;

  const SensorReading({
    required this.timestamp,
    required this.value,
  });

  bool get isAnomaly => value.abs() > 5.0;

  @override
  String toString() => 'SensorReading(time: $timestamp, value: $value A)';
}
