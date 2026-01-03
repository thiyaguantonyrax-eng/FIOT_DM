// screens/vendor_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../Models/Vendor/VendorDashboardResponse.dart';
import '../../Riverpod/vendor_dashboard_provider.dart';
import '../../Riverpod/vendor_profile_riverpad.dart';

class VendorDashboardScreen extends ConsumerWidget {
  const VendorDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final vendorId = ref.watch(vendorIdProvider);
    final dashboardAsync = ref.watch(vendorDashboardProvider(vendorId));

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: _buildAppBar(context),
      body: dashboardAsync.when(
        data: (dashboard) => VendorDashboardContent(dashboard: dashboard),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(vendorDashboardProvider(vendorId)),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      toolbarHeight: 70,
      automaticallyImplyLeading: false,
      title: const Text(
        'Dashboard',
        style: TextStyle(
          color: Color(0xFF1A1D1F),
          fontSize: 30,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        // Breadcrumb Navigation on the right
        Row(
          children: [


            const Text(
              '',
              style: TextStyle(
                color: Color(0xFF6B7280),
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
            // const Icon(Icons.chevron_left, color: Color(0xFF6B7280), size: 20),
            // TextButton(
            //   onPressed: () {
            //     // Navigate to Dashboard
            //     Navigator.pushNamed(context, '/engineer'); // or use Navigator.pop(context)
            //   },
            //   child: const Text(
            //     'engineer',
            //     style: TextStyle(
            //       color: Color(0xFF00A8E8),
            //       fontSize: 16,
            //       fontWeight: FontWeight.w600,
            //     ),
            //   ),
            // ),
            // const SizedBox(width: 16),
          ],
        ),
      ],
    );
  }
}

class VendorDashboardContent extends StatelessWidget {
  final VendorDashboardResponse dashboard;

  const VendorDashboardContent({Key? key, required this.dashboard})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;
    final height = size.height;

    return SingleChildScrollView(
      padding: EdgeInsets.all(width * 0.02),
      child: Column(
        children: [
          // First Row - 4 Cards
          _buildFirstRow(width, height),
          SizedBox(height: height * 0.02),

          // Second Row - 2 Charts with Zoom Controls
          _buildSecondRow(width, height),
          SizedBox(height: height * 0.02),

          // Third Row - Recent Orders and Device Status with Zoom
          _buildThirdRow(width, height),
          SizedBox(height: height * 0.02),

          _buildFourRow(width, height),
        ],
      ),
    );
  }

  Widget _buildFirstRow(double width, double height) {
    final cardHeight = height * 0.28;

    return Row(
      children: [
        Expanded(child: _buildRegisteredDevicesCard(cardHeight, width)),
        SizedBox(width: width * 0.015),
        Expanded(child: _buildActiveSubscriptionsCardTOP(cardHeight, width)),
        SizedBox(width: width * 0.015),
        Expanded(child: _buildInStockCard(cardHeight, width)),
        SizedBox(width: width * 0.015),
        Expanded(child: _buildTopProductsCard(cardHeight, width)),
      ],
    );
  }

  Widget _buildSecondRow(double width, double height) {
    final cardHeight = height * 0.45;

    return Row(
      children: [
        Expanded(child: _buildSubscriptionsActiveChart(cardHeight, width)),
        SizedBox(width: width * 0.02),
        Expanded(child: _buildSubscriptionsHistoryChart(cardHeight, width)),
      ],
    );
  }

  Widget _buildThirdRow(double width, double height) {
    final cardHeight = height * 0.45;

    return Row(
      children: [
        Expanded(child: _buildInStockOverviewChart(cardHeight, width)),
        SizedBox(width: width * 0.02),
        Expanded(child: _buildDeviceRegistrationChart(cardHeight, width)),

      ],
    );
  }

  Widget _buildFourRow(double width, double height) {
    final cardHeight = height * 0.45;

    return Row(
      children: [
        Expanded(child: _buildRecentOrdersCard(cardHeight)),
        SizedBox(width: width * 0.02),
        Expanded(
          child: _DeviceStatusCard(
            cardHeight: cardHeight,
            width: width,
            dashboard: dashboard,
          ),
        ),
      ],
    );
  }

  // Card 1: Registered Devices with Chart
  Widget _buildRegisteredDevicesCard(double cardHeight, double width) {
    final data = dashboard.data.registeredDevices;
    final total = data.totalDevices;
    final pending = data.pending;
    final approved = data.approved;
    final rejected = data.rejected;

    return Container(
      height: cardHeight,
      padding: EdgeInsets.all(width * 0.012),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Devices',
            style: TextStyle(
              fontSize: width * 0.009,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: cardHeight * 0.05),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$total',
                      style: TextStyle(
                        fontSize: width * 0.022,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1D1F),
                      ),
                    ),
                    SizedBox(height: cardHeight * 0.01),
                    Text(
                      'Total Devices',
                      style: TextStyle(
                        fontSize: width * 0.007,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: width * 0.08,
                height: cardHeight * 0.35,
                child: _buildDeviceFunnelChart(pending, approved, rejected),
              ),
            ],
          ),
          const Spacer(),
          Column(
            children: [
              _buildVerticalStatus('Pending', pending, Colors.orange, width),
              SizedBox(height: cardHeight * 0.02),
              _buildVerticalStatus('Approved', approved, Colors.green, width),
              SizedBox(height: cardHeight * 0.02),
              _buildVerticalStatus('Rejected', rejected, Colors.red, width),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceFunnelChart(int pending, int approved, int rejected) {
    final total = pending + approved + rejected;
    if (total == 0) return const SizedBox();

    return CustomPaint(
      painter: FunnelChartPainter(
        pendingPercent: pending / total,
        approvedPercent: approved / total,
        rejectedPercent: rejected / total,
      ),
    );
  }

  Widget _buildActiveSubscriptionsCardTOP(double cardHeight, double width) {
    final subscriptions = dashboard.data.activeSubscriptions;
    final totalActive = subscriptions.fold<int>(0, (sum, sub) => sum + sub.active);
    final totalRenew = subscriptions.fold<int>(0, (sum, sub) => sum + sub.renew);
    final totalExpiry = subscriptions.fold<int>(0, (sum, sub) => sum + sub.expiry);

    return Container(
      height: cardHeight,
      padding: EdgeInsets.all(width * 0.012),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Active Subscriptions',
            style: TextStyle(
              fontSize: width * 0.009,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: cardHeight * 0.05),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalActive',
                      style: TextStyle(
                        fontSize: width * 0.022,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1D1F),
                      ),
                    ),
                    SizedBox(height: cardHeight * 0.01),
                    Text(
                      'Active',
                      style: TextStyle(
                        fontSize: width * 0.007,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(width * 0.008),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.card_membership,
                  size: width * 0.03,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            children: [
              _buildVerticalStatus('Renew', totalRenew, Colors.blue, width),
              SizedBox(height: cardHeight * 0.02),
              _buildVerticalStatus('Expiring', totalExpiry, Colors.red, width),
            ],
          ),
        ],
      ),
    );
  }



  Widget _buildSubscriptionsActiveChart(double cardHeight, double width) {
    return _ZoomableChart(
      cardHeight: cardHeight,
      width: width,
      title: 'Active Subscriptions ',
      child: (timeFilter) {
        final subsData = _filterSubscriptionsData(
          dashboard.data.activeSubscriptions,
          timeFilter,
        );

        return LineChart(
          LineChartData(
            gridData: FlGridData(show: true, drawVerticalLine: false),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= 0 && value.toInt() < subsData.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          subsData[value.toInt()].month.substring(0, 3),
                          style: TextStyle(fontSize: width * 0.006),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: width * 0.025,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: TextStyle(fontSize: width * 0.006),
                    );
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: List.generate(
                  subsData.length,
                      (index) => FlSpot(index.toDouble(), subsData[index].active.toDouble()),
                ),
                isCurved: true,
                color: Colors.blue,
                barWidth: 3,
                dotData: FlDotData(show: true),
                belowBarData: BarAreaData(
                  show: true,
                  color: Colors.blue.withOpacity(0.1),
                ),
              ),
              LineChartBarData(
                spots: List.generate(
                  subsData.length,
                      (index) => FlSpot(index.toDouble(), subsData[index].renew.toDouble()),
                ),
                isCurved: true,
                color: Colors.orange,
                barWidth: 3,
                dotData: FlDotData(show: true),
                belowBarData: BarAreaData(
                  show: true,
                  color: Colors.orange.withOpacity(0.1),
                ),
              ),
            ],
          ),
        );
      },
      legends: [
        _LegendItem('Active', Colors.blue),
        _LegendItem('Renew', Colors.orange),
      ],
    );
  }


  Widget _buildInStockCard(double cardHeight, double width) {
    final stockData = dashboard.data.stockSummary;
    final totalInStock = stockData.fold<int>(0, (sum, s) => sum + s.totalInStock);
    final available = stockData.fold<int>(0, (sum, s) => sum + s.available);
    final lowStock = stockData.fold<int>(0, (sum, s) => sum + s.lowStock);
    final outOfStock = stockData.fold<int>(0, (sum, s) => sum + s.outOfStock);

    return Container(
      height: cardHeight,
      padding: EdgeInsets.all(width * 0.012),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'In-Stock Units',
            style: TextStyle(
              fontSize: width * 0.009,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: cardHeight * 0.05),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$totalInStock',
                      style: TextStyle(
                        fontSize: width * 0.022,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1A1D1F),
                      ),
                    ),
                    SizedBox(height: cardHeight * 0.01),
                    Text(
                      'In Stock',
                      style: TextStyle(
                        fontSize: width * 0.007,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.all(width * 0.008),
                decoration: BoxDecoration(
                  color: Colors.purple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.inventory_2,
                  size: width * 0.034,
                  color: Colors.purple,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            children: [
              _buildVerticalStatus('Available', available, Colors.green, width),
              SizedBox(height: cardHeight * 0.01),
              _buildVerticalStatus('Low', lowStock, Colors.orange, width),
              SizedBox(height: cardHeight * 0.01),
              _buildVerticalStatus('Out', outOfStock, Colors.red, width),
            ],
          ),
        ],
      ),
    );
  }

  // Card 4: Top Products Ordered
  Widget _buildTopProductsCard(double cardHeight, double width) {
    final orderData = dashboard.data.orderSummary;

    return Container(
      height: cardHeight,
      padding: EdgeInsets.all(width * 0.012),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Top Products Ordered',
            style: TextStyle(
              fontSize: width * 0.009,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(height: cardHeight * 0.05),
          Row(
            children: [
              Expanded(
                child: Text(
                  '\$${orderData.totalRevenue}',
                  style: TextStyle(
                    fontSize: width * 0.022,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1D1F),
                  ),
                ),
              ),
              SizedBox(
                width: width * 0.065,
                height: cardHeight * 0.4,
                child: PieChart(
                  PieChartData(
                    sectionsSpace: 1,
                    centerSpaceRadius: width * 0.02,
                    sections: [
                      PieChartSectionData(
                        value: orderData.inProgress.toDouble(),
                        color: Colors.orange,
                        radius: width * 0.015,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: orderData.delivered.toDouble(),
                        color: Colors.green,
                        radius: width * 0.015,
                        showTitle: false,
                      ),
                      PieChartSectionData(
                        value: orderData.cancelled.toDouble(),
                        color: Colors.red,
                        radius: width * 0.015,
                        showTitle: false,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            children: [
              _buildVerticalStatus('Progress', orderData.inProgress, Colors.orange, width),
              SizedBox(height: cardHeight * 0.01),
              _buildVerticalStatus('Delivered', orderData.delivered, Colors.green, width),
              SizedBox(height: cardHeight * 0.01),
              _buildVerticalStatus('Cancelled', orderData.cancelled, Colors.red, width),
            ],
          ),
        ],
      ),
    );
  }

  // Device Registration Status Chart with Zoom
  Widget _buildDeviceRegistrationChart(double cardHeight, double width) {
    return _ZoomableChart(
      cardHeight: cardHeight,
      width: width,
      title: 'Device Registration Status',
      child: (timeFilter) {
        final regData = _filterDataByTime(
          dashboard.data.deviceRegistrationStatus,
          timeFilter,
        );

        return BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: regData.map((e) => (e.pending + e.approved + e.rejected).toDouble()).reduce((a, b) => a > b ? a : b) + 20,
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= 0 && value.toInt() < regData.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          _getMonthLabel(regData[value.toInt()].month, timeFilter),
                          style: TextStyle(fontSize: width * 0.006),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: width * 0.025,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: TextStyle(fontSize: width * 0.006),
                    );
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(show: true, drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(
              regData.length,
                  (index) => BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: regData[index].pending.toDouble(),
                    color: Colors.orange,
                    width: width * 0.005,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                  BarChartRodData(
                    toY: regData[index].approved.toDouble(),
                    color: Colors.green,
                    width: width * 0.005,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                  BarChartRodData(
                    toY: regData[index].rejected.toDouble(),
                    color: Colors.red,
                    width: width * 0.005,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      legends: [
        _LegendItem('Pending', Colors.orange),
        _LegendItem('Approved', Colors.green),
        _LegendItem('Rejected', Colors.red),
      ],
    );
  }

  // Subscriptions History Chart with Line
  Widget _buildSubscriptionsHistoryChart(double cardHeight, double width) {
    return _ZoomableChart(
      cardHeight: cardHeight,
      width: width,
      title: 'Subscriptions History',
      child: (timeFilter) {
        final subsData = _filterSubscriptionsData(
          dashboard.data.subscriptionsHistory,
          timeFilter,
        );

        return LineChart(
          LineChartData(
            gridData: FlGridData(show: true, drawVerticalLine: false),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= 0 && value.toInt() < subsData.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          subsData[value.toInt()].month.substring(0, 3),
                          style: TextStyle(fontSize: width * 0.006),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: width * 0.025,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: TextStyle(fontSize: width * 0.006),
                    );
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            lineBarsData: [
              LineChartBarData(
                spots: List.generate(
                  subsData.length,
                      (index) => FlSpot(index.toDouble(), subsData[index].count.toDouble()),
                ),
                isCurved: true,
                color: Colors.blue,
                barWidth: 3,
                dotData: FlDotData(show: true),
                belowBarData: BarAreaData(
                  show: true,
                  color: Colors.blue.withOpacity(0.1),
                ),
              ),
            ],
          ),
        );
      },
      legends: [
        _LegendItem('Subscriptions', Colors.blue),
      ],
    );
  }

  // In-Stock Overview Chart with Zoom
  Widget _buildInStockOverviewChart(double cardHeight, double width) {
    return _ZoomableChart(
      cardHeight: cardHeight,
      width: width,
      title: 'In-Stock Overview',

      child: (timeFilter) {
        final stockData = _filterStockData(
          dashboard.data.stockSummary,
          timeFilter,

        );


        return BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: stockData.map((e) => e.totalInStock.toDouble()).reduce((a, b) => a > b ? a : b) + 10,
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(
              show: true,
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= 0 && value.toInt() < stockData.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          _getMonthLabel(stockData[value.toInt()].month, timeFilter),
                          style: TextStyle(fontSize: width * 0.006),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: width * 0.025,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      value.toInt().toString(),
                      style: TextStyle(fontSize: width * 0.006),
                    );
                  },
                ),
              ),
              topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
              rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            ),
            gridData: FlGridData(show: true, drawVerticalLine: false),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(
              stockData.length,
                  (index) => BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: stockData[index].available.toDouble(),
                    color: Colors.green,
                    width: width * 0.007,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                  BarChartRodData(
                    toY: stockData[index].lowStock.toDouble(),
                    color: Colors.orange,
                    width: width * 0.007,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                  BarChartRodData(
                    toY: stockData[index].outOfStock.toDouble(),
                    color: Colors.red,
                    width: width * 0.007,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      legends: [
        _LegendItem('Available', Colors.green),
        _LegendItem('Low Stock', Colors.orange),
        _LegendItem('Out of Stock', Colors.red),
      ],
    );
  }



  Widget _buildRecentOrdersCard(double cardHeight) {
    final orders = dashboard.data.recentOrders;

    return Container(
      height: cardHeight,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Recent Orders',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1A1D1F),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: const Text('View All →'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: orders.isEmpty
                ? const Center(child: Text('No recent orders'))
                : ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final order = orders[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  title: Text(
                    order.productName,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Order: ${order.orderNo} • Qty: ${order.quantity}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      order.status,
                      style: TextStyle(
                        color: _getStatusColor(order.status),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }




  // Helper Widgets
  Widget _buildVerticalStatus(String label, int count, Color color, double width) {
    return Row(
      children: [
        Icon(Icons.circle, size: width * 0.005, color: color),
        SizedBox(width: width * 0.004),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: width * 0.007,
            color: const Color(0xFF6B7280),
          ),
        ),
        Text(
          '$count',
          style: TextStyle(
            fontSize: width * 0.008,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }


  // Filter helpers
  List<dynamic> _filterDataByTime(List<dynamic> data, String timeFilter) {
    switch (timeFilter) {
      case 'Week':
        return data.take(1).toList();
      case 'Month':
        return data.take(4).toList();
      case 'Year':
        return data;
      default:
        return data;
    }
  }

  List<dynamic> _filterSubscriptionsData(List<dynamic> data, String timeFilter) {
    switch (timeFilter) {
      case 'Week':
        return data.take(1).toList();
      case 'Month':
        return data.take(4).toList();
      case 'Year':
        return data;
      default:
        return data;
    }
  }

  List<dynamic> _filterStockData(List<dynamic> data, String timeFilter) {
    switch (timeFilter) {
      case 'Week':
        return data.take(1).toList();
      case 'Month':
        return data.take(4).toList();
      case 'Year':
        return data;
      default:
        return data;
    }
  }

  String _getMonthLabel(String month, String timeFilter) {
    if (timeFilter == 'Week') {
      return 'W${month.substring(0, 1)}';
    }
    return month.substring(0, 3);
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'delivered':
        return Colors.green;
      case 'in progress':
      case 'pending':
        return Colors.orange;
      case 'cancelled':
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }}


// Zoomable Chart Widget
class _ZoomableChart extends StatefulWidget {
  final double cardHeight;
  final double width;
  final String title;
  final Widget Function(String timeFilter) child;
  final List<_LegendItem> legends;

  const _ZoomableChart({
    required this.cardHeight,
    required this.width,
    required this.title,
    required this.child,
    required this.legends,
  });

  @override
  State<_ZoomableChart> createState() => _ZoomableChartState();
}

class _ZoomableChartState extends State<_ZoomableChart> {
  String _selectedFilter = 'Overall';

  @override
  Widget build(BuildContext context) {
    return Container(
      height: widget.cardHeight,
      padding: EdgeInsets.all(widget.width * 0.012),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  fontSize: widget.width * 0.01,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1D1F),
                ),
              ),
              Row(
                children: [
                  _buildFilterButton('Week'),
                  SizedBox(width: widget.width * 0.005),
                  _buildFilterButton('Month'),
                  SizedBox(width: widget.width * 0.005),
                  _buildFilterButton('Year'),
                  SizedBox(width: widget.width * 0.005),
                  _buildFilterButton('Overall'),
                ],
              ),
            ],
          ),
          SizedBox(height: widget.cardHeight * 0.04),
          Expanded(
            child: widget.child(_selectedFilter),
          ),
          SizedBox(height: widget.cardHeight * 0.03),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: widget.legends.map((legend) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: widget.width * 0.008),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: widget.width * 0.007,
                      height: widget.width * 0.007,
                      decoration: BoxDecoration(
                        color: legend.color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    SizedBox(width: widget.width * 0.003),
                    Text(
                      legend.label,
                      style: TextStyle(
                        fontSize: widget.width * 0.007,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String filter) {
    final isSelected = _selectedFilter == filter;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedFilter = filter;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: widget.width * 0.008,
          vertical: widget.cardHeight * 0.02,
        ),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          filter,
          style: TextStyle(
            fontSize: widget.width * 0.007,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.grey[700],
          ),
        ),
      ),
    );
  }
}

// Updated filter helper for Overall
List<dynamic> _filterDataByTime(List<dynamic> data, String timeFilter) {
  switch (timeFilter) {
    case 'Week':
      return data.take(1).toList();
    case 'Month':
      return data.take(4).toList();
    case 'Year':
      return data.take(12).toList();
    case 'Overall':
      return data;
    default:
      return data;
  }
}

class _LegendItem {
  final String label;
  final Color color;

  _LegendItem(this.label, this.color);
}

// Custom Funnel Chart Painter
class FunnelChartPainter extends CustomPainter {
  final double pendingPercent;
  final double approvedPercent;
  final double rejectedPercent;

  FunnelChartPainter({
    required this.pendingPercent,
    required this.approvedPercent,
    required this.rejectedPercent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;

    // Pending (Orange) - Top
    paint.color = Colors.orange;
    final pendingPath = Path()
      ..moveTo(size.width * 0.1, 0)
      ..lineTo(size.width * 0.9, 0)
      ..lineTo(size.width * 0.8, size.height * 0.33)
      ..lineTo(size.width * 0.2, size.height * 0.33)
      ..close();
    canvas.drawPath(pendingPath, paint);

    // Approved (Green) - Middle
    paint.color = Colors.green;
    final approvedPath = Path()
      ..moveTo(size.width * 0.2, size.height * 0.33)
      ..lineTo(size.width * 0.8, size.height * 0.33)
      ..lineTo(size.width * 0.7, size.height * 0.66)
      ..lineTo(size.width * 0.3, size.height * 0.66)
      ..close();
    canvas.drawPath(approvedPath, paint);

    // Rejected (Red) - Bottom
    paint.color = Colors.red;
    final rejectedPath = Path()
      ..moveTo(size.width * 0.3, size.height * 0.66)
      ..lineTo(size.width * 0.7, size.height * 0.66)
      ..lineTo(size.width * 0.6, size.height)
      ..lineTo(size.width * 0.4, size.height)
      ..close();
    canvas.drawPath(rejectedPath, paint);

    // Draw percentage text
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    // Pending text
    textPainter.text = TextSpan(
      text: '${(pendingPercent * 100).toInt()}%',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(size.width * 0.5 - textPainter.width / 2, size.height * 0.12),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}


class _DeviceStatusCard extends StatefulWidget {
  final double cardHeight;
  final double width;
  final VendorDashboardResponse dashboard;

  const _DeviceStatusCard({
    required this.cardHeight,
    required this.width,
    required this.dashboard,
  });

  @override
  State<_DeviceStatusCard> createState() => _DeviceStatusCardState();
}

class _DeviceStatusCardState extends State<_DeviceStatusCard> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final devices = widget.dashboard.data.deviceStatuses;
    final online = devices.where((d) => d.status == 'Online').length;
    final offline = devices.where((d) => d.status == 'Offline').length;

    return Container(
      height: widget.cardHeight,
      padding: EdgeInsets.all(widget.width * 0.012),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Device Status',
                style: TextStyle(
                  fontSize: widget.width * 0.01,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1A1D1F),
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'View All →',
                  style: TextStyle(fontSize: widget.width * 0.008),
                ),
              ),
            ],
          ),
          SizedBox(height: widget.cardHeight * 0.03),
          Row(
            children: [
              _buildDeviceStatusSummary('Online', online, Colors.green),
              SizedBox(width: widget.width * 0.02),
              _buildDeviceStatusSummary('Offline', offline, Colors.red),
            ],
          ),
          SizedBox(height: widget.cardHeight * 0.03),

          // Table Header
          Container(
            padding: EdgeInsets.symmetric(vertical: widget.cardHeight * 0.02, horizontal: widget.width * 0.01),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: widget.width * 0.01,
                  child: Text(
                    '',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: widget.width * 0.007,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    'Device Name',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: widget.width * 0.007,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'Model',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: widget.width * 0.007,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    'MAC ID',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: widget.width * 0.007,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
                SizedBox(
                  width: widget.width * 0.05,
                  child: Text(
                    'Status',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: widget.width * 0.007,
                      color: const Color(0xFF6B7280),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: widget.cardHeight * 0.02),

          // Scrollable Table Body
          Expanded(
            child: devices.isEmpty
                ? const Center(child: Text('No devices'))
                : Scrollbar(
              controller: _scrollController,
              thumbVisibility: true,
              child: ListView.separated(
                controller: _scrollController,
                itemCount: devices.length,
                separatorBuilder: (context, index) => Divider(
                  height: 1,
                  color: Colors.grey[200],
                ),
                itemBuilder: (context, index) {
                  final device = devices[index];
                  return Container(
                    padding: EdgeInsets.symmetric(
                      vertical: widget.cardHeight * 0.02,
                      horizontal: widget.width * 0.01,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: widget.width * 0.01,
                          child: Container(
                            width: widget.width * 0.006,
                            height: widget.width * 0.006,
                            decoration: BoxDecoration(
                              color: device.status == 'Online' ? Colors.green : Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            device.deviceName,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: widget.width * 0.007,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            device.modelNo,
                            style: TextStyle(
                              fontSize: widget.width * 0.007,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            device.macId,
                            style: TextStyle(
                              fontSize: widget.width * 0.007,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        SizedBox(
                          width: widget.width * 0.05,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: widget.width * 0.008,
                              vertical: widget.cardHeight * 0.01,
                            ),
                            decoration: BoxDecoration(
                              color: (device.status == 'Online' ? Colors.green : Colors.red).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              device.status,
                              style: TextStyle(
                                color: device.status == 'Online' ? Colors.green : Colors.red,
                                fontSize: widget.width * 0.006,
                                fontWeight: FontWeight.w600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildDeviceStatusSummary(String label, int count, Color color) {
    return Row(
      children: [
        Container(
          width: widget.width * 0.006,
          height: widget.width * 0.006,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: widget.width * 0.004),
        Text(
          '$label: ',
          style: TextStyle(fontSize: widget.width * 0.007, color: const Color(0xFF6B7280)),
        ),
        Text(
          '$count',
          style: TextStyle(
            fontSize: widget.width * 0.008,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }
}


