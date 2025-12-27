import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../Helper/Route_Helper.dart';
import '../../../Helper/animated_Loading.dart';
import '../../../Helper/helper.dart';
import '../../../Helper/helper_ShowDialog.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Add.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Family.dart';
import '../../../Riverpod/engineer_Notifier/subscription_Add.dart';

class EkartOrdersTable extends ConsumerStatefulWidget {
  const EkartOrdersTable({super.key, this.orders});
  final List<dynamic>? orders;

  @override
  ConsumerState<EkartOrdersTable> createState() => _EkartOrdersTableState();
}

class _EkartOrdersTableState extends ConsumerState<EkartOrdersTable> {

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _sortColumnName = 'ekartId';
  bool _sortAscending = true;
  List<String>? _filterTexts;
  List<String> _selectedRowKeys = [];
  int _rowsPerPage = 5;

  final _nameCtrl = TextEditingController();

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

    final asyncResp = ref.watch(GetAllOrderList);

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'Order Lists',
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
                    label: "Orders",
                    icon: Icons.inventory_2_rounded,
                    onTap: null,
                  ),
                  BreadcrumbItem(
                    label: "Dashboard",
                    icon: Icons.home_rounded,
                    onTap: () => Navigator.pushNamed(context, Routes.engineer),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: asyncResp.when(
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
              data: (resp) {
                /// ✅ IMPORTANT:
                /// Your response is EkartOrderListResponse
                final List<dynamic> list = (resp.data is List) ? List<dynamic>.from(resp.data) : <dynamic>[];

                final rows = List<Map<String, dynamic>>.generate(list.length, (i) {
                  final o = list[i];

                  final ekartId = _readInt(o, ['EkartId', 'ekartId']);
                  final orderId = _readString(o, ['OrderId', 'orderId']);
                  final price = _readNum(o, ['Price', 'price']);
                  final shipping = _readNum(o, ['Shipping', 'shipping']);
                  final date = _readAny(o, ['OrderPlacedOn', 'orderPlacedOn']);
                  final status = _readString(o, ['OrderStatus', 'orderStatus']);

                  return {
                    'sno': i + 1,
                    'ekartId': ekartId,
                    'orderId': orderId,
                    'price': price,
                    'shipping': shipping,
                    'date': date,
                    'orderStatus': status,
                    'action': o,
                  };
                });

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final double tableWidth = math.max(constraints.maxWidth, 1150);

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
                                      width: isMobile ? 180 : 380,
                                      height: 42,
                                      child: TextField(
                                        controller: _searchCtrl,
                                        style: const TextStyle(fontSize: 13, color: Colors.black),
                                        decoration: InputDecoration(
                                          prefixIcon: const Icon(Icons.search, color: Colors.black54),
                                          hintText: "Search order id...",
                                          filled: true,
                                          fillColor: Colors.white,
                                          contentPadding:
                                          const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
                                    const Spacer(),
                                    Text(""),
                                  ],
                                ),
                                actions: const [],
                                headingRowHeight: 40,
                                dataRowHeight: 50,
                                rowsPerPage: _rowsPerPage,
                                source: WebDataTableSource(
                                  filterTexts: _filterTexts,
                                  primaryKeyName: 'ekartId',
                                  selectedRowKeys: _selectedRowKeys,
                                  columns: [
                                    WebDataColumn(
                                      name: 'sno',
                                      label: _headerCell('S.NO'),
                                      dataCell: (v) => DataCell(
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            v.toString(),
                                            style: const TextStyle(fontWeight: FontWeight.w900),
                                          ),
                                        ),
                                      ),
                                      filterText: (_) => '',
                                    ),
                                    WebDataColumn(
                                      name: 'orderId',
                                      label: _headerCell('ORDER ID'),
                                      sortable: true,
                                      dataCell: (v) => DataCell(
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: SizedBox(
                                            width: 200,
                                            child: Text(
                                              (v ?? '').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'price',
                                      label: _headerCell('PRICE'),
                                      sortable: true,
                                      dataCell: (v) => DataCell(_moneyCell(v)),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'date',
                                      label: _headerCell('ORDER PLACED'),
                                      sortable: true,
                                      dataCell: (v) => DataCell(_dateCell(v)), // ✅ date cell
                                      filterText: (v) => _fmtDate(v),
                                    ),
                                    WebDataColumn(
                                      name: 'orderStatus',
                                      label: _headerCell('ORDER STATUS'),
                                      sortable: true,
                                      dataCell: (v) => DataCell(
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: _statusPill((v ?? '').toString()),
                                        ),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'action',
                                      label: _headerCell('ACTION'),
                                      sortable: false,
                                      dataCell: (value) {
                                        final order = value;

                                        return DataCell(
                                          _iconButton(
                                            icon: LucideIcons.moveVertical,
                                            tooltip: "Actions",
                                            color: const Color(0xFFDDC39F),
                                            onPressed: () async {
                                              final selected = await showMenu<String>(
                                                context: context,
                                                position: const RelativeRect.fromLTRB(1000, 120, 20, 0), // ✅ adjust if needed
                                                color: Colors.white,
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                items: [
                                                  PopupMenuItem(
                                                    value: "view",
                                                    child: Row(
                                                      children: const [
                                                        Icon(Icons.remove_red_eye_rounded, size: 18),
                                                        SizedBox(width: 10),
                                                        Text("View Details", style: TextStyle(fontWeight: FontWeight.w800)),
                                                      ],
                                                    ),
                                                  ),
                                                  PopupMenuItem(
                                                    value: "shipping",
                                                    child: Row(
                                                      children: const [
                                                        Icon(Icons.local_shipping_rounded, size: 18, color: Color(0xFF1D4ED8)),
                                                        SizedBox(width: 10),
                                                        Text("Move to Shipping", style: TextStyle(fontWeight: FontWeight.w800)),
                                                      ],
                                                    ),
                                                  ),
                                                  PopupMenuItem(
                                                    value: "reject",
                                                    child: Row(
                                                      children: const [
                                                        Icon(Icons.block_rounded, size: 18, color: Color(0xFFB91C1C)),
                                                        SizedBox(width: 10),
                                                        Text("Reject", style: TextStyle(fontWeight: FontWeight.w800)),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              );
                                              if (selected == null) return;
                                              if (selected == "view") {
                                                final orderId = _readString(order, ['OrderId', 'orderId']);
                                                await showOrderDetailsDialog(
                                                  context: context,
                                                  ref: ref,
                                                  orderId: orderId.isEmpty ? Helper.orderIdR : orderId,
                                                  name: Helper.oName,
                                                  phone: Helper.oPhoneNo,
                                                );
                                                return;
                                              }else if(selected == "shipping"){
                                                final ok = await showDialog<bool>(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (_) => UpdateShippingDialog(
                                                    order: order,
                                                  ),
                                                );
                                                if (ok == true && mounted) {
                                                  ref.invalidate(GetAllOrderList);
                                                }
                                              }else{
                                                final ok = await showDialog<bool>(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (_) => RejectShippingDialog(
                                                    order: order,
                                                  ),
                                                );
                                                if (ok == true && mounted) {
                                                  ref.invalidate(GetAllOrderList);
                                                }
                                              }},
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
    );
  }

  DateTime? _toDateTime(dynamic v) {
    if (v == null) return null;

    if (v is DateTime) return v;

    if (v is String) {
      final s = v.trim();
      if (s.isEmpty) return null;

      // Support: "2025-11-27 12:26:55.905648" (space) and "2025-11-27T12:26:55.905648"
      final normalized = s.contains('T') ? s : s.replaceFirst(' ', 'T');

      try {
        return DateTime.parse(normalized);
      } catch (_) {
        return null;
      }
    }

    // If backend sends milliseconds
    if (v is int) {
      try {
        return DateTime.fromMillisecondsSinceEpoch(v);
      } catch (_) {
        return null;
      }
    }

    return null;
  }

  String _fmtDate(dynamic v) {
    final dt = _toDateTime(v);
    if (dt == null) return '-';

    String two(int n) => n.toString().padLeft(2, '0');

    // Example: 27-11-2025 12:26
    return '${two(dt.day)}-${two(dt.month)}-${dt.year} ${two(dt.hour)}:${two(dt.minute)}';
  }

  Widget _dateCell(dynamic v) {
    return Text(
      _fmtDate(v),
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: Color(0xFF0F172A),
      ),
    );
  }

  static Widget _headerCell(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 11.5,
      fontWeight: FontWeight.w900,
      color: Color(0xFF0F172A),
    ),
  );

  static Widget _moneyCell(dynamic value) {
    final v = (value == null) ? 0 : num.tryParse(value.toString()) ?? 0;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          v.toStringAsFixed(2),
          style: const TextStyle(fontWeight: FontWeight.w900),
        ),
      ),
    );
  }

  static Widget _statusPill(String statusRaw) {
    final s = statusRaw.trim();
    final lower = s.toLowerCase();

    Color border = const Color(0xFFE2E8F0);
    Color bg = const Color(0xFFF1F5F9);
    Color fg = const Color(0xFF0F172A);
    IconData icon = Icons.info_outline_rounded;

    if (lower.contains('shipped') || lower.contains('complete') || lower.contains('success')) {
      bg = const Color(0xFFEFFAF1);
      border = const Color(0xFFBBF7D0);
      fg = const Color(0xFF16A34A);
      icon = Icons.check_circle_outline_rounded;
    } else if (lower.contains('pending') || lower.contains('process')) {
      bg = const Color(0xFFFFF7ED);
      border = const Color(0xFFFED7AA);
      fg = const Color(0xFFB45309);
      icon = Icons.timelapse_rounded;
    } else if (lower.contains('cancel') || lower.contains('fail') || lower.contains('reject')) {
      bg = const Color(0xFFFEF2F2);
      border = const Color(0xFFFECACA);
      fg = const Color(0xFFDC2626);
      icon = Icons.cancel_outlined;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 8),
          Text(
            s.isEmpty ? '—' : s,
            style: TextStyle(fontWeight: FontWeight.w900, color: fg, fontSize: 12.5),
          ),
        ],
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
          child: Icon(Icons.more_vert_outlined, color: Colors.black, size: 20),
        ),
      ),
    );
  }
}

class UpdateShippingDialog extends ConsumerStatefulWidget {
  const UpdateShippingDialog({
    super.key,
    required this.order,
  });

  final dynamic order;

  @override
  ConsumerState<UpdateShippingDialog> createState() => _UpdateShippingDialogState();
}

class _UpdateShippingDialogState extends ConsumerState<UpdateShippingDialog> {
  final _formKey = GlobalKey<FormState>();
  int _shippingDays = 3;
  bool _saving = false;

  String OrderId = "";

  @override
  void initState() {
    super.initState();
    final existingDays = _readInt(widget.order, ['ShippingDays', 'shippingDays']);
    if (existingDays > 0) _shippingDays = existingDays.clamp(1, 30);
  }

  @override
  Widget build(BuildContext context) {
    OrderId = _readString(widget.order, ['OrderId', 'orderId']);
    final status = _readString(widget.order, ['OrderStatus', 'orderStatus']);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(18),
      child: Container(
        width: 540,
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
                    child: const Icon(Icons.local_shipping_rounded, color: Color(0xFF0EA5E9), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Update Shipping",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${OrderId.isEmpty ? "—" : OrderId}  •  ${status.isEmpty ? "—" : status}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Shipping Days",
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<int>(
                      value: _shippingDays,
                      isExpanded: true,
                      decoration: _input("Select shipping days"),
                      items: const [1, 2, 3, 4, 5, 7, 10, 14, 21, 30]
                          .map((d) => DropdownMenuItem(value: d, child: Text("$d days")))
                          .toList(),
                      onChanged: (v) => setState((){
                        _shippingDays = v ?? 3;

                        print("shipping days=======${_shippingDays}");

                      },),
                      validator: (v) => (v == null || v <= 0) ? "Required" : null,
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "Choose one action below.",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.black.withOpacity(0.45),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(width: 10),
                  SizedBox(
                    height: 40,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0EA5E9),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      onPressed: _saving ? null : Update,
                      icon: _saving
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Icon(Icons.local_shipping_rounded, size: 18),
                      label: const Text("Move to Shipping", style: TextStyle(fontWeight: FontWeight.w900)),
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

  InputDecoration _input(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
      borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 1.4),
    ),
  );

  Future<void> Update() async {
    setState(() => _saving = true);

    final notifier = ref.read(SubscriptionAddNotifier.notifier);

    try {

      print("order ID====${OrderId}");
      print("order days====${_shippingDays}");

      final ok = await notifier.UpdateShippingDate(OrderId,_shippingDays);
      if (!mounted) return;

      final m = ok.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("success")) {
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: 'Delete Successful',
          message: '',
          primaryText: 'Continue',
          onPrimary: () {},
        );
        if (!mounted) return;
        Navigator.of(context).pop(true);
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showLoginDialog({
    required BuildContext context,
    required LoginDialogType type,
    required String title,
    required String message,
    required String primaryText,
    required VoidCallback onPrimary,
    bool barrierDismissible = false,
  }) {
    Color bg, fg;
    IconData icon;
    switch (type) {
      case LoginDialogType.success:
        bg = const Color(0xFFEFFAF1);
        fg = const Color(0xFF16A34A);
        icon = Icons.check_rounded;
        break;
      case LoginDialogType.failed:
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFFDC2626);
        icon = Icons.close_rounded;
        break;
      case LoginDialogType.error:
        bg = const Color(0xFFFFF7ED);
        fg = const Color(0xFFF1B04C);
        icon = Icons.warning_rounded;
        break;
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: fg),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onPrimary();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  minimumSize: const Size.fromHeight(44),
                ),
                child: Text(primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

class RejectShippingDialog extends ConsumerStatefulWidget {
  const RejectShippingDialog({
    super.key,
    required this.order,
  });

  final dynamic order;

  @override
  ConsumerState<RejectShippingDialog> createState() => _RejectShippingDialogState();
}

class _RejectShippingDialogState extends ConsumerState<RejectShippingDialog> {
  final _formKey = GlobalKey<FormState>();
  int _shippingDays = 3;
  bool _saving = false;

  final _nameCtrl = TextEditingController();

  String OrderId = "";

  @override
  void initState() {
    super.initState();
    final existingDays = _readInt(widget.order, ['ShippingDays', 'shippingDays']);
    if (existingDays > 0) _shippingDays = existingDays.clamp(1, 30);
  }

  InputDecoration _fieldDeco({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
        borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 1.2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    OrderId = _readString(widget.order, ['OrderId', 'orderId']);
    final status = _readString(widget.order, ['OrderStatus', 'orderStatus']);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(18),
      child: Container(
        width: 540,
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
                    child: const Icon(Icons.local_shipping_rounded, color: Color(0xFF0EA5E9), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Rejected Remarks",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${OrderId.isEmpty ? "—" : OrderId}  •  ${status.isEmpty ? "—" : status}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context, false),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
            SizedBox(height: 5),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextFormField(
                style: TextStyle(fontSize: 12),
                controller: _nameCtrl,
                decoration: _fieldDeco(hint: "Enter rejected remarks"),
                validator: (v) => (v == null || v.trim().isEmpty) ? "" : null,
              ),
            ),
            SizedBox(height: 5),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "Choose one action below.",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.black.withOpacity(0.45),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(
                    height: 40,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFB91C1C),
                        side: const BorderSide(color: Color(0xFFFECACA)),
                        backgroundColor: const Color(0xFFFEF2F2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _saving ? null : Rejected,
                      icon: _saving
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.block_rounded, size: 18),
                      label: const Text("Rejected", style: TextStyle(fontWeight: FontWeight.w900)),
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

  Future<void> Rejected() async {

    setState(() => _saving = true);

    final notifier = ref.read(SubscriptionAddNotifier.notifier);

    try {
      final ok = await notifier.ShippingRejected(OrderId,_nameCtrl.text);
      if (!mounted) return;

      final m = ok.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("success")) {
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: 'Updated Successful',
          message: '',
          primaryText: 'Continue',
          onPrimary: () {},
        );
        if (!mounted) return;
        Navigator.of(context).pop(true);
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showLoginDialog({
    required BuildContext context,
    required LoginDialogType type,
    required String title,
    required String message,
    required String primaryText,
    required VoidCallback onPrimary,
    bool barrierDismissible = false,
  }) {
    Color bg, fg;
    IconData icon;
    switch (type) {
      case LoginDialogType.success:
        bg = const Color(0xFFEFFAF1);
        fg = const Color(0xFF16A34A);
        icon = Icons.check_rounded;
        break;
      case LoginDialogType.failed:
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFFDC2626);
        icon = Icons.close_rounded;
        break;
      case LoginDialogType.error:
        bg = const Color(0xFFFFF7ED);
        fg = const Color(0xFFF1B04C);
        icon = Icons.warning_rounded;
        break;
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: fg),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onPrimary();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  minimumSize: const Size.fromHeight(44),
                ),
                child: Text(primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }

}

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
        final isLast = i == 0;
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

int _readInt(dynamic obj, List<String> keys) {
  final v = _readAny(obj, keys);
  if (v == null) return 0;
  if (v is int) return v;
  return int.tryParse(v.toString()) ?? 0;
}

num _readNum(dynamic obj, List<String> keys) {
  final v = _readAny(obj, keys);
  if (v == null) return 0;
  if (v is num) return v;
  return num.tryParse(v.toString()) ?? 0;
}

String _readString(dynamic obj, List<String> keys) {
  final v = _readAny(obj, keys);
  if (v == null) return '';
  return v.toString();
}

Future<bool?> showOrderDetailsDialog({
  required BuildContext context,
  required WidgetRef ref,
  required String orderId,
  String? name,
  String? phone,
}) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierColor: Colors.black.withOpacity(.35),
    builder: (_) => OrderDetailsDialog(
      orderId: orderId,
      name: name,
      phone: phone,
    ),
  );
}

class OrderDetailsDialog extends ConsumerStatefulWidget {
  const OrderDetailsDialog({
    super.key,
    required this.orderId,
    this.name,
    this.phone,
  });

  final String orderId;
  final String? name;
  final String? phone;

  @override
  ConsumerState<OrderDetailsDialog> createState() => _OrderDetailsDialogState();
}

class _OrderDetailsDialogState extends ConsumerState<OrderDetailsDialog> {
  bool _isOpening = false;

  final Color primary = const Color(0xFF0EA5E9);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;

    // ✅ dialog width for web
    final dialogWidth = (w * 0.90).clamp(720.0, 980.0);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(18),
      child: Container(
        width: dialogWidth,
        height: (MediaQuery.of(context).size.height * .92).clamp(520.0, 900.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18.r),
          boxShadow: [
            BoxShadow(
              blurRadius: 30,
              offset: const Offset(0, 18),
              color: Colors.black.withOpacity(.18),
            ),
          ],
        ),
        child: Column(
          children: [
            _DialogHeader(
              title: "Order Details",
              subtitle: widget.orderId,
              onClose: () => Navigator.of(context).pop(false),
            ),

            Expanded(
              child: ref.watch(getOrderDetailsByOrderId(widget.orderId)).when(
                loading: () => const _ShimmerLoading(),
                error: (err, st) => _ErrorState(
                  message: "Failed to load order.\n$err",
                  onRetry: () => setState(() {}),
                ),
                data: (orderData) {
                  final parsed = _parseOrder(orderData);

                  if (parsed == null) {
                    return _EmptyState(
                      message: "No order data.",
                      onRetry: () => setState(() {}),
                    );
                  }

                  final d = parsed;

                  return Scrollbar(
                    thumbVisibility: true,
                    child: ListView(
                      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                      children: [
                        // Status bar
                        _SoftCard(
                          child: Row(
                            children: [
                              _StatusChip(
                                icon: Icons.verified_rounded,
                                label: d.paymentStatus ?? "—",
                                bg: _statusBg(d.paymentStatus),
                                fg: _statusFg(d.paymentStatus),
                              ),
                              SizedBox(width: 8.w),
                              _StatusChip(
                                icon: Icons.local_shipping_rounded,
                                label: d.orderStatus ?? "—",
                                bg: _orderBg(d.orderStatus),
                                fg: _orderFg(d.orderStatus),
                              ),
                              const Spacer(),
                              Text(
                                d.orderId ?? "—",
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11.sp,
                                  color: const Color(0xFF0F172A),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 14.h),

                        // Address
                        const _SectionTitle("Shipping Address"),
                        SizedBox(height: 8.h),
                        _AddressCard(
                          name: widget.name ?? "—",
                          phone: widget.phone ?? "—",
                          line1: (d.address ?? "—"),
                          pincode: d.pincode ?? "",
                        ),

                        SizedBox(height: 16.h),

                        // Items
                        _SectionTitle("Items (${d.devices.length})"),
                        SizedBox(height: 8.h),
                        if (d.devices.isEmpty)
                          const _SoftCard(
                            child: Text(
                              "No items in this order.",
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                          )
                        else
                          ...d.devices.map((it) {
                            return Padding(
                              padding: EdgeInsets.only(bottom: 10.h),
                              child: _ItemTile(
                                title: it.productName ?? "—",
                                subtitle:
                                "Quantity - ${it.quantity ?? 0} • ${it.manufacturer ?? '—'}",
                                trailing: "₹${_money(it.price ?? 0)}",
                              ),
                            );
                          }),

                        SizedBox(height: 6.h),

                        if (d.orderPlacedOn != null)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              "Placed on: ${_fmtDate(d.orderPlacedOn!)}",
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),

                        SizedBox(height: 16.h),

                        // Summary
                        const _SectionTitle("Summary"),
                        SizedBox(height: 8.h),
                        _SummaryCard(
                          rows: [
                            _SummaryRow(label: "Total", value: "₹${_money(d.price ?? 0)}"),
                            _SummaryRow(label: "Tax", value: "₹${_money(d.totalTax ?? 0)}"),
                            _SummaryRow(
                                label: "Platform Fee", value: "₹${_money(d.platformFee ?? 0)}"),
                            _SummaryRow(label: "Shipping", value: "₹${_money(d.shipping ?? 0)}"),
                            _SummaryRow(
                                label: "Discount", value: "-₹${_money(d.discount ?? 0)}"),
                          ],
                          totalLabel: "To Pay",
                          totalValue: "₹${_money(d.totalPrice ?? 0)}",
                        ),

                        SizedBox(height: 20.h),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _isOpening
                                ? null
                                : () async {
                              final orderId = (d.orderId ?? '').toString().trim();
                              if (orderId.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('OrderId not found')),
                                );
                                return;
                              }

                              setState(() => _isOpening = true);

                              try {
                                final uri = Uri(
                                  scheme: 'https',
                                  host: 'platform.fiot.app',
                                  path: '/FIOT_Gateway/Ekart/DownloadInvoice',
                                  queryParameters: {'orderId': orderId},
                                );

                                print("URI=====$uri");

                                final ok = await launchUrl(
                                  uri,
                                  mode: LaunchMode.platformDefault, // ✅ best for web
                                  webOnlyWindowName: '_blank',      // ✅ open new tab
                                );

                                if (!ok) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Popup blocked / cannot open invoice.')),
                                  );
                                }
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Error opening invoice: $e')),
                                );
                              } finally {
                                if (mounted) setState(() => _isOpening = false);
                              }
                            },
                            icon: _isOpening
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                                : const Icon(Icons.download_rounded),
                            label: Text(_isOpening ? "Opening…" : "Download Invoice"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0B1220),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),



                  SizedBox(height: 6.h),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _snack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

}



_OrderParsed? _parseOrder(dynamic input) {
  try {
    dynamic obj = input;

    if (obj is String) {
      obj = jsonDecode(obj);
    } else {
      // if typed model, convert to map using jsonEncode
      obj = jsonDecode(jsonEncode(obj));
    }

    if (obj is Map<String, dynamic>) {
      // sometimes response is { "data": {...} }
      final dataObj = obj['data'] ?? obj['Data'] ?? obj;
      if (dataObj is Map<String, dynamic>) {
        return _OrderParsed.fromMap(dataObj);
      }
    }

    return null;
  } catch (_) {
    return null;
  }
}

class _OrderParsed {
  final int? ekartId;
  final String? orderId;
  final num? price;
  final num? shipping;
  final num? totalTax;
  final num? platformFee;
  final num? totalPrice;
  final num? discount;
  final String? paymentStatus;
  final String? orderStatus;
  final DateTime? orderPlacedOn;
  final String? address;
  final String? pincode;
  final List<_OrderDevice> devices;

  _OrderParsed({
    this.ekartId,
    this.orderId,
    this.price,
    this.shipping,
    this.totalTax,
    this.platformFee,
    this.totalPrice,
    this.discount,
    this.paymentStatus,
    this.orderStatus,
    this.orderPlacedOn,
    this.address,
    this.pincode,
    required this.devices,
  });

  factory _OrderParsed.fromMap(Map<String, dynamic> m) {
    final list = (m['DeviceList'] ?? m['deviceList'] ?? m['Devices'] ?? m['devices']);
    final devices = (list is List)
        ? list.map((e) => _OrderDevice.fromAny(e)).toList()
        : <_OrderDevice>[];

    return _OrderParsed(
      ekartId: _readInt(m, ['EkartId', 'ekartId']),
      orderId: _readString(m, ['OrderId', 'orderId']),
      price: _readNum(m, ['Price', 'price']),
      shipping: _readNum(m, ['Shipping', 'shipping']),
      totalTax: _readNum(m, ['TotalTax', 'totalTax']),
      platformFee: _readNum(m, ['PlatformFee', 'platformFee']),
      totalPrice: _readNum(m, ['TotalPrice', 'totalPrice']),
      discount: _readNum(m, ['Discount', 'discount']),
      paymentStatus: _readString(m, ['PaymentStatus', 'paymentStatus']),
      orderStatus: _readString(m, ['OrderStatus', 'orderStatus']),
      orderPlacedOn: _readDate(m, ['OrderPlacedOn', 'orderPlacedOn']),
      address: _readString(m, ['Address', 'address']),
      pincode: _readString(m, ['Pincode', 'pincode']),
      devices: devices,
    );
  }
}

class _OrderDevice {
  final int? edgeId;
  final String? productName;
  final num? price;
  final int? quantity;
  final String? manufacturer;
  final String? productImg;

  _OrderDevice({
    this.edgeId,
    this.productName,
    this.price,
    this.quantity,
    this.manufacturer,
    this.productImg,
  });

  factory _OrderDevice.fromAny(dynamic obj) {
    final m = (obj is Map<String, dynamic>) ? obj : jsonDecode(jsonEncode(obj));
    return _OrderDevice(
      edgeId: _readInt(m, ['EdgeId', 'edgeId']),
      productName: _readString(m, ['ProductName', 'productName']),
      price: _readNum(m, ['Price', 'price']),
      quantity: _readInt(m, ['Quantity', 'quantity']),
      manufacturer: _readString(m, ['Manufacturer', 'manufacturer']),
      productImg: _readString(m, ['ProductImg', 'productImg']),
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({
    required this.title,
    required this.subtitle,
    required this.onClose,
  });

  final String title;
  final String subtitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0B1220),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: const Color(0xFF0EA5E9).withOpacity(.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.receipt_long_rounded, color: Color(0xFF0EA5E9), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 15.5,
                    )),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w800,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: "Close",
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            splashRadius: 20,
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.w900,
        color: const Color(0xFF0F172A),
      ),
    );
  }
}

class _SoftCard extends StatelessWidget {
  const _SoftCard({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(.05),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: bg.withOpacity(.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: fg),
          SizedBox(width: 6.w),
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 12.sp,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.name,
    required this.phone,
    required this.line1,
    required this.pincode,
  });

  final String name;
  final String phone;
  final String line1;
  final String pincode;

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_rounded, size: 18, color: Color(0xFF0EA5E9)),
              const SizedBox(width: 8),
              Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
              ),
              const Spacer(),
              Text(
                phone,
                style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            line1,
            style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
          ),
          if (pincode.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              "Pincode: $pincode",
              style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF64748B)),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemTile extends StatelessWidget {
  const _ItemTile({
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final String title;
  final String subtitle;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Icon(Icons.inventory_2_rounded, color: Color(0xFF0EA5E9)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                const SizedBox(height: 4),
                Text(subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            trailing,
            style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow {
  final String label;
  final String value;
  const _SummaryRow({required this.label, required this.value});
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.rows,
    required this.totalLabel,
    required this.totalValue,
  });

  final List<_SummaryRow> rows;
  final String totalLabel;
  final String totalValue;

  @override
  Widget build(BuildContext context) {
    return _SoftCard(
      child: Column(
        children: [
          ...rows.map((r) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(r.label,
                      style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF64748B))),
                ),
                Text(r.value, style: const TextStyle(fontWeight: FontWeight.w900)),
              ],
            ),
          )),
          const Divider(height: 22),
          Row(
            children: [
              Expanded(
                child: Text(totalLabel,
                    style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
              ),
              Text(totalValue,
                  style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0EA5E9))),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_rounded, size: 42, color: Color(0xFF94A3B8)),
            const SizedBox(height: 10),
            Text(message, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text("Retry"),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0EA5E9)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline_rounded, size: 42, color: Color(0xFFEF4444)),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text("Retry"),
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0EA5E9)),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerLoading extends StatelessWidget {
  const _ShimmerLoading();

  @override
  Widget build(BuildContext context) {
    // lightweight placeholder (no shimmer package)
    return ListView(
      padding: const EdgeInsets.all(16),
      children: List.generate(
        7,
            (i) => Container(
          height: 70,
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

String _money(num v) => v.toStringAsFixed(2);

String _fmtDate(DateTime dt) {
  // simple formatter
  return "${dt.day.toString().padLeft(2, '0')}-"
      "${dt.month.toString().padLeft(2, '0')}-"
      "${dt.year}  "
      "${dt.hour.toString().padLeft(2, '0')}:"
      "${dt.minute.toString().padLeft(2, '0')}";
}

Color _statusBg(String? paymentStatus) {
  final s = (paymentStatus ?? "").trim().toLowerCase();
  if (s == "paid" || s == "success") return const Color(0xFFECFDF5);
  if (s == "pending") return const Color(0xFFFFFBEB);
  if (s == "failed") return const Color(0xFFFEF2F2);
  return const Color(0xFFF1F5F9);
}

Color _statusFg(String? paymentStatus) {
  final s = (paymentStatus ?? "").trim().toLowerCase();
  if (s == "paid" || s == "success") return const Color(0xFF047857);
  if (s == "pending") return const Color(0xFF92400E);
  if (s == "failed") return const Color(0xFFB91C1C);
  return const Color(0xFF0F172A);
}

Color _orderBg(String? orderStatus) {
  final s = (orderStatus ?? "").trim().toLowerCase();
  if (s == "pending") return const Color(0xFFFFFBEB);
  if (s == "shipping" || s == "shipped") return const Color(0xFFEFF6FF);
  if (s == "delivered") return const Color(0xFFECFDF5);
  if (s == "rejected" || s == "cancelled") return const Color(0xFFFEF2F2);
  return const Color(0xFFF1F5F9);
}

Color _orderFg(String? orderStatus) {
  final s = (orderStatus ?? "").trim().toLowerCase();
  if (s == "pending") return const Color(0xFF92400E);
  if (s == "shipping" || s == "shipped") return const Color(0xFF1D4ED8);
  if (s == "delivered") return const Color(0xFF047857);
  if (s == "rejected" || s == "cancelled") return const Color(0xFFB91C1C);
  return const Color(0xFF0F172A);
}

DateTime? _readDate(Map<String, dynamic> m, List<String> keys) {
  for (final k in keys) {
    final v = m[k];
    if (v == null) continue;
    if (v is DateTime) return v;
    final s = v.toString().trim();
    if (s.isEmpty) continue;
    final dt = DateTime.tryParse(s);
    if (dt != null) return dt;
  }
  return null;
}

