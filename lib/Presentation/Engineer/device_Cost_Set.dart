import 'dart:convert';

import 'package:fiotplatform_web/Models/all_Edge_Device_Cost.dart'
    hide ShippingInterval, Sharing;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../Helper/helper.dart';
import '../../Models/edge_Device_Cost.dart';
import '../../Riverpod/engineer_Notifier/engineer_Add.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';

final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

class DeviceCostDialog extends ConsumerStatefulWidget {
  final CostDetails? initialData;
  final VoidCallback onSaved;

  const DeviceCostDialog({
    super.key,
    this.initialData,
    required this.onSaved,
  });

  @override
  ConsumerState<DeviceCostDialog> createState() => _DeviceCostDialogState();
}

class _DeviceCostDialogState extends ConsumerState<DeviceCostDialog> {
  // =========================
  // THEME (SKY BLUE)
  // =========================
  static const Color _sky = Color(0xFF38BDF8); // sky-400
  static const Color _skyDark = Color(0xFF0284C7); // sky-600
  static const Color _skySoft = Color(0xFFE0F2FE); // sky-100
  static const Color _border = Color(0xFF7DD3FC); // sky-300
  static const Color _borderSoft = Color(0xFFBAE6FD); // sky-200
  static const Color _textDark = Color(0xFF0F172A); // slate-900
  static const Color _muted = Color(0xFF64748B); // slate-500
  static const Color _bg = Color(0xFFF8FBFF); // very light

  final _form = GlobalKey<FormState>();

  final _price = TextEditingController();
  final _tax = TextEditingController();
  final _group = TextEditingController(); // Discount
  final _platformFee = TextEditingController();
  final _shippingDays = TextEditingController();
  final _warrantyMonths = TextEditingController();

  bool _active = true;
  bool _submitting = false;

  bool get isEdit => widget.initialData != null;

  final List<_ShareRow> _shareRows = [];

  @override
  void initState() {
    super.initState();
    final d = widget.initialData;
    if (d != null) {
      _price.text = _numStr(d.price);
      _tax.text = _numStr(d.tax);
      _platformFee.text = _numStr(d.platformFee);
      _group.text = _numStr(d.discount);
      final ship = d.shippingInterval;
      _shippingDays.text = (ship?.day ?? '').toString();
      final warr = d.warrenty;
      _warrantyMonths.text = (warr?.month ?? '').toString();
      _active = (d.isActive) == true;

      final sharing = d.sharing;
      if (sharing.isNotEmpty) {
        for (final item in sharing) {
          final name = (item.name).toString();
          final pct = (item.percentage).toString();
          _shareRows.add(_ShareRow(name: name, pct: pct));
        }
      } else {
        _addDefaultShares();
      }
    } else {
      _active = true;
      _addDefaultShares();
    }
  }

  void _addDefaultShares() {
    if (_shareRows.isNotEmpty) return;
    _shareRows.addAll([
      _ShareRow(name: 'Admin', pct: '0'),
      _ShareRow(name: 'Field Engineer', pct: '0'),
      _ShareRow(name: 'System Integrator', pct: '0'),
      _ShareRow(name: 'Vendor', pct: '0'),
    ]);
  }

  String _numStr(dynamic v) {
    if (v == null) return '';
    if (v is num) return v.toString();
    return v.toString();
  }

  @override
  void dispose() {
    _price.dispose();
    _tax.dispose();
    _group.dispose();
    _platformFee.dispose();
    _shippingDays.dispose();
    _warrantyMonths.dispose();
    for (final r in _shareRows) {
      r.dispose();
    }
    super.dispose();
  }

  double get _total {
    final p = double.tryParse(_price.text) ?? 0;
    final t = double.tryParse(_tax.text) ?? 0;
    final f = double.tryParse(_platformFee.text) ?? 0;
    return p + t + f;
  }

