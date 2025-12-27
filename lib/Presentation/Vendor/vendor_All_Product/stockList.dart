import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../Helper/Route_Helper.dart';
import '../../../Helper/animated_Loading.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Add.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Family.dart';

class Vendor_Stock_List_Table extends ConsumerStatefulWidget {
  const Vendor_Stock_List_Table({super.key, this.products});
  final List<dynamic>? products;

  @override
  ConsumerState<Vendor_Stock_List_Table> createState() => _Vendor_Stock_List_TableState();
}

class _Vendor_Stock_List_TableState extends ConsumerState<Vendor_Stock_List_Table> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _sortColumnName = 'productId';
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

    final asyncList = widget.products != null
        ? AsyncValue.data(widget.products!)
        : ref.watch(GetAllProductList).whenData((resp) => resp.data);

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'Stock List',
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
                    label: "Stock List",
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
            child: asyncList.when(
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
                final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                  final p = items[i];

                  final productId = _readInt(p, ['productId', 'ProductId']);
                  final productName = _readString(p, ['productName', 'ProductName']);
                  final productCode = _readString(p, ['productCode', 'ProductCode']);

                  final qty = _readInt(p, ['quantity', 'Quantity']);
                  final stockQty = _readInt(p, ['stockQuantity', 'StockQuantity', 'stockQty', 'StockQty']);
                  final shippedQty = _readInt(p, ['shippedQty', 'ShippedQty']);
                  final returnQty = _readInt(p, ['returnQty', 'ReturnQty']);

                  final minQty = _readInt(p, ['minStockQuantity', 'MinStockQuantity']);

                  return {
                    'sno': i + 1,
                    'productId': productId,
                    'productName': productName,
                    'productCode': productCode,
                    'quantity': qty,
                    'stockQuantity': stockQty,
                    'shippedQty': shippedQty,
                    'returnQty': returnQty,
                    'minStockQuantity': minQty,
                    'action': p,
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
                                      width: isMobile ? 160 : 360,
                                      height: 42,
                                      child: TextField(
                                        controller: _searchCtrl,
                                        style: const TextStyle(fontSize: 13, color: Colors.black),
                                        decoration: InputDecoration(
                                          prefixIcon: const Icon(Icons.search, color: Colors.black54),
                                          hintText: "Search product name / code...",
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
                                    const Spacer(),
                                    Text(""),
                                  ],
                                ),
                                actions: const [],
                                headingRowHeight: 40,
                                dataRowHeight: 50,
                                rowsPerPage: _rowsPerPage,
                                source: WebDataTableSource(
                                  sortColumnName: _sortColumnName,
                                  sortAscending: _sortAscending,
                                  filterTexts: _filterTexts,
                                  primaryKeyName: 'productId',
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
                                            style: const TextStyle(fontWeight: FontWeight.w900),
                                          ),
                                        ),
                                      ),
                                      filterText: (_) => '',
                                    ),
                                    WebDataColumn(
                                      name: 'productName',
                                      label: _headerCell(text: 'PRODUCT NAME'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: SizedBox(
                                            width: 200,
                                            child: Text(
                                              (value ?? '').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'productCode',
                                      label: _headerCell(text: 'PRODUCT CODE'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(
                                        Align(
                                          alignment: Alignment.centerLeft,
                                          child: Text(
                                            (value ?? '—').toString(),
                                            style: const TextStyle(fontWeight: FontWeight.w900),
                                          ),
                                        ),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'quantity',
                                      label: _headerCell(text: 'QUANTITY'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(
                                        _numCell(value),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'stockQuantity',
                                      label: _headerCell(text: 'STOCK QTY'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(
                                        _numCell(value, highlight: true),
                                      ),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'shippedQty',
                                      label: _headerCell(text: 'SHIPPED QTY'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(_numCell(value)),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    WebDataColumn(
                                      name: 'returnQty',
                                      label: _headerCell(text: 'RETURN QTY'),
                                      sortable: true,
                                      dataCell: (value) => DataCell(_numCell(value)),
                                      filterText: (v) => (v ?? '').toString(),
                                    ),
                                    /*WebDataColumn(
                                      name: 'action',
                                      label: _headerCell(text: 'ACTION'),
                                      sortable: false,
                                      dataCell: (value) {
                                        final product = value;
                                        return DataCell(
                                          Align(
                                            alignment: Alignment.centerLeft,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                _iconButton(
                                                  icon: LucideIcons.pencil,
                                                  tooltip: "Update Stock Qty",
                                                  color: const Color(0xFFF59E0B),
                                                  onPressed: () async {
                                                    final ok = await showDialog<bool>(
                                                      context: context,
                                                      barrierDismissible: false,
                                                      builder: (_) => UpdateStockDialog(
                                                        product: product,
                                                        onSubmit: (stockQty, minQty) async {
                                                          final productId =
                                                          _readInt(product, ['productId', 'ProductId']);
                                                          await ref.read(EngineerNotifier.notifier).UpdateStock(
                                                            productId: productId,
                                                            stockQty: stockQty,
                                                            minQty: minQty,
                                                          );
                                                        },
                                                      ),
                                                    );
                                                    if (ok == true && mounted) {
                                                      ref.invalidate(GetAllProductList);
                                                    }
                                                  },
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

  static Widget _numCell(dynamic value, {bool highlight = false}) {
    final txt = (value == null) ? '0' : value.toString();
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: highlight ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Text(
          txt,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: highlight ? const Color(0xFF0EA5E9) : const Color(0xFF0F172A),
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
}

/// ===============================
/// ✅ UPDATE STOCK POPUP
/// Only Stock Quantity + Min Qty
/// ===============================
class UpdateStockDialog extends StatefulWidget {
  const UpdateStockDialog({
    super.key,
    required this.product,
    required this.onSubmit,
  });

  final dynamic product;
  final Future<void> Function(int stockQty, int minQty) onSubmit;

  @override
  State<UpdateStockDialog> createState() => _UpdateStockDialogState();
}

class _UpdateStockDialogState extends State<UpdateStockDialog> {
  final _formKey = GlobalKey<FormState>();

  final _stockQtyCtrl = TextEditingController();
  final _minQtyCtrl = TextEditingController();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final stockQty = _readInt(widget.product, ['stockQuantity', 'StockQuantity', 'stockQty', 'StockQty']);
    final minQty = _readInt(widget.product, ['minStockQuantity', 'MinStockQuantity']);

    _stockQtyCtrl.text = stockQty.toString();
    _minQtyCtrl.text = minQty.toString();
  }

  @override
  void dispose() {
    _stockQtyCtrl.dispose();
    _minQtyCtrl.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final productName = _readString(widget.product, ['productName', 'ProductName']);
    final productCode = _readString(widget.product, ['productCode', 'ProductCode']);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(18),
      child: Container(
        width: 520,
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
            // header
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
                    child: const Icon(Icons.inventory_2_rounded, color: Color(0xFF0EA5E9), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Update Stock",
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15.5),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "${productName.isEmpty ? "—" : productName}  •  ${productCode.isEmpty ? "—" : productCode}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w800, fontSize: 12),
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
                  children: [
                    _field(
                      "Stock Quantity",
                      TextFormField(
                        controller: _stockQtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _input("Enter stock quantity"),
                        validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _field(
                      "Min Stock Qty",
                      TextFormField(
                        controller: _minQtyCtrl,
                        keyboardType: TextInputType.number,
                        decoration: _input("Enter min stock qty"),
                        validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                      ),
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
                      "Only these 2 fields are editable.",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.black.withOpacity(0.45),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    onPressed: _saving ? null : () => Navigator.pop(context, false),
                    child: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.w900)),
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
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: _saving
                          ? null
                          : () async {
                        if (!(_formKey.currentState?.validate() ?? false)) return;

                        final stockQty = int.tryParse(_stockQtyCtrl.text) ?? 0;
                        final minQty = int.tryParse(_minQtyCtrl.text) ?? 0;

                        setState(() => _saving = true);
                        try {
                          await widget.onSubmit(stockQty, minQty);
                          if (mounted) Navigator.pop(context, true);
                        } catch (e) {
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("Update failed: $e")),
                          );
                        } finally {
                          if (mounted) setState(() => _saving = false);
                        }
                      },
                      icon: _saving
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Icon(Icons.save_outlined, size: 18),
                      label: const Text("Update", style: TextStyle(fontWeight: FontWeight.w900)),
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

  Widget _field(String label, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

/// ===============================
/// Breadcrumb (same as yours)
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
              //const SizedBox(width: 4),
              Icon(Icons.chevron_left_rounded, size: 18, color: inactiveColor),
            ],
          );
        }
        return crumb;
      }),
    );
  }
}

/// ===============================
/// Safe Readers (same as yours)
/// ===============================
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
