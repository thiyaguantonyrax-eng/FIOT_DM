import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../Helper/Route_Helper.dart';
import '../../../Helper/animated_Loading.dart';
import '../../../Helper/helper.dart';
import '../../../Helper/helper_ShowDialog.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Family.dart';
import '../../../Riverpod/engineer_Notifier/subscription_Add.dart';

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
        final isLast = i == 0;
        final textColor = isLast ? activeColor : inactiveColor;

        final crumb = InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: isLast ? null : item.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Text(
              item.label,
              style: TextStyle(
                color: textColor,
                fontWeight: isLast ? FontWeight.w900 : FontWeight.w700,
                fontSize: 12.8,
              ),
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

class ShippingListTable extends ConsumerStatefulWidget {
  const ShippingListTable({super.key});

  @override
  ConsumerState<ShippingListTable> createState() => _ShippingListTableState();
}

class _ShippingListTableState extends ConsumerState<ShippingListTable> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _sortColumnName = 'orderId';
  bool _sortAscending = true;
  List<String>? _filterTexts;
  List<String> _selectedRowKeys = [];
  int _rowsPerPage = 5;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    const kCellStyle = TextStyle(fontSize: 13, color: Color(0xFF0F172A));

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    final asyncResp = ref.watch(getShippingListById(Helper.userId.toString()));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Text(
                    "Shipping",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontSize: 28,
                    ),
                  ),
                  const Spacer(),
                  BreadcrumbNav(
                    items: [
                      const BreadcrumbItem(
                        label: "Shipping",
                        icon: Icons.local_shipping_outlined,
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

                    final raw = _pick(resp, ['data', 'Data']);
                    final List<dynamic> list = raw is List ? List<dynamic>.from(raw) : <dynamic>[];

                    final rows = List<Map<String, dynamic>>.generate(list.length, (i) {
                      final it = list[i];

                      final orderId = _str(_pick(it, ['orderId', 'OrderId'])) ?? '';
                      final shippingDays = _pick(it, ['shippingDays', 'ShippingDays', 'shippingDay', 'ShippingDay', 'Shipping']);
                      final orderPlacedOn = _str(_pick(it, ['orderPlacedOn', 'OrderPlacedOn', 'placedOn', 'PlacedOn', 'OrderDate'])) ?? '';
                      final orderStatus = _str(_pick(it, ['orderStatus', 'OrderStatus', 'status', 'Status'])) ?? '';

                      final key = (orderId.isEmpty) ? 'row_$i' : '${orderId}_$i';

                      return {
                        'pk': key,
                        'sno': i + 1,
                        'orderId': orderId,
                        'shippingDays': shippingDays,
                        'orderPlacedOn': orderPlacedOn,
                        'orderStatus': orderStatus,
                      };
                    });

                    return Column(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final double tableWidth = math.max(constraints.maxWidth, 980);
                              return SingleChildScrollView(
                                child: SizedBox(
                                  width: constraints.maxWidth,
                                  height: constraints.maxHeight,
                                  child: Scrollbar(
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
                                                    width: isMobile ? 170 : 360,
                                                    height: 42,
                                                    child: TextField(
                                                      controller: _searchCtrl,
                                                      style: const TextStyle(fontSize: 13, color: Colors.black),
                                                      decoration: InputDecoration(
                                                        prefixIcon: const Icon(Icons.search, color: Colors.black54),
                                                        hintText: "Search OrderId / Status / Date...",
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
                                                          _filterTexts = v.trim().isEmpty ? null : v.trim().split(RegExp(r"\s+"));
                                                        });
                                                      },
                                                    ),
                                                  ),
                                                  const Spacer(),
                                                  IconButton(
                                                    tooltip: "Refresh",
                                                    onPressed: () => ref.invalidate(getShippingListById(Helper.userId.toString())),
                                                    icon: const Icon(Icons.refresh_rounded),
                                                  )
                                                ],
                                              ),
                                              actions: const [],
                                              headingRowHeight: 40,
                                              dataRowHeight: 56,
                                              rowsPerPage: _rowsPerPage,
                                              source: WebDataTableSource(
                                                filterTexts: _filterTexts,
                                                primaryKeyName: 'pk',
                                                selectedRowKeys: _selectedRowKeys,
                                                columns: [
                                                  WebDataColumn(
                                                    name: 'sno',
                                                    label: _headerCell(text: 'S.NO'),
                                                    dataCell: (value) => DataCell(
                                                      Text(value.toString(), style: const TextStyle(fontWeight: FontWeight.w900)),
                                                    ),
                                                    filterText: (_) => '',
                                                  ),
                                                  WebDataColumn(
                                                    name: 'orderId',
                                                    label: _headerCell(text: 'ORDER ID'),
                                                    sortable: true,
                                                    dataCell: (value) => DataCell(
                                                      SizedBox(
                                                        width: 240,
                                                        child: Text(
                                                          (value ?? '').toString(),
                                                          overflow: TextOverflow.ellipsis,
                                                          style: const TextStyle(fontWeight: FontWeight.w800),
                                                        ),
                                                      ),
                                                    ),
                                                    filterText: (v) => (v ?? '').toString(),
                                                  ),
                                                  WebDataColumn(
                                                    name: 'shippingDays',
                                                    label: _headerCell(text: 'SHIPPING DAYS'),
                                                    sortable: true,
                                                    dataCell: (value) => DataCell(
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                        decoration: BoxDecoration(
                                                          color: const Color(0xFFF1F5F9),
                                                          borderRadius: BorderRadius.circular(999),
                                                          border: Border.all(color: const Color(0xFFE2E8F0)),
                                                        ),
                                                        child: Text(
                                                          _safeText(value, dashIfEmpty: true),
                                                          style: const TextStyle(fontWeight: FontWeight.w900),
                                                        ),
                                                      ),
                                                    ),
                                                    filterText: (v) => (v ?? '').toString(),
                                                  ),
                                                  WebDataColumn(
                                                    name: 'orderPlacedOn',
                                                    label: _headerCell(text: 'ORDER PLACED ON'),
                                                    sortable: true,
                                                    dataCell: (value) => DataCell(
                                                      SizedBox(
                                                        width: 220,
                                                        child: Text(
                                                          _safeText(value, dashIfEmpty: true),
                                                          overflow: TextOverflow.ellipsis,
                                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                                        ),
                                                      ),
                                                    ),
                                                    filterText: (v) => (v ?? '').toString(),
                                                  ),
                                                  WebDataColumn(
                                                    name: 'orderStatus',
                                                    label: _headerCell(text: 'ORDER STATUS'),
                                                    sortable: true,
                                                    dataCell: (value) => DataCell(
                                                      _statusPill((value ?? '').toString()),
                                                    ),
                                                    filterText: (v) => (v ?? '').toString(),
                                                  ),
                                                  WebDataColumn(
                                                    name: 'action',
                                                    label: _headerCell(text: 'ACTION'),
                                                    sortable: false,
                                                    dataCell: (value) {
                                                      final order = value;
                                                      return DataCell(
                                                        _iconButton(
                                                          icon: LucideIcons.moveVertical,
                                                          tooltip: "Actions",
                                                          color: const Color(
                                                              0xFFCDB894),
                                                          onPressed: () async {
                                                            final selected = await showMenu<String>(
                                                              context: context,
                                                              position: const RelativeRect.fromLTRB(1000, 120, 20, 0), // ✅ adjust if needed
                                                              color: Colors.white,
                                                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                                              items: [
                                                                PopupMenuItem(
                                                                  value: "Delivery",
                                                                  child: Row(
                                                                    children: const [
                                                                      Icon(Icons.block_rounded, size: 18, color: Color(0xFFB91C1C)),
                                                                      SizedBox(width: 10),
                                                                      Text("Delivery", style: TextStyle(fontWeight: FontWeight.w800)),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            );
                                                            if (selected == null) return;

                                                              final ok = await showDialog<bool>(
                                                                context: context,
                                                                barrierDismissible: false,
                                                                builder: (_) => DeliveryDialog(
                                                                  order: order,
                                                                ),
                                                              );
                                                              if (ok == true && mounted) {
                                                                ref.invalidate(GetAllOrderList);
                                                              }
                                                            },
                                                        ),
                                                      );
                                                    },
                                                    filterText: (_) => '',
                                                  ),
                                                ],
                                                rows: rows,
                                              ),
                                              onSort: (c, a) => setState(() {
                                                _sortColumnName = c;
                                                _sortAscending = a;
                                              }),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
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
          child: Icon(Icons.more_vert_outlined, color: Colors.black, size: 18),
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

  Widget _statusPill(String statusRaw) {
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

  @override
  void initState() {
    super.initState();
    final existingDays = _readInt(widget.order, ['ShippingDays', 'shippingDays']);
    if (existingDays > 0) _shippingDays = existingDays.clamp(1, 30);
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

  String _readString(dynamic obj, List<String> keys) {
    final v = _readAny(obj, keys);
    if (v == null) return '';
    return v.toString();
  }

  @override
  Widget build(BuildContext context) {
    final orderId = _readString(widget.order, ['OrderId', 'orderId']);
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
                          "${orderId.isEmpty ? "—" : orderId}  •  ${status.isEmpty ? "—" : status}",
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
      final ok = await notifier.UpdateShippingDate(widget.order,_shippingDays);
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

class DeliveryDialog extends ConsumerStatefulWidget {
  const DeliveryDialog({
    super.key,
    required this.order,
  });

  final dynamic order;

  @override
  ConsumerState<DeliveryDialog> createState() => _DeliveryDialogState();
}

class _DeliveryDialogState extends ConsumerState<DeliveryDialog> {

  final _formKey = GlobalKey<FormState>();
  int _shippingDays = 3;
  bool _saving = false;

  final _nameCtrl = TextEditingController();

  String orderId = "";

  @override
  void initState() {
    super.initState();
    final existingDays = _readInt(widget.order, ['ShippingDays', 'shippingDays']);
    if (existingDays > 0) _shippingDays = existingDays.clamp(1, 30);
  }

  int _readInt(dynamic obj, List<String> keys) {
    final v = _readAny(obj, keys);
    if (v == null) return 0;
    if (v is int) return v;
    return int.tryParse(v.toString()) ?? 0;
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

  String _readString(dynamic obj, List<String> keys) {
    final v = _readAny(obj, keys);
    if (v == null) return '';
    return v.toString();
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

  @override
  Widget build(BuildContext context) {
    orderId = _readString(widget.order, ['OrderId', 'orderId']);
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
                          "Delivery",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${orderId.isEmpty ? "—" : orderId}  •  ${status.isEmpty ? "—" : status}",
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
                      onPressed: _saving ? null : Delivery,
                      icon: _saving
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.block_rounded, size: 18),
                      label: const Text("Delivery", style: TextStyle(fontWeight: FontWeight.w900)),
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

  Future<void> Delivery() async {

    setState(() => _saving = true);

    final notifier = ref.read(SubscriptionAddNotifier.notifier);

    try {
      final ok = await notifier.delivery(orderId,_nameCtrl.text);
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

dynamic _pick(dynamic obj, List<String> keys) {

  if (obj == null) return null;

  if (obj is Map) {
    for (final k in keys) {
      if (obj.containsKey(k)) return obj[k];
    }
    return null;
  }

  try {
    final dynamic toJson = (obj as dynamic).toJson;
    if (toJson is Function) {
      final m = (obj as dynamic).toJson();
      if (m is Map) {
        for (final k in keys) {
          if (m.containsKey(k)) return m[k];
        }
      }
    }
  } catch (_) {}

  for (final k in keys) {
    try {
      final v = (obj as dynamic).__get(k);
      if (v != null) return v;
    } catch (_) {}
    try {
      final v = (obj as dynamic)[k];
      if (v != null) return v;
    } catch (_) {}
    try {
      final v = (obj as dynamic).$k; // will throw, keep catch
      if (v != null) return v;
    } catch (_) {}
  }

  return null;
}

String? _str(dynamic v) {
  if (v == null) return null;
  final s = v.toString().trim();
  return s.isEmpty ? null : s;
}

String _safeText(dynamic v, {bool dashIfEmpty = false}) {
  if (v == null) return dashIfEmpty ? '—' : '';
  final s = v.toString().trim();
  if (s.isEmpty) return dashIfEmpty ? '—' : '';
  return s;
}

class StockShippingListResponse {
  final dynamic data;
  StockShippingListResponse({this.data});
}
