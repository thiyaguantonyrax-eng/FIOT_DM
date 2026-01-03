import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Product_buy_Model/product_Buy.dart';
import '../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import 'buy_product.dart';

class CustomerProductCatalogView extends ConsumerWidget {
  CustomerProductCatalogView({super.key});

  final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(getAllProductDevices);

    // Cap text scale so web zoom doesn’t break card sizing
    final ts = MediaQuery.textScaleFactorOf(context);
    final cappedTS = ts.clamp(0.9, 1.1);

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: cappedTS),
      child: Scaffold(
        body: SafeArea(
          child: productsAsync.when(
            loading: () => const _CatalogLoading(),
            error: (err, _) => _CatalogError(
              message: err.toString(),
              onRetry: () => ref.refresh(getAllProductDevices),
            ),
            data: (catalog) {
              final items = catalog.data;
              if (items.isEmpty) return const _EmptyView();

              return LayoutBuilder(
                builder: (context, c) {
                  // Target ~320–360 px tile width → choose sensible column count.
                  final targetTileWidth = c.maxWidth < 700 ? 320.0 : 340.0;
                  final columns =
                  (c.maxWidth / targetTileWidth).floor().clamp(1, 6);
                  final width = c.maxWidth;
                  // ─────── Responsive breakpoints ───────
                  final bool isMobile = width < 600;
                  final bool isTablet = width >= 600 && width < 1000;
                  final bool isDesktop = width >= 800;

                  int crossAxisCount;
                  double tileHeight;
                  double childAspectRatio;

                  if (isDesktop) {
                    // Big screens
                    crossAxisCount = width >= 800 ? 4 : 3;
                    tileHeight = 300;
                    childAspectRatio = 1.25;
                  } else if (isTablet) {
                    // Tablets
                    crossAxisCount = 2;
                    tileHeight = 340;
                    childAspectRatio = 1.1;
                  } else {
                    // Mobiles
                    crossAxisCount = 1;
                    tileHeight = 420;
                    childAspectRatio = 1.0;
                  }

                  // Background color slightly different on mobile vs big screens
                  final Color bgColor = isMobile
                      ? const Color(0xFFF9FAFB)
                      : const Color(0xFFCEDDF8);

                  // Enough height so no overflow (image + texts + footer).
                  final isWide = c.maxWidth >= 900;
                  //final tileHeight = isWide ? 300.0 : 390.0;

                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      mainAxisExtent: tileHeight,
                    ),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final p = items[i];
                      final img = _firstImage(p);
                      final price = p.costDetails?.price ?? 0;
                      final tax = p.costDetails?.tax ?? 0;
                      final fee = p.costDetails?.platformFee ?? 0;
                      final total = price + tax + fee;

                      return _StaggeredFadeSlide(
                        // small stagger; safe values on mobile/web
                        delayMs: 40 * (i % 12),
                        child: _ProductTile(
                          imageUrl: img,
                          title: p.productName ?? 'Unnamed Product',
                          subtitle: p.productCode ?? '',
                          priceText: _inr.format(price),
                          totalText: _inr.format(total),
                          onTap: () {
                            showProductBuyDialog(
                              context,
                              product: p,
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  // Prefer top-level product image, fallback to first component image
  static String? _firstImage(ProductItem p) {
    if ((p.img ?? '').trim().isNotEmpty) return p.img;
    if (p.components.isNotEmpty && p.components.first.imageUrl.isNotEmpty) {
      return p.components.first.imageUrl.first.imgUrl;
    }
    return null;
  }
}

class _ProductTile extends StatefulWidget {
  const _ProductTile({
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.priceText,
    required this.totalText,
    required this.onTap,
  });

  final String? imageUrl;
  final String title;
  final String subtitle;
  final String priceText;
  final String totalText;
  final VoidCallback onTap;

  @override
  State<_ProductTile> createState() => _ProductTileState();
}

class _ProductTileState extends State<_ProductTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final inter = GoogleFonts.inter;

    // Hover/press animations for web/desktop
    final hoverable = kIsWeb || [
      TargetPlatform.macOS,
      TargetPlatform.linux,
      TargetPlatform.windows
    ].contains(Theme.of(context).platform);

    final card = InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: widget.onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE8EEF5)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              blurRadius: 12,
              spreadRadius: -6,
              offset: const Offset(0, 10),
              color: _hover ? const Color(0x26000000) : const Color(0x1A000000),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Image area — fixed ratio; use contain to avoid cropping
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: FutureBuilder<Uint8List?>(
                  future: _getImageBytes(widget.imageUrl),
                  builder: (context, snapshot) {
                    /*if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }*/

                    if (snapshot.hasData && snapshot.data != null) {
                      return Image(
                        image: MemoryImage(snapshot.data!),
                        height: 40,
                        fit: BoxFit.contain,
                      );
                    }

                    return Icon(Icons.devices_other,size: 30);
                  },
                ),
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: Text(
                widget.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: inter(
                  fontSize: 16,
                  height: 1.25,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            if (widget.subtitle.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
                child: Text(
                  widget.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                  ),
                ),
              ),
            const SizedBox(height: 15),
            // Footer
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: _priceBlock(
                      label: 'Price',
                      value: widget.priceText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return hoverable
        ? MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _hover ? 1.02 : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOut,
          transform: Matrix4.identity()..translate(0.0, _hover ? -2.0 : 0.0),
          child: card,
        ),
      ),
    )
        : card;
  }

  Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
    if (imgValue == null) return null;

    final imgStr = imgValue.toString().trim();

    print("imgStr ===> $imgStr");

    // Case 2: It’s an ID -> fetch from server
    if (!imgStr.startsWith('http://') && !imgStr.startsWith('https://')) {
      return await Base64ImageHelper.fetchImageBytesById(imgStr);
    }
  }

  Widget _priceBlock({required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, color: Colors.blueGrey,fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

/*class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.url});
  final String? url;

  @override
  Widget build(BuildContext context) {
    final bg = BoxDecoration(
      color: Colors.white,
    );

    if (url == null || url!.isEmpty) {
      return Container(
        decoration: bg,
        child: Center(
          child: Icon(Icons.devices_other,
              size: 72, color: Colors.blueGrey.shade300),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        Container(decoration: bg),
        Image.network(
          url!,
          fit: BoxFit.contain,           // <= prevents cropping
          filterQuality: FilterQuality.medium,
          alignment: Alignment.center,
          loadingBuilder: (context, child, loading) {
            if (loading == null) {
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                builder: (_, t, __) => Opacity(opacity: t, child: child),
              );
            }
            return const Center(
              child: SizedBox(
                height: 24, width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (_, __, ___) => Center(
            child: Icon(Icons.image_not_supported_outlined,
                size: 56, color: Colors.grey.shade400),
          ),
        ),
      ],
    );
  }
}*/

class _ProductImage extends StatelessWidget {
  const _ProductImage({required this.imageIdOrUrl});
  final String? imageIdOrUrl;

  bool get _isNetwork {
    if (imageIdOrUrl == null) return false;
    final v = imageIdOrUrl!.trim().toLowerCase();
    return v.startsWith('http://') || v.startsWith('https://');
  }

  @override
  Widget build(BuildContext context) {

    final bg = BoxDecoration(
      color: Colors.white,
    );

    if (imageIdOrUrl == null || imageIdOrUrl!.trim().isEmpty) {
      return _fallback(bg);
    }

    if (_isNetwork) {
      return _networkImage(imageIdOrUrl!.trim(), bg);
    }

    return FutureBuilder<Uint8List?>(
      future: Base64ImageHelper.fetchImageBytesById(imageIdOrUrl!.trim()),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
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
              fit: BoxFit.contain, // ✅ keeps full product visible
              filterQuality: FilterQuality.medium,
              alignment: Alignment.center,
            ),
          );
        }

        return _fallback(bg);
      },
    );
  }

  Widget _networkImage(String url, BoxDecoration bg) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(decoration: bg),
        Image.network(
          url,
          fit: BoxFit.contain, // ✅ prevents cropping
          filterQuality: FilterQuality.medium,
          alignment: Alignment.center,
          loadingBuilder: (context, child, loading) {
            if (loading == null) {
              return TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
                builder: (_, t, __) => Opacity(opacity: t, child: child),
              );
            }
            return const Center(
              child: SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
          errorBuilder: (_, __, ___) => _fallback(bg),
        ),
      ],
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

/// Image that **never crops**, keeps a stable layout, and fades in when loaded.
/// Use `AspectRatio(16/9, child: _SafeProductImage().withImage(url))`
class _SafeProductImage extends StatefulWidget {
  const _SafeProductImage({Key? key}) : super(key: key);

  @override
  State<_SafeProductImage> createState() => _SafeProductImageState();
}

class _SafeProductImageState extends State<_SafeProductImage> {
  String? _url;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    final gradientBg = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.blue.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );

    if (_url == null || _url!.isEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          gradientBg,
          Center(
            child: Icon(Icons.devices_other,
                size: 72, color: Colors.blueGrey.shade300),
          ),
        ],
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        gradientBg, // letterbox background
        Image.network(
          _url!,
          fit: BoxFit.contain, // <- prevents cropping
          filterQuality: FilterQuality.medium,
          alignment: Alignment.center,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return _fadeIn(child);
            // Keep layout; show subtle loader without shifting
            return Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.blueGrey.shade400,
                    ),
                  ),
                )
              ],
            );
          },
          errorBuilder: (_, __, ___) => Center(
            child: Icon(Icons.image_not_supported_outlined,
                size: 56, color: Colors.grey.shade400),
          ),
        ),
      ],
    );
  }

  Widget _fadeIn(Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (_, t, __) => Opacity(opacity: t, child: child),
      onEnd: () => _loaded = true,
    );
  }
}

