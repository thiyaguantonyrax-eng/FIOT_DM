import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Product_buy_Model/product_Buy.dart';
import '../../Riverpod/user_Notifier/cart_Controller.dart' show cartProvider;

Future<void> showSystemProductBuyDialog(
    BuildContext context, {
      required ProductItem product,
    }) {
  return showGeneralDialog(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: Colors.black54,
    transitionDuration: Duration.zero,
    pageBuilder: (_, __, ___) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980, maxHeight: 780),
          child: Material(
            color: Colors.transparent,
            child: _ProductBuyDialog(product: product),
          ),
        ),
      );
    },
  );
}

class _ProductBuyDialog extends ConsumerStatefulWidget {
  const _ProductBuyDialog({required this.product});
  final ProductItem product;

  @override
  ConsumerState<_ProductBuyDialog> createState() =>
      _ProductBuyDialogState();
}

class _ProductBuyDialogState extends ConsumerState<_ProductBuyDialog> {
  final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
  int _qty = 1;
  int _page = 0;

  List<String> get _images => _collectImages(widget.product);

  double get _price => widget.product.costDetails?.price ?? 0;
  double get _tax => widget.product.costDetails?.tax ?? 0;
  double get _fee => widget.product.costDetails?.platformFee ?? 0;

  double get _unitTotal => _price + _tax + _fee;
  double get _grandTotal => _unitTotal * _qty;

  @override
  Widget build(BuildContext context) {
    final ts = MediaQuery.textScaleFactorOf(context).clamp(0.9, 1.1);
    final inter = GoogleFonts.inter;

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: ts),
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 24,
        ),
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: LayoutBuilder(
          builder: (context, b) {
            final maxW = b.maxWidth.clamp(340.0, 900.0);
            final isWide = maxW >= 820;

            const imageAspect = 16 / 10;
            final imageHeight = isWide ? 260.0 : 220.0;
            const thumbHeight = 56.0;
            const thumbWidth = 78.0;

            final gallery = _Gallery(
              images: _images,
              page: _page,
              onPageChanged: (i) => setState(() => _page = i),
              imageAspect: imageAspect,
              imageHeight: imageHeight,
              thumbHeight: thumbHeight,
              thumbWidth: thumbWidth,
            );

            final buyPanel = _BuyPanel(
              product: widget.product,
              inter: inter,
              inr: _inr,
              qty: _qty,
              price: _price,
              tax: _tax,
              fee: _fee,
              unitTotal: _unitTotal,
              grandTotal: _grandTotal,
              onQtyMinus: _qty > 1 ? () => setState(() => _qty--) : null,
              onQtyPlus: () => setState(() => _qty++),
              onBuyNow: _buyNow,
              onClose: () => Navigator.of(context).pop(),
            );

            return ConstrainedBox(
              constraints:
              const BoxConstraints(maxWidth: 980, maxHeight: 780),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: isWide
                    ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 6, child: gallery),
                    const SizedBox(width: 16),
                    Expanded(flex: 5, child: buyPanel),
                  ],
                )
                    : SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      gallery,
                      const SizedBox(height: 12),
                      buyPanel,
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// ✅ SharedPreferences + Riverpod refresh
  Future<void> _addToCart() async {
    final prefs = await SharedPreferences.getInstance();
    const key = 'cart_items';

    final item = {
      'edgeid': widget.product.edgeId ?? 0,
      'productCode': widget.product.productCode ?? '',
      'productName': widget.product.productName ?? '',
      'image': _images.isNotEmpty ? _images.first : '',
      'qty': _qty,
      'price': _price,        // unit price
      'tax': _tax,            // unit tax
      'platformFee': _fee,    // unit fee
      'unitTotal': _unitTotal // price + tax + fee
    };

    // read current list
    List<dynamic> list = [];
    final raw = prefs.getString(key);
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) list = decoded;
      } catch (_) {
        list = [];
      }
    }

    // merge by productCode
    final idx = list.indexWhere((e) =>
    e is Map &&
        (e['productCode'] ?? '') == (item['productCode'] ?? ''));
    if (idx >= 0) {
      final old = Map<String, dynamic>.from(list[idx] as Map);
      final oldQty = (old['qty'] as int?) ?? 1;
      old['qty'] = oldQty + _qty;
      list[idx] = old;
    } else {
      list.add(item);
    }

    // save
    await prefs.setString(key, jsonEncode(list));

    // 🔁 Tell Riverpod cartProvider to reload from SharedPreferences
    ref.read(cartProvider.notifier).refresh();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          elevation: 6,
          backgroundColor: Colors.transparent,
          margin: const EdgeInsets.only(bottom: 20, left: 60, right: 60),
          padding: EdgeInsets.zero,
          content: Container(
            width: 80,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFF8B5CF6),
              borderRadius: BorderRadius.circular(12),
            ),
            alignment: Alignment.center,
            child: const Text(
              "Added to cart",
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      );
    }
  }

  Future<void> _buyNow() async {
    await _addToCart();
    if (mounted) Navigator.of(context).pop();
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({
    required this.images,
    required this.page,
    required this.onPageChanged,
    required this.imageAspect,
    required this.imageHeight,
    required this.thumbHeight,
    required this.thumbWidth,
  });

  final List<String> images;
  final int page;
  final ValueChanged<int> onPageChanged;
  final double imageAspect;
  final double imageHeight;
  final double thumbHeight;
  final double thumbWidth;

  @override
  Widget build(BuildContext context) {
    final hasImages = images.isNotEmpty;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  height: imageHeight,
                  color: const Color(0xFFF6F7FB),
                  child: AspectRatio(
                    aspectRatio: imageAspect,
                    child: hasImages
                        ? PageView.builder(
                      itemCount: images.length,
                      onPageChanged: onPageChanged,
                      physics: const ClampingScrollPhysics(),
                      itemBuilder: (_, i) =>
                          _NetworkImageContain(images[i]),
                    )
                        : _PlaceholderStage(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const _TrustBadge(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  const _TrustBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
          decoration: BoxDecoration(
            color: const Color(0xFFF6F7FB),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: const [
              Icon(
                Icons.verified_user,
                color: Color(0xFF6B7280),
                size: 20,
              ),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  "Safe and Secure Payments. 100% Authentic products.",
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
        Image.asset(
          'assets/images/4493104.png',
          height: 250,
          width: 300,
        ),
      ],
    );
  }
}

class _NetworkImageContain extends StatelessWidget {
  const _NetworkImageContain(this.url);
  final String url;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Uint8List?>(
      future: _getImageBytes(url),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }

        if (snapshot.hasData && snapshot.data != null) {
          return Image(
            image: MemoryImage(snapshot.data!),
            fit: BoxFit.contain,
          );
        }

        return const Icon(Icons.devices_other, size: 30);
      },
    );
  }

  Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
    if (imgValue == null) return null;

    final imgStr = imgValue.toString().trim();
    debugPrint("imgStr ===> $imgStr");

    if (!imgStr.startsWith('http://') && !imgStr.startsWith('https://')) {
      return Base64ImageHelper.fetchImageBytesById(imgStr);
    }
    return null;
  }
}

