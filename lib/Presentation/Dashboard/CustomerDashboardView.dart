import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../Models/Admin/admin_Dashboard_Model.dart';

class CustomerDashboardShellView extends StatelessWidget {
  const CustomerDashboardShellView({super.key, required this.data});
  final RoleBasedDashboardResponse data;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isLg = width >= 1200;
    final isMd = width >= 800;

    const double _kStatusCardHeight = 260; // tweak as you like

    final subTotal = data.data.subscriptionCount.newCount +
        data.data.subscriptionCount.expiryCount +
        data.data.subscriptionCount.renewCount;

    final deviceTotal =
        data.data.deviceCount.newCount +
            data.data.deviceCount.purchaseCount;

    final userTotal = data.data.userCount.newUserCount +
        data.data.userCount.integratorCount +
        data.data.userCount.vendorCount +
        data.data.userCount.engineerCount;

    final alertsTotal =
        data.data.alertsCount.lowPriorityCount +
            data.data.alertsCount.normalPriorityCount +
            data.data.alertsCount.highPriorityCount;

    final healthTotal =
        data.data.deviceHealthCount.onlineCount +
            data.data.deviceHealthCount.offlilneCount;

    final paymentsTotal =
        data.data.paymentCount.weeklyCount +
            data.data.paymentCount.monthlyCount +
            data.data.paymentCount.yearlyCount;

    final months = _months;

    List<int> buildMonthly<T>(
        Iterable<T> items,
        String Function(T e) monthSelector,
        int Function(T e) valueSelector,
        ) {
      final result = List<int>.filled(12, 0);
      for (final e in items) {
        final mStr = monthSelector(e);
        final m = _parseMonthIndex(mStr);
        if (m == null) continue;
        result[m - 1] += valueSelector(e);
      }
      return result;
    }

    final devicePurchase12 = buildMonthly(
      data.data.deviceTrend,
          (e) => e.month,
          (e) => e.purchaseCount,
    );
    final deviceNew12 = buildMonthly(
      data.data.deviceTrend,
          (e) => e.month,
          (e) => e.newCount,
    );

    final newUsers12 = buildMonthly(
      data.data.userTrend,
          (e) => e.month,
          (e) => e.newUserCount,
    );

    final alertsLow12 = buildMonthly(
      data.data.alertsTrend,
          (e) => e.month,
          (e) => e.lowPriorityCount,
    );
    final alertsNormal12 = buildMonthly(
      data.data.alertsTrend,
          (e) => e.month,
          (e) => e.normalPriorityCount,
    );
    final alertsHigh12 = buildMonthly(
      data.data.alertsTrend,
          (e) => e.month,
          (e) => e.highPriorityCount,
    );

    final subNew12 = buildMonthly(
      data.data.subscriptionTrend,
          (e) => e.month,
          (e) => e.newCount,
    );
    final subExpiry12 = buildMonthly(
      data.data.subscriptionTrend,
          (e) => e.month,
          (e) => e.expiryCount,
    );
    final subRenew12 = buildMonthly(
      data.data.subscriptionTrend,
          (e) => e.month,
          (e) => e.renewCount,
    );

    final stockIn12 = buildMonthly(
      data.data.stockTrend,
          (e) => e.month,
          (e) => e.deviceCount,
    );