extension _ImgSetter on Widget {
  /// Attach an image URL to `_SafeProductImage`.
  Widget withImage(String? url) {
    if (this is! _SafeProductImage) return this;
    return _SafeProductImageProxy(url: url);
  }
}

// Proxy to pass URL into stateful _SafeProductImage without changing tree shape.
class _SafeProductImageProxy extends _SafeProductImage {
  final String? url;
  const _SafeProductImageProxy({required this.url, Key? key}) : super(key: key);

  @override
  State<_SafeProductImage> createState() => _SafeProductImageProxyState();
}

class _SafeProductImageProxyState extends _SafeProductImageState {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    // Inject url into parent state
    // ignore: invalid_use_of_protected_member
    // access parent private via cast
    // safer approach: duplicate state logic with url available
    final proxy = widget as _SafeProductImageProxy;

    // Rebuild with url available
    return _SafeImageBody(url: proxy.url);
  }
}

class _SafeImageBody extends StatefulWidget {
  const _SafeImageBody({required this.url});
  final String? url;

  @override
  State<_SafeImageBody> createState() => _SafeImageBodyState();
}

class _SafeImageBodyState extends State<_SafeImageBody> {
  @override
  Widget build(BuildContext context) {
    final gradientBg = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue.shade50, Colors.blue.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );

