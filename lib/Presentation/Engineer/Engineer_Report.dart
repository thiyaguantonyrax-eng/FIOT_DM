import 'dart:typed_data';
import 'package:excel/excel.dart' as xls;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tuple/tuple.dart';
import 'package:universal_html/html.dart' as html;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Helper/helper.dart';
import '../../Models/Engineer/engineer_Report_Model.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';

class EngineerShareReport extends ConsumerStatefulWidget {
  const EngineerShareReport({super.key});

  @override
  ConsumerState<EngineerShareReport> createState() => _EngineerShareReportState();

}

class _EngineerShareReportState extends ConsumerState<EngineerShareReport> {
  final _searchCtrl = TextEditingController();

  int _rowsPerPage = 10;
  int? _sortColumnIndex;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() {})); // rebuild to apply filter
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<DeviceInfo> _applyFilterAndSort(List<DeviceInfo> input) {
    final q = _searchCtrl.text.trim().toLowerCase();

    List<DeviceInfo> out = q.isEmpty ? List<DeviceInfo>.from(input) : input.where((d) {
      final pn = (d.productName ?? '').toLowerCase();
      final pc = (d.productCode ?? '').toLowerCase();
      final dn = (d.deviceName ?? '').toLowerCase();
      final mac = (d.macId ?? '').toLowerCase();
      return pn.contains(q) ||
          pc.contains(q) ||
          dn.contains(q) ||
          mac.contains(q);
    }).toList();

    int cmpStr(String a, String b) => a.compareTo(b);
    int cmpNum(num a, num b) => a.compareTo(b);

    out.sort((a, b) {
      if (_sortColumnIndex == null) return 0;

      switch (_sortColumnIndex) {
        case 1: // Product Name
          final av = (a.productName ?? '').toLowerCase();
          final bv = (b.productName ?? '').toLowerCase();
          return _sortAscending ? cmpStr(av, bv) : cmpStr(bv, av);

        case 2: // Product Code
          final av = (a.productCode ?? '').toLowerCase();
          final bv = (b.productCode ?? '').toLowerCase();
          return _sortAscending ? cmpStr(av, bv) : cmpStr(bv, av);

        case 3: // Device Name
          final av = (a.deviceName ?? '').toLowerCase();
          final bv = (b.deviceName ?? '').toLowerCase();
          return _sortAscending ? cmpStr(av, bv) : cmpStr(bv, av);

        case 4: // MAC ID
          final av = (a.macId ?? '').toLowerCase();
          final bv = (b.macId ?? '').toLowerCase();
          return _sortAscending ? cmpStr(av, bv) : cmpStr(bv, av);

        case 5: // Engineer Share (numeric)
          final av = (a.engineerShare ?? 0);
          final bv = (b.engineerShare ?? 0);
          return _sortAscending ? cmpNum(av, bv) : cmpNum(bv, av);

        default:
          return 0;
      }
    });
    return out;
  }

  Future<void> _exportToExcel(List<DeviceInfo> rows) async {

    final excel = xls.Excel.createExcel();
    final sheet = excel['EngineerShare'];

    sheet.merge(
      xls.CellIndex.indexByString("A1"),
      xls.CellIndex.indexByString("F1"),
    );
    sheet.cell(xls.CellIndex.indexByString("A1")).value = xls.TextCellValue('Engineer Share Report');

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
        // backgroundColorHex: 'FFF1B04C',
      );
    }

    sheet.setRowHeight(1, 22);

    for (var i = 0; i < rows.length; i++) {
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

    sheet.setColumnWidth(0, 10); // S.No
    sheet.setColumnWidth(1, 28); // Product Name
    sheet.setColumnWidth(2, 20); // Product Code
    sheet.setColumnWidth(3, 28); // Device Name
    sheet.setColumnWidth(4, 30); // MAC ID
    sheet.setColumnWidth(5, 20); // Share


    final bytes = excel.encode()!;

    final fileName = 'Engineer_Share_Report_${DateTime.now().millisecondsSinceEpoch}.xlsx';

    if (kIsWeb) {
      final blob = html.Blob([Uint8List.fromList(bytes)]);
      final url = html.Url.createObjectUrlFromBlob(blob);

      final anchor = html.AnchorElement(href: url)
        ..setAttribute('download', fileName)
        ..click();

      html.Url.revokeObjectUrl(url);
    } else {
      if (!context.mounted) return;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Excel created'),
          content: const Text('Add a file_saver package to save to Downloads.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final role = (Helper.role).toString();
    final asyncRows =
    ref.watch(getReportByRoleId(Tuple2(Helper.Engineerid, role)));

    return LayoutBuilder(
      builder: (context, constraints) {
        final s = _Sizes.fromWidth(constraints.maxWidth);
        final bool isMobile = constraints.maxWidth < 700;

        return Scaffold(
          backgroundColor: const Color(0xFFF7FAFC),
          appBar: isMobile
              ? AppBar(
            elevation: 0,
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF0F172A),
            title: Text(
              'Engineer Share Report',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            centerTitle: false,
          )
              : null,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1300),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 8 : 16,
                    vertical: isMobile ? 8 : 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // ───────────── Header Bar: Search + Refresh + Export ─────────────
                      _HeaderBar(
                        isMobile: isMobile,
                        searchCtrl: _searchCtrl,
                        role: role,
                        asyncRows: asyncRows,
                        sizes: s,
                        onRefresh: () {
                          ref.invalidate(
                              getReportByRoleId(Tuple2(Helper.Engineerid, role)));
                          setState(() {});
                        },
                        onExport: (rows) => _exportToExcel(rows),
                      ),
                      const SizedBox(height: 12),

                      // ───────────── Main Content (Table / Cards + empty/error/loading) ─────────────
                      Expanded(
                        child: asyncRows.when(
                          loading: () => const Center(
                            child: CircularProgressIndicator(),
                          ),
                          error: (err, _) => _CenteredMessage(
                            message: 'Failed to load: $err',
                            sizes: s,
                            color: Colors.red,
                            icon: Icons.error_outline,
                            subtitle:
                            'Please check your connection and try again.',
                          ),
                          data: (rows) {
                            final filtered = _applyFilterAndSort(rows);
                            if (filtered.isEmpty) {
                              return _CenteredMessage(
                                message: 'No reports found',
                                subtitle:
                                'Try adjusting your search or refreshing the page.',
                                sizes: s,
                                icon: Icons.bar_chart_rounded,
                              );
                            }

                            return _EngineerShareTable(
                              sizes: s,
                              rows: filtered,
                              rowsPerPage: _rowsPerPage,
                              sortColumnIndex: _sortColumnIndex,
                              sortAscending: _sortAscending,
                              onSort: <T>(getField, columnIndex, ascending) {
                                setState(() {
                                  _sortColumnIndex = columnIndex;
                                  _sortAscending = ascending;
                                });
                              },
                              onRowsPerPageChanged: (v) =>
                                  setState(() => _rowsPerPage = v ?? 10),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.isMobile,
    required this.searchCtrl,
    required this.role,
    required this.asyncRows,
    required this.sizes,
    required this.onRefresh,
    required this.onExport,
  });

  final bool isMobile;
  final TextEditingController searchCtrl;
  final String role;
  final AsyncValue<List<DeviceInfo>> asyncRows;
  final _Sizes sizes;
  final VoidCallback onRefresh;
  final Future<void> Function(List<DeviceInfo> rows) onExport;

  @override
  Widget build(BuildContext context) {
    final themeText = GoogleFonts.inter;

    final searchField = SizedBox(
      width: isMobile ? double.infinity : 360,
      child: TextField(
        controller: searchCtrl,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8)),
          hintText: 'Search product/device/MAC...',
          hintStyle: themeText(color: const Color(0xFF94A3B8), fontSize: 12),
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Color(0xFF2563EB), width: 1.2),
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          isDense: true,
          contentPadding:
          const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        ),
        style: themeText(color: const Color(0xFF0F172A)),
      ),
    );

    final refreshButton = ElevatedButton.icon(
      onPressed: onRefresh,
      icon: const Icon(Icons.refresh),
      label: const Text('Refresh'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFFF1B04C),
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          vertical: sizes.btnV * 0.7,
          horizontal: sizes.btnH,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );

    final exportButton = asyncRows.when(
      data: (rows) {
        // export always uses latest filtered in parent; here just enable/disable
        return ElevatedButton.icon(
          onPressed: rows.isEmpty ? null : () => onExport(rows),
          icon: const Icon(Icons.file_download),
          label: const Text('Export Excel'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF1B04C),
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              vertical: sizes.btnV * 0.7,
              horizontal: sizes.btnH,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      },
      loading: () => ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.file_download),
        label: const Text('Export Excel'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF1B04C),
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: sizes.btnV * 0.7,
            horizontal: sizes.btnH,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      error: (_, __) => ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.file_download),
        label: const Text('Export Excel'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFF1B04C),
          foregroundColor: Colors.white,
          padding: EdgeInsets.symmetric(
            vertical: sizes.btnV * 0.7,
            horizontal: sizes.btnH,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    );

    if (isMobile) {
      // Stack vertically in 2–3 rows on mobile
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          searchField,
          SizedBox(height: sizes.gap),
          Row(
            children: [
              Expanded(child: refreshButton),
              SizedBox(width: sizes.gap),
              Expanded(child: exportButton),
            ],
          ),
        ],
      );
    }

    // Web / wide: horizontal row with Spacer
    return Row(
      children: [
        searchField,
        const SizedBox(width: 12),
        refreshButton,
        const Spacer(),
        exportButton,
      ],
    );
  }
}

