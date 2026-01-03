import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'device_registration_report.dart';
import 'order_status_report.dart';
import 'subscription_report.dart';
import 'stock_report.dart';
import 'device_monitoring_report.dart';

class ReportsMainPage extends ConsumerWidget {
  final String reportType;

  const ReportsMainPage({
    super.key,
    this.reportType = 'device_registration',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: _getReportWidget(),
    );
  }

  Widget _getReportWidget() {
    switch (reportType) {
      case 'device_registration':
        return const DeviceRegistrationReport();
      case 'order_status':
        return const OrderStatusReport();
      case 'subscription':
        return const SubscriptionReport();
      case 'stock':
        return const StockReport();
      case 'device_monitoring':
        return const DeviceMonitoringReport();
      default:
        return const DeviceRegistrationReport();
    }
  }
}