  InputDecoration _dec(
      String label, {
        String? hint,
      }) =>
      InputDecoration(
        labelText: label.isEmpty ? null : label,
        hintText: hint,
        labelStyle: const TextStyle(fontSize: 12.5, color: _muted),
        hintStyle: const TextStyle(fontSize: 12, color: _muted),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _borderSoft, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: _sky, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.6),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      );

  String? _reqInt(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = int.tryParse(v);
    if (n == null) return 'Invalid number';
    if (n < 0) return 'Must be ≥ 0';
    return null;
  }

  String? _reqDouble(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = double.tryParse(v);
    if (n == null) return 'Invalid number';
    if (n < 0) return 'Must be ≥ 0';
    return null;
  }

  final List<TextInputFormatter> _numInput = <TextInputFormatter>[
    FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
  ];

  final TextInputFormatter _intInput =
  FilteringTextInputFormatter.allow(RegExp(r'^\d{0,6}'));

  String? _validateShareRowPct(String? v) {
    if (v == null || v.trim().isEmpty) return 'Required';
    final n = double.tryParse(v);
    if (n == null) return 'Invalid';
    if (n < 0 || n > 100) return '0–100 only';
    return null;
  }

  bool _validateShareSum() {
    double sum = 0;
    for (final r in _shareRows) {
      final n = double.tryParse(r.pctCtrl.text.trim()) ?? 0;
      sum += n;
    }
    if (sum.toStringAsFixed(2) != '100.00' && sum.round() != 100) {
      Helper.showOverlayErrorMessage(context, "Sharing must total 100%");
      return false;
    }
    return true;
  }

  String _shareAmountLabel(_ShareRow row) {
    final pct = double.tryParse(row.pctCtrl.text.trim()) ?? 0;
    if (_total <= 0 || pct <= 0) return '';
    final amount = _total * pct / 100;
    return 'Amount: ${_inr.format(amount)}';
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!_validateShareSum()) return;

    setState(() => _submitting = true);

    final int integratorId = isEdit
        ? int.tryParse(widget.initialData!.deviceCostId.toString()) ?? 0
        : 0;

    final cost = DeviceCost(
      deviceCostId: integratorId,
      edgeId: Helper.currentEdgeDevId,
      price: double.tryParse(_price.text) ?? 0.0,
      tax: double.tryParse(_tax.text) ?? 0.0,
      platformFee: double.tryParse(_platformFee.text) ?? 0.0,
      discount: double.tryParse(_group.text) ?? 0.0,
      sharing: _shareRows
          .map(
            (e) => Sharing(
          name: e.nameCtrl.text,
          percentage: e.pctCtrl.text,
        ),
      )
          .toList(),
      shippingInterval: ShippingInterval(day: _shippingDays.text.trim()),
      warranty: Warranty(month: _warrantyMonths.text.trim()),
      isActive: _active,
    );

    try {
      final notifier = ref.read(EngineerNotifier.notifier);

      final raw =
      isEdit ? await notifier.UpdateDeviceCost(cost) : await notifier.AddDeviceCost(cost);

      final Map<String, dynamic>? response = switch (raw) {
        Map<String, dynamic> m => m,
        String s => () {
          try {
            return (jsonDecode(s) as Map<String, dynamic>);
          } catch (_) {
            return null;
          }
        }(),
        _ => null,
      };

      if (response == null) {
        if (!mounted) return;
        Helper.showOverlayErrorMessage(
          context,
          "Request failed (no/invalid JSON).",
        );
        return;
      }

      String _asString(dynamic v) => v?.toString() ?? "";
      final data = response['Data'];
      final msg = switch (data) {
        Map m => _asString(m['Msg']),
        _ => _asString(data),
      };

      if (!mounted) return;
      final m = msg.toLowerCase();

      if (m.contains('wrong')) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains('success')) {
        await showLoginSuccessDialog(context);
        if (!mounted) return;
        widget.onSaved();
        ref.invalidate(getAllEdgeDeviceCost);
        Navigator.of(context).pop(true);
      } else if (m.contains('already exists')) {
        Helper.showOverlayErrorMessage(context, "Device cost already exists");
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 820),
      child: Material(
        color: _bg,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Revenue Sharing + Shipping & Warranty
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Column(
                              children: [
                                Row(
                                  children: [
                                    Text("Pricing",style: TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5,
                                      color: Color(0xFF0F172A),
                                    )),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: 240,
                                  child: TextFormField(
                                    controller: _price,
                                    style: const TextStyle(fontSize: 12),
                                    decoration: _dec(
                                      'Price (₹)',
                                      hint: 'Base device price',
                                    ),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: _numInput,
                                    validator: _reqDouble,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: 240,
                                  child: TextFormField(
                                    controller: _tax,
                                    style: const TextStyle(fontSize: 12),
                                    decoration: _dec(
                                      'Tax (₹)',
                                      hint: 'GST or other taxes',
                                    ),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: _numInput,
                                    validator: _reqDouble,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: 240,
                                  child: TextFormField(
                                    controller: _platformFee,
                                    style: const TextStyle(fontSize: 12),
                                    decoration: _dec(
                                      'Platform Fee (₹)',
                                      hint: 'FIOT platform charges',
                                    ),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: _numInput,
                                    validator: _reqDouble,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SizedBox(
                                  width: 240,
                                  child: TextFormField(
                                    controller: _group,
                                    style: const TextStyle(fontSize: 12),
                                    decoration: _dec(
                                      'Discount (₹)',
                                      hint: 'Discount',
                                    ),
                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    inputFormatters: _numInput,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: _Section(
                                title: 'Revenue Sharing',
                                icon: Icons.pie_chart_outline,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: _borderSoft),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(left: 4, right: 4, bottom: 8),
                                          child: Row(
                                            children: [
                                              Expanded(
                                                flex: 4,
                                                child: Text(
                                                  'Role',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                    color: _textDark,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 10),
                                              Expanded(
                                                flex: 3,
                                                child: Text(
                                                  'Share (%)',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                    color: _textDark,
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 10),
                                              Expanded(
                                                flex: 4,
                                                child: Text(
                                                  'Amount (₹)',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w800,
                                                    color: _textDark,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Divider(height: 1, color: _borderSoft),

                                        ...List.generate(_shareRows.length, (i) {
                                          final r = _shareRows[i];
                                          final name = r.nameCtrl;

                                          return Padding(
                                            padding: EdgeInsets.only(
                                              top: 8,
                                              bottom: i == _shareRows.length - 1 ? 2 : 6,
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  flex: 4,
                                                  child: Text(
                                                    name.text,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w700,
                                                      fontSize: 13,
                                                      color: _textDark,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),

                                                Expanded(
                                                  flex: 3,
                                                  child: TextFormField(
                                                    controller: r.pctCtrl,
                                                    style: const TextStyle(fontSize: 12),
                                                    decoration: _dec(
                                                      '',
                                                      hint: '0-100',
                                                    ),
                                                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                    inputFormatters: _numInput,
                                                    validator: _validateShareRowPct,
                                                    onChanged: (_) => setState(() {}),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),

                                                Expanded(
                                                  flex: 4,
                                                  child: Builder(
                                                    builder: (context) {
                                                      final label = _shareAmountLabel(r);
                                                      if (label.isEmpty) {
                                                        return const Text(
                                                          '—',
                                                          style: TextStyle(
                                                            fontSize: 11.5,
                                                            color: _muted,
                                                          ),
                                                        );
                                                      }
                                                      return Text(
                                                        label,
                                                        style: const TextStyle(
                                                          fontSize: 11.5,
                                                          color: _skyDark,
                                                          fontWeight: FontWeight.w700,
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }),

                                        const SizedBox(height: 10),

                                        Builder(
                                          builder: (context) {
                                            final total = _shareTotalPct();
                                            final c = _totalColor(context, total);
                                            return Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  _remainLabel(total),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w700,
                                                    color: c,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                ClipRRect(
                                                  borderRadius: BorderRadius.circular(10),
                                                  child: LinearProgressIndicator(
                                                    minHeight: 7,
                                                    value: total <= 0 ? 0 : (total >= 100 ? 1 : total / 100),
                                                    backgroundColor: _skySoft,
                                                    color: c,
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 20),

                            Expanded(
                              child: _Section(
                                title: 'Shipping & Warranty',
                                icon: Icons.local_shipping_outlined,
                                child: Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: _borderSoft),
                                  ),
                                  child: Wrap(
                                    spacing: 12,
                                    runSpacing: 12,
                                    children: [
                                      SizedBox(
                                        width: 280,
                                        child: TextFormField(
                                          controller: _shippingDays,
                                          style: const TextStyle(fontSize: 12),
                                          decoration: _dec(
                                            'Shipping (days)',
                                          ),
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [_intInput],
                                          validator: _reqInt,
                                        ),
                                      ),
                                      SizedBox(
                                        width: 280,
                                        child: TextFormField(
                                          controller: _warrantyMonths,
                                          style: const TextStyle(fontSize: 12),
                                          decoration: _dec(
                                            'Warranty (months)',
                                          ),
                                          keyboardType: TextInputType.number,
                                          inputFormatters: [_intInput],
                                          validator: _reqInt,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),


                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Footer
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  child: Row(
                    children: [
                      OutlinedButton(
                        onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _skyDark,
                          side: const BorderSide(color: _border, width: 1.2),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        child: const Text('Cancel', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: _skyDark,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        ),
                        icon: _submitting
                            ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                            : const Icon(Icons.check_rounded, size: 18),
                        label: Text(
                          isEdit ? 'Update' : 'Save',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                        ),
                        onPressed: _submitting ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  double _shareTotalPct() {
    double sum = 0;
    for (final r in _shareRows) {
      sum += double.tryParse(r.pctCtrl.text.trim()) ?? 0;
    }
    return sum;
  }

  Color _totalColor(BuildContext context, double total) {
    // keep your green/amber/red rule, but still neat with sky UI overall
    if (total == 100) return const Color(0xFF16A34A);
    if (total < 100) return const Color(0xFFF59E0B);
    return const Color(0xFFDC2626);
  }

  String _remainLabel(double total) {
    final remain = 100 - total;
    final v = remain.abs().toStringAsFixed(2).replaceAll(RegExp(r'\.00$'), '');
    if (remain > 0) return 'Remaining: $v%';
    if (remain < 0) return 'Excess: $v%';
    return 'Perfect: 100%';
  }

  Future<void> showLoginSuccessDialog(BuildContext context) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.success,
      title: 'Saved Successfully',
      message: '',
      primaryText: 'Continue',
      onPrimary: () {},
    );
  }

  Future<void> _showLoginDialog({
    required BuildContext context,
    required LoginDialogType type,
    required String title,
    required String message,
    required String primaryText,
    required VoidCallback onPrimary,
    String? secondaryText,
    VoidCallback? onSecondary,
    bool barrierDismissible = false,
    String? smallDetail,
  }) {
    // Sky themed dialog too
    Color bg, fg;
    IconData icon;

    switch (type) {
      case LoginDialogType.success:
        bg = _skySoft;
        fg = _skyDark;
        icon = Icons.check_rounded;
        break;
      case LoginDialogType.failed:
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFFDC2626);
        icon = Icons.close_rounded;
        break;
      case LoginDialogType.error:
        bg = const Color(0xFFFFF7ED);
        fg = const Color(0xFFF59E0B);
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
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            if (smallDetail != null) ...[
              const SizedBox(height: 8),
              Text(
                smallDetail,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black38, fontSize: 12),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                if (secondaryText != null && onSecondary != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onSecondary();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _skyDark,
                        side: const BorderSide(color: _border, width: 1.2),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(secondaryText),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onPrimary();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: _skyDark,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: Text(primaryText),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShareRow {
  final TextEditingController nameCtrl;
  final TextEditingController pctCtrl;

  _ShareRow({String name = '', String pct = ''})
      : nameCtrl = TextEditingController(text: name),
        pctCtrl = TextEditingController(text: pct);

  Map<String, dynamic> toJson() => {
    'Name': nameCtrl.text.trim(),
    'Percentage': pctCtrl.text.trim(),
  };

  void dispose() {
    nameCtrl.dispose();
    pctCtrl.dispose();
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.trailing,
    this.icon,
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final IconData? icon;

  static const Color _skyDark = Color(0xFF0284C7);
  static const Color _borderSoft = Color(0xFFBAE6FD);
  static const Color _skySoft = Color(0xFFE0F2FE);

  @override
  Widget build(BuildContext context) {
    final titleStyle = Theme.of(context).textTheme.titleMedium?.copyWith(
      fontWeight: FontWeight.w800,
      fontSize: 14.5,
      color: const Color(0xFF0F172A),
    ) ??
        const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 14.5,
          color: Color(0xFF0F172A),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: titleStyle),
            const Spacer(),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

enum LoginDialogType { success, failed, error }
