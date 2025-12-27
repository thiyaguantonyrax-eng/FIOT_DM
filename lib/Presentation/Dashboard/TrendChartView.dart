import 'dart:convert';
import 'package:fiotplatform_web/Presentation/Dashboard/vintage_Theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../Helper/helper.dart';
import '../../Riverpod/room_Notifier/room_Details.dart';

class TrendChartView extends ConsumerStatefulWidget {
  const TrendChartView({super.key});

  @override
  ConsumerState<TrendChartView> createState() => _TrendChartViewState();
}

class _TrendChartViewState extends ConsumerState<TrendChartView> {
  DateTime? date = DateTime.now();
  String cDate = DateTime.now().toString().split(" ")[0];

  var trendFlg = "1";
  TimeRange _value = TimeRange.d1;

  // UI controls:
  ChartType _chartType = ChartType.bar; // will be overridden by API Data.ChartType
  String? _selectedComponent; // single component to display (for bar/line)

  @override
  Widget build(BuildContext context) {
    final key =
        "$trendFlg#$cDate#${Helper.currentMacId}#${Helper.Edgeid}#${Helper.comID}";
    final trendAsync = ref.watch(getTrendByMac(key));
    final size = MediaQuery.sizeOf(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1320),
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 20.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Trend',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(height: 12.h),

                  // Time range segmented
                  SizedBox(
                    width: 0.95.sw,
                    child: TimeRangeSegmented(
                      value: _value,
                      onChanged: (v) {
                        setState(() {
                          _value = v;
                          if (_value == TimeRange.all) {
                            trendFlg = "1";
                          } else if (_value == TimeRange.d1) {
                            date = DateTime.now();
                            trendFlg = "1";
                          } else if (_value == TimeRange.m1) {
                            date = DateTime.now();
                            trendFlg = "2";
                          } else if (_value == TimeRange.w1) {
                            date = DateTime.now();
                            trendFlg = "3";
                          } else if (_value == TimeRange.y1) {
                            date = DateTime.now();
                            trendFlg = "4";
                          }
                          refreshTrend();
                        });
                      },
                    ),
                  ),

                  SizedBox(height: 12.h),

                  // Main content
                  trendAsync.when(
                    data: (trendData) {
                      Map<String, dynamic>? trendMap;
                      String? jsonError;

                      try {
                        if (trendData.trim().isEmpty) {
                          jsonError = 'Empty response';
                        } else {
                          final decoded = jsonDecode(trendData);
                          if (decoded is Map<String, dynamic>) {
                            trendMap = decoded;
                          } else {
                            jsonError = 'Unexpected data format';
                          }
                        }
                      } on FormatException {
                        return _prettyError(
                          title: "Something went wrong",
                          description:
                          "Please try again later or check your internet connection.",
                          onRetry: refreshTrend,
                        );
                      } catch (_) {
                        jsonError = 'Failed to parse data';
                      }

                      if (jsonError != null || trendMap == null) {
                        return SizedBox(
                          width: size.width / 1.1,
                          height: size.height / 1.9,
                          child: Center(
                            child: Text(jsonError ?? 'No data'),
                          ),
                        );
                      }

                      // Read chart type from API
                      final apiTypeStr = (trendMap['Data'][0]?['ChartType'] ?? '')
                          .toString()
                          .toLowerCase()
                          .trim();
                      final apiType = _parseApiChartType(apiTypeStr);
                      if (apiType != null && apiType != _chartType) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) setState(() => _chartType = apiType);
                        });
                      }

                      // Components dropdown list
                      final components =
                      _extractComponentNamesFromNewFormat(trendMap)
                          .where((n) => n.toLowerCase() != 'tamper')
                          .toList();

                      if (_chartType == ChartType.bar ||
                          _chartType == ChartType.line) {
                        if (_selectedComponent == null ||
                            !components.contains(_selectedComponent)) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            if (mounted && components.isNotEmpty) {
                              setState(
                                      () => _selectedComponent = components.first);
                            }
                          });
                        }
                      }

                      return Column(
                        children: [
                          SizedBox(
                            width: 0.95.sw,
                            child: _ModernControlBar(
                              components: components,
                              selectedComponent: (components
                                  .contains(_selectedComponent))
                                  ? _selectedComponent
                                  : (components.isNotEmpty
                                  ? components.first
                                  : null),
                              onComponentChanged: (val) =>
                                  setState(() => _selectedComponent = val),
                              chartType: _chartType,
                              onChartTypeChanged: (t) =>
                                  setState(() => _chartType = t),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: size.width / 1.05,
                            height: size.height / 1.9,
                            child: VintageThemeChart(
                              tData: trendMap,
                              chartType: _chartType,
                              selectedComponent: _chartType == ChartType.pie
                                  ? null
                                  : _selectedComponent,
                            ),
                          ),
                        ],
                      );
                    },
                    error: (error, s) => _prettyError(
                      title: "Something went wrong",
                      description:
                      "Please try again later or check your internet connection.",
                      onRetry: refreshTrend,
                    ),
                    loading: () => const _TrendLoadingShimmer(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }


  Future<void> refreshTrend() async {
    final today = DateTime.now().toString().split(" ")[0];
    cDate = today;
    final key = "$trendFlg#$today#${Helper.currentMacId}#${Helper.Edgeid}";
    ref.refresh(getTrendByMac(key));
  }

  // ---- Helpers for new format ----

  /// Map API "ChartType" string to enum.
  ChartType? _parseApiChartType(String s) {
    if (s.contains('pie')) return ChartType.pie;
    if (s.contains('line')) return ChartType.line;
    if (s.contains('bar')) return ChartType.bar;
    return null;
  }

  /// New format: Data.ChartData is a flat list with ComponentName / Value / TimeInterval
  List<String> _extractComponentNamesFromNewFormat(Map<String, dynamic> payload) {
    final data = (payload['Data'][0]?['ChartData'] as List?) ?? const [];
    final names = <String>{};
    for (final row in data.whereType<Map<String, dynamic>>()) {
      final name = row['ComponentName']?.toString().trim();
      if (name != null && name.isNotEmpty) names.add(name);
    }
    return names.toList();
  }

  Widget _prettyError({
    required String title,
    required String description,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 40.sp, color: Colors.redAccent),
            SizedBox(height: 24.h),
            Text(
              title,
              style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              description,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 28.h),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                padding: EdgeInsets.symmetric(horizontal: 40.w, vertical: 14.h),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: const Text("Retry", style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

enum TimeRange { d1, w1, m1, y1, all }

class TimeRangeSegmented extends StatelessWidget {
  const TimeRangeSegmented({
    super.key,
    required this.value,
    required this.onChanged,
    this.height = 36,
    this.background = const Color(0xFFF2F5FA),
  });

  final TimeRange value;
  final ValueChanged<TimeRange> onChanged;
  final double height;
  final Color background;

  static const _labels = {
    TimeRange.d1: '1d',
    TimeRange.w1: '1w',
    TimeRange.m1: '1m',
    TimeRange.y1: '1y',
    TimeRange.all: 'All Time',
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final items = TimeRange.values;
        final count = items.length;
        final w = c.maxWidth;
        final segW = w / count;
        final idx = items.indexOf(value);

        return Container(
          height: height,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                left: idx * segW + 3,
                top: 3,
                bottom: 3,
                width: segW - 6,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10.r),
                    border: const Border.fromBorderSide(BorderSide(color: Color(0xFFE5E9F0))),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: items.map((t) {
                  final i = items.indexOf(t);
                  final isSelected = i == idx;
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(10.r),
                      onTap: () => onChanged(t),
                      child: Center(
                        child: Text(
                          _labels[t]!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected ? const Color(0xFF111827) : const Color(0xFF9AA1AF),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Chart type control (Bar / Line / Pie)
class ChartTypeSegmented extends StatelessWidget {
  const ChartTypeSegmented({
    super.key,
    required this.value,
    required this.onChanged,
    this.height = 44,
    this.background = const Color(0xFFF2F5FA),
  });

  final ChartType value;
  final ValueChanged<ChartType> onChanged;
  final double height;
  final Color background;

  static const _labels = {
    ChartType.bar: 'Bar',
    ChartType.line: 'Line',
    ChartType.pie: 'Pie',
  };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final items = ChartType.values;
        final count = items.length;
        final w = c.maxWidth;
        final segW = w / count;
        final idx = items.indexOf(value);

        return Container(
          height: height,
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                left: idx * segW + 4,
                top: 4,
                bottom: 4,
                width: segW - 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: const Border.fromBorderSide(BorderSide(color: Color(0xFFE5E9F0))),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: items.map((t) {
                  final i = items.indexOf(t);
                  final isSelected = i == idx;
                  return Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12.r),
                      onTap: () => onChanged(t),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: Text(
                            _labels[t]!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                              color: isSelected ? const Color(0xFF0F172A) : const Color(0xFF9AA1AF),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Modern control bar: Component dropdown + ChartType segmented
class _ModernControlBar extends StatelessWidget {
  const _ModernControlBar({
    required this.components,
    required this.selectedComponent,
    required this.onComponentChanged,
    required this.chartType,
    required this.onChartTypeChanged,
  });

  final List<String> components;
  final String? selectedComponent;
  final ValueChanged<String?> onComponentChanged;
  final ChartType chartType;
  final ValueChanged<ChartType> onChartTypeChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10.r),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFE5E9F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, c) {
          final isNarrow = c.maxWidth < 560;
          final dropdown = _ComponentDropdown(
            components: components,
            selected: selectedComponent,
            onChanged: chartType == ChartType.pie ? (_) {} : onComponentChanged, // pie ignores component selection
            enabled: chartType != ChartType.pie, // disable on Pie
          );
          final segmented = ChartTypeSegmented(value: chartType, onChanged: onChartTypeChanged);

          return isNarrow
              ? Column(
            children: [
              dropdown,
              const SizedBox(height: 10),
              segmented,
            ],
          )
              : Row(
            children: [
              Expanded(flex: 3, child: dropdown),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: segmented),
            ],
          );
        },
      ),
    );
  }
}

class _ComponentDropdown extends StatelessWidget {
  const _ComponentDropdown({
    required this.components,
    required this.selected,
    required this.onChanged,
    this.enabled = true,
  });

  final List<String> components;
  final String? selected;
  final ValueChanged<String?> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      value: (components.contains(selected)) ? selected : (components.isNotEmpty ? components.first : null),
      items: components
          .map((c) => DropdownMenuItem<String>(
        value: c,
        child: Row(
          children: [
            const SizedBox(width: 8),
            Expanded(
              child: Text(c, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ))
          .toList(),
      onChanged: enabled ? onChanged : null,
      decoration: InputDecoration(
        labelText: 'Component',
        hintText: 'Select a component',
        filled: true,
        fillColor: enabled ? Colors.white : const Color(0xFFF5F6F8),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFF2563EB)),
        ),
      ),
      dropdownColor: Colors.white,
    );
  }
}

class _TrendLoadingShimmer extends StatelessWidget {
  const _TrendLoadingShimmer();

  Widget _box({
    double h = 16,
    double w = double.infinity,
    double r = 10,
    Color color = Colors.white,
  }) {
    return Container(
      height: h,
      width: w,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(r),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);

    return Shimmer.fromColors(
      baseColor: const Color(0xFFE5E7EB),
      highlightColor: const Color(0xFFF3F4F6),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // Segmented time-range placeholder
            Container(
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
              child: Row(
                children: List.generate(
                  5,
                      (i) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: i == 4 ? 0 : 6),
                      child: _box(h: double.infinity, r: 8, color: const Color(0xFFF9FAFB)),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Chart card skeleton
            Container(
              width: size.width * 0.95,
              height: size.height / 1.9,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Fake legend pills
                  Row(
                    children: List.generate(
                      3,
                          (i) => Padding(
                        padding: EdgeInsets.only(right: i == 2 ? 0 : 10),
                        child: _box(h: 18, w: 80, r: 20, color: const Color(0xFFF9FAFB)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Grid lines
                  ...List.generate(
                    4,
                        (i) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: _box(h: 1, w: double.infinity, r: 0, color: const Color(0xFFEAECEF)),
                    ),
                  ),
                  const Spacer(),

                  // Bars/line dots area (fake bars)
                  SizedBox(
                    height: 120,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        for (final h in const [60.0, 90.0, 45.0, 110.0, 80.0, 95.0, 50.0, 70.0])
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: _box(h: h, r: 8, color: const Color(0xFFF3F4F6)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
