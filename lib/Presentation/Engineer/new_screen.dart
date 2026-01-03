import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../Helper/helper.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/all_Edge_Device_Cost.dart';
import 'device_Cost_Set.dart';
import 'get_All_Edge_Devices.dart';
import 'subscrition_Add_Screen.dart';

class ClientConfigurationScreen extends StatelessWidget {
  const ClientConfigurationScreen({
    super.key,
    required this.components,
    this.imageIdOrUrl,
    this.costdetail,
  });

  final List<AdminCostComponent> components;
  final AdminDeviceCostData? imageIdOrUrl;
  final CostDetails? costdetail;

  static const _bg = Color(0xFFF8FAFC);
  static const _card = Colors.white;
  static const _muted = Color(0xFF64748B);
  static const _accent = Color(0xFF38BDF8);
  static const _line = Color(0xFFE5E7EB);

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isWebWide = w >= 900;

    return DefaultTabController(
      length: 3,
      child: Container(
        color: _bg,
        child: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            // ===== HEADER CARD (scrolls with page) =====
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: _card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _line),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 14,
                        offset: Offset(0, 6),
                        color: Color(0x0D000000),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(14),
                  child: isWebWide
                      ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // LEFT
                      SizedBox(
                        width: (w * 0.30).clamp(260.0, 420.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            _DeviceThumbSmall(
                              image: imageIdOrUrl?.img?.toString(),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              Helper.ProductDescription,
                              maxLines: 4,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.start,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: Colors.blueGrey,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: 60),

                      // MIDDLE
                      Expanded(
                        flex: 2,
                        child: _InfoCard(imageIdOrUrl: imageIdOrUrl),
                      ),

                      const SizedBox(width: 24),

                      // RIGHT
                      SizedBox(
                        width: (w * 0.32).clamp(320.0, 520.0),
                        child: _ComponentsCard(components: components),
                      ),
                    ],
                  )
                      : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 140,
                            child: Column(
                              children: [
                                _DeviceThumbSmall(
                                  image: imageIdOrUrl?.img?.toString(),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  Helper.ProductDescription,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.blueGrey,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _InfoCard(imageIdOrUrl: imageIdOrUrl),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _ComponentsCard(components: components),
                    ],
                  ),
                ),
              ),
            ),

            // ===== TAB BAR (pinned, scrolls as one with body) =====
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverTabBarDelegate(
                child: Container(
                  color: _bg,
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: _line),
                    ),
                    child: TabBar(
                      isScrollable: false,
                      labelColor: _accent,
                      unselectedLabelColor: _muted,
                      indicatorColor: _accent,
                      indicatorWeight: 3,
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelStyle: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800),
                      unselectedLabelStyle: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w700),
                      tabs: const [
                        Tab(
                          icon: Icon(Icons.currency_rupee_outlined, size: 18),
                          text: "Device Cost",
                        ),
                        Tab(
                          icon: Icon(Icons.tune_rounded, size: 18),
                          text: "Configuration",
                        ),
                        Tab(
                          icon: Icon(Icons.subscriptions_outlined, size: 18),
                          text: "Subscription",
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],

          // ===== BODY (same scroll controller as header) =====
          body: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: TabBarView(
                children: [
                  // Device Cost
                  Container(
                    color: const Color(0xFFF9FAFB),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: DeviceCostDialog(
                        initialData: costdetail,
                        onSaved: () {},
                      ),
                    ),
                  ),

                  // Configuration
                  Container(
                    color: const Color(0xFFF9FAFB),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: TrendConfigurationTab(components: components),
                    ),
                  ),

                  // Subscription
                  SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: SubscritionAddScreen(embedded: true),
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ✅ Needed for pinned TabBar in NestedScrollView
class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverTabBarDelegate({required this.child});

  final Widget child;

  @override
  double get minExtent => 74;
  @override
  double get maxExtent => 74;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return child;
  }

  @override
  bool shouldRebuild(covariant _SliverTabBarDelegate oldDelegate) => false;
}

