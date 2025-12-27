import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../Models/Product_buy_Model/product_Buy.dart';
import '../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';

class ProductCatalogView extends ConsumerWidget {
  ProductCatalogView({super.key});

  final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(getAllProductDevices);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        centerTitle: true,
      ),
      body: productsAsync.when(
        loading: () => const _CatalogLoading(),
        error: (err, _) => _CatalogError(
          message: err.toString(),
          onRetry: () => ref.refresh(getAllProductDevices),
        ),
        data: (catalog) {
          final items = catalog.data;
          if (items.isEmpty) {
            return const _EmptyView();
          }

          print("ITEMS===${items}");

          return LayoutBuilder(
            builder: (context, c) {
              final isWide = c.maxWidth >= 900;
              final crossAxisCount = isWide ? 4 : 1;
              return GridView.builder(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: isWide ? 1.25 : 1.15,
                ),
                itemCount: items.length,
                itemBuilder: (_, i) {
                  final p = items[i];
                  final img = _firstImage(p);
                  final price = p.costDetails?.price ?? 0;
                  final tax = p.costDetails?.tax ?? 0;
                  final fee = p.costDetails?.platformFee ?? 0;
                  final total = price + tax + fee;
                  return _ProductTile(
                    imageUrl: img,
                    title: p.productName ?? 'Unnamed Product',
                    subtitle: p.productCode ?? '',
                    priceText: _inr.format(price),
                    totalText: _inr.format(total),
                    onTap: () {
                      /*Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProductBuyScreen(product: p),
                        ),
                      );*/
                    },
                  );
                },
              );
            },
          );
        },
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

class _ProductTile extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Ink(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE8EEF5)),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              blurRadius: 12,
              spreadRadius: -6,
              offset: Offset(0, 8),
              color: Color(0x1A000000),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: imageUrl == null || imageUrl!.isEmpty
                    ? Container(
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade50, Colors.blue.shade100],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(Icons.devices_other,
                      size: 72, color: Colors.blueGrey.shade300),
                ) : Image.network(
                  imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.shade100,
                    child: Icon(Icons.image_not_supported_outlined,
                        size: 60, color: Colors.grey.shade400),
                  ),
                ),
              ),
            ),
            // Name + Code
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ),
            if (subtitle.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                  theme.textTheme.labelLarge?.copyWith(color: Colors.black54),
                ),
              ),

            const Spacer(),

            // Cost Row: Price (big) + Total (pill)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Price',
                            style:
                            TextStyle(fontSize: 12, color: Colors.black54)),
                        Text(
                          priceText,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _pill(totalText),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF2FF),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFD6E0FF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.summarize_outlined, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _CatalogLoading extends StatelessWidget {
  const _CatalogLoading();

  @override
  Widget build(BuildContext context) {
    // Simple skeletons
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 1,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.15,
      ),
      itemCount: 4,
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }
}

class _CatalogError extends StatelessWidget {
  const _CatalogError({required this.message, required this.onRetry});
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
            const Icon(Icons.error_outline, size: 36, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              'Failed to load products',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style:
              const TextStyle(color: Colors.black54, fontSize: 13, height: 1.3),
            ),
            const SizedBox(height: 16),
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