    final online = data.data.deviceHealthCount.onlineCount;
    final offline = data.data.deviceHealthCount.offlilneCount;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 18.h),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer Dashboard',
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Short & sweet overview of subscriptions, devices, alerts and health.',
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),

            ],
          ),
        ),

        _AnimatedGrid(
          crossAxisCount: isLg
              ? 4
              : (isMd ? 3 : 2), // on phones = 2 per row
          children: [
            _MetricCard(
              title: "Subscriptions",
              total: "$subTotal",
              tint: const Color(0xFF053695),
              colornew: Colors.blue,
              icon: Icons.subscriptions_outlined,
              breakdowns: [
                MapEntry("New", "${data.data.subscriptionCount.newCount}"),
                MapEntry("Expiry", "${data.data.subscriptionCount.expiryCount}"),
                MapEntry("Renew", "${data.data.subscriptionCount.renewCount}"),
              ],
            ),
            _MetricCard(
              title: "Devices",
              total: "$deviceTotal",
              tint: const Color(0xFF10B981),
              colornew: Colors.green,
              icon: Icons.devices_other_outlined,
              breakdowns: [
                MapEntry("New", "${data.data.deviceCount.newCount}"),
                MapEntry("Purchase", "${data.data.deviceCount.purchaseCount}"),
                MapEntry("Stock", "${data.data.stockCount.deviceCount}"),
              ],
            ),
            _MetricCard(
              title: "Alerts",
              total: "$alertsTotal",
              tint: const Color(0xFFF59E0B),
              colornew: Colors.amber,
              icon: Icons.warning_amber_rounded,
              breakdowns: [
                MapEntry("Low", "${data.data.alertsCount.lowPriorityCount}"),
                MapEntry("Normal", "${data.data.alertsCount.normalPriorityCount}"),
                MapEntry("High", "${data.data.alertsCount.highPriorityCount}"),
              ],
            ),
            _MetricCard(
              title: "Device Health",
              total: "$healthTotal",
              tint: const Color(0xFF3B82F6),
              colornew: Colors.blueAccent,
              icon: Icons.health_and_safety_outlined,
              breakdowns: [
                MapEntry("Online", "$online"),
                MapEntry("Offline", "$offline"),
              ],
            ),
            /*_MetricCard(
              title: "Payments",
              total: "$paymentsTotal",
              tint: const Color(0xFF0EA5E9),
              colornew: Colors.lightBlueAccent,
              icon: Icons.payments_outlined,
              breakdowns: [
                MapEntry("Week", "${data.data.paymentCount.weeklyCount}"),
                MapEntry("Month", "${data.data.paymentCount.monthlyCount}"),
                MapEntry("Year", "${data.data.paymentCount.yearlyCount}"),
              ],
            ),*/
          ],
        ),


        SizedBox(height: 20.h),

        const _SectionHeader(title: "Key Trends"),
        SizedBox(height: 10.h),
        _ResponsiveRow(children: [
          _ResponsiveItem(
            span: 12,
            md: 6,
            lg: 6,
            child: _SlideFade(
              delayMs: 60,
              child: _DeviceMonthlyChartCard(
                months: months,
                purchase: devicePurchase12,
                newDevice: deviceNew12,
              ),
            ),
          ),
          _ResponsiveItem(
            span: 12,
            md: 6,
            lg: 6,
            child: _SlideFade(
              delayMs: 120,
              child: _DeviceStatusPieCard(
                online: online,
                offline: offline,
              ),
            ),
          ),
        ]),

        SizedBox(height: 16.h),

        const _SectionHeader(title: "Alerts & Subscriptions"),
        SizedBox(height: 10.h),
        _ResponsiveRow(children: [
          _ResponsiveItem(
            span: 12,
            md: 6,
            lg: 6,
            child: _SlideFade(
              delayMs: 180,
              child: _AlertsBarChartCard(
                months: months,
                low: alertsLow12,
                normal: alertsNormal12,
                high: alertsHigh12,
              ),
            ),
          ),
          _ResponsiveItem(
            span: 12,
            md: 6,
            lg: 6,
            child: _SlideFade(
              delayMs: 240,
              child: _SubscriptionMonthlyChartCard(
                months: months,
                newSubs: subNew12,
                expirySubs: subExpiry12,
                renewSubs: subRenew12,
              ),
            ),
          ),
        ]),
      ],
    );
  }
}

class _MetricCard extends StatefulWidget {
  const _MetricCard({
    super.key,
    required this.title,
    required this.total,
    required this.breakdowns,
    required this.tint,
    required this.colornew, // still available if you need later
    required this.icon,
  });

  final String title;
  final String total;
  final List<MapEntry<String, String>> breakdowns;
  final Color tint;
  final Color colornew;
  final IconData icon;

  @override
  State<_MetricCard> createState() => _MetricCardState();
}

class _MetricCardState extends State<_MetricCard> {
  bool _hover = false;

