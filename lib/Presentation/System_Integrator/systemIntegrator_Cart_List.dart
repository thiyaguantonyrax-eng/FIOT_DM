import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:fiotplatform_web/Models/Product_buy_Model/payment_Model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:razorpay_web/razorpay_web.dart';
import '../../Helper/helper.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Product_buy_Model/cart_Model.dart';
import '../../Riverpod/user_Notifier/cart_Controller.dart';
import '../../Riverpod/user_Notifier/user_product_Order.dart';
import 'package:flutter/foundation.dart';

class R {
  R.of(this._w, this._ts) {
    // clamp user text scale so UI stays neat on web zoom
    textScale = _ts.clamp(0.9, 1.15);

    if (_w < 640) {
      // compact / mobile
      pad = 12;
      cardPad = 12;
      radius = 14;
      title = 15;
      body = 13;
      small = 12;
      h1 = 18;
      icon = 20;
      pill = 12.5;
      qty = 15;
      listImageW = 96;
      listImageH = 68;
      summaryW = 360;
    } else if (_w < 1024) {
      // medium / tablet
      pad = 14;
      cardPad = 14;
      radius = 14;
      title = 16;
      body = 13.5;
      small = 12.5;
      h1 = 18.5;
      icon = 22;
      pill = 13.5;
      qty = 16;
      listImageW = 116;
      listImageH = 78;
      summaryW = 360;
    } else {
      // wide / desktop
      pad = 16;
      cardPad = 14;
      radius = 14;
      title = 16.5;
      body = 14;
      small = 13;
      h1 = 19;
      icon = 22;
      pill = 13.5;
      qty = 16;
      listImageW = 120;
      listImageH = 80;
      summaryW = 380;
    }
  }

  final double _w;
  final double _ts;
  late final double textScale;
  late final double pad, cardPad, radius, title, body, small, h1, icon, pill, qty;
  late final double listImageW, listImageH, summaryW;
}

final _inter = GoogleFonts.inter;

class SyatemIntegCartListScreen extends ConsumerWidget {
  const SyatemIntegCartListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartAsync = ref.watch(cartProvider);

