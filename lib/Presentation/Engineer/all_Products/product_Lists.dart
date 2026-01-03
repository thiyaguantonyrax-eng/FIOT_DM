import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../Helper/Route_Helper.dart';
import '../../../Helper/animated_Loading.dart';
import '../../../Helper/helper.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Family.dart';
import '../stock_Devices/insert_Device_Stock.dart';

class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap; // null = current page
  final IconData? icon;

  const BreadcrumbItem({
    required this.label,
    this.onTap,
    this.icon,
  });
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
              Icon(Icons.chevron_left_rounded, size: 18, color: inactiveColor),
            ],
          );
        }
        return crumb;
      }),
    );
  }
}

class ProductTable extends ConsumerStatefulWidget {

  const ProductTable({super.key, this.products});

  final List<dynamic>? products;

  @override
  ConsumerState<ProductTable> createState() => _ProductTableState();
}

class _ProductTableState extends ConsumerState<ProductTable> {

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

    const kFontSize = 13.0;
    const kCellStyle = TextStyle(fontSize: kFontSize, color: Color(0xFF0F172A));

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    final asyncList = widget.products != null
        ? AsyncValue.data(widget.products!)
        : ref.watch(GetAllProductList).whenData((resp) {return resp.data;});

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'Products',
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
                    label: "Products",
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
                  final groupName = _readString(p, ['productGroupName', 'ProductGroupName']);
                  final partNo = _readString(p, ['partNo', 'PartNo']);
                  final qty = _readNum(p, ['quantity', 'Quantity']);
                  final minQty = _readNum(p, ['minStockQuantity', 'MinStockQuantity']);
                  final price = _readNum(p, ['price', 'Price']);
                  final manufacturer = _readString(p, ['manufacturer', 'Manufacturer']);
                  final model = _readString(p, ['model', 'Model']);
                  final code = _readString(p, ['productCode', 'ProductCode']);
                  final warranty = _readString(p, ['warranty', 'Warranty']);

                  dynamic keywords = _readAny(p, ['keywords', 'Keywords']);
                  if (keywords == null) keywords = const [];
                  if (keywords is! List) keywords = [keywords];

