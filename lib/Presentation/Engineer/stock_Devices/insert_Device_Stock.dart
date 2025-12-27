import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../Helper/helper.dart';
import '../../../Helper/image_Helper.dart';
import '../../../Models/Engineer/all_Product_Models/device_Stock_Model.dart';
import '../../../Models/Engineer/edge_Device_Model.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Family.dart';


class StockInsertDialog extends ConsumerStatefulWidget {
  const StockInsertDialog({
    super.key,
    required this.onSubmit,
    this.initial,
  });

  final void Function(StockInsertModel model) onSubmit;
  final StockInsertModel? initial;

  @override
  ConsumerState<StockInsertDialog> createState() => _StockInsertDialogState();
}

class _StockInsertDialogState extends ConsumerState<StockInsertDialog> {
  final _formKey = GlobalKey<FormState>();

  EdgeDeviceModel? _selectedEdge;

  // ✅ Dropdown selections
  String? _selectedGroup;
  StockInsertModel? _selectedProduct;

  // ✅ Controllers (ONLY required fields)
  final _productCodeCtrl = TextEditingController();
  final _openStockCtrl = TextEditingController(text: '0');
  final _weightCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();

  // ✅ Keywords
  final _keywordCtrl = TextEditingController();
  final List<String> _keywords = [];

  bool _submitting = false;
  bool get isEdit => widget.initial != null;

  // ---- styles ----
  static const double kFontSize = 12.5;
  static const kCellStyle = TextStyle(
    fontSize: kFontSize,
    color: Color(0xFF0F172A),
    fontWeight: FontWeight.w800,
  );

  static const kHint = Color(0xFF64748B);
  static const kBorder = Color(0xFFE2E8F0);

  static const kHeader = Color(0xFF0B1220);
  static const kPrimary = Color(0xFF0EA5E9);

  @override
  void initState() {
    super.initState();

    final initial = widget.initial;
    if (initial != null) {
      _selectedGroup = initial.productGroupName;
      _productCodeCtrl.text = initial.productCode ?? '';
      _openStockCtrl.text = (initial.quantity ?? 0).toString();
      _weightCtrl.text = (initial.weight ?? 0).toString();
      _modelCtrl.text = initial.model ?? '';
      _keywords
        ..clear()
        ..addAll(initial.keywords ?? <String>[]);
    }
  }

