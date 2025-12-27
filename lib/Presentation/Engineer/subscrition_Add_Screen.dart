import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Helper/helper.dart';
import '../../Helper/helper_ShowDialog.dart';
import '../../Models/Device/Device_Suscription_Model.dart';
import '../../Models/subscription/subscription_Model.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';
import '../../Riverpod/engineer_Notifier/subscription_Add.dart';

class SubscritionAddScreen extends ConsumerStatefulWidget {
  final SubscriptionRoot? initialData;

  /// Use inside TabBarView / RightSheet => true
  final bool embedded;

  const SubscritionAddScreen({
    super.key,
    this.initialData,
    this.embedded = true,
  });

  @override
  ConsumerState<SubscritionAddScreen> createState() =>
      _SubscritionAddScreenState();
}

class _SubscritionAddScreenState extends ConsumerState<SubscritionAddScreen> {
  static const Color _sky = Color(0xFF38BDF8);
  static const Color _skyDark = Color(0xFF0284C7);
  static const Color _border = Color(0xFFBAE6FD);
  static const Color _line = Color(0xFFE5E7EB);
  static const Color _text = Color(0xFF0F172A);
  static const Color _muted = Color(0xFF64748B);

  final _formKey = GlobalKey<FormState>();

  final _subscriptionIdCtrl = TextEditingController();
  final _taxCtrl = TextEditingController();
  final _platformFeeCtrl = TextEditingController();

  bool _isActive = true;
  bool _submitting = false;

  List<_SubscriptionPlanRow> _plans = [];

  SubscriptionRoot? _remoteModel;
  bool _editingFromRemote = false;