                  return {
                    'sno': i + 1,
                    'productId': productId,
                    'productName': productName,
                    'productGroupName': groupName,
                    'partNo': partNo,
                    'quantity': qty,
                    'minStockQuantity': minQty,
                    'price': price,
                    'manufacturer': manufacturer,
                    'model': model,
                    'productCode': code,
                    'warranty': warranty,
                    'keywords': keywords,
                    'action': p,
                  };
                });
                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final double tableWidth = math.max(constraints.maxWidth, 1500);
                          return SingleChildScrollView(
                            child: SizedBox(
                              width: constraints.maxWidth,
                              height: constraints.maxHeight,
                              child: Scrollbar(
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
                                                width: isMobile ? 150 : 340,
                                                height: 42,
                                                child: TextField(
                                                  controller: _searchCtrl,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.black,
                                                  ),
                                                  decoration: InputDecoration(
                                                    prefixIcon: const Icon(
                                                      Icons.search,
                                                      color: Colors.black54,
                                                    ),
                                                    hintText: "Search product name...",
                                                    filled: true,
                                                    fillColor: Colors.white,
                                                    contentPadding: const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 10,
                                                    ),
                                                    border: OutlineInputBorder(
                                                      borderRadius: BorderRadius.circular(12),
                                                      borderSide: const BorderSide(
                                                        color: Color(0xFFE2E8F0),
                                                      ),
                                                    ),
                                                    enabledBorder: OutlineInputBorder(
                                                      borderRadius: BorderRadius.circular(12),
                                                      borderSide: const BorderSide(
                                                        color: Color(0xFFE2E8F0),
                                                      ),
                                                    ),
                                                    focusedBorder: OutlineInputBorder(
                                                      borderRadius: BorderRadius.circular(12),
                                                      borderSide: const BorderSide(
                                                        color: Color(0xFF0EA5E9),
                                                      ),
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
                                              InkWell(
                                                onTap: () => _openAddDialog(context),
                                                child: Container(
                                                  height: 40,
                                                  width: 200,
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFF0EA5E9),
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  child: const Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Icon(Icons.add, color: Colors.white),
                                                      SizedBox(width: 5),
                                                      Text(
                                                        "Add Product",
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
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
                                                      style: const TextStyle(fontWeight: FontWeight.w800),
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
                                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'partNo',
                                                label: _headerCell(text: 'PART NO'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: Text((value ?? '—').toString(),
                                                        style: const TextStyle(fontWeight: FontWeight.w800)),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'price',
                                                label: _headerCell(text: 'PRICE'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: Text(
                                                      (value == null || value.toString().isEmpty)
                                                          ? '—'
                                                          : value.toString(),
                                                      style: const TextStyle(fontWeight: FontWeight.w900),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'manufacturer',
                                                label: _headerCell(text: 'MANUFACTURER'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 160,
                                                      child: Text(
                                                        (value ?? '—').toString(),
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(fontWeight: FontWeight.w700),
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
                                                name: 'keywords',
                                                label: _headerCell(text: 'KEYWORDS'),
                                                sortable: false,
                                                dataCell: (value) {
                                                  final list = value is List ? value : (value == null ? const [] : [value]);
                                                  return DataCell(
                                                    Align(
                                                      alignment: Alignment.centerLeft,
                                                      child: SizedBox(
                                                        width: 220,
                                                        child: _keywordsCell(list),
                                                      ),
                                                    ),
                                                  );
                                                },
                                                filterText: (v) {
                                                  try {
                                                    return jsonEncode(v);
                                                  } catch (_) {
                                                    return v.toString();
                                                  }
                                                },
                                              ),
                                              WebDataColumn(
                                                name: 'action',
                                                label: _headerCell(text: 'ACTION'),
                                                sortable: false,
                                                dataCell: (value) {
                                                  final product = value; // keep your object
                                                  return DataCell(
                                                    Align(
                                                      alignment: Alignment.centerLeft,
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          _iconButton(
                                                            icon: LucideIcons.pencil,
                                                            tooltip: "Update",
                                                            color: const Color(0xFFF59E0B),
                                                              onPressed: () async {
                                                                final ok = await showDialog<bool>(
                                                                  context: context,
                                                                  barrierDismissible: false,
                                                                  builder: (_) => StockInsertDialog(
                                                                    initial: product, // StockInsertModel
                                                                    onSubmit: (model) async {
                                                                      // ✅ call your insert/update API here
                                                                      // Example (replace with your notifier/repo):
                                                                      //await ref.read(stockInsertProvider.notifier).save(model);
                                                                    },
                                                                  ),
                                                                );
                                                                if (ok == true && mounted) {
                                                                  ref.invalidate(GetAllProductList);
                                                                }
                                                              }
                                                          ),
                                                          const SizedBox(width: 10),
                                                          _iconButton(
                                                            icon: LucideIcons.trash2,
                                                            tooltip: "Delete",
                                                            color: const Color(0xFFEF4444),
                                                            onPressed: () async {
                                                              final productId =
                                                              _readInt(product, ['productId', 'ProductId']);
                                                              final ok = await showDialog<bool>(
                                                                context: context,
                                                                barrierDismissible: false,
                                                                builder: (_) => DeleteProductDialog(
                                                                  productId: productId,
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
                                              ),
                                            ],
                                            rows: rows,
                                          ),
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
    );
  }

  void _openAddDialog(BuildContext context) {
    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StockInsertDialog(
        onSubmit: (model) async {
          ref.invalidate(GetAllProductList);
        },
      ),
    );
  }

  Widget _headerCell({required String text}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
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

  Widget _pill({required String text}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        text,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }

  Widget _keywordsCell(List list) {
    if (list.isEmpty) {
      return const Text('—', style: TextStyle(fontWeight: FontWeight.w700));
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: list.map((e) {
          final s = (e ?? '').toString().trim();
          if (s.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Tooltip(
              message: s,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFCFDFED),
                  border: Border.all(color: const Color(0xFF0EA5E9)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  s,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }


  Future<T?> showRightSideSheet<T>({
    required BuildContext context,
    required Widget child,
    double widthFactor = 0.95,
    bool barrierDismissible = true,
    bool showHeader = true,
  }) {
    final w = MediaQuery.of(context).size.width;
    final sheetWidth = (w * widthFactor).clamp(440.0, 1600.0);

    return showGeneralDialog<T>(
      context: context,
      barrierLabel: "right_sheet",
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, a1, a2) {
        final h = MediaQuery.of(ctx).size.height;

        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            type: MaterialType.transparency,
            child: SizedBox(
              width: sheetWidth,
              height: h,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                ),
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: Colors.white),
                  child: SafeArea(
                    child: Column(
                      children: [
                        if (showHeader) _RightSheetHeader(ctx: ctx),
                        Expanded(
                          child: child, // ✅ let child handle its own scroll
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, anim, sec, widget) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(curved),
          child: widget,
        );
      },
    );
  }



}

class _RightSheetHeader extends StatelessWidget {
  const _RightSheetHeader({required this.ctx});
  final BuildContext ctx;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              Helper.ProductName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          IconButton(
            tooltip: "Close",
            onPressed: () => Navigator.of(ctx).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

dynamic _readAny(dynamic obj, List<String> keys) {
  if (obj == null) return null;

  // If it's a Map
  if (obj is Map) {
    for (final k in keys) {
      if (obj.containsKey(k)) return obj[k];
    }
    return null;
  }

  // If it's a typed model: try via jsonEncode/jsonDecode fallback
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

class AddProductDialog extends StatelessWidget {
  const AddProductDialog({super.key, this.initial, required this.onSaved});
  final dynamic initial; // your model
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: Text(initial == null ? "Add Product" : "Update Product"),
      content: const Text("Replace this dialog with your Product Add/Update UI."),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          onPressed: () {
            onSaved();
            Navigator.pop(context, true);
          },
          child: const Text("Save"),
        ),
      ],
    );
  }
}

class DeleteProductDialog extends StatelessWidget {
  const DeleteProductDialog({super.key, required this.productId});
  final int productId;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text("Delete Product?"),
      content: Text("ProductId: $productId\nThis action cannot be undone."),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text("Cancel"),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0EA5E9)),
          onPressed: () {
            // call your delete api here (or via notifier)
            Navigator.pop(context, true);
          },
          child: const Text("Delete"),
        ),
      ],
    );
  }
}

class ProductDetailsSheet extends StatelessWidget {
  const ProductDetailsSheet({super.key, required this.product});
  final dynamic product;

  @override
  Widget build(BuildContext context) {
    // ✅ read fields safely
    final groupName = _readString(product, ['ProductGroupName', 'productGroupName']);
    final productName = _readString(product, ['ProductName', 'productName']);
    final productCode = _readString(product, ['ProductCode', 'productCode']);

    final issuedQty = _readNum(product, ['IssuedQty', 'issuedQty']);
    final shippedQty = _readNum(product, ['ShippedQty', 'shippedQty']);
    final returnQty = _readNum(product, ['ReturnQty', 'returnQty']);
    final packingQty = _readNum(product, ['PackingQty', 'packingQty']);

    final weight = _readNum(product, ['Weight', 'weight']);
    final price = _readNum(product, ['Price', 'price']);
    final warranty = _readString(product, ['Warranty', 'warranty']);

    return Column(
      children: [
        // ✅ Header (same as dialog header)
        _HeaderBar(
          title: "Product Details",
          subtitle: productName.isEmpty ? "—" : productName,
          onClose: () => Navigator.of(context).pop(),
        ),

        // ✅ make scroll inside sheet
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
            child: Column(
              children: [
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _chip(icon: LucideIcons.layers, label: groupName.isEmpty ? "—" : groupName),
                    _chip(icon: LucideIcons.qrCode, label: productCode.isEmpty ? "—" : productCode),
                    _chip(icon: LucideIcons.badgeCheck, label: warranty.isEmpty ? "—" : warranty),
                  ],
                ),
                const SizedBox(height: 14),

                LayoutBuilder(
                  builder: (context, c) {
                    final isTight = c.maxWidth < 760;
                    return isTight
                        ? Column(
                      children: [
                        _sectionBasic(productName, groupName, productCode),
                        const SizedBox(height: 12),
                        _sectionStats(
                          issuedQty,
                          shippedQty,
                          returnQty,
                          packingQty,
                          weight,
                          price,
                          warranty,
                        ),
                      ],
                    )
                        : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _sectionBasic(productName, groupName, productCode)),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _sectionStats(
                            issuedQty,
                            shippedQty,
                            returnQty,
                            packingQty,
                            weight,
                            price,
                            warranty,
                          ),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 14),

                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF64748B)),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "This is view-only. Use Edit action to update product fields.",
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),

        const Divider(height: 1, color: Color(0xFFE5E7EB)),

        // ✅ Bottom buttons fixed
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  "Showing: ProductGroupName, ProductName, ProductCode, Qty & Price details",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: Colors.black.withOpacity(0.45),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Cancel", style: TextStyle(fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 40,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0EA5E9),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: const Text("Done", style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------- UI blocks (same as yours) ----------------

  Widget _sectionBasic(String productName, String group, String code) {
    return _card(
      title: "Product",
      icon: LucideIcons.box,
      child: Column(
        children: [
          _kvRow("Product Name", productName.isEmpty ? "—" : productName),
          const SizedBox(height: 10),
          _kvRow("Product Group", group.isEmpty ? "—" : group),
          const SizedBox(height: 10),
          _kvRow("Product Code", code.isEmpty ? "—" : code),
        ],
      ),
    );
  }

  Widget _sectionStats(
      num issuedQty,
      num shippedQty,
      num returnQty,
      num packingQty,
      num weight,
      num price,
      String warranty,
      ) {
    return _card(
      title: "Stock & Pricing",
      icon: LucideIcons.badgeDollarSign,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _metricTile("Issued Qty", issuedQty.toString(), LucideIcons.arrowUpRight)),
              const SizedBox(width: 10),
              Expanded(child: _metricTile("Shipped Qty", shippedQty.toString(), LucideIcons.truck)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _metricTile("Return Qty", returnQty.toString(), LucideIcons.rotateCcw)),
              const SizedBox(width: 10),
              Expanded(child: _metricTile("Packing Qty", packingQty.toString(), LucideIcons.package)),
            ],
          ),
          const SizedBox(height: 12),
          _kvRow("Weight", weight == 0 ? "—" : "$weight kg"),
          const SizedBox(height: 10),
          _kvRow("Price", price == 0 ? "—" : price.toStringAsFixed(2)),
          const SizedBox(height: 10),
          _kvRow("Warranty", warranty.isEmpty ? "—" : warranty),
        ],
      ),
    );
  }

  static Widget _card({required String title, required IconData icon, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            blurRadius: 14,
            offset: const Offset(0, 8),
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFFE6F6FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: const Color(0xFF0EA5E9)),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  static Widget _kvRow(String k, String v) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            k,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Text(
              v,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
        ),
      ],
    );
  }

  static Widget _metricTile(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF0EA5E9)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _chip({required IconData icon, required String label}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF0EA5E9)),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
          ),
        ],
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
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
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 15.5,
                  ),
                ),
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
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            splashRadius: 20,
            tooltip: "Close",
          ),
        ],
      ),
    );
  }
}