class _EngineerShareTable extends StatefulWidget {
  const _EngineerShareTable({
    required this.sizes,
    required this.rows,
    required this.rowsPerPage,
    required this.sortColumnIndex,
    required this.sortAscending,
    required this.onSort,
    required this.onRowsPerPageChanged,
  });

  final _Sizes sizes;
  final List<DeviceInfo> rows;
  final int rowsPerPage;
  final int? sortColumnIndex;
  final bool sortAscending;
  final void Function<T>(
      Comparable<T> Function(DeviceInfo d) getField,
      int columnIndex,
      bool ascending,
      ) onSort;
  final ValueChanged<int?> onRowsPerPageChanged;

  @override
  State<_EngineerShareTable> createState() => _EngineerShareTableState();
}

class _EngineerShareTableState extends State<_EngineerShareTable> {
  late int _rowsPerPage;
  int _page = 0;

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  @override
  void initState() {
    super.initState();
    _rowsPerPage = widget.rowsPerPage;
  }

  @override
  void didUpdateWidget(covariant _EngineerShareTable oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.rowsPerPage != widget.rowsPerPage) {
      _rowsPerPage = widget.rowsPerPage;
      _page = 0;
    }

    // Clamp current page when data length changes
    final total = widget.rows.length;
    final totalPages = total == 0 ? 0 : (total / _rowsPerPage).ceil();
    if (_page >= totalPages && totalPages > 0) {
      _page = totalPages - 1;
    } else if (totalPages == 0) {
      _page = 0;
    }
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sizes;