    final size = MediaQuery.sizeOf(context);
    final w = size.width;
    final ts = MediaQuery.textScaleFactorOf(context);
    final R r = R.of(w, ts);
    final bottom = MediaQuery.of(context).padding.bottom;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: r.textScale),
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 12,
          title: Text(
            'My Cart',
            style: _inter(fontWeight: FontWeight.w800, letterSpacing: -0.2),
          ),
          actions: [
            IconButton(
              tooltip: 'Clear cart',
              onPressed: cartAsync.hasValue && (cartAsync.value?.isNotEmpty ?? false)
                  ? () => _confirmClear(context, ref)
                  : null,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        body: cartAsync.when(
          loading: () => const _CartLoading(),
          error: (err, _) => _CartError(
            message: err.toString(),
            onRetry: () => ref.read(cartProvider.notifier).refresh(),
          ),
          data: (items) {
            if (items.isEmpty) return const _CartEmpty();

            final totals = ref.watch(cartTotalsProvider);
            final isWideLayout = w >= 980; // desktop breakpoint

            // Common summary widget
            final summary = _SummaryCard(
              r: r,
              totals: totals,
              onCheckout: () => _onCheckout(context, ref),
            );

            if (isWideLayout) {
              // ───────────── DESKTOP / WEB ─────────────
              final listView = ScrollConfiguration(
                behavior: const MaterialScrollBehavior().copyWith(scrollbars: true),
                child: ListView.separated(
                  padding: EdgeInsets.fromLTRB(r.pad, r.pad, r.pad, r.pad + 8),
                  itemBuilder: (_, i) => _CartTile(item: items[i], r: r),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemCount: items.length,
                ),
              );

              return Padding(
                padding: EdgeInsets.fromLTRB(
                  r.pad,
                  r.pad - 4,
                  r.pad,
                  bottom + r.pad - 4,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: listView),
                    const SizedBox(width: 18),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: r.summaryW,
                        minWidth: 280,
                      ),
                      child: summary,
                    ),
                  ],
                ),
              );
            }

            // ───────────── MOBILE / TABLET ─────────────
            // One scrollable page: list first, summary after.
            final listForMobile = ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(r.pad, r.pad, r.pad, 8),
              itemBuilder: (_, i) => _CartTile(item: items[i], r: r),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: items.length,
            );

            return SingleChildScrollView(
              padding: EdgeInsets.only(bottom: bottom + r.pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  listForMobile,
                  Padding(
                    padding: EdgeInsets.fromLTRB(r.pad, 8, r.pad, 0),
                    child: summary,
                  ),
                ],
              ),
            );
          },

        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Clear cart?'),
        content: const Text('This will remove all items from your cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6366F1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(cartProvider.notifier).clear();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cart cleared')),
        );
      }
    }
  }

  Future<void> _onCheckout(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_CheckoutResult>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CheckoutDialog(ref: ref),
    );
    if (result == null) return; // user cancelled

    final cartOrder = ref.read(cartProvider.notifier).buildOrder(
      userId: int.parse(Helper.userId),
      address: result.address,
      shipping: result.shipping,
      discount: result.discount,
      paymentStatus: 'Pending',
      orderStatus: 'New',
      isActive: true,
    );

    final receipt = 'ORD-${DateTime.now().millisecondsSinceEpoch}';

    final paymentReq = PaymentRequest(
      amount: cartOrder.totalPrice, // Rupees; server should respond with paise
      currency: 'INR',
      receipt: receipt,
      notes: PaymentNotes(
        orderId: '',
        edgeId: (cartOrder.deviceList.isNotEmpty
            ? cartOrder.deviceList.first.edgeId.toString()
            : ''),
        plan: 'BASIC_MONTHLY',
      ),
    );

    Map<String, dynamic>? payInit;

    try {
      final svc = ref.read(ProductOrderNotifier.notifier);
      final payment = await svc.productPayment(paymentReq);
      payInit = jsonDecode(payment);
      debugPrint('payInit => $payInit');
    } catch (e) {
      if (context.mounted) {
        Helper.showOverlayErrorMessage(context, "Payment init failed: $e");
      }
      return;
    }

    if (payInit == null || payInit['orderId'] == null || payInit['key'] == null) {
      if (!context.mounted) return;
      Helper.showOverlayErrorMessage(context, "Payment init failed.");
      return;
    }

    await _openRazorpay(
      context: context,
      key: payInit['key'] as String,
      orderId: payInit['orderId'] as String,
      amountPaise: (payInit['amount'] as num).toInt(), // IN PAISE from server
      currency: (payInit['currency'] as String?) ?? 'INR',
      name: (payInit['prefill']?['name'] as String?) ?? 'FIOT',
      description: 'Order payment',
      email: (payInit['prefill']?['email'] as String?) ?? '',
      contact: (payInit['prefill']?['contact'] as String?) ?? '',
      notes: (payInit['notes'] as Map?)?.map((k, v) => MapEntry('$k', '$v')) ?? const {},
      onSuccess: (paymentId) async {
        if (context.mounted) {
          await ref.read(cartProvider.notifier).clear();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Payment successful!')),
          );
        }
        if (context.mounted) await showLoginSuccessDialog(context);
      },
      onError: (code, message) async {
        if (context.mounted) {
          await showLoginFailedDialog(context, message ?? 'Payment failed ($code)');
        }
      },
    );
  }
}

// ───────────────────── Checkout Dialog (responsive) ─────────────────────

class CheckoutDialog extends ConsumerStatefulWidget {
  const CheckoutDialog({super.key, required this.ref});
  final WidgetRef ref;

