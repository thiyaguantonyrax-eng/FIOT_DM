import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:intl/intl.dart';
import '../../Models/systemIntegrator/subscription_System_Integrator.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';

class VendorSubscriptionViewTable extends ConsumerStatefulWidget {
  const VendorSubscriptionViewTable({super.key});

  @override
  ConsumerState<VendorSubscriptionViewTable> createState() =>
      _VendorSubscriptionViewTableState();
}

class _VendorSubscriptionViewTableState
    extends ConsumerState<VendorSubscriptionViewTable> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _sortColumnName = 'sno';
  bool _sortAscending = true;
  List<String>? _filterTexts;
  List<String> _selectedRowKeys = [];
  int _rowsPerPage = 5;

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const kCellStyle = TextStyle(fontSize: 13.0, color: Color(0xFF0F172A));

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    final asyncList = ref.watch(getSubscritionNotifier);

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ===== Top Title Row =====
          Row(
            children: [
              const Text(
                'Subscriptions',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 30,
                ),
              ),
              const Spacer(),
              BreadcrumbNav(
                items: [
                  const BreadcrumbItem(
                    label: "Subscriptions",
                    icon: Icons.subscriptions_rounded,
                    onTap: null,
                  ),
                  BreadcrumbItem(
                    label: "Dashboard",
                    icon: Icons.home_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // ===== Table Area =====
          Expanded(
            child: asyncList.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Failed to load: $e', style: kCellStyle),
              ),
              data: (items) {
                final subs = List<SubscriptionData>.from(items);

                if (subs.isEmpty) {
                  return _emptyState(
                    context: context,
                    title: "No subscriptions found",
                    subtitle: "Try changing the search or refresh to fetch latest subscriptions.",
                    onRefresh: () {
                      // Reload provider
                      ref.invalidate(getSubscritionNotifier);
                    },
                  );
                }

                final rows = List<Map<String, dynamic>>.generate(subs.length,
                        (i) {
                      final s = subs[i];

                      final mac = _safeStr(s.macAddress);
                      final order = _safeStr(s.orderId);

                      final price = _safeNumToString(s.subscriptionPrice);
                      final date = _fmtDateAny(s.subscriptionDate);

                      return {
                        'sno': i + 1,
                        'macAddress': mac,
                        'orderId': order,
                        'subscriptionPrice': price, // keep string for display
                        'subscriptionDate': date, // formatted string
                        'action': s, // keep object
                      };
                    });

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final double tableWidth =
                    math.max(constraints.maxWidth, 1200);

                    return Scrollbar(
                      controller: _horizontalController,
                      thumbVisibility: true,
                      notificationPredicate: (n) =>
                      n.metrics.axis == Axis.horizontal,
                      child: SingleChildScrollView(
                        controller: _horizontalController,
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: tableWidth,
                          height: constraints.maxHeight,
                          child: Scrollbar(
                            controller: _verticalController,
                            thumbVisibility: true,
                            notificationPredicate: (n) =>
                            n.metrics.axis == Axis.vertical,
                            child: SingleChildScrollView(
                              controller: _verticalController,
                              scrollDirection: Axis.vertical,
                              child: WebDataTable(
                                header: Row(
                                  children: [
                                    SizedBox(
                                      width: isMobile ? 180 : 360,
                                      height: 42,
                                      child: TextField(
                                        controller: _searchCtrl,
                                        style: const TextStyle(
                                            fontSize: 13, color: Colors.black),
                                        decoration: InputDecoration(
                                          prefixIcon: const Icon(Icons.search,
                                              color: Colors.black54),
                                          hintText: "Search MAC / Order ID...",
                                          filled: true,
                                          fillColor: Colors.white,
                                          contentPadding:
                                          const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10),
                                          border: OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.circular(12),
                                            borderSide: const BorderSide(
                                                color: Color(0xFFE2E8F0)),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.circular(12),
                                            borderSide: const BorderSide(
                                                color: Color(0xFFE2E8F0)),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius:
                                            BorderRadius.circular(12),
                                            borderSide: const BorderSide(
                                                color: Color(0xFF0EA5E9)),
                                          ),
                                        ),
                                        onChanged: (v) {
                                          setState(() {
                                            _filterTexts = v.trim().isEmpty
                                                ? null
                                                : v.trim()
                                                .split(RegExp(r"\s+"));
                                          });
                                        },
                                      ),
                                    ),
                                    const Spacer(),
                                    const Text(""),
                                  ],
                                ),
                                actions: const [],
                                headingRowHeight: 40,
                                dataRowHeight: 50,
                                rowsPerPage: _rowsPerPage,
                                source: WebDataTableSource(
                                  filterTexts: _filterTexts,
                                  primaryKeyName: 'sno',
                                  selectedRowKeys: _selectedRowKeys,
                                  columns: [
                                    WebDataColumn(
                                      name: 'sno',
                                      label: _headerCell(text: 'S.NO'),
                                      dataCell: (value) => DataCell(
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            value.toString(),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w900),
                                          ),
                                        ),
                                      ),
                                      filterText: (_) => '',
                                      sortable: true,
                                    ),
                                    WebDataColumn(
                                      name: 'macAddress',
                                      label: _headerCell(text: 'MAC'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: SizedBox(
                                            width: 220,
                                            child: Text(
                                              (value ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'orderId',
                                      label: _headerCell(text: 'ORDER ID'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: SizedBox(
                                            width: 260,
                                            child: Text(
                                              (value ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w900),
                                            ),
                                          ),
                                        ),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'subscriptionPrice',
                                      label: _headerCell(text: 'PRICE'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(
                                        _pricePill(value),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'subscriptionDate',
                                      label: _headerCell(text: 'DATE'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: SizedBox(
                                            width: 220,
                                            child: Text(
                                              (value ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                                color: Color(0xFF0F172A),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    /*WebDataColumn(
                                      name: 'action',
                                      label: _headerCell(text: 'ACTION'),
                                      sortable: false,
                                      dataCell: (value) {
                                        final SubscriptionData sub = value;
                                        return DataCell(
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                _iconButton(
                                                  icon: LucideIcons.eye,
                                                  tooltip: "View Details",
                                                  color:
                                                  const Color(0xFF0EA5E9),
                                                  onPressed: () =>
                                                      _showSubDetailsDialog(
                                                          context, sub),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      filterText: (_) => '',
                                    ),*/
                                  ],
                                  rows: rows,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState({
    required BuildContext context,
    required String title,
    required String subtitle,
    required VoidCallback onRefresh,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: const Color(0xFF0EA5E9).withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.subscriptions_rounded,
              size: 36,
              color: Color(0xFF0EA5E9),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: Color(0xFF64748B),
              height: 1.3,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 42,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0EA5E9),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text(
                "Refresh",
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }


  // ===== UI helpers =====

  static Widget _pricePill(dynamic value) {
    final txt = (value == null || value.toString().trim().isEmpty)
        ? '—'
        : value.toString();
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF6FF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          txt,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            color: Color(0xFF0EA5E9),
          ),
        ),
      ),
    );
  }

  Widget _headerCell({required String text}) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w900,
        color: Color(0xFF0F172A),
      ),
    );
  }

  Widget _iconButton({
    required IconData icon,
    required String tooltip,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }


  void _showSubDetailsDialog(BuildContext context, SubscriptionData s) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(18),
        child: Container(
          width: 560,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                blurRadius: 30,
                offset: const Offset(0, 18),
                color: Colors.black.withOpacity(0.18),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 62,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: const BoxDecoration(
                  color: Color(0xFF0B1220),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0EA5E9).withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.subscriptions_rounded,
                          color: Color(0xFF0EA5E9), size: 18),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        "Subscription Details",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 15.5),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kv("MAC", _safeStr(s.macAddress)),
                    _kv("Order ID", _safeStr(s.orderId)),
                    _kv("Price", _safeNumToString(s.subscriptionPrice)),
                    _kv("Date", _fmtDateAny(s.subscriptionDate)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              k,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              v.isEmpty ? '—' : v,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ===============================
/// Breadcrumb (same style you shared)
/// ===============================
class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  const BreadcrumbItem({required this.label, this.onTap, this.icon});
}

class BreadcrumbNav extends StatelessWidget {
  final List<BreadcrumbItem> items;
  final Color bgColor;
  final Color borderColor;
  final Color activeColor;
  final Color inactiveColor;

  const BreadcrumbNav({
    super.key,
    required this.items,
    this.bgColor = Colors.white,
    this.borderColor = const Color(0xFFE2E8F0),
    this.activeColor = const Color(0xFF0EA5E9),
    this.inactiveColor = const Color(0xFF64748B),
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: List.generate(items.length, (i) {
        final item = items[i];
        final isLast = i == 0; // your logic
        final textColor = isLast ? activeColor : inactiveColor;

        final crumb = InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: isLast ? null : item.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.label,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: isLast ? FontWeight.w900 : FontWeight.w700,
                    fontSize: 12.8,
                  ),
                ),
              ],
            ),
          ),
        );

        if (isLast) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              crumb,
              Icon(Icons.chevron_left_rounded,
                  size: 18, color: inactiveColor),
            ],
          );
        }
        return crumb;
      }),
    );
  }
}

/// ===============================
/// Safe helpers (NO null trim bugs)
/// ===============================

String _safeStr(dynamic v) {
  if (v == null) return '';
  return v.toString().trim();
}

String _safeNumToString(dynamic v) {
  if (v == null) return '—';
  if (v is num) return NumberFormat.decimalPattern().format(v);
  final s = v.toString().trim();
  final n = num.tryParse(s);
  if (n == null) return s.isEmpty ? '—' : s;
  return NumberFormat.decimalPattern().format(n);
}

String _fmtDateAny(dynamic v) {
  if (v == null) return '—';

  // if already DateTime
  if (v is DateTime) {
    return DateFormat('yyyy-MM-dd  HH:mm').format(v.toLocal());
  }

  final s = v.toString().trim();
  if (s.isEmpty) return '—';

  // try parse
  try {
    final dt = DateTime.parse(s).toLocal();
    return DateFormat('yyyy-MM-dd  HH:mm').format(dt);
  } catch (_) {
    return s;
  }
}

/// If you ever need map-readers like your stock table:
dynamic _readAny(dynamic obj, List<String> keys) {
  if (obj == null) return null;
  if (obj is Map) {
    for (final k in keys) {
      if (obj.containsKey(k)) return obj[k];
    }
    return null;
  }
  try {
    final m = jsonDecode(jsonEncode(obj)) as Map<String, dynamic>;
    for (final k in keys) {
      if (m.containsKey(k)) return m[k];
    }
  } catch (_) {}
  return null;
}