class _PlaceholderStage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFDDEAFE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.devices_other,
        size: 64,
        color: Colors.blueGrey.shade300,
      ),
    );
  }
}

class _BuyPanel extends StatelessWidget {
  const _BuyPanel({
    required this.product,
    required this.inter,
    required this.inr,
    required this.qty,
    required this.price,
    required this.tax,
    required this.fee,
    required this.unitTotal,
    required this.grandTotal,
    required this.onQtyMinus,
    required this.onQtyPlus,
    required this.onBuyNow,
    required this.onClose,
  });

  final ProductItem product;
  final TextStyle Function({
  double? fontSize,
  FontWeight? fontWeight,
  double? letterSpacing,
  double? height,
  Color? color,
  }) inter;
  final NumberFormat inr;

  final int qty;
  final double price;
  final double tax;
  final double fee;
  final double unitTotal;
  final double grandTotal;

  final VoidCallback? onQtyMinus;
  final VoidCallback onQtyPlus;
  final Future<void> Function() onBuyNow;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final code = product.productCode ?? '';
    final title = product.productName ?? 'Product';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: inter(
                      fontSize: 18,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            if (code.isNotEmpty)
              Text(
                code,
                style: inter(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),

            _row('Price', inr.format(price)),
            _row('Tax', inr.format(tax)),
            _row('Platform Fee', inr.format(fee)),
            const SizedBox(height: 6),
            _row('Unit Total (incl. tax)', inr.format(unitTotal),
                bold: true, big: true),

            const SizedBox(height: 12),
            _qtySelector(qty: qty, onMinus: onQtyMinus, onPlus: onQtyPlus),

            const SizedBox(height: 12),
            _totalBox(inr.format(grandTotal)),

            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6366F1),
                      foregroundColor: Colors.white,
                      padding:
                      const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.flash_on_outlined),
                    label: const Text(
                      'Place Order',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: onBuyNow,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value,
      {bool bold = false, bool big = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: inter(
                fontSize: 13,
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: inter(
              fontSize: big ? 18 : 14,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtySelector({
    required int qty,
    required VoidCallback? onMinus,
    required VoidCallback onPlus,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            'Quantity',
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.1,
            ),
          ),
          const Spacer(),
          _circleIconButton(
            icon: Icons.remove,
            onPressed: onMinus,
            filled: false,
            tooltip: 'Decrease',
          ),
          _countPill(qty),
          _circleIconButton(
            icon: Icons.add,
            onPressed: onPlus,
            filled: true,
            tooltip: 'Increase',
          ),
        ],
      ),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback? onPressed,
    required bool filled,
    required String tooltip,
  }) {
    final shape = const CircleBorder();
    final size = const Size(40, 40);

    if (filled) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Tooltip(
          message: tooltip,
          child: ElevatedButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              shape: shape,
              minimumSize: size,
              padding: EdgeInsets.zero,
            ),
            child: Icon(icon, size: 20),
          ),
        ),
      );
    } else {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Tooltip(
          message: tooltip,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              shape: shape,
              minimumSize: size,
              padding: EdgeInsets.zero,
            ),
            child: Icon(icon, size: 20),
          ),
        ),
      );
    }
  }

  Widget _countPill(int qty) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Text(
        '$qty',
        style: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w900,
          letterSpacing: -0.2,
        ),
      ),
    );
  }

  Widget _totalBox(String totalText) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD6E0FF)),
      ),
      child: Row(
        children: [
          const Icon(Icons.summarize_outlined, size: 18),
          const SizedBox(width: 8),
          const Text(
            'Grand Total',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          const Spacer(),
          Text(
            totalText,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.2,
            ),
          ),
        ],
      ),
    );
  }
}

List<String> _collectImages(ProductItem p) {
  final set = <String>{};
  if ((p.img ?? '').trim().isNotEmpty) set.add(p.img!.trim());
  for (final comp in p.components) {
    for (final iu in comp.imageUrl) {
      final u = (iu.imgUrl ?? '').trim();
      if (u.isNotEmpty) set.add(u);
    }
  }
  return set.toList(growable: false);
}
