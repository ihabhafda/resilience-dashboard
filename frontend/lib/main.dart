import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'models/metric.dart';
import 'services/socket_service.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final SocketService socketService = SocketService();
  final Map<String, List<FlSpot>> cpuHistory = {};
  final Map<String, DateTime> lastSeen = {};
  List<Metric> metrics = [];
  Timer? timer;

  @override
  void initState() {
    super.initState();
    socketService.connect();

    // الاستماع للبيانات من السيرفر
    socketService.listenToMetrics((data) {
      final List<Metric> newMetrics = data
          .map((json) => Metric.fromJson(Map<String, dynamic>.from(json)))
          .toList();

      setState(() {
        metrics = newMetrics;

        for (var metric in newMetrics) {
          final id = metric.serverId;

          // تحديث آخر مرة تم استقبال البيانات فيها
          lastSeen[id] = DateTime.now();

          cpuHistory.putIfAbsent(id, () => []);
          final history = cpuHistory[id]!;

          // إضافة قيمة CPU الجديدة
          history.add(FlSpot(history.length.toDouble(), metric.cpu));

          // حفظ آخر 20 نقطة فقط لتقليل الضغط على UI
          if (history.length > 20) history.removeAt(0);

          // إعادة ترقيم الـ X axis
          for (int i = 0; i < history.length; i++) {
            history[i] = FlSpot(i.toDouble(), history[i].y);
          }
        }
      });
    });

    // Timer دوري كل ثانية لإعادة تقييم Online/Offline
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {}); // مجرد إعادة تقييم isOnline
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    socketService.dispose();
    super.dispose();
  }

  Color getCpuColor(double cpu) {
    if (cpu < 50) return Colors.green;
    if (cpu < 75) return Colors.yellow.shade700;
    return Colors.red;
  }

  bool isOnline(String serverId) {
    if (!lastSeen.containsKey(serverId)) return false;
    return DateTime.now().difference(lastSeen[serverId]!).inSeconds < 30;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text("Server Monitoring Dashboard")),
        body: ListView.builder(
          itemCount: metrics.length,
          itemBuilder: (context, index) {
            final metric = metrics[index];
            final cpuData = cpuHistory[metric.serverId] ?? [];
            final cpuValue = metric.cpu;

            return Card(
              margin: const EdgeInsets.all(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      metric.serverId,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // رسم بياني للـ CPU
                    SizedBox(
                      height: 150,
                      child: LineChart(
                        LineChartData(
                          minY: 0,
                          maxY: 100,
                          gridData: FlGridData(show: true),
                          titlesData: FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineTouchData: LineTouchData(enabled: false),
                          lineBarsData: [
                            LineChartBarData(
                              spots: cpuData,
                              isCurved: true,
                              dotData: FlDotData(show: false),
                              color: getCpuColor(cpuValue),
                              gradient: LinearGradient(
                                colors: [
                                  getCpuColor(cpuValue).withOpacity(0.6),
                                  getCpuColor(cpuValue),
                                ],
                              ),
                              isStrokeCapRound: true,
                              barWidth: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text("CPU: ${cpuValue.toStringAsFixed(2)} %"),
                        Text(
                          isOnline(metric.serverId) ? "Online ✅" : "Offline ⚠️",
                          style: TextStyle(
                            color: isOnline(metric.serverId)
                                ? Colors.green
                                : Colors.red,
                          ),
                        ),
                      ],
                    ),
                    Text("Memory: ${metric.memory.toStringAsFixed(2)} %"),
                    Text("Latency: ${metric.latency.toStringAsFixed(2)} ms"),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