  bool get isEdit => widget.initialData != null || _editingFromRemote;

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      _fillFromModel(widget.initialData!);
    } else {
      _plans = [_SubscriptionPlanRow()];
    }
  }

  void _fillFromModel(SubscriptionRoot? m) {
    if (m == null) return;

    setState(() {
      _remoteModel = m;
      _editingFromRemote = true;

      _subscriptionIdCtrl.text = m.data.subscriptionId.toString();
      _taxCtrl.text = m.data.tax.toString();
      _platformFeeCtrl.text = m.data.platformFee.toString();
      _isActive = m.data.isActive;

      final subs = m.data.subscription;

      _plans = subs
          .map(
            (p) => _SubscriptionPlanRow(
          Id: p.id,
          initialCost: p.subscriptionCost,
          initialInterval: p.deviceInterval,
        ),
      )
          .toList();

      if (_plans.isEmpty) _plans = [_SubscriptionPlanRow()];
    });
  }

  @override
  void dispose() {
    _subscriptionIdCtrl.dispose();
    _taxCtrl.dispose();
    _platformFeeCtrl.dispose();
    for (final p in _plans) {
      p.dispose();
    }
    super.dispose();
  }

  void _addPlanRow() {
    setState(() => _plans.add(_SubscriptionPlanRow()));
  }

  void _removePlanRow(int index) {
    setState(() {
      _plans[index].dispose();
      _plans.removeAt(index);
      if (_plans.isEmpty) _plans.add(_SubscriptionPlanRow());
    });
  }

  Future<void> _onSave() async {
    if (_submitting) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    try {
      final int subscriptionId =
          widget.initialData?.data.subscriptionId ??
              _remoteModel?.data.subscriptionId ??
              0;

      final model = EdgeSubscriptionModel(
        edgeId: Helper.currentEdgeDevId,
        subscriptionId: subscriptionId,
        price: 0,
        tax: double.tryParse(_taxCtrl.text.trim()) ?? 0.0,
        platformFee: double.tryParse(_platformFeeCtrl.text.trim()) ?? 0.0,
        isActive: _isActive,
        subscription: _plans
            .map(
              (row) => SubscriptionPlan(
            id: row.id,
            subscriptionCost:
            double.tryParse(row.costCtrl.text.trim()) ?? 0.0,
            deviceInterval: int.tryParse(row.intervalCtrl.text.trim()) ?? 0,
          ),
        )
            .toList(),
      );

      final notifier = ref.read(SubscriptionAddNotifier.notifier);

      final raw = isEdit
          ? await notifier.updateSubscription(model)
          : await notifier.AddSubscrition(model);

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
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: isEdit
              ? 'Subscription Updated Successfully'
              : 'Subscription Added Successfully',
          message: '',
          primaryText: 'Continue',
          onPrimary: () {},
        );

        ref.invalidate(getSubcriptionById(Helper.currentEdgeDevId));

        Future.delayed(const Duration(milliseconds: 900), () {
          if (mounted) Navigator.of(context).pop(true);
        });
      } else if (m.contains('already exists')) {
        Helper.showOverlayErrorMessage(context, "Subscription already exists");
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e, st) {
      debugPrint("Error in _onSave: $e\n$st");
      if (mounted) {
        Helper.showOverlayErrorMessage(context, "Unexpected error occurred");
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  InputDecoration _dec(String label, {String? hint}) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      isDense: true,
      filled: true,
      fillColor: Colors.white,
      labelStyle: const TextStyle(fontSize: 12, color: _muted),
      hintStyle: const TextStyle(fontSize: 12, color: _muted),

      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _border, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: _sky, width: 1.6),
      ),
    );
  }

  Widget _sectionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _line),
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final subscriptionAsync =
    ref.watch(getSubcriptionById(Helper.currentEdgeDevId));

    // ✅ Only fill once, post-frame
    subscriptionAsync.whenData((m) {
      if (!_editingFromRemote && widget.initialData == null && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _editingFromRemote) return;
          _fillFromModel(m);
        });
      }
    });

    return Material(
      color: Colors.transparent,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===== HEADER =====
            Row(
              children: [
                const Icon(Icons.subscriptions_outlined, size: 22, color: _text),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isEdit
                        ? 'Edit Device Subscription'
                        : 'Add Device Subscription',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      fontSize: 16,
                      color: _text,
                    ),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text("Active",
                        style: TextStyle(fontSize: 11.5, color: _muted)),
                    Switch(
                      value: _isActive,
                      activeColor: _skyDark,
                      onChanged: (v) => setState(() => _isActive = v),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ===== TAX + PLATFORM FEE (NO Expanded in Column) =====
            _sectionCard(
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _taxCtrl,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      decoration: _dec(
                        'Tax (₹)',
                        hint: 'GST / taxes',
                      ),
                      style: const TextStyle(fontSize: 12),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Enter tax';
                        if (double.tryParse(v) == null) return 'Invalid number';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _platformFeeCtrl,
                      keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                      decoration: _dec(
                        'Platform Fee (₹)',
                        hint: 'Platform charges',
                      ),
                      style: const TextStyle(fontSize: 12),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Enter platform fee';
                        }
                        if (double.tryParse(v) == null) return 'Invalid number';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // ===== PLANS HEADER =====
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Subscription Plans',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: _text,
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: _sky,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _addPlanRow,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text(
                    'Add Plan',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // ===== PLANS LIST =====
            ...List.generate(_plans.length, (index) {
              final row = _plans[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _line),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: row.costCtrl,
                          keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                          decoration: _dec(
                            'Subscription Cost (₹)',
                            hint: 'ex: 199',
                          ),
                          style: const TextStyle(fontSize: 12),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Enter cost';
                            if (double.tryParse(v) == null) return 'Invalid number';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: row.intervalCtrl,
                          keyboardType: TextInputType.number,
                          decoration: _dec(
                            'Device Interval (Min)',
                            hint: 'ex: 5',
                          ),
                          style: const TextStyle(fontSize: 12),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) return 'Enter interval';
                            if (int.tryParse(v) == null) return 'Invalid number';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: _plans.length == 1
                            ? null
                            : () => _removePlanRow(index),
                        icon: Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: _plans.length == 1
                              ? const Color(0xFFCBD5E1)
                              : _skyDark,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 6),

            // ===== ACTIONS =====
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: _submitting
                      ? null
                      : () => Navigator.of(context).pop(false),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _skyDark,
                    side: const BorderSide(color: _border, width: 1.2),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: _submitting ? null : _onSave,
                  style: FilledButton.styleFrom(
                    backgroundColor: _sky,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  icon: _submitting
                      ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor:
                      AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                      : const Icon(Icons.check, size: 18),
                  label: Text(
                    isEdit ? 'Update Subscription' : 'Save Subscription',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
    Color bg, fg;
    IconData icon;
    switch (type) {
      case LoginDialogType.success:
        bg = const Color(0xFFE0F2FE);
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
            Text(title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 18),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: _skyDark,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                minimumSize: const Size.fromHeight(44),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                onPrimary();
              },
              child: Text(primaryText),
            ),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionPlanRow {
  int id = 0;
  final TextEditingController costCtrl = TextEditingController();
  final TextEditingController intervalCtrl = TextEditingController();

  _SubscriptionPlanRow({
    int? Id,
    double? initialCost,
    int? initialInterval,
  }) {
    if (Id != null) id = Id;
    if (initialCost != null) costCtrl.text = initialCost.toString();
    if (initialInterval != null) intervalCtrl.text = initialInterval.toString();
  }

  void dispose() {
    costCtrl.dispose();
    intervalCtrl.dispose();
  }
}
