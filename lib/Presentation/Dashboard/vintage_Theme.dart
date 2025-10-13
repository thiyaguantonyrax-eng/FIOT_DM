// vintage_theme_chart.dart
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb, mapEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_echarts/flutter_echarts.dart';
import 'package:fl_chart/fl_chart.dart';

enum ChartType { bar, line, pie }

class VintageThemeChart extends StatefulWidget {
  final Map<String, dynamic> tData;
  final ChartType chartType;
  final String? selectedComponent;

  const VintageThemeChart({
    super.key,
    required this.tData,
    required this.chartType,
    required this.selectedComponent,
  });

  @override
  State<VintageThemeChart> createState() => _VintageThemeChartState();
}

class _VintageThemeChartState extends State<VintageThemeChart> {
  // --- ECharts theme script (non-web only) ---
  String? _extraScript; // JS to register 'vintage'
  String? _option;      // ECharts option (non-web)

  // Tailwind-like palette
  static const String _green = '#10B981';
  static const String _amber = '#FE9900';
  static const String _red = '#EF4444';
  static const List<String> _palette = [_green, _amber, _red];

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _loadThemeAndBuild(); // ECharts needs theme registration via WebView (mobile/desktop)
    } else {
      // Web path uses fl_chart (no WebView), no theme load required.
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(covariant VintageThemeChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed = !mapEquals(oldWidget.tData, widget.tData) ||
        oldWidget.chartType != widget.chartType ||
        oldWidget.selectedComponent != widget.selectedComponent;

    if (!changed) return;

    if (kIsWeb) {
      // fl_chart path: just rebuild
      setState(() {});
    } else {
      // ECharts path: rebuild option
      _buildOption();
    }
  }

  Future<void> _loadThemeAndBuild() async {
    try {
      final raw = await rootBundle.loadString('assets/newjson/vintage.json');
      final String objLiteral = jsonEncode(jsonDecode(raw));
      _extraScript = '''
        (function(){
          try {
            var obj = $objLiteral;
            echarts.registerTheme('vintage', obj);
          } catch (e) { console.error('Theme register error:', e); }
        })();
      ''';
    } catch (_) {
      _extraScript = '''
        (function(){ try { echarts.registerTheme('vintage', {}); } catch(e){} })();
      ''';
    } finally {
      _buildOption();
      if (mounted) setState(() {});
    }
  }

  void _buildOption() {
    if (widget.chartType == ChartType.pie) {
      _option = _buildOptionPie(widget.tData);
    } else {
      final all = _extractComponentNamesFromNewFormat(widget.tData)
          .where((n) => n.toLowerCase() != 'tamper')
          .toList();
      final chosen = (widget.selectedComponent != null && all.contains(widget.selectedComponent))
          ? widget.selectedComponent
          : (all.isNotEmpty ? all.first : null);

      final seriesType = widget.chartType == ChartType.bar ? 'bar' : 'line';
      _option = _buildOptionSingleComponentFromChartData(
        widget.tData,
        chosen,
        seriesType: seriesType,
        smoothLines: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // --- WEB: fl_chart (no WebView; avoids setBackgroundColor crash) ---
    if (kIsWeb) {
      if (_isEmptyData(widget.tData)) {
        return const _WaitingState(); // nice waiting placeholder
      }
      switch (widget.chartType) {
        case ChartType.pie:
          return _WebPieChart(
            entries: _pieEntries(widget.tData),
            colorFor: _colorForLabel,
          );
        case ChartType.bar:
          final comp = _resolveComponent(widget.tData, widget.selectedComponent);
          final series = _seriesForComponent(widget.tData, comp);
          return _WebBarChart(series: series, label: comp ?? 'Series', colorHex: _colorForLabel(comp ?? '', 0));
        case ChartType.line:
          final comp = _resolveComponent(widget.tData, widget.selectedComponent);
          final series = _seriesForComponent(widget.tData, comp);
          return _WebLineChart(series: series, label: comp ?? 'Series', colorHex: _colorForLabel(comp ?? '', 0));
      }
    }

    // --- MOBILE/DESKTOP: ECharts ---
    if (_extraScript == null) return const _WaitingState();
    if (_option == null) {
      // If theme loaded but option hasn’t built yet, build it now.
      _buildOption();
      if (_option == null) return const _WaitingState();
    }

    // IMPORTANT: put this inside a parent with a fixed height, e.g. SizedBox(height: 360).
    return SizedBox.expand(
      child: Echarts(
        key: const ValueKey('vintage-echarts'),
        option: _option!,
        theme: 'vintage',
        extraScript: _extraScript!,
        captureAllGestures: true,
        // Avoid setting backgroundColor so the underlying plugin
        // won’t call WebViewController.setBackgroundColor on platforms that lack it.
      ),
    );
  }

  // ----------------- Data helpers (shared) -----------------
  bool _isEmptyData(Map<String, dynamic> payload) {
    final list = (payload['Data'] is List ? payload['Data'] : const []);
    if (list is! List || list.isEmpty) return true;
    final cd = (list[0]?['ChartData'] as List?) ?? const [];
    return cd.isEmpty;
  }

  List<String> _extractComponentNamesFromNewFormat(Map<String, dynamic> payload) {
    final list = (payload['Data'][0]?['ChartData'] as List?) ?? const [];
    final names = <String>{};
    for (final row in list.whereType<Map<String, dynamic>>()) {
      final name = row['ComponentName']?.toString().trim();
      if (name != null && name.isNotEmpty) names.add(name);
    }
    return names.toList();
  }

  String _resolveComponent(Map<String, dynamic> payload, String? wanted) {
    final all = _extractComponentNamesFromNewFormat(payload).where((n) => n.toLowerCase() != 'tamper').toList();
    if (wanted != null && all.contains(wanted)) return wanted;
    return all.isNotEmpty ? all.first : '';
  }

  // label → hex color (G/A/R)
  String _colorForLabel(String label, int index) {
    final l = label.toLowerCase();
    if (l.contains('very good') || l.contains('excellent') || l.contains('great') || l.contains('ok') || l.contains('normal')) return _green;
    if (l.contains('bad') || l.contains('poor') || l.contains('fail') || l.contains('critical') || l.contains('alert')) return _red;
    if (l == 'good' || l.contains('avg') || l.contains('average') || l.contains('moderate') || l.contains('warning') || l.contains('fair') || l.contains('medium')) return _amber;
    return _palette[index % _palette.length];
  }

  num _parseNumeric(dynamic raw) {
    if (raw == null) return 0;
    if (raw is num) return raw;
    final s = raw.toString().trim();
    if (s.isEmpty) return 0;
    final i = int.tryParse(s);
    if (i != null) return i;
    final d = double.tryParse(s);
    return d ?? 0;
  }

  // ----------------- ECharts option builders (non-web) -----------------
  String _buildOptionPie(Map<String, dynamic> payload) {
    final entries = _pieEntries(payload);
    if (entries.isEmpty) {
      return jsonEncode({'title': {'text': 'No data'}, 'series': []});
    }

    final data = <Map<String, dynamic>>[];
    for (var i = 0; i < entries.length; i++) {
      final e = entries[i];
      data.add({
        'value': e.value,
        'name': e.name,
        'itemStyle': {'color': e.hex},
      });
    }

    final option = {
      'color': _palette,
      'tooltip': {'trigger': 'item', 'formatter': '{b}: {c} ({d}%)'},
      'legend': {'orient': 'horizontal', 'bottom': 0},
      'series': [
        {
          'name': 'Distribution',
          'type': 'pie',
          'radius': ['35%', '65%'],
          'avoidLabelOverlap': true,
          'itemStyle': {'borderRadius': 8, 'borderColor': '#fff', 'borderWidth': 1},
          'label': {'show': true, 'formatter': '{b}: {d}%'},
          'labelLine': {'show': true},
          'data': data,
        }
      ],
    };
    return jsonEncode(option);
  }

  String _buildOptionSingleComponentFromChartData(
      Map<String, dynamic> payload,
      String? componentName, {
        String seriesType = 'bar',
        bool smoothLines = true,
      }) {
    final rows = (payload['Data'][0]?['ChartData'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? const [];
    if (rows.isEmpty || (componentName == null || componentName.isEmpty)) {
      return jsonEncode({'title': {'text': 'No data'}, 'xAxis': {'type': 'category', 'data': []}, 'yAxis': {'type': 'value'}, 'series': []});
    }

    final compRows = rows.where((r) => (r['ComponentName'] ?? '').toString().trim() == componentName).toList();
    final iter = compRows.isEmpty ? rows : compRows;

    final xAxis = <String>[];
    final values = <num>[];
    for (var idx = 0; idx < iter.length; idx++) {
      final row = iter[idx];
      final time = (row['TimeInterval'] ?? row['Time'] ?? '').toString().trim();
      xAxis.add(time.isNotEmpty ? time : 'Row ${idx + 1}');
      values.add(_parseNumeric(row['Value']));
    }

    final seriesColor = _colorForLabel(componentName, 0);
    final series = <String, dynamic>{
      'name': componentName,
      'type': seriesType,
      'data': values,
      'emphasis': {'focus': 'series'},
      'itemStyle': {'color': seriesColor},
    };

    if (seriesType == 'bar') {
      series['barWidth'] = '39%';
      series['itemStyle'] = {'borderRadius': [8, 8, 0, 0], 'color': seriesColor};
    } else {
      series['smooth'] = smoothLines;
      series['symbol'] = 'circle';
      series['symbolSize'] = 6;
      series['lineStyle'] = {'width': 2, 'color': seriesColor};
      series['itemStyle'] = {'color': seriesColor};
    }

    final option = {
      'color': _palette,
      'tooltip': {'trigger': 'axis', 'axisPointer': {'type': seriesType == 'bar' ? 'shadow' : 'line'}},
      'legend': {'data': [componentName]},
      'grid': {'left': '6%', 'right': '4%', 'bottom': '12%', 'containLabel': true},
      'xAxis': {'type': 'category', 'boundaryGap': seriesType == 'bar', 'data': xAxis},
      'yAxis': {'type': 'value'},
      'dataZoom': (xAxis.length > 12)
          ? [
        {'type': 'slider', 'height': 18, 'bottom': 6},
        {'type': 'inside'}
      ]
          : [],
      'series': [series],
    };

    return jsonEncode(option);
  }

  // ----------------- fl_chart builders (web) -----------------
  // Pie entries (name,value,hex)
  List<_PieEntry> _pieEntries(Map<String, dynamic> payload) {
    final rows = (payload['Data'][0]?['ChartData'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? const [];
    final out = <_PieEntry>[];
    var i = 0;
    for (final r in rows) {
      final name = (r['ComponentName'] ?? '').toString().trim();
      if (name.isEmpty || name.toLowerCase() == 'tamper') continue;
      out.add(_PieEntry(name: name, value: _parseNumeric(r['Value']).toDouble(), hex: _colorForLabel(name, i++)));
    }
    return out;
  }

  // Time-series for a component (x labels + y values)
  _Series _seriesForComponent(Map<String, dynamic> payload, String? comp) {
    final rows = (payload['Data'][0]?['ChartData'] as List?)?.whereType<Map<String, dynamic>>().toList() ?? const [];
    final iter = rows.where((r) => (r['ComponentName'] ?? '').toString().trim() == comp).toList();
    final list = iter.isEmpty ? rows : iter;

    final labels = <String>[];
    final values = <double>[];
    for (var idx = 0; idx < list.length; idx++) {
      final r = list[idx];
      final t = (r['TimeInterval'] ?? r['Time'] ?? '').toString().trim();
      labels.add(t.isNotEmpty ? t : 'Row ${idx + 1}');
      values.add(_parseNumeric(r['Value']).toDouble());
    }
    return _Series(labels: labels, values: values);
  }
}

// -------------------- WEB widgets (fl_chart) --------------------

class _WebPieChart extends StatelessWidget {
  const _WebPieChart({required this.entries, required this.colorFor});
  final List<_PieEntry> entries;
  final String Function(String label, int index) colorFor;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const _EmptyChart();
    final total = entries.fold<double>(0, (a, b) => a + b.value);
    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 48,
        sections: [
          for (var i = 0; i < entries.length; i++)
            PieChartSectionData(
              value: entries[i].value,
              title: total > 0 ? '${(entries[i].value / total * 100).toStringAsFixed(0)}%' : '0%',
              radius: 70,
              color: _hex(entries[i].hex),
              titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white),
            ),
        ],
      ),
    );
  }
}

class _WebLineChart extends StatelessWidget {
  const _WebLineChart({required this.series, required this.label, required this.colorHex});
  final _Series series;
  final String label;
  final String colorHex;

  @override
  Widget build(BuildContext context) {
    if (series.values.isEmpty) return const _EmptyChart();
    final spots = <FlSpot>[
      for (var i = 0; i < series.values.length; i++) FlSpot(i.toDouble(), series.values[i]),
    ];
    final maxY = series.values.fold<double>(0, (m, e) => math.max(m, e)) * 1.1;

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (spots.length - 1).toDouble(),
        minY: 0,
        maxY: maxY == 0 ? 1 : maxY,
        gridData: FlGridData(show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: (spots.length / 6).clamp(1, 6).toDouble(),
              getTitlesWidget: (v, meta) {
                final i = v.round();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(i >= 0 && i < series.labels.length ? series.labels[i] : '', style: const TextStyle(fontSize: 10)),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 34)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            barWidth: 3,
            color: _hex(colorHex),
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, gradient: LinearGradient(colors: [_hex(colorHex).withOpacity(.30), _hex(colorHex).withOpacity(0)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
          ),
        ],
      ),
    );
  }
}

class _WebBarChart extends StatelessWidget {
  const _WebBarChart({
    required this.series,
    required this.label,
    required this.colorHex,
  });

  final _Series series;
  final String label;
  final String colorHex;

  @override
  Widget build(BuildContext context) {
    if (series.values.isEmpty) return const _EmptyChart();

    // --- Nice axis scaling ---
    final rawMax = series.values.fold<double>(0, (m, v) => math.max(m, v));
    final step   = _niceNum((rawMax == 0 ? 1 : rawMax) / 5, round: true);
    final maxY   = ((rawMax / step).ceil() * step).toDouble();

    // --- Bars + spacing ---
    final barWidth = series.values.length <= 12
        ? 18.0
        : math.max(6.0, 180.0 / series.values.length);

    final groups = <BarChartGroupData>[
      for (var i = 0; i < series.values.length; i++)
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: series.values[i],
              width: barWidth,
              borderRadius: BorderRadius.circular(6),
              color: _hex(colorHex),
            ),
          ],
        ),
    ];

    // Show ≈ up to 6 bottom labels
    final showEvery = (series.labels.length / 6).clamp(1, 6).floor();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceBetween,
        minY: 0,
        maxY: maxY == 0 ? 1 : maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: step,
          getDrawingHorizontalLine: (v) =>
              FlLine(strokeWidth: 0.8, color: Colors.black12),
        ),
        borderData: FlBorderData(show: false),
        barGroups: groups,
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            //tooltipBgColor: Colors.black87,
            getTooltipItem: (group, groupIndex, rod, rodIndex) => BarTooltipItem(
              '${series.labels[group.x]} \n${_fmt(rod.toY)}',
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              interval: 1,
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                final show = i % showEvery == 0;
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: SizedBox(
                    width: 48, // ensures single-line, no wrap
                    child: Text(
                      show && i >= 0 && i < series.labels.length ? series.labels[i] : '',
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.fade,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 10),
                    ),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44, // wider so "12K" doesn't wrap
              interval: step,
              getTitlesWidget: (v, meta) => SizedBox(
                width: 44,
                child: Text(
                  _fmt(v),
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.clip,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.left,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---- formatting helpers ----
  static String _fmt(double v) {
    if (v >= 1e6) {
      final n = v / 1e6;
      return n == n.floorToDouble() ? '${n.toStringAsFixed(0)}M' : '${n.toStringAsFixed(1)}M';
    }
    if (v >= 1e3) {
      final n = v / 1e3;
      return n == n.floorToDouble() ? '${n.toStringAsFixed(0)}K' : '${n.toStringAsFixed(1)}K';
    }
    return v == v.floorToDouble() ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
  }

  static double _niceNum(double x, {bool round = false}) {
    final expv = (math.log(x) / math.ln10).floor();
    final f = x / math.pow(10, expv);
    double nf;
    if (round) {
      if (f < 1.5) {
        nf = 1;
      } else if (f < 3) {
        nf = 2;
      } else if (f < 7) {
        nf = 5;
      } else {
        nf = 10;
      }
    } else {
      if (f <= 1) {
        nf = 1;
      } else if (f <= 2) {
        nf = 2;
      } else if (f <= 5) {
        nf = 5;
      } else {
        nf = 10;
      }
    }
    return nf * math.pow(10, expv);
  }
}

// -------------------- Small helpers --------------------
class _PieEntry {
  final String name;
  final double value;
  final String hex;
  _PieEntry({required this.name, required this.value, required this.hex});
}

class _Series {
  final List<String> labels;
  final List<double> values;
  _Series({required this.labels, required this.values});
}

Color _hex(String s) {
  var c = s.replaceAll('#', '');
  if (c.length == 6) c = 'FF$c';
  return Color(int.parse(c, radix: 16));
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart();
  @override
  Widget build(BuildContext context) =>
      const Center(child: Text('No chart data', style: TextStyle(color: Colors.black54)));
}

class _WaitingState extends StatelessWidget {
  const _WaitingState();
  @override
  Widget build(BuildContext context) => const Center(
    child: SizedBox(
      width: 36, height: 36,
      child: CircularProgressIndicator(strokeWidth: 3),
    ),
  );
}