  @override
  ConsumerState<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends ConsumerState<CheckoutDialog> {
  final _formKey = GlobalKey<FormState>();
  final _addressCtrl = TextEditingController();
  final _shippingCtrl = TextEditingController(text: '0');
  final _discountCtrl = TextEditingController(text: '0');

  bool _submitting = false;

  @override
  void dispose() {
    _addressCtrl.dispose();
    _shippingCtrl.dispose();
    _discountCtrl.dispose();
    super.dispose();
  }

  double _parseMoney(TextEditingController c) =>
      double.tryParse(c.text.trim()) ?? 0.0;

  @override
  Widget build(BuildContext context) {
    final cart = widget.ref.watch(cartProvider).value ?? const <CartItem>[];

    final subtotal = cart.fold<double>(
      0.0,
          (sum, it) => sum + (it.price ?? 0.0) * (it.qty ?? 1),
    );

    final shipping = _parseMoney(_shippingCtrl);
    final discount = _parseMoney(_discountCtrl);
    final total = (subtotal + shipping - discount).clamp(0.0, double.infinity);

    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 480;

    return AlertDialog(
      backgroundColor: Colors.white,
      insetPadding: EdgeInsets.symmetric(
        horizontal: isSmall ? 8 : 24,
        vertical: isSmall ? 8 : 24,
      ),
      title: const Text('Checkout'),
      content: Builder(
        builder: (context) {
          final innerSize = MediaQuery.of(context).size;
          final maxWidth = math.min(innerSize.width - 32, 700.0);
          final listHeight = math.min(innerSize.height * 0.4, 320.0);

          return SizedBox(
            width: maxWidth,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // CART LIST
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: SizedBox(
                      height: listHeight,
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        primary: false,
                        physics: const ClampingScrollPhysics(),
                        itemCount: cart.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (_, i) {
                          final it = cart[i];
                          final name = (it.productName ?? '').toString();
                          final code = (it.productCode ?? '').toString();
                          final price = (it.price ?? 0.0);
                          final qty = (it.qty ?? 1);
                          final line = price * qty;

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      if (code.isNotEmpty)
                                        Text(
                                          'Code: $code',
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall
                                              ?.copyWith(
                                            color: const Color(0xFF6B7280),
                                          ),
                                        ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Qty: $qty',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      currencyINR.format(price),
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                    Text(
                                      'Total: ${currencyINR.format(line)}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // TOTALS
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FAFB),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _totalRow('Subtotal', currencyINR.format(subtotal)),
                        const SizedBox(height: 6),
                        _totalRow('Shipping', currencyINR.format(shipping)),
                        const SizedBox(height: 6),
                        _totalRow(
                          'Discount',
                          '- ${currencyINR.format(discount)}',
                        ),
                        const Divider(height: 18),
                        _totalRow(
                          'Grand Total',
                          currencyINR.format(total),
                          isStrong: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ADDRESS FORM
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        TextFormField(
                          controller: _addressCtrl,
                          minLines: 2,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Delivery Address',
                            hintText: 'House/Flat, Street, City, State, PIN',
                            border: OutlineInputBorder(),
                          ),
                          validator: (v) =>
                          (v == null || v.trim().isEmpty)
                              ? 'Address is required'
                              : null,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      actionsAlignment: isSmall ? MainAxisAlignment.center : MainAxisAlignment.end,
      actions: [
        TextButton(
          onPressed: _submitting ? null : () => Navigator.pop(context, null),
          child: const Text('Cancel'),
        ),
        SizedBox(
          width: isSmall ? double.infinity : null,
          child: FilledButton.icon(
            onPressed: _submitting
                ? null
                : () {
              if (!_formKey.currentState!.validate()) return;
              setState(() => _submitting = true);
              final res = _CheckoutResult(
                address: _addressCtrl.text.trim(),
                shipping: _parseMoney(_shippingCtrl),
                discount: _parseMoney(_discountCtrl),
              );
              Navigator.pop(context, res);
            },
            icon: _submitting
                ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : const Icon(Icons.payment),
            label: const Text('Proceed to Payment'),
          ),
        ),
      ],
    );
  }

  Widget _totalRow(String label, String value, {bool isStrong = false}) {
    final style = TextStyle(
      fontWeight: isStrong ? FontWeight.w700 : FontWeight.w500,
    );
    return Row(
      children: [
        Expanded(child: Text(label, style: style)),
        Text(value, style: style),
      ],
    );
  }
}

class _CheckoutResult {
  final String address;
  final double shipping;
  final double discount;
  _CheckoutResult({
    required this.address,
    required this.shipping,
    required this.discount,
  });
}

// ───────────────────── Razorpay Helper ─────────────────────

Future<void> _openRazorpay({
  required BuildContext context,
  required String key,
  required String orderId,
  required int amountPaise,
  required String currency,
  required String name,
  required String description,
  String email = '',
  String contact = '',
  Map<String, String> notes = const {},
  required Future<void> Function(String paymentId) onSuccess,
  required Future<void> Function(int code, String? message) onError,
}) async {
  final razorpay = Razorpay();

  void _success(PaymentSuccessResponse r) async {
    await onSuccess(r.paymentId ?? '');
  }

  void _error(PaymentFailureResponse r) {
    final code = (r.code is int) ? (r.code as int) : -1;
    onError(code, r.message);
  }

  void _wallet(ExternalWalletResponse r) {
    // optional: handle wallet event if needed
  }

  razorpay.on('payment.success', _success);
  razorpay.on('payment.error', _error);
  razorpay.on('external_wallet', _wallet);

  final options = {
    'key': key,
    'order_id': orderId,
    'amount': amountPaise,
    'currency': currency,
    'name': name,
    'description': description,
    'prefill': {
      'contact': contact,
      'email': email,
      'name': name,
    },
    'notes': notes,
    'theme': {'color': '#4F46E5'},
  };

  try {
    razorpay.open(options);
  } catch (e) {
    await onError(-1, e.toString());
  } finally {
    Future.delayed(const Duration(milliseconds: 500), () {
      try {
        razorpay.clear();
      } catch (_) {}
    });
  }
}

// ───────────────────── Cart Tile (responsive) ─────────────────────

class _CartTile extends ConsumerWidget {
  const _CartTile({required this.item, required this.r});
  final CartItem item;
  final R r;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final w = MediaQuery.sizeOf(context).width;
    final isStack = w < 640; // mobile breakpoint

    final bg = BoxDecoration(
      color: Colors.white,
    );

    final image = ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: r.listImageW,
        height: r.listImageH,
        child: item.image.isEmpty
            ? Container(
          color: Colors.grey.shade100,
          alignment: Alignment.center,
          child:
          Icon(Icons.image_outlined, color: Colors.grey.shade400),
        )
            : FutureBuilder<Uint8List?>(
          future: Base64ImageHelper.fetchImageBytesById(item.image),
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return Container(
                decoration: bg,
                child: const Center(
                  child: SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              return Container(
                decoration: bg,
                child: Image.memory(
                  snapshot.data!,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.medium,
                  alignment: Alignment.center,
                ),
              );
            }

            return _fallback(bg);
          },
        ),
      ),
    );

    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.productName,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: _inter(
            fontSize: r.title,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          item.productCode,
          style: _inter(
            fontSize: r.small,
            fontWeight: FontWeight.w600,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 6,
          children: [
            RichText(
              text: TextSpan(
                style: _inter(fontSize: r.small),
                children: [
                  const TextSpan(
                    text: 'Price: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: currencyINR.format(item.price),
                    style: const TextStyle(color: Color(0xFF3B82F6)),
                  ),
                  const TextSpan(text: '   '),
                  const TextSpan(
                    text: 'Tax: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: currencyINR.format(item.tax),
                    style: const TextStyle(color: Color(0xFF06C167)),
                  ),
                  const TextSpan(text: '   '),
                  const TextSpan(
                    text: 'Fee: ',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  TextSpan(
                    text: currencyINR.format(item.platformFee),
                    style: const TextStyle(color: Color(0xFFFB923C)),
                  ),
                ],
              ),
            )
          ],
        ),
      ],
    );

    final qtyBlock = ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 200),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton.filledTonal(
                tooltip: 'Decrease',
                onPressed: item.qty > 1
                    ? () => ref
                    .read(cartProvider.notifier)
                    .decrement(item.productCode)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '${item.qty}',
                  style: _inter(
                    fontSize: r.qty,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton.filled(
                tooltip: 'Increase',
                onPressed: () => ref
                    .read(cartProvider.notifier)
                    .increment(item.productCode),
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Line Total: ${currencyINR.format(item.unitTotal * item.qty)}',
            style: _inter(
              fontSize: r.body,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                barrierDismissible: false,
                builder: (context) {
                  return AlertDialog(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    title: const Text(
                      "Remove Item",
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                    content: const Text(
                      "Are you sure you want to remove this item?",
                      style: TextStyle(fontSize: 14),
                    ),
                    actionsPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    actions: [
                      TextButton(
                        child: const Text(
                          "Cancel",
                          style: TextStyle(color: Colors.grey),
                        ),
                        onPressed: () => Navigator.pop(context, false),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6366F1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          "Remove",
                          style: TextStyle(color: Colors.white),
                        ),
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ],
                  );
                },
              );

              if (confirm == true) {
                await ref
                    .read(cartProvider.notifier)
                    .remove(item.productCode);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Removed')),
                  );
                }
              }
            },
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            label: const Text(
              'Remove',
              style: TextStyle(color: Colors.red),
            ),
          )
        ],
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(r.radius),
        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            spreadRadius: -8,
            offset: Offset(0, 10),
            color: Color(0x1A000000),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(r.cardPad + 2),
        child: isStack
            ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                image,
                const SizedBox(width: 12),
                Expanded(child: titleBlock),
              ],
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: qtyBlock,
            ),
          ],
        )
            : Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            image,
            const SizedBox(width: 12),
            Expanded(child: titleBlock),
            const SizedBox(width: 12),
            qtyBlock,
          ],
        ),
      ),
    );
  }

  Widget _fallback(BoxDecoration bg) {
    return Container(
      decoration: bg,
      child: Center(
        child: Icon(
          Icons.devices_other,
          size: 64,
          color: Colors.blueGrey.shade300,
        ),
      ),
    );
  }
}

