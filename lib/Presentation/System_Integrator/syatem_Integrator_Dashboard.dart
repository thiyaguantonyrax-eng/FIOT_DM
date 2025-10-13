import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Helper/helper.dart';
import '../../Models/systemIntegrator/system_Integrator_Dashboard.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';

class SystemIntegratorDashboard extends ConsumerStatefulWidget {
  const SystemIntegratorDashboard({super.key});

  @override
  ConsumerState<SystemIntegratorDashboard> createState() =>
      _SystemIntegratorDashboardState();
}

class _SystemIntegratorDashboardState extends ConsumerState<SystemIntegratorDashboard> {

  List<Map<String, dynamic>> _buildSummaryData(DashboardSummaryResponse s) => [
    {
      'title': 'Total Clients',
      'count': s.data.customerCount, // strings are fine
      'icon': Icons.people_alt,
      'gradient': [Color(0xAA555555), Color(0x638F8E8E)],
    },
    {
      'title': 'Total Devices',
      'count': s.data.deviceCount,
      'icon': Icons.devices,
      'gradient': [Color(0xAA555555), Color(0x638F8E8E)],
    },
    {
      'title': 'Total Alerts',
      'count': s.data.alertCount,
      'icon': Icons.notifications_active_outlined,
      'gradient': [Color(0xAA555555), Color(0x638F8E8E)],
    },
    {
      'title': 'Active Subscriptions',
      'count': s.data.subsCount,
      'icon': Icons.subscriptions_rounded,
      'gradient': [Color(0xAA555555), Color(0x638F8E8E)],
    },
  ];

  @override
  void initState() {

    super.initState();
  }

  @override
  Widget build(BuildContext context) {


    final dashboarddata = ref.watch(getSystemIntegratorDashboard(Helper.systemIntegID));


    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'System Integrator Dashboard',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: dashboarddata.when(
        data: (systemdashboard) {

          final newdata = systemdashboard;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                buildSummaryCardsFrom(newdata),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load sites: $e')),
      ));
  }

  Widget buildSummaryCardsFrom(DashboardSummaryResponse summary) {
    final cards = _buildSummaryData(summary);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(cards.length, (i) {
        final card = cards[i];
        return Expanded(
          child: FadeInUp(
            delay: Duration(milliseconds: 150 * i),
            duration: const Duration(milliseconds: 600),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 6),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: List<Color>.from(card['gradient']),
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(card['icon'], color: Colors.white, size: 36),
                  const SizedBox(height: 10),
                  Text(
                    card['title'],
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${card['count']}',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildBarChart() {
    return SlideInUp(
      duration: const Duration(milliseconds: 800),
      child: Container(
        height: 320,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFe0f7fa), Color(0xFFf1f8e9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            barGroups: List.generate(6, (index) {
              final y = Random().nextInt(90) + 10;
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: y.toDouble(),
                    color: Colors.blueAccent,
                    width: 12,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ],
              );
            }),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: true),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (v, meta) => Text(
                    'W${v.toInt() + 1}',
                    style: const TextStyle(color: Colors.black87, fontSize: 10),
                  ),
                ),
              ),
              rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(show: false),
            borderData: FlBorderData(show: false),
          ),
        ),
      ),
    );
  }

  Widget _buildPieChart() {
    final sections = [
      PieChartSectionData(
        color: Colors.greenAccent,
        value: 45,
        title: 'Online',
        radius: 50,
        titleStyle:
        const TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize: 10),
      ),
      PieChartSectionData(
        color: Colors.redAccent,
        value: 20,
        title: 'Offline',
        radius: 50,
        titleStyle:
        const TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize: 10),
      ),
      PieChartSectionData(
        color: Colors.orangeAccent,
        value: 25,
        title: 'Warning',
        radius: 50,
        titleStyle:
        const TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize: 10),
      ),
      PieChartSectionData(
        color: Colors.blueAccent,
        value: 10,
        title: 'Idle',
        radius: 50,
        titleStyle:
        const TextStyle(color: Colors.black, fontWeight: FontWeight.bold,fontSize: 10),
      ),
    ];

    return FadeInUp(
      duration: const Duration(milliseconds: 900),
      child: Container(
        height: 320,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFFCE4EC), Color(0xFFE3F2FD)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'System Health Overview',
              style: TextStyle(
                  color: Colors.black87,
                  fontSize: 18,
                  fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: PieChart(
                PieChartData(
                  sections: sections,
                  centerSpaceRadius: 45,
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

}
