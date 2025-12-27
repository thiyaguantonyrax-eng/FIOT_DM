import 'dart:convert';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Helper/helper.dart';
import '../../Models/Device/DeviceEvent_Model.dart';
import '../../Riverpod/room_Notifier/room_Details.dart';

class EventDataScreen extends ConsumerStatefulWidget {
  const EventDataScreen({super.key});

  @override
  ConsumerState<EventDataScreen> createState() => _EventDataScreenState();
}

class _EventDataScreenState extends ConsumerState<EventDataScreen> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  final TextEditingController _searchCtrl = TextEditingController();
  static const int _pageSize = 20;
  int _page = 0;

  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  Future<void> _pickFromDate() async {
    final now = DateTime.now();
    final initial = _fromDate ?? _toDate ?? now;
    final picked = await showDatePicker(
      fieldLabelText: 'From Date',
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF19306A),  // Selected date + header color
              onPrimary: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
            dialogBackgroundColor: const Color(0xFFFFFFFF),
            textTheme: const TextTheme(
              headlineMedium: TextStyle(
                fontSize:16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF0F172A),
              ),
              bodyLarge: TextStyle(
                fontSize: 12,
                color: Color(0xFF0F172A),
              ),
              bodyMedium: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Color(0xFF475569),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked;
        if (_toDate != null && _toDate!.isBefore(_fromDate!)) {
          _toDate = _fromDate;
        }
        _page = 0;
      });
    }
  }

  Future<void> _pickToDate() async {
    final now = DateTime.now();
    final initial = _toDate ?? _fromDate ?? now;

    final picked = await showDatePicker(
      fieldLabelText: 'To Date',
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            // COLORS
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1A2E61),   // header + selected day
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF0F172A),
            ),
            dialogBackgroundColor: const Color(0xFFF8FAFC),

            textTheme: const TextTheme(
              // Month-Year header
              headlineMedium: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xFF0F172A),
              ),
              // Day numbers
              bodyLarge: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xFF0F172A),
              ),
              // Weekday names (Mon, Tue, ...)
              bodyMedium: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Color(0xFF475569),
              ),
            ),

            // BUTTON STYLE (CANCEL / OK)
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF2563EB),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _toDate = picked;
        if (_fromDate != null && _toDate!.isBefore(_fromDate!)) {
          _fromDate = _toDate;
        }
        _page = 0;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    const kFontSize = 13.0;
    const kFontSize1 = 13.0;

    const kCellStyle = TextStyle(fontSize: kFontSize, color: Colors.black);
    const kCellStyle1 =
    TextStyle(fontSize: kFontSize1, color: Colors.white, fontWeight: FontWeight.bold);

    // Softer header background for readability
    const kHeaderBgColor = Color(0xFF333B57);
    const kHeaderTextStyle = kCellStyle1; // use white text on dark header

    final AsyncValue<List<EventData>> asyncList =
    ref.watch(getDevicesEventsByUser(Helper.currentMobileNo)).whenData((resp) => resp.data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // HEADER ROW
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(
            children: [
              const Icon(Icons.developer_board, size: 28, color: Color(0xFF0F172A)),
              const SizedBox(width: 8),
              const Text(
                'Device Events',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: Colors.black,
                  fontSize: 14.0,
                ),
              ),
              const SizedBox(width: 10),

              // Total count pill (from API)
              asyncList.maybeWhen(
                data: (items) => _CountPill(count: items.length),
                orElse: () => const _CountPill(count: 0),
              ),

              const Spacer(),

              // FROM DATE CHIP (popup)
              InkWell(
                onTap: _pickFromDate,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _fromDate != null
                        ?  Color(0xFFE0F2FE)
                        :  Colors.blue,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _fromDate != null ? _formatDate(_fromDate!) : 'From date',
                        style: const TextStyle(fontSize: 12, color: Colors.white,fontWeight: FontWeight.bold),
                      ),
                      if (_fromDate != null) ...[
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _fromDate = null;
                              _page = 0;
                            });
                          },
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 8),

              // TO DATE CHIP (popup)
              InkWell(
                onTap: _pickToDate,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: _toDate != null
                        ? const Color(0xFFE0F2FE)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: Color(0xFF475569),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        _toDate != null ? _formatDate(_toDate!) : 'To date',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF0F172A),fontWeight: FontWeight.bold),
                      ),
                      if (_toDate != null) ...[
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _toDate = null;
                              _page = 0;
                            });
                          },
                          child: const Icon(
                            Icons.close,
                            size: 14,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 12),

              // SEARCH FIELD
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (_) => setState(() => _page = 0),
                  decoration: InputDecoration(
                    hintText: 'Search event / remarks / date...',
                    hintStyle: const TextStyle(fontSize: 12),
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                    ),
                    suffixIcon: _searchCtrl.text.isEmpty
                        ? null
                        : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _page = 0);
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 6),

        // TABLE + PAGINATION
        Expanded(
          child: asyncList.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Failed to load: $e', style: kCellStyle),
            ),
            data: (items) {
              // ---- base list ----
              List<EventData> filtered = List<EventData>.from(items);

              // ---- Search filter ----
              final q = _searchCtrl.text.trim().toLowerCase();
              if (q.isNotEmpty) {
                filtered = filtered.where((e) {
                  final name = (e.eventName ?? '').toLowerCase();
                  final rem = (e.remarks ?? '').toLowerCase();
                  final dt = (e.eventDate ?? '').toLowerCase();
                  return name.contains(q) || rem.contains(q) || dt.contains(q);
                }).toList();
              }

              // ---- Date range filter (FromDate / ToDate) ----
              if (_fromDate != null || _toDate != null) {
                final from = _fromDate != null
                    ? DateTime(_fromDate!.year, _fromDate!.month, _fromDate!.day)
                    : null;
                final to = _toDate != null
                    ? DateTime(
                  _toDate!.year,
                  _toDate!.month,
                  _toDate!.day,
                  23,
                  59,
                  59,
                  999,
                )
                    : null;

                filtered = filtered.where((e) {
                  final s = e.eventDate;
                  if (s == null || s.isEmpty) return false;

                  DateTime? dt = DateTime.tryParse(s);
                  if (dt == null) {
                    final parts = s.split(' ');
                    if (parts.isNotEmpty) {
                      dt = DateTime.tryParse(parts.first);
                    }
                  }
                  if (dt == null) return false;

                  if (from != null && dt.isBefore(from)) return false;
                  if (to != null && dt.isAfter(to)) return false;

                  return true;
                }).toList();
              }

              // ---- Pagination (20/page) ----
              final total = filtered.length;
              final totalPages = (total / _pageSize).ceil();
              final currentPage =
              totalPages == 0 ? 0 : _page.clamp(0, totalPages - 1);
              if (currentPage != _page) {
                _page = currentPage; // clamp if search shrank pages
              }
              final start = currentPage * _pageSize;
              final end = (start + _pageSize).clamp(0, total);
              final pageItems = filtered.sublist(start, end);

              return LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    children: [
                      Expanded(
                        child: Scrollbar(
                          controller: _verticalController,
                          thumbVisibility: true,
                          child: SingleChildScrollView(
                            controller: _verticalController,
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Scrollbar(
                              controller: _horizontalController,
                              thumbVisibility: true,
                              notificationPredicate: (notif) =>
                              notif.metrics.axis == Axis.horizontal,
                              child: SingleChildScrollView(
                                controller: _horizontalController,
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minWidth: constraints.maxWidth,
                                  ),
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      dataTableTheme: const DataTableThemeData(
                                        headingRowColor:
                                        WidgetStatePropertyAll(kHeaderBgColor),
                                        headingRowHeight: 40,
                                      ),
                                    ),
                                    child: DataTable(
                                      headingTextStyle: kHeaderTextStyle,
                                      dataTextStyle: kCellStyle,
                                      columns: [
                                        DataColumn(
                                          label: Row(
                                            children: const [
                                              Icon(
                                                Icons.format_list_numbered,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                              SizedBox(width: 6),
                                              Text('S.No', style: kCellStyle1),
                                            ],
                                          ),
                                        ),
                                        DataColumn(
                                          label: Row(
                                            children: const [
                                              Icon(
                                                Icons.event_note_outlined,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                              SizedBox(width: 6),
                                              Text('Event Name', style: kCellStyle1),
                                            ],
                                          ),
                                        ),
                                        DataColumn(
                                          label: Row(
                                            children: const [
                                              Icon(
                                                Icons.flag_outlined,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                'Remarks / Priority',
                                                style: kCellStyle1,
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataColumn(
                                          label: Row(
                                            children: const [
                                              Icon(
                                                Icons.access_time_outlined,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                              SizedBox(width: 6),
                                              Text(
                                                'Date & Time',
                                                style: kCellStyle1,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                      rows: List<DataRow>.generate(pageItems.length, (i) {
                                        final idx = start + i; // global index
                                        final component = pageItems[i];
                                        return DataRow.byIndex(
                                          index: i,
                                          cells: [
                                            DataCell(
                                              SizedBox(
                                                width: 48,
                                                child: Text(
                                                  '${idx + 1}',
                                                  style: kCellStyle,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              SizedBox(
                                                width: 240,
                                                child: Text(
                                                  component.eventName ?? '—',
                                                  style: kCellStyle,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              SizedBox(
                                                width: 200,
                                                child: _PriorityChipFromRemarks(
                                                  remarks: component.remarks,
                                                ),
                                              ),
                                            ),
                                            DataCell(
                                              SizedBox(
                                                width: 200,
                                                child: Text(
                                                  (component.eventDate?.isEmpty ?? true)
                                                      ? '—'
                                                      : component.eventDate!,
                                                  style: kCellStyle,
                                                  overflow: TextOverflow.ellipsis,
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      }),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Footer: range + Prev/Next
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                          color: Color(0xFFFCFCFD),
                        ),
                        child: Row(
                          children: [
                            Text(
                              total == 0 ? '0 of 0' : '${start + 1}–$end of $total',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF475569),
                              ),
                            ),
                            const Spacer(),
                            TextButton.icon(
                              onPressed: currentPage > 0
                                  ? () => setState(() => _page -= 1)
                                  : null,
                              icon: const Icon(Icons.chevron_left),
                              label: const Text(
                                'Prev',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 6),
                            TextButton.icon(
                              onPressed: currentPage < totalPages - 1
                                  ? () => setState(() => _page += 1)
                                  : null,
                              icon: const Icon(Icons.chevron_right),
                              label: const Text(
                                'Next',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Count pill (total events from API)
class _CountPill extends StatelessWidget {
  final int count;
  const _CountPill({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }
}

/// Priority chip derived from `remarks` text
class _PriorityChipFromRemarks extends StatelessWidget {
  final String? remarks;
  const _PriorityChipFromRemarks({this.remarks});

  @override
  Widget build(BuildContext context) {
    final r = (remarks ?? '').toLowerCase();

    // basic keyword mapping; tweak as needed
    late Color bg, fg;
    late String label;

    if (r.contains('high') || r.contains('critical') || r.contains('urgent')) {
      bg = const Color(0xFFFFE4E6); // soft red
      fg = const Color(0xFFB91C1C);
      label = 'High';
    } else if (r.contains('low')) {
      bg = const Color(0xFFECFDF5); // soft green
      fg = const Color(0xFF065F46);
      label = 'Low';
    } else {
      // normal/medium/default
      bg = const Color(0xFFFFF7ED); // soft amber
      fg = const Color(0xFF92400E);
      // if remarks is empty, show "Normal"; else show trimmed remarks
      label = r.isEmpty ? 'Normal' : (remarks!.trim());
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          label,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class ConvertUnitCell extends StatelessWidget {
  final List<dynamic> items;
  final TextStyle textStyle;
  const ConvertUnitCell({super.key, required this.items, required this.textStyle});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return Text('—', style: textStyle);

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: items.map((it) {
        final str = _safeToText(it);
        return Tooltip(
          message: str,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE2E8F0)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(str, style: textStyle),
          ),
        );
      }).toList(),
    );
  }
}

class ImageUrlsCell extends StatelessWidget {
  final List<String> urls;
  final TextStyle textStyle;
  const ImageUrlsCell({super.key, required this.urls, required this.textStyle});

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return Text('—', style: textStyle);

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: urls.map((u) {
        final url = (u).trim();
        if (url.isEmpty) return Text('—', style: textStyle);
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.network(
            url,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('N/A', style: textStyle),
            ),
          ),
        );
      }).toList(),
    );
  }
}

String _safeToText(dynamic v) {
  if (v == null) return 'null';
  if (v is String || v is num || v is bool) return v.toString();
  try {
    return jsonEncode(v);
  } catch (_) {
    return v.toString();
  }
}

enum AnimatedDialogStyle { zoomFade, slideUp }

Future<T?> showAnimatedDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  AnimatedDialogStyle style = AnimatedDialogStyle.zoomFade,
  bool barrierDismissible = true,
  Color barrierColor = const Color(0xCC0B1220),
  Duration duration = const Duration(milliseconds: 260),
  Curve curve = Curves.easeOutCubic,
  Curve reverseCurve = Curves.easeInCubic,
  bool blurBackground = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: barrierColor,
    transitionDuration: duration,
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (ctx, anim, sec, __) {
      final a =
      CurvedAnimation(parent: anim, curve: curve, reverseCurve: reverseCurve);
      final dialog = Builder(builder: builder);

      Widget child;
      switch (style) {
        case AnimatedDialogStyle.slideUp:
          child = SlideTransition(
            position:
            Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero)
                .animate(a),
            child: FadeTransition(opacity: a, child: dialog),
          );
          break;
        case AnimatedDialogStyle.zoomFade:
        default:
          child = ScaleTransition(
            scale: Tween<double>(begin: .98, end: 1).animate(a),
            child: FadeTransition(opacity: a, child: dialog),
          );
      }

      return Stack(
        children: [
          if (blurBackground)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: 8 * a.value,
                  sigmaY: 8 * a.value,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          Center(child: child),
        ],
      );
    },
  );
}