  LinearGradient _gradient(Color tint) {
    if (tint == const Color(0xFF053695)) {
      // Subscriptions
      return const LinearGradient(
        colors: [Color(0xFF053695), Color(0xFF3B82F6)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (tint == const Color(0xFF10B981)) {
      // Devices
      return const LinearGradient(
        colors: [Color(0xFF10B981), Color(0xFF6EE7B7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (tint == const Color(0xFFF59E0B)) {
      // Alerts
      return const LinearGradient(
        colors: [Color(0xFFF59E0B), Color(0xFFFDE68A)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (tint == const Color(0xFF3B82F6)) {
      // Device Health
      return const LinearGradient(
        colors: [Color(0xFF3B82F6), Color(0xFF93C5FD)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    if (tint == const Color(0xFF8B5CF6)) {
      // Clients / Users
      return const LinearGradient(
        colors: [Color(0xFF8B5CF6), Color(0xFFD8B4FE)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }

    // Fallback
    return LinearGradient(
      colors: [tint.withOpacity(0.9), tint.withOpacity(0.5)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final bool isSmall = width < 600;
    final bool isVerySmall = width < 400;

    final double titleSize = isVerySmall ? 14 : (isSmall ? 13 : 13);
    final double totalSize = isVerySmall ? 22 : (isSmall ? 21 : 20);
    final double labelSize = isVerySmall ? 12 : (isSmall ? 11.5 : 11);
    final double valueSize = isVerySmall ? 13 : (isSmall ? 12.5 : 12);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 150,
        width: 160,
        child: Card(
          elevation: _hover ? 6 : 3,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              gradient: _gradient(widget.tint),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ───────── Top Row ─────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          widget.icon,
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Title + Total
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: titleSize,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              widget.total,
                              style: GoogleFonts.inter(
                                fontSize: totalSize,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                                height: 1.05,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),
                  Container(
                    height: 1,
                    color: Colors.white.withOpacity(0.25),
                  ),
                  const SizedBox(height: 8),

                  // ───────── Breakdown rows ─────────
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    children: widget.breakdowns.map((e) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.key,
                            style: GoogleFonts.inter(
                              fontSize: labelSize,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            e.value,
                            style: GoogleFonts.inter(
                              fontSize: valueSize,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetricCard1 extends StatefulWidget {
  const _MetricCard1({
    super.key,
    required this.title,
    required this.total,
    required this.breakdowns,
    required this.tint,
    required this.colornew,
    required this.icon,
  });

  final String title;
  final String total;
  final List<MapEntry<String, String>> breakdowns; // Week / Month / Year
  final Color tint;
  final Color colornew;
  final IconData icon;

  @override
  State<_MetricCard1> createState() => __MetricCard1State();
}

class __MetricCard1State extends State<_MetricCard1> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isSmall = width < 600;

    final double titleSize = isSmall ? 14 : 15;
    final double totalSize = isSmall ? 24 : 26;
    final double labelSize = isSmall ? 11 : 12;
    final double valueSize = isSmall ? 14 : 15;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_hover ? 0.08 : 0.03),
              blurRadius: _hover ? 16 : 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ───────── Header (icon + title) ─────────
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    height: 40,
                    width: 40,
                    decoration: BoxDecoration(
                      color: widget.tint.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.icon,
                      color: widget.tint,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    widget.title,
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF111827),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ───────── Total payments ─────────
              Text(
                widget.total,
                style: TextStyle(
                  fontSize: totalSize,
                  fontWeight: FontWeight.w700,
                  color: widget.tint,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Total payments",
                style: TextStyle(
                  fontSize: labelSize,
                  color: Colors.grey[500],
                ),
              ),

              const SizedBox(height: 14),

              // ───────── Divider line ─────────
              const Divider(
                height: 1,
                thickness: 0.6,
              ),

              const SizedBox(height: 12),

              // ───────── Week / Month / Year ─────────
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: widget.breakdowns.map((e) {
                  return Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.key, // Week / Month / Year
                          style: TextStyle(
                            fontSize: labelSize,
                            color: Colors.grey[500],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          e.value,
                          style: TextStyle(
                            fontSize: valueSize,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF0EA5E9),
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget child;
  final Widget? trailing;

  const DashCard({
    super.key,
    required this.title,
    required this.child,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18.r);
    return Container(
      margin: EdgeInsets.only(bottom: 4.h),
      decoration: BoxDecoration(
        borderRadius: radius,
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.03),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          )),
                      if (subtitle != null)
                        Text(subtitle!,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: const Color(0xFF475569),
                            )),
                    ],
                  ),
                  const Spacer(),
                  if (trailing != null) trailing!,
                ],
              ),
              SizedBox(height: 12),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
              color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF334155),
          ),
        ),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(title,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF0F172A),
            )),
        const SizedBox(width: 8),
        Expanded(
          child: Container(
            height: 1,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFE2E8F0), Color(0x00E2E8F0)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _DeviceMonthlyChartCard extends StatelessWidget {
  final List<String> months;
  final List<int> purchase;
  final List<int> newDevice;

  const _DeviceMonthlyChartCard({
    required this.months,
    required this.purchase,
    required this.newDevice,
  });

  @override
  Widget build(BuildContext context) {
    return DashCard(
      title: 'Devices (Yearly)',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          _Legend(color: Color(0xFF3F51B5), label: 'Purchase'),
          SizedBox(width: 12),
          _Legend(color: Color(0xFF26A69A), label: 'New Devices'),
        ],
      ),
      child: SizedBox(
        height: 260,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: (months.length - 1).toDouble(),
            minY: 0,
            maxY: _niceMax([purchase, newDevice]),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
              const FlLine(
                  color: Color(0xFFE2E8F0), strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (v, _) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      v.toInt().toString(),
                      style: GoogleFonts.inter(fontSize: 11),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i < 0 || i >= months.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        months[i],
                        style: GoogleFonts.inter(fontSize: 11),
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
            ),
            lineBarsData: [
              _lineSeries(purchase, const Color(0xFF3F51B5)),
              _lineSeries(newDevice, const Color(0xFF26A69A)),
            ],
          ),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOutCubic,
        ),
      ),
    );
  }

  static LineChartBarData _lineSeries(List<int> data, Color color) {
    return LineChartBarData(
      isCurved: true,
      color: color,
      barWidth: 3,
      dotData: FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          colors: [color.withOpacity(.25), color.withOpacity(0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      spots: [
        for (var i = 0; i < data.length; i++)
          FlSpot(i.toDouble(), data[i].toDouble())
      ],
    );
  }
}

class _AlertsBarChartCard extends StatelessWidget {
  final List<String> months;
  final List<int> low, normal, high;

  const _AlertsBarChartCard({
    required this.months,
    required this.low,
    required this.normal,
    required this.high,
  });

  @override
  Widget build(BuildContext context) {
    final maxY = _niceMax([low, normal, high]);

    return DashCard(
      title: 'Alerts (Yearly)',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          _Legend(color: Color(0xFF60A5FA), label: 'Low'),
          SizedBox(width: 12),
          _Legend(color: Color(0xFF34D399), label: 'Normal'),
          SizedBox(width: 12),
          _Legend(color: Color(0xFFF87171), label: 'High'),
        ],
      ),
      child: SizedBox(
        height: 280,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
              const FlLine(
                  color: Color(0xFFE2E8F0), strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (v, _) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      v.toInt().toString(),
                      style: GoogleFonts.inter(fontSize: 11),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 2,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i < 0 || i >= months.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        months[i],
                        style: GoogleFonts.inter(fontSize: 11),
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            alignment: BarChartAlignment.spaceAround,
            barGroups: [
              for (var i = 0; i < months.length; i++)
                BarChartGroupData(
                  x: i,
                  barsSpace: 6,
                  barRods: [
                    BarChartRodData(
                      toY: (i < low.length
                          ? low[i].toDouble()
                          : 0),
                      width: 15,
                      color: const Color(0xFF60A5FA),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    BarChartRodData(
                      toY: (i < normal.length
                          ? normal[i].toDouble()
                          : 0),
                      width: 10,
                      color: const Color(0xFF34D399),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    BarChartRodData(
                      toY: (i < high.length
                          ? high[i].toDouble()
                          : 0),
                      width: 10,
                      color: const Color(0xFFF87171),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
            ],
          ),
          swapAnimationDuration:
          const Duration(milliseconds: 750),
          swapAnimationCurve: Curves.easeOutCubic,
        ),
      ),
    );
  }
}

class _DeviceStatusPieCard extends StatelessWidget {
  final int online, offline;
  const _DeviceStatusPieCard({
    required this.online,
    required this.offline,
  });

  @override
  Widget build(BuildContext context) {
    final total = (online + offline).clamp(1, 1 << 30);
    final onlinePct =
    (online / total * 100).toStringAsFixed(0);
    final offlinePct =
    (offline / total * 100).toStringAsFixed(0);

    return DashCard(
      title: 'Device Status',
      subtitle: 'Online vs Offline',
      child: SizedBox(
        height: 240,
        child: Row(
          children: [
            Expanded(
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 52,
                  sections: [
                    PieChartSectionData(
                      value: online.toDouble(),
                      title: '$onlinePct%',
                      radius: 70,
                      color: const Color(0xFF26A69A),
                      titleStyle: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                    PieChartSectionData(
                      value: offline.toDouble(),
                      title: '$offlinePct%',
                      radius: 58,
                      color: const Color(0xFFF43F5E),
                      titleStyle: GoogleFonts.inter(
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                swapAnimationDuration:
                const Duration(milliseconds: 650),
                swapAnimationCurve: Curves.easeOutCubic,
              ),
            ),
            SizedBox(width: 12.w),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _Legend(color: Color(0xFF26A69A), label: 'Online'),
                SizedBox(height: 8),
                _Legend(color: Color(0xFFF43F5E), label: 'Offline'),
              ],
            ),
            SizedBox(width: 8.w),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionMonthlyChartCard extends StatelessWidget {
  final List<String> months;
  final List<int> newSubs;
  final List<int> expirySubs;
  final List<int> renewSubs;

  const _SubscriptionMonthlyChartCard({
    required this.months,
    required this.newSubs,
    required this.expirySubs,
    required this.renewSubs,
  });

  @override
  Widget build(BuildContext context) {
    final maxY =
    _niceMax([newSubs, expirySubs, renewSubs]);

    return DashCard(
      title: 'Subscription Trend (Yearly)',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          _Legend(color: Color(0xFF3F51B5), label: 'New'),
          SizedBox(width: 12),
          _Legend(color: Color(0xFFF59E0B), label: 'Expiry'),
          SizedBox(width: 12),
          _Legend(color: Color(0xFF26A69A), label: 'Renew'),
        ],
      ),
      child: SizedBox(
        height: 280,
        child: BarChart(
          BarChartData(
            maxY: maxY,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
              const FlLine(
                  color: Color(0xFFE2E8F0), strokeWidth: 1),
            ),
            titlesData: FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  getTitlesWidget: (v, _) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Text(
                      v.toInt().toString(),
                      style: GoogleFonts.inter(fontSize: 11),
                    ),
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: 1,
                  getTitlesWidget: (v, _) {
                    final i = v.toInt();
                    if (i < 0 || i >= months.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        months[i],
                        style: GoogleFonts.inter(fontSize: 11),
                      ),
                    );
                  },
                ),
              ),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
            ),
            borderData: FlBorderData(show: false),
            alignment: BarChartAlignment.spaceAround,
            barGroups: [
              for (var i = 0; i < months.length; i++)
                BarChartGroupData(
                  x: i,
                  barsSpace: 6,
                  barRods: [
                    BarChartRodData(
                      toY: (i < newSubs.length
                          ? newSubs[i].toDouble()
                          : 0),
                      width: 10,
                      color: const Color(0xFF3F51B5),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    BarChartRodData(
                      toY: (i < expirySubs.length
                          ? expirySubs[i].toDouble()
                          : 0),
                      width: 10,
                      color: const Color(0xFFF59E0B),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    BarChartRodData(
                      toY: (i < renewSubs.length
                          ? renewSubs[i].toDouble()
                          : 0),
                      width: 10,
                      color: const Color(0xFF26A69A),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ],
                ),
            ],
          ),
          swapAnimationDuration:
          const Duration(milliseconds: 750),
          swapAnimationCurve: Curves.easeOutCubic,
        ),
      ),
    );
  }
}

class _ResponsiveRow extends StatelessWidget {
  final List<_ResponsiveItem> children;
  final int maxCols;
  const _ResponsiveRow({required this.children, this.maxCols = 2});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final w = c.maxWidth;
      int cols = w <= 480 ? 1 : (w <= 920 ? 2 : 3);
      cols = cols.clamp(1, maxCols);
      const gap = 12.0;

      final rows = <List<Widget>>[];
      var cur = <Widget>[];
      var curSpan = 0;

      for (final item in children) {
        final span = item._spanFor(cols);
        if (curSpan + span > cols) {
          rows.add(cur);
          cur = [];
          curSpan = 0;
        }
        cur.add(Expanded(flex: span, child: item.child));
        curSpan += span;
      }
      if (cur.isNotEmpty) rows.add(cur);

      return Column(
        children: [
          for (var r = 0; r < rows.length; r++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < rows[r].length; i++) ...[
                  rows[r][i],
                  if (i != rows[r].length - 1)
                    const SizedBox(width: gap),
                ],
              ],
            ),
            if (r != rows.length - 1) const SizedBox(height: gap),
          ],
        ],
      );
    });
  }
}

class _ResponsiveItem {
  final int span;
  final int? md;
  final int? lg;
  final Widget child;
  const _ResponsiveItem({
    required this.span,
    this.md,
    this.lg,
    required this.child,
  });

  int _spanFor(int cols) {
    final use = (cols == 1)
        ? span
        : (cols == 2 ? (md ?? span) : (lg ?? md ?? span));
    final portion = (use / 12.0);
    return portion <= (1 / cols)
        ? 1
        : (portion <= (2 / cols) ? 2 : cols);
  }
}

class _SlideFade extends StatefulWidget {
  final Widget child;
  final int delayMs;
  const _SlideFade({required this.child, this.delayMs = 0});

  @override
  State<_SlideFade> createState() => _SlideFadeState();
}

class _SlideFadeState extends State<_SlideFade> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _opacity =
  CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  late final Animation<Offset> _offset = Tween<Offset>(
    begin: const Offset(0, .06),
    end: Offset.zero,
  ).animate(CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutCubic,
  ));

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: widget.delayMs), _c.forward);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _offset, child: widget.child),
    );
  }
}

class _AnimatedGrid extends StatelessWidget {
  final int crossAxisCount;
  final List<Widget> children;
  const _AnimatedGrid({
    required this.crossAxisCount,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final rows = (children.length / crossAxisCount).ceil();
    final grid = <Widget>[];
    var idx = 0;
    for (var r = 0; r < rows; r++) {
      final rowChildren = <Widget>[];
      for (var c = 0; c < crossAxisCount; c++) {
        if (idx >= children.length) break;
        rowChildren.add(Expanded(
          child: _SlideFade(
            delayMs: (r * crossAxisCount + c) * 60,
            child: children[idx],
          ),
        ));
        if (c != crossAxisCount - 1) rowChildren.add(SizedBox(width: 12.w));
        idx++;
      }
      grid.add(Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren));
      if (r != rows - 1) grid.add(SizedBox(height: 12.h));
    }
    return Column(children: grid);
  }
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

int? _parseMonthIndex(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;

  if (RegExp(r'^\d{1,2}$').hasMatch(s)) {
    final n = int.tryParse(s);
    if (n != null && n >= 1 && n <= 12) return n;
  }

  if (s.contains('-') || s.contains('/')) {
    final parts = s.split(RegExp(r'[-/]'));
    for (final p in parts) {
      if (RegExp(r'^\d{1,2}$').hasMatch(p)) {
        final n = int.tryParse(p);
        if (n != null && n >= 1 && n <= 12) return n;
      }
    }
  }

  final lower = s.toLowerCase();
  const monthNames = {
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };

  for (final e in monthNames.entries) {
    if (lower.startsWith(e.key)) return e.value;
  }
  return null;
}

double _niceMax(List<List<int>> series) {
  final maxVal =
  series.expand((e) => e).fold<int>(0, (m, v) => v > m ? v : m).toDouble();
  if (maxVal <= 0) return 10;
  const steps = [10, 20, 25, 50, 100, 200, 500, 1000, 2000, 5000, 10000];
  for (final s in steps) {
    if (maxVal <= s) return s.toDouble();
  }
  return (maxVal / 50.0).ceil() * 50.0;
}