// ───────────────────── Summary Card ─────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.r,
    required this.totals,
    required this.onCheckout,
  });

  final R r;
  final CartTotals totals;
  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    Widget row(
        String label,
        String value, {
          bool bold = false,
          bool big = false,
        }) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: _inter(
                  fontSize: r.small,
                  color: const Color(0xFF6B7280),
                ),
              ),
            ),
            Text(
              value,
              style: _inter(
                fontSize: big ? r.h1 : r.body,
                fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      );
    }

    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(r.radius),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          r.cardPad + 2,
          r.cardPad + 2,
          r.cardPad + 2,
          r.cardPad,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 35,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFF6366F1),
              ),
              child: Center(
                child: Text(
                  'Order Summary',
                  style: _inter(
                    fontSize: r.h1,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            row('Price', currencyINR.format(totals.price)),
            row('Tax', currencyINR.format(totals.tax)),
            row('Platform Fee', currencyINR.format(totals.fee)),
            const SizedBox(height: 6),
            row(
              'Grand Total',
              currencyINR.format(totals.grand),
              bold: true,
              big: true,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6366F1),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                icon: const Icon(Icons.flash_on_outlined),
                label: const Text(
                  'BUY NOW',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onPressed: onCheckout,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding:
              const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF6F7FB),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user,
                    color: Color(0xFF6B7280),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      "Safe & Secure Payments. 100% Authentic IoT Products.",
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFF4B5563),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Image.asset(
              'assets/images/BuyNowpreview.png',
              height: 160,
              width: 350,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }
}

// ───────────────────── Loading / Error / Empty ─────────────────────

class _CartLoading extends StatelessWidget {
  const _CartLoading();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemBuilder: (_, __) => Container(
        height: 104,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemCount: 6,
    );
  }
}