    final headingStyle = GoogleFonts.inter(
      fontWeight: FontWeight.w700,
      color: Colors.white,
      fontSize: s.header,
      letterSpacing: .3,
    );

    final dataStyle = GoogleFonts.inter(
      fontSize: s.body,
      color: const Color(0xFF0F172A),
      height: 1.2,
    );

    final mono = GoogleFonts.robotoMono(fontSize: s.body);

    final total = widget.rows.length;
    final totalPages = total == 0 ? 0 : (total / _rowsPerPage).ceil();
    final currentPage = totalPages == 0 ? 0 : _page.clamp(0, totalPages - 1);

    final int start = total == 0 ? 0 : currentPage * _rowsPerPage;
    final int end =
    total == 0 ? 0 : (start + _rowsPerPage > total ? total : start + _rowsPerPage);

    final List<DeviceInfo> pageItems =
    total == 0 ? const [] : widget.rows.sublist(start, end);

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isMobile = constraints.maxWidth < 700;

        return Column(
          children: [
            // ───────────── Scrollable area: DataTable (web) or Cards (mobile) ─────────────
            Expanded(
              child: isMobile
                  ? _buildMobileList(pageItems, start, dataStyle, mono)
                  : Scrollbar(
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
                            dataTableTheme: DataTableThemeData(
                              headingRowColor:
                              MaterialStateProperty.all(
                                const Color(0xFFF1B04C),
                              ),
                              headingRowHeight: s.headRowH,
                              dataTextStyle: dataStyle,
                              headingTextStyle: headingStyle,
                            ),
                          ),
                          child: DataTable(
                            headingRowHeight: 40,
                            sortColumnIndex: widget.sortColumnIndex,
                            sortAscending: widget.sortAscending,
                            columnSpacing: s.colSpace,
                            columns: [
                              const DataColumn(
                                label: Row(
                                  children: [
                                    Icon(
                                      Icons.format_list_numbered,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text('S.No'),
                                  ],
                                ),
                              ),
                              DataColumn(
                                label: const Row(
                                  children: [
                                    Icon(
                                      Icons.shopping_bag_outlined,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text('Product Name'),
                                  ],
                                ),
                                onSort: (i, asc) => widget.onSort(
                                      (d) => (d.productName ?? '').toLowerCase(),
                                  i,
                                  asc,
                                ),
                              ),
                              DataColumn(
                                label: const Row(
                                  children: [
                                    Icon(
                                      Icons.qr_code_2_outlined,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text('Product Code'),
                                  ],
                                ),
                                onSort: (i, asc) => widget.onSort(
                                      (d) => (d.productCode ?? '').toLowerCase(),
                                  i,
                                  asc,
                                ),
                              ),
                              DataColumn(
                                label: const Row(
                                  children: [
                                    Icon(
                                      Icons.devices_other_outlined,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text('Device Name'),
                                  ],
                                ),
                                onSort: (i, asc) => widget.onSort(
                                      (d) => (d.deviceName ?? '').toLowerCase(),
                                  i,
                                  asc,
                                ),
                              ),
                              DataColumn(
                                label: const Row(
                                  children: [
                                    Icon(
                                      Icons.memory_outlined,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text('MAC ID'),
                                  ],
                                ),
                                onSort: (i, asc) => widget.onSort(
                                      (d) => (d.macId ?? '').toLowerCase(),
                                  i,
                                  asc,
                                ),
                              ),
                              DataColumn(
                                numeric: true,
                                label: const Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Icon(
                                      Icons.currency_rupee_outlined,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    SizedBox(width: 6),
                                    Text('Engineer Share'),
                                  ],
                                ),
                                onSort: (i, asc) => widget.onSort(
                                      (d) => (d.engineerShare ?? 0),
                                  i,
                                  asc,
                                ),
                              ),
                            ],
                            rows: List<DataRow>.generate(
                              pageItems.length,
                                  (rowIndex) {
                                final idx = start + rowIndex;
                                final d = pageItems[rowIndex];

                                Widget _cell(
                                    String text, {
                                      double width = 180,
                                      TextAlign align = TextAlign.left,
                                      TextStyle? style,
                                      String? tooltip,
                                    }) {
                                  final childText = Text(
                                    text,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: align,
                                    style: style ?? dataStyle,
                                  );

                                  final content = SizedBox(
                                    width: width,
                                    child: childText,
                                  );

                                  if (tooltip != null &&
                                      tooltip.isNotEmpty) {
                                    return Tooltip(
                                      message: tooltip,
                                      child: content,
                                    );
                                  }
                                  return content;
                                }

                                return DataRow.byIndex(
                                  index: rowIndex,
                                  color: MaterialStateProperty.resolveWith(
                                        (states) {
                                      if (idx.isEven) {
                                        return const Color(0xFFF9FAFB);
                                      }
                                      return null;
                                    },
                                  ),
                                  cells: [
                                    DataCell(
                                      _cell(
                                        '${idx + 1}',
                                        width: 60,
                                        align: TextAlign.left,
                                      ),
                                    ),
                                    DataCell(
                                      _cell(
                                        d.productName ?? '—',
                                        width: 220,
                                        style: dataStyle.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      _cell(
                                        d.productCode ?? '—',
                                        width: 180,
                                      ),
                                    ),
                                    DataCell(
                                      _cell(
                                        d.deviceName ?? '—',
                                        width: 220,
                                        style: dataStyle.copyWith(
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      _cell(
                                        d.macId ?? '—',
                                        width: 200,
                                        tooltip: d.macId ?? '',
                                      ),
                                    ),
                                    DataCell(
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: SizedBox(
                                          width: 120,
                                          child: Text(
                                            (d.engineerShare ?? 0)
                                                .toStringAsFixed(2),
                                            textAlign: TextAlign.right,
                                            style: mono,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // ───────────── Footer: range + Prev/Next ─────────────
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Color(0xFFE2E8F0)),
                ),
                color: Color(0xFFFCFCFD),
              ),
              child: Row(
                children: [
                  Text(
                    total == 0 ? '0 of 0' : '${start + 1}–$end of $total',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: const Color(0xFF475569),
                    ),
                  ),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: currentPage > 0
                        ? () => setState(() {
                      _page -= 1;
                    })
                        : null,
                    icon: const Icon(Icons.chevron_left, size: 18),
                    label: const Text(
                      'Prev',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 6),
                  TextButton.icon(
                    onPressed: currentPage < totalPages - 1
                        ? () => setState(() {
                      _page += 1;
                    })
                        : null,
                    icon: const Icon(Icons.chevron_right, size: 18),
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
  }

  Widget _buildMobileList(
      List<DeviceInfo> pageItems,
      int start,
      TextStyle dataStyle,
      TextStyle mono,
      ) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: pageItems.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final idx = start + index;
        final d = pageItems[index];

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top row: S.No + Share
                Row(
                  children: [
                    Text(
                      '#${idx + 1}',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        const Icon(
                          Icons.currency_rupee_outlined,
                          size: 16,
                          color: Color(0xFF16A34A),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          (d.engineerShare ?? 0).toStringAsFixed(2),
                          style: mono.copyWith(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  d.productName ?? '—',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                if ((d.deviceName ?? '').isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    d.deviceName ?? '',
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: const Color(0xFF4B5563),
                    ),
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    _chip(
                      icon: Icons.qr_code_2_outlined,
                      label: d.productCode ?? 'No product code',
                    ),
                    _chip(
                      icon: Icons.memory_outlined,
                      label: d.macId ?? 'No MAC ID',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _chip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: const Color(0xFF64748B)),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: const Color(0xFF475569),
            ),
          ),
        ],
      ),
    );
  }
}

class _Sizes {
  final double scale;
  final double title;
  final double header;
  final double body;
  final double headRowH;
  final double dataRowH;
  final double gap;
  final double btnV;
  final double btnH;
  final double inputV;
  final double inputH;
  final double tablePad;
  final double radius;
  final double colSpace;

  _Sizes({
    required this.scale,
    required this.title,
    required this.header,
    required this.body,
    required this.headRowH,
    required this.dataRowH,
    required this.gap,
    required this.btnV,
    required this.btnH,
    required this.inputV,
    required this.inputH,
    required this.tablePad,
    required this.radius,
    required this.colSpace,
  });

  static _Sizes fromWidth(double w) {
    if (w <= 900) {
      return _Sizes(
        scale: 0.92,
        title: 16,
        header: 12,
        body: 12,
        headRowH: 44,
        dataRowH: 46,
        gap: 10,
        btnV: 10,
        btnH: 12,
        inputV: 10,
        inputH: 12,
        tablePad: 8,
        radius: 10,
        colSpace: 28,
      );
    } else if (w <= 1400) {
      return _Sizes(
        scale: 1.0,
        title: 18,
        header: 13,
        body: 13,
        headRowH: 46,
        dataRowH: 50,
        gap: 12,
        btnV: 12,
        btnH: 14,
        inputV: 12,
        inputH: 14,
        tablePad: 10,
        radius: 12,
        colSpace: 36,
      );
    } else {
      return _Sizes(
        scale: 1.08,
        title: 20,
        header: 14,
        body: 14,
        headRowH: 50,
        dataRowH: 54,
        gap: 14,
        btnV: 12,
        btnH: 16,
        inputV: 12,
        inputH: 16,
        tablePad: 12,
        radius: 12,
        colSpace: 44,
      );
    }
  }
}

class _CenteredMessage extends StatelessWidget {
  const _CenteredMessage({
    required this.message,
    required this.sizes,
    this.color,
    this.icon,
    this.subtitle,
  });

  final String message;
  final _Sizes sizes;
  final Color? color;
  final IconData? icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final double iconSize = sizes.body * 4.5;

    return Center(
      child: Padding(
        padding: EdgeInsets.all(sizes.gap * 1.5),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon ?? Icons.insert_chart_outlined_rounded,
              size: iconSize,
              color: const Color(0xFFCBD5F5),
            ),
            SizedBox(height: sizes.gap),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: sizes.title,
                fontWeight: FontWeight.w600,
                color: color ?? const Color(0xFF0F172A),
              ),
            ),
            if (subtitle != null) ...[
              SizedBox(height: sizes.gap * 0.6),
              Text(
                subtitle!,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: sizes.body,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