    final url = widget.url;
    if (url == null || url.isEmpty) {
      return Stack(
        fit: StackFit.expand,
        children: [
          gradientBg,
          Center(
            child: Icon(Icons.devices_other,
                size: 72, color: Colors.blueGrey.shade300),
          ),
        ],
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        gradientBg,
        Image.network(
          url,
          fit: BoxFit.contain, // <- key: no cropping
          filterQuality: FilterQuality.medium,
          alignment: Alignment.center,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return _fadeIn(child);
            return Stack(
              fit: StackFit.expand,
              children: [
                Center(
                  child: SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.blueGrey.shade400,
                    ),
                  ),
                )
              ],
            );
          },
          errorBuilder: (_, __, ___) => Center(
            child: Icon(Icons.image_not_supported_outlined,
                size: 56, color: Colors.grey.shade400),
          ),
        ),
      ],
    );
  }

  Widget _fadeIn(Widget child) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      builder: (_, t, __) => Opacity(opacity: t, child: child),
    );
  }
}

/// Tiny staggered fade + slide for each grid tile
class _StaggeredFadeSlide extends StatelessWidget {
  const _StaggeredFadeSlide({
    required this.child,
    this.delayMs = 0,
  });

  final Widget child;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOut,
      child: child,
      builder: (context, t, child) {
        final dt = (t * t); // ease a bit more
        return Opacity(
          opacity: dt,
          child: Transform.translate(
            offset: Offset(0, (1 - dt) * 16), // slide up 16px
            child: child,
          ),
        );
      },
      onEnd: () {},
      // Add a post-frame delayed start
      // ignore: deprecated_member_use
      // (works fine for a tiny entrance; no controller needed)
    ).delay(Duration(milliseconds: delayMs));
  }
}