class _CartError extends StatelessWidget {
  const _CartError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 36,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 10),
            const Text('Failed to load cart'),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CartEmpty extends StatelessWidget {
  const _CartEmpty();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.shopping_cart, size: 120, color: Color(0xFF393CEF)),
          SizedBox(height: 8),
          Text(
            'Your cart is empty.',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }
}

// ───────────────────── Dialog helpers ─────────────────────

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
      fg = const Color(0xFFF59E0B);
      icon = Icons.warning_rounded;
      break;
  }

  return showDialog<void>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (_) => AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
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
              style:
              const TextStyle(color: Colors.black38, fontSize: 12),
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
                      side: const BorderSide(color: Color(0xFFE5E7EB)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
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
                    backgroundColor: type == LoginDialogType.success
                        ? Colors.black
                        : (type == LoginDialogType.failed
                        ? const Color(0xFFDC2626)
                        : const Color(0xFF3B82F6)),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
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

Future<void> showLoginSuccessDialog(BuildContext context) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.success,
    title: 'Login successful',
    message: 'We’ve verified your mobile number.',
    primaryText: 'Continue',
    onPrimary: () {},
  );
}

Future<void> showSomethingWentWrongDialog(
    BuildContext context, {
      required VoidCallback onRetry,
      String? detail,
    }) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.error,
    title: 'Something went wrong',
    message: 'We couldn’t complete your request.',
    smallDetail: detail,
    primaryText: 'Retry',
    onPrimary: onRetry,
    secondaryText: 'Cancel',
    onSecondary: () {},
  );
}

Future<void> showLoginFailedDialog(BuildContext context, String s) {
  return _showLoginDialog(
    context: context,
    type: LoginDialogType.failed,
    title: 'Login failed',
    message: s.isNotEmpty
        ? s
        : 'Invalid mobile number or password. Please try again.',
    primaryText: 'Try again',
    onPrimary: () {},
    barrierDismissible: true,
  );
}

enum LoginDialogType { success, failed, error }
