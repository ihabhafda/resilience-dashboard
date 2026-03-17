class Metric {
  final String serverId;
  final double cpu;
  final double memory;
  final double latency;
  final DateTime timestamp;

  Metric({
    required this.serverId,
    required this.cpu,
    required this.memory,
    required this.latency,
    required this.timestamp,
  });

  factory Metric.fromJson(Map<String, dynamic> json) {
    return Metric(
      serverId: json['serverId'],
      cpu: (json['cpu'] as num).toDouble(),
      memory: (json['memory'] as num).toDouble(),
      latency: (json['latency'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}
