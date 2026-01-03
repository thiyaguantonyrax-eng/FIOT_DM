import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:excel/excel.dart' as xls;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:tuple/tuple.dart';
import 'package:universal_html/html.dart' as html;
import '../../../Helper/animated_Loading.dart';
import '../../../Helper/helper.dart';
import '../../../Models/Engineer/engineer_Report_Model.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Family.dart';

class VendorReportTable extends ConsumerStatefulWidget {
  const VendorReportTable({super.key});

  @override
  ConsumerState<VendorReportTable> createState() => _VendorReportTableState();
}

class _VendorReportTableState extends ConsumerState<VendorReportTable> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  List<String>? _filterTexts;
  List<String> _selectedRowKeys = [];
  int _rowsPerPage = 10;

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _exportToExcel(List<DeviceInfo> rows) async {
    final excel = xls.Excel.createExcel();
    final sheet = excel['VendorReport'];

    sheet.merge(
      xls.CellIndex.indexByString("A1"),
      xls.CellIndex.indexByString("F1"),
    );

    sheet.cell(xls.CellIndex.indexByString("A1")).value =
        xls.TextCellValue('Vendor Report');

    sheet.cell(xls.CellIndex.indexByString("A1")).cellStyle = xls.CellStyle(
      bold: true,
      fontSize: 16,
      horizontalAlign: xls.HorizontalAlign.Center,
      verticalAlign: xls.VerticalAlign.Center,
    );
    sheet.setRowHeight(0, 28);

    final headers = [
      'S.No',
      'Product Name',
      'Product Code',
      'Device Name',
      'MAC ID',
      'Engineer Share',
    ];

    sheet.appendRow(headers.map((e) => xls.TextCellValue(e)).toList());

    for (int i = 0; i < headers.length; i++) {
      sheet
          .cell(xls.CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 1))
          .cellStyle = xls.CellStyle(
        bold: true,
        fontSize: 12,
        horizontalAlign: xls.HorizontalAlign.Center,
        verticalAlign: xls.VerticalAlign.Center,
      );
    }
    sheet.setRowHeight(1, 22);

    for (int i = 0; i < rows.length; i++) {
      final d = rows[i];
      sheet.appendRow([
        xls.IntCellValue(i + 1),
        xls.TextCellValue(d.productName ?? ''),
        xls.TextCellValue(d.productCode ?? ''),
        xls.TextCellValue(d.deviceName ?? ''),
        xls.TextCellValue(d.macId ?? ''),
        xls.DoubleCellValue((d.engineerShare ?? 0).toDouble()),
      ]);
    }

    sheet.setColumnWidth(0, 10);
    sheet.setColumnWidth(1, 28);
    sheet.setColumnWidth(2, 20);
    sheet.setColumnWidth(3, 28);
    sheet.setColumnWidth(4, 30);
    sheet.setColumnWidth(5, 20);

    final bytes = excel.encode()!;
    final fileName =
        'Vendor_Report_${DateTime.now().millisecondsSinceEpoch}.xlsx';

    if (kIsWeb) {
      final blob = html.Blob([Uint8List.fromList(bytes)]);
      final url = html.Url.createObjectUrlFromBlob(blob);
      html.AnchorElement(href: url)
        ..setAttribute('download', fileName)
        ..click();
      html.Url.revokeObjectUrl(url);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Excel generated (use file saver for mobile)")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const kCellStyle = TextStyle(fontSize: 13.0, color: Color(0xFF0F172A));

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    // ✅ keep your existing logic
    final role = (Helper.role).toString();
    final asyncRows = ref.watch(getReportByRoleId(Tuple2(Helper.Engineerid, role)));

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===== Title + Breadcrumb =====
            Row(
              children: [
                const Text(
                  'Vendor Reports',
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
                      label: "Vendor Reports",
                      icon: Icons.bar_chart_rounded,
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

            // ===== Table content =====
            Expanded(
              child: asyncRows.when(
                loading: () => Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children:  [
                    Center(
                      child: LoadingHelperload.loaderWidget(),
                    ),
                  ],
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text('Failed to load: $e', style: kCellStyle),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return _EmptyState(
                      title: "No reports found",
                      subtitle: "Try refresh or adjust search.",
                      onRefresh: () => ref.invalidate(
                        getReportByRoleId(Tuple2(Helper.Engineerid, role)),
                      ),
                    );
                  }

                  final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                    final d = items[i];
                    return {
                      'sno': i + 1,
                      'productName': d.productName ?? '',
                      'productCode': d.productCode ?? '',
                      'deviceName': d.deviceName ?? '',
                      'macId': d.macId ?? '',
                      'engineerShare': (d.engineerShare ?? 0).toStringAsFixed(2),
                      'action': d,
                    };
                  });

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final double tableWidth = math.max(constraints.maxWidth, 1300);

                      return Scrollbar(
                        controller: _horizontalController,
                        thumbVisibility: true,
                        notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                        child: SingleChildScrollView(
                          controller: _horizontalController,
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: tableWidth,
                            height: constraints.maxHeight,
                            child: Scrollbar(
                              controller: _verticalController,
                              thumbVisibility: true,
                              notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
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
                                          style: const TextStyle(fontSize: 13, color: Colors.black),
                                          decoration: InputDecoration(
                                            prefixIcon: const Icon(Icons.search, color: Colors.black54),
                                            hintText: "Search product / device / MAC...",
                                            filled: true,
                                            fillColor: Colors.white,
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(12),
                                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                            ),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(12),
                                              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                            ),
                                            focusedBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(12),
                                              borderSide: const BorderSide(color: Color(0xFF0EA5E9)),
                                            ),
                                          ),
                                          onChanged: (v) {
                                            setState(() {
                                              _filterTexts = v.trim().isEmpty
                                                  ? null
                                                  : v.trim().split(RegExp(r"\s+"));
                                            });
                                          },
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      _btn(
                                        label: "Refresh",
                                        icon: Icons.refresh_rounded,
                                        onTap: () {
                                          ref.invalidate(getReportByRoleId(Tuple2(Helper.Engineerid, role)));
                                        },
                                      ),
                                      const Spacer(),
                                      _btn(
                                        label: "Export Excel",
                                        icon: Icons.file_download_outlined,
                                        onTap: () => _exportToExcel(items),
                                      ),
                                    ],
                                  ),
                                  actions: const [],
                                  headingRowHeight: 40,
                                  dataRowHeight: 52,
                                  rowsPerPage: _rowsPerPage,
                                  source: WebDataTableSource(
                                    filterTexts: _filterTexts,
                                    primaryKeyName: 'sno',
                                    selectedRowKeys: _selectedRowKeys,
                                    columns: [
                                      WebDataColumn(
                                        name: 'sno',
                                        label: _headerCell(text: 'S.NO'),
                                        sortable: true,
                                        dataCell: (v) => DataCell(
                                          Text(v.toString(), style: const TextStyle(fontWeight: FontWeight.w900)),
                                        ),
                                        filterText: (_) => '',
                                      ),
                                      WebDataColumn(
                                        name: 'productName',
                                        label: _headerCell(text: 'PRODUCT NAME'),
                                        sortable: true,
                                        dataCell: (v) => DataCell(
                                          SizedBox(
                                            width: 220,
                                            child: Text(
                                              (v ?? '').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                        filterText: (v) => (v ?? '').toString(),
                                      ),
                                      WebDataColumn(
                                        name: 'productCode',
                                        label: _headerCell(text: 'PRODUCT CODE'),
                                        sortable: true,
                                        dataCell: (v) => DataCell(
                                          Text((v ?? '—').toString(),
                                              style: const TextStyle(fontWeight: FontWeight.w900)),
                                        ),
                                        filterText: (v) => (v ?? '').toString(),
                                      ),
                                      WebDataColumn(
                                        name: 'deviceName',
                                        label: _headerCell(text: 'DEVICE NAME'),
                                        sortable: true,
                                        dataCell: (v) => DataCell(
                                          SizedBox(
                                            width: 220,
                                            child: Text(
                                              (v ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                        filterText: (v) => (v ?? '').toString(),
                                      ),
                                      WebDataColumn(
                                        name: 'macId',
                                        label: _headerCell(text: 'MAC ID'),
                                        sortable: true,
                                        dataCell: (v) => DataCell(
                                          SizedBox(
                                            width: 220,
                                            child: Text(
                                              (v ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                        filterText: (v) => (v ?? '').toString(),
                                      ),
                                      WebDataColumn(
                                        name: 'engineerShare',
                                        label: _headerCell(text: 'ENGINEER SHARE'),
                                        sortable: true,
                                        dataCell: (v) => DataCell(_sharePill(v)),
                                        filterText: (v) => (v ?? '').toString(),
                                      ),
                                      WebDataColumn(
                                        name: 'action',
                                        label: _headerCell(text: 'ACTION'),
                                        sortable: false,
                                        dataCell: (v) {
                                          final DeviceInfo d = v;
                                          return DataCell(
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                _iconButton(
                                                  icon: LucideIcons.eye,
                                                  tooltip: "View",
                                                  color: const Color(0xFF0EA5E9),
                                                  onPressed: () => _showDetails(context, d),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                        filterText: (_) => '',
                                      ),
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
      ),
    );
  }

  static Widget _btn({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFF1B04C),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
    );
  }

  static Widget _sharePill(dynamic value) {
    final txt = (value == null) ? '0.00' : value.toString();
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

  static Widget _headerCell({required String text}) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w900,
        color: Color(0xFF0F172A),
      ),
    );
  }

  static Widget _iconButton({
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

  void _showDetails(BuildContext context, DeviceInfo d) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 560,
          padding: const EdgeInsets.all(16),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Report Details",
                  style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              _kv("Product", d.productName ?? '—'),
              _kv("Product Code", d.productCode ?? '—'),
              _kv("Device", d.deviceName ?? '—'),
              _kv("MAC", d.macId ?? '—'),
              _kv("Engineer Share", (d.engineerShare ?? 0).toStringAsFixed(2)),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              k,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w900,
                color: const Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              v,
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w700,
                color: const Color(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.subtitle,
    required this.onRefresh,
  });

  final String title;
  final String subtitle;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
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
              Icons.bar_chart_rounded,
              size: 36,
              color: Color(0xFF0EA5E9),
            ),
          ),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF0F172A))),
          const SizedBox(height: 6),
          Text(subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF64748B))),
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
              label: const Text("Refresh",
                  style: TextStyle(fontWeight: FontWeight.w900)),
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
  final Color activeColor;
  final Color inactiveColor;

  const BreadcrumbNav({
    super.key,
    required this.items,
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
              Icon(Icons.chevron_left_rounded, size: 18, color: inactiveColor),
            ],
          );
        }
        return crumb;
      }),
    );
  }
}