  @override
  void dispose() {
    _productCodeCtrl.dispose();
    _openStockCtrl.dispose();
    _weightCtrl.dispose();
    _modelCtrl.dispose();
    _keywordCtrl.dispose();
    super.dispose();
  }

  Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
    if (imgValue == null) return null;
    final imgStr = imgValue.toString().trim();
    if (!imgStr.startsWith('http://') && !imgStr.startsWith('https://')) {
      return await Base64ImageHelper.fetchImageBytesById(imgStr);
    }
    return null;
  }

  InputDecoration _input(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: kCellStyle.copyWith(color: kHint, fontWeight: FontWeight.w700),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderSide: const BorderSide(color: kBorder),
      borderRadius: BorderRadius.circular(12),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: kBorder),
      borderRadius: BorderRadius.circular(12),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: kPrimary, width: 1.4),
      borderRadius: BorderRadius.circular(12),
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );

  bool _validateForm() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return false;

    if (_selectedEdge == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an Edge Device')),
      );
      return false;
    }
    if (_selectedGroup == null || _selectedGroup!.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Product Group')),
      );
      return false;
    }
    if (_selectedProduct == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Product Name')),
      );
      return false;
    }
    return true;
  }

  void _onSave() {
    if (!_validateForm()) return;

    final p = _selectedProduct!;

    final model = StockInsertModel(
      productId: widget.initial?.productId ?? p.productId,
      edgeId: _selectedEdge!.edgeId,

      // ✅ from dropdown
      productGroupName: _selectedGroup!,
      productName: p.productName ?? '',

      // ✅ from fields
      productCode: _productCodeCtrl.text.trim(),
      quantity: int.tryParse(_openStockCtrl.text) ?? 0,
      weight: double.tryParse(_weightCtrl.text) ?? 0,
      model: _modelCtrl.text.trim(),

      // ✅ list keywords
      keywords: List<String>.from(_keywords),

      // keep your existing audit fields
      createdBy: widget.initial?.createdBy ?? Helper.userId,
      createdDate: widget.initial?.createdDate ?? DateTime.now().toIso8601String(),
      updatedBy: Helper.userId,
      updatedDate: DateTime.now().toIso8601String(),
      isActive: widget.initial?.isActive ?? true,

      // keep optional fields (safe)
      partNo: widget.initial?.partNo ?? p.partNo,
      minStockQuantity: widget.initial?.minStockQuantity ?? p.minStockQuantity,
      packingQty: widget.initial?.packingQty ?? p.packingQty,
      manufacturer: widget.initial?.manufacturer ?? p.manufacturer ?? "",
      issuedQty: widget.initial?.issuedQty ?? p.issuedQty ?? 0,
      shippedQty: widget.initial?.shippedQty ?? p.shippedQty ?? 0,
      returnQty: widget.initial?.returnQty ?? p.returnQty ?? 0,
      price: widget.initial?.price ?? p.price ?? 0,
      platformFee: widget.initial?.platformFee ?? p.platformFee ?? 0,
      warranty: widget.initial?.warranty ?? p.warranty,
    );

    widget.onSubmit(model);
    Navigator.of(context).pop(true);
  }

  void _addKeyword() {
    final k = _keywordCtrl.text.trim();
    if (k.isEmpty) return;
    if (_keywords.any((e) => e.toLowerCase() == k.toLowerCase())) {
      _keywordCtrl.clear();
      return;
    }
    setState(() {
      _keywords.add(k);
      _keywordCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final asyncEdges = ref.watch(getEdgeDevice);

    final w = MediaQuery.of(context).size.width;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      child: Container(
        width: (w * 0.92).clamp(720.0, 980.0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              blurRadius: 30,
              offset: const Offset(0, 18),
              color: Colors.black.withOpacity(0.20),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // ✅ HEADER
              Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: const BoxDecoration(
                  color: kHeader,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: kPrimary.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.inventory_2_rounded, color: kPrimary, size: 18),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isEdit ? "Update Stock Device" : "Add Stock Device",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      splashRadius: 20,
                    ),
                  ],
                ),
              ),

              // ✅ BODY
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // -----------------------------
                      // Edge dropdown (full width)
                      // -----------------------------
                      _title("Edge Device"),
                      const SizedBox(height: 8),
                      asyncEdges.when(
                        data: (edges) {
                          final list = edges.data1;
                          final safeSelected = list.any((e) => e.edgeId == _selectedEdge?.edgeId)
                              ? _selectedEdge
                              : null;

                          return DropdownButtonFormField<EdgeDeviceModel>(
                            value: safeSelected,
                            isExpanded: true,
                            isDense: true,
                            items: list.map((e) {
                              return DropdownMenuItem<EdgeDeviceModel>(
                                value: e,
                                child: Row(
                                  children: [
                                    FutureBuilder<Uint8List?>(
                                      future: _getImageBytes(e.img),
                                      builder: (context, snap) {
                                        if (snap.hasData && snap.data != null) {
                                          return ClipRRect(
                                            borderRadius: BorderRadius.circular(8),
                                            child: Image.memory(
                                              snap.data!,
                                              width: 28,
                                              height: 28,
                                              fit: BoxFit.cover,
                                            ),
                                          );
                                        }
                                        return Icon(Icons.devices_other,
                                            size: 20, color: Colors.grey.shade600);
                                      },
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        e.productName,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontWeight: FontWeight.w800),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                            decoration: _input("Select Edge Device"),
                            validator: (v) => v == null ? "Please select an Edge Device" : null,
                            onChanged: (val) => setState(() => _selectedEdge = val),
                          );
                        },
                        loading: () => const Padding(
                          padding: EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                              SizedBox(width: 10),
                              Text("Loading devices...",
                                  style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF64748B))),
                            ],
                          ),
                        ),
                        error: (_, __) => const Text(
                          "Failed to load devices",
                          style: TextStyle(color: Color(0xFFDC2626), fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(height: 14),

                      LayoutBuilder(
                        builder: (context, c) {
                          final colW = (c.maxWidth - 14) / 2;
                          return Wrap(
                            spacing: 14,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: colW,
                                child: _field(
                                  label: "Product Code",
                                  child: TextFormField(
                                    controller: _productCodeCtrl,
                                    decoration: _input("Auto from product").copyWith(
                                      //suffixIcon: const Icon(Icons.lock_outline_rounded, size: 18),
                                    ),
                                    style: kCellStyle,
                                    validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: colW,
                                child: _field(
                                  label: "Open Stock Quantity",
                                  child: TextFormField(
                                    controller: _openStockCtrl,
                                    decoration: _input("e.g. 50"),
                                    keyboardType: TextInputType.number,
                                    style: kCellStyle,
                                    validator: (v) => (v == null || v.trim().isEmpty) ? "Required" : null,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: colW,
                                child: _field(
                                  label: "Weight (kg)",
                                  child: TextFormField(
                                    controller: _weightCtrl,
                                    decoration: _input("Auto / editable"),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    style: kCellStyle,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: colW,
                                child: _field(
                                  label: "Model",
                                  child: TextFormField(
                                    controller: _modelCtrl,
                                    decoration: _input("Auto / editable"),
                                    style: kCellStyle,
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),

                      const SizedBox(height: 14),

                      _field(
                        label: "Keywords",
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _keywordCtrl,
                                    decoration: _input("Type keyword and press +"),
                                    style: kCellStyle,
                                    onFieldSubmitted: (_) => _addKeyword(),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                SizedBox(
                                  height: 44,
                                  child: ElevatedButton(
                                    onPressed: _addKeyword,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: kPrimary,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                      elevation: 0,
                                    ),
                                    child: const Icon(Icons.add, color: Colors.white),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            if (_keywords.isEmpty)
                              Text(
                                "No keywords added",
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: Colors.black.withOpacity(0.45),
                                  fontSize: 12,
                                ),
                              )
                            else
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: _keywords.map((k) {
                                  return Chip(
                                    label: Text(k, style: const TextStyle(fontWeight: FontWeight.w900)),
                                    backgroundColor: const Color(0xFFEFF6FF),
                                    deleteIcon: const Icon(Icons.close_rounded, size: 18),
                                    onDeleted: () => setState(() => _keywords.remove(k)),
                                  );
                                }).toList(),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const Divider(height: 1, color: kBorder),

              // ✅ FOOTER
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Select product from dropdown, then enter opening stock quantity.",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.black.withOpacity(0.45),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                      child: const Text("Cancel",
                          style: TextStyle(fontWeight: FontWeight.w900, color: Colors.black)),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      height: 40,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                        ),
                        onPressed: _submitting
                            ? null
                            : () {
                          setState(() => _submitting = true);
                          try {
                            _onSave();
                          } finally {
                            if (mounted) setState(() => _submitting = false);
                          }
                        },
                        icon: _submitting
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                            : const Icon(Icons.save_outlined, size: 18),
                        label: Text(isEdit ? "Update" : "Save",
                            style: const TextStyle(fontWeight: FontWeight.w900)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _title(String text) => Text(
    text,
    style: const TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w900,
      color: Color(0xFF0F172A),
    ),
  );

  Widget _field({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