extension _Delayed on Widget {
  Widget delay(Duration d) => _DelayedWidget(delay: d, child: this);
}

class _DelayedWidget extends StatefulWidget {
  const _DelayedWidget({required this.delay, required this.child});
  final Duration delay;
  final Widget child;

  @override
  State<_DelayedWidget> createState() => _DelayedWidgetState();
}

class _DelayedWidgetState extends State<_DelayedWidget>
    with SingleTickerProviderStateMixin {
  bool _show = false;

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) setState(() => _show = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    return _show ? widget.child : const SizedBox.shrink();
  }
}

class _CatalogLoading extends StatelessWidget {
  const _CatalogLoading();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final targetWidth = c.maxWidth < 700 ? 320.0 : 340.0;
        final cols = (c.maxWidth / targetWidth).floor().clamp(1, 6);
        final tileHeight = c.maxWidth >= 900 ? 410.0 : 380.0;

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisExtent: tileHeight,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
          ),
          itemCount: 8,
          itemBuilder: (_, __) => _ShimmerCard(),
        );
      },
    );
  }
}

class _ShimmerCard extends StatefulWidget {
  @override
  State<_ShimmerCard> createState() => _ShimmerCardState();
}

class _ShimmerCardState extends State<_ShimmerCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac =
  AnimationController(vsync: this, duration: const Duration(seconds: 2))
    ..repeat();

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ac,
      builder: (_, __) {
        final t = _ac.value;
        final base = Colors.grey.shade300;
        final hi = Colors.grey.shade100;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment(-1 + t * 2, -1),
              end: Alignment(1 + t * 2, 1),
              colors: [base, hi, base],
              stops: const [0.25, 0.5, 0.75],
            ),
          ),
        );
      },
    );
  }
}

class _CatalogError extends StatelessWidget {
  const _CatalogError({
    required this.message,
    required this.onRetry,
    this.assetPath = "assets/images/Image_2.png",
  });

  final String message;
  final VoidCallback onRetry;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final isMobile = w < 600;
        final contentMaxWidth = isMobile ? math.min(w * 0.92, 520.0) : 520.0;

        // Image scales between 160 and 340 based on screen width.
        final imageSize = (w * 0.28).clamp(160.0, 340.0);

        // Vertical rhythm scales slightly with width.
        final gapSmall = isMobile ? 8.0 : 10.0;
        final gap = isMobile ? 12.0 : 16.0;

        return Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16 : 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: contentMaxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline,
                      size: isMobile ? 32 : 40,
                      color: Colors.redAccent,
                      semanticLabel: 'Error'),
                  SizedBox(height: gapSmall),
                  Text(
                    'Failed to load products',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: gap),
                  SizedBox(
                    height: imageSize,
                    width: imageSize,
                    child: Image.asset(assetPath, fit: BoxFit.contain),
                  ),
                  SizedBox(height: gap),
                  SizedBox(
                    width: isMobile ? double.infinity : null,
                    child: ElevatedButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(
                          horizontal: isMobile ? 16 : 22,
                          vertical: isMobile ? 12 : 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No products available.',
        style: TextStyle(color: Colors.black54),
      ),
    );
  }
}