// ------------------------------
// INFO CARD (same as your code)
// ------------------------------
class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.imageIdOrUrl});
  final AdminDeviceCostData? imageIdOrUrl;

  @override
  Widget build(BuildContext context) {
    final productCode = imageIdOrUrl?.productCode ?? "-";
    final configType = imageIdOrUrl?.configType ?? "-";
    final manufacture = imageIdOrUrl?.group ?? "-";

    String category = "-";
    try {
      final c = imageIdOrUrl?.category;
      if (c == null) category = "-";
      else if (c is List && c.isNotEmpty) category = c.first.toString();
      else category = c.toString();
    } catch (_) {
      category = "-";
    }

    final weight = (imageIdOrUrl?.Weight?.toString().trim().isNotEmpty ?? false)
        ? imageIdOrUrl!.Weight.toString()
        : "-";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Device Details",
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, c) {
            final colW = (c.maxWidth - 6) / 2;
            return Wrap(
              spacing: 5,
              runSpacing: 8,
              children: [
                SizedBox(width: colW, child: _kv("Product Code", productCode)),
                SizedBox(width: colW, child: _kv("Config Type", configType)),
                SizedBox(width: colW, child: _kv("Category", category)),
                SizedBox(width: colW, child: _kv("Weight", weight)),
                SizedBox(width: colW, child: _kv("Manufacturing", manufacture)),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _kv(String k, String v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          k,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          v,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class _ComponentsCard extends StatelessWidget {
  const _ComponentsCard({required this.components});
  final List<AdminCostComponent> components;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 240,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 14,
            offset: Offset(0, 8),
            color: Color(0x14000000),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Components",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 12),
          ComponentsWrap2Rows(components: components),
        ],
      ),
    );
  }
}

class ComponentsWrap2Rows extends StatelessWidget {
  const ComponentsWrap2Rows({super.key, required this.components});
  final List<AdminCostComponent> components;

  @override
  Widget build(BuildContext context) {
    if (components.isEmpty) {
      return const Align(
        alignment: Alignment.centerRight,
        child: Text(
          "No components",
          style: TextStyle(
            fontSize: 12,
            color: Color(0xFF94A3B8),
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, c) {
        const int perRow = 6;
        const int maxRows = 2;
        const int maxVisible = perRow * maxRows;

        const double spacing = 14;
        const double runSpacing = 10;

        final int total = components.length;
        final bool hasExtra = total > maxVisible;
        final int visibleCount = hasExtra ? (maxVisible - 1) : total;
        final int extra = hasExtra ? (total - visibleCount) : 0;
        final visible = components.take(visibleCount).toList();

        final usableW = (c.maxWidth - (perRow - 1) * spacing)
            .clamp(220.0, c.maxWidth);
        final tileW = (usableW / perRow).clamp(110.0, 160.0);
        const tileH = 56.0;
        final fixedHeight = (tileH * maxRows) + (runSpacing * (maxRows - 1));

        return Align(
          alignment: Alignment.centerLeft,
          child: SizedBox(
            height: fixedHeight,
            child: Wrap(
              spacing: spacing,
              runSpacing: runSpacing,
              alignment: WrapAlignment.end,
              runAlignment: WrapAlignment.center,
              children: [
                ...List.generate(visible.length, (i) {
                  final comp = visible[i];
                  final img = (comp.imageUrl.isNotEmpty
                      ? comp.imageUrl.first.imgUrl
                      : "")
                      .toString()
                      .trim();

                  return _ComponentPill(
                    name: (comp.componentName ?? "").toString(),
                    img: img,
                  );
                }),
                if (extra > 0)
                  SizedBox(width: tileW, height: tileH, child: _MorePill(extra: extra)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ComponentPill extends StatelessWidget {
  const _ComponentPill({required this.name, required this.img});
  final String name;
  final String img;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 40,
            height: 40,
            color: const Color(0xFFF1F5F9),
            alignment: Alignment.center,
            child: _SmartImageSquare(
              value: img,
              size: 35,
              placeholder: const Icon(
                Icons.widgets_outlined,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 10.2,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class _MorePill extends StatelessWidget {
  const _MorePill({required this.extra});
  final int extra;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Text(
              "+$extra",
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              "More",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w900,
                color: Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceThumbSmall extends StatelessWidget {
  const _DeviceThumbSmall({required this.image});
  final String? image;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: _SmartImageSquare(
        value: image,
        size: 140,
        placeholder: const Icon(
          Icons.devices_other,
          size: 28,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }
}

class _SmartImageSquare extends StatelessWidget {
  const _SmartImageSquare({
    required this.value,
    required this.size,
    required this.placeholder,
  });

  final dynamic value;
  final double size;
  final Widget placeholder;

  @override
  Widget build(BuildContext context) {
    final v = value?.toString().trim() ?? "";
    if (v.isEmpty) return placeholder;

    final isUrl = v.startsWith('http://') || v.startsWith('https://');
    if (isUrl) {
      return Image.network(
        v,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => placeholder,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return const Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        },
      );
    }

    return FutureBuilder<Uint8List?>(
      future: _getImageBytesById(v),
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const Center(
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          );
        }
        if (snap.hasData && snap.data != null) {
          return Image.memory(
            snap.data!,
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          );
        }
        return placeholder;
      },
    );
  }
}

Future<Uint8List?> _getImageBytesById(String imageId) async {
  try {
    final id = imageId.trim();
    if (id.isEmpty) return null;
    return await Base64ImageHelper.fetchImageBytesById(id);
  } catch (_) {
    return null;
  }
}
