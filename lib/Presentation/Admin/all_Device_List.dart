import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../Helper/Route_Helper.dart';
import '../../Helper/helper.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/all_Edge_Device_Cost.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';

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
  final Color activeColor;
  final Color inactiveColor;

  const BreadcrumbNav({
    super.key,
    required this.items,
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
            child: Text(
              item.label,
              style: TextStyle(
                color: textColor,
                fontWeight: isLast ? FontWeight.w900 : FontWeight.w700,
                fontSize: 12.8,
              ),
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

class AdminEdgeDevicesTableWeb extends ConsumerStatefulWidget {
  const AdminEdgeDevicesTableWeb({super.key});

  @override
  ConsumerState<AdminEdgeDevicesTableWeb> createState() => _AdminEdgeDevicesTableWebState();
}

class _AdminEdgeDevicesTableWebState extends ConsumerState<AdminEdgeDevicesTableWeb> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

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

    final asyncPayload = ref.watch(getAllEdgeDeviceCost);
    final w = MediaQuery.of(context).size.width;
    final isMobile = w < 900;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title + Breadcrumb
          Row(
            children: [
              const Text(
                'Devices',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 30,
                ),
              ),
              const Spacer(),
              BreadcrumbNav(
                items: [
                  const BreadcrumbItem(label: "Devices", onTap: null),
                  BreadcrumbItem(
                    label: "Dashboard",
                    onTap: () => Navigator.pushNamed(context, Routes.engineer),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          Expanded(
            child: asyncPayload.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Failed to load: $e', style: kCellStyle),
              ),
              data: (payload) {
                final items = payload.data; // List<...> from your API

                if (items.isEmpty) {
                  return _EmptyState(
                    isSearch: _searchCtrl.text.trim().isNotEmpty,
                    onRetry: () => ref.invalidate(getAllEdgeDeviceCost),
                  );
                }

                // Build rows for WebDataTable
                final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                  final d = items[i];
                  return {
                    'sno': i + 1,
                    'productCode': (d.productCode ?? '').toString(),
                    'productName': (d.productName ?? '').toString(),
                    'configType': (d.configType ?? '').toString(),
                    'img': (d.img ?? '').toString(),
                    'details': d, // pass full device object
                  };
                });

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final double tableWidth = math.max(constraints.maxWidth, 1200);

                    return SingleChildScrollView(
                      child: SizedBox(
                        width: constraints.maxWidth,
                        height: constraints.maxHeight,
                        child: Scrollbar(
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
                                          width: isMobile ? 180 : 360,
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
                                              suffixIcon: _searchCtrl.text.isEmpty
                                                  ? null
                                                  : IconButton(
                                                icon: const Icon(Icons.clear),
                                                onPressed: () {
                                                  _searchCtrl.clear();
                                                  setState(() => _filterTexts = null);
                                                },
                                              ),
                                            ),
                                            onChanged: (v) {
                                              setState(() {
                                                _filterTexts =
                                                v.trim().isEmpty ? null : v.trim().split(RegExp(r"\s+"));
                                              });
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    actions: const [],
                                    headingRowHeight: 40,
                                    dataRowHeight: 55,
                                    rowsPerPage: _rowsPerPage,
                                    source: WebDataTableSource(
                                      filterTexts: _filterTexts,
                                      primaryKeyName: 'productCode',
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
                                          name: 'img',
                                          label: _headerCell(text: 'IMAGE'),
                                          sortable: false,
                                          dataCell: (value) => DataCell(
                                            Align(
                                              alignment: Alignment.center,
                                              child: SizedBox(
                                                width: 86,
                                                child: _DeviceThumb(url: (value ?? '').toString()),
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
                                                width: 320,
                                                child: Text(
                                                  (value ?? '—').toString(),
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
                                              child: SizedBox(
                                                width: 180,
                                                child: Text(
                                                  (value ?? '—').toString(),
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(fontWeight: FontWeight.w800),
                                                ),
                                              ),
                                            ),
                                          ),
                                          filterText: (v) => (v ?? '').toString(),
                                        ),
                                        WebDataColumn(
                                          name: 'configType',
                                          label: _headerCell(text: 'CONFIG TYPE'),
                                          sortable: true,
                                          dataCell: (value) => DataCell(
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: SizedBox(
                                                width: 130,
                                                child: _Badge((value ?? '').toString()),
                                              ),
                                            ),
                                          ),
                                          filterText: (v) => (v ?? '').toString(),
                                        ),
                                        WebDataColumn(
                                          name: 'details',
                                          label: _headerCell(text: 'ACTION'),
                                          sortable: false,
                                          dataCell: (value) {
                                            final device = value; // keep as dynamic (your model)
                                            return DataCell(
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: _iconButton(
                                                  icon: LucideIcons.info,
                                                  tooltip: "View cost & components",
                                                  color: Colors.blue.shade600,
                                                  onPressed: () => _showCostAndComponentsDialog(
                                                    context: context,
                                                    device: device,
                                                  ),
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
                );
              },
            ),
          ),
        ],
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

  void _showCostAndComponentsDialog({
    required BuildContext context,
    required dynamic device,
  }) {
    final cost = device?.costDetails;
    final List<AdminCostComponent> components =
    (device?.components is List<AdminCostComponent>)
        ? (device.components as List<AdminCostComponent>)
        : const [];

    final sharingRaw = cost?.sharing;
    final List<dynamic> sharing = sharingRaw is List ? sharingRaw : const [];

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Cost & Components',
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => _CostComponentsDialog(
        device: device,
        cost: cost,
        components: components,
        sharing: sharing,
      ),
      transitionBuilder: (context, anim, sec, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.97, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

class _CostComponentsDialog extends StatelessWidget {
  const _CostComponentsDialog({
    required this.device,
    required this.cost,
    required this.components,
    required this.sharing,
  });

  final dynamic device;
  final dynamic cost;
  final List<AdminCostComponent> components;
  final List<dynamic> sharing;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final h = MediaQuery.sizeOf(context).height;
    final isMobile = w < 920;

    final title = (device?.productName ?? 'Cost & Components').toString();
    final code = (device?.productCode ?? '').toString().trim();
    final type = (device?.configType ?? '').toString().trim();

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 22),
          constraints: BoxConstraints(
            maxWidth: 1040,
            maxHeight: h * 0.90,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                blurRadius: 26,
                spreadRadius: 1,
                offset: Offset(0, 18),
                color: Color(0x33000000),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Column(
              children: [
                _DialogHeader(
                  title: title,
                  subtitle: [
                    if (code.isNotEmpty) 'Code: $code',
                    if (type.isNotEmpty) 'Type: $type',
                  ].join('   •   ').trim().isEmpty
                      ? null
                      : [
                    if (code.isNotEmpty) 'Code: $code',
                    if (type.isNotEmpty) 'Type: $type',
                  ].join('   •   '),
                ),
                Expanded(
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                      child: isMobile
                          ? Column(
                        children: [
                          _CostCard(cost: cost, sharing: sharing),
                          const SizedBox(height: 12),
                          Expanded(
                            child: _ComponentsPanel(components: components),
                          ),
                        ],
                      )
                          : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 380,
                            child: _CostCard(cost: cost, sharing: sharing),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ComponentsPanel(components: components),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------- HEADER ----------------

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  static const Color _navy = Color(0xFF0B1020);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: const BoxDecoration(color: _navy),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: 10,
          top: 10,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.22),
                    border: Border.all(color: Colors.white.withOpacity(0.25)),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------- COST CARD ----------------

class _CostCard extends StatelessWidget {
  const _CostCard({required this.cost, required this.sharing});

  final dynamic cost;
  final List<dynamic> sharing;

  @override
  Widget build(BuildContext context) {
    final price = _toDouble(cost?.price);
    final tax = _toDouble(cost?.tax);
    final platformFee = _toDouble(cost?.platformFee);

    final shippingDay = _toInt(cost?.shippingInterval?.day);
    final warrantyMonth = _toInt(cost?.warrenty?.month);

    final total = price + tax + platformFee;

    return _SectionCard(
      title: 'Cost Details',
      icon: Icons.payments_outlined,
      child: cost == null
          ? const _EmptyNote(text: 'No cost details available.')
          : Column(
        children: [
          _KpiRow(
            items: [
              _Kpi(
                label: 'Price',
                value: '₹${price.toStringAsFixed(2)}',
                chipColor: const Color(0xFFEFF6FF),
                chipBorder: const Color(0xFFBFDBFE),
              ),
              _Kpi(
                label: 'Total',
                value: '₹${total.toStringAsFixed(2)}',
                chipColor: const Color(0xFFECFDF5),
                chipBorder: const Color(0xFFBBF7D0),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          _CostLine(label: 'Device Price', value: '₹${price.toStringAsFixed(2)}'),
          _CostLine(label: 'Tax', value: '₹${tax.toStringAsFixed(2)}'),
          _CostLine(label: 'Platform Fee', value: '₹${platformFee.toStringAsFixed(2)}'),
          if (shippingDay > 0) _CostLine(label: 'Shipping Duration', value: '$shippingDay Days'),
          if (warrantyMonth > 0) _CostLine(label: 'Warranty', value: '$warrantyMonth Months'),

          if (sharing.isNotEmpty) ...[
            const SizedBox(height: 14),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Revenue Sharing',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: const Color(0xFF0F172A),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: sharing.map<Widget>((s) {
                String name = '';
                String percentage = '';

                if (s is Sharing) {
                  name = s.name;
                  percentage = s.percentage;
                } else if (s is Map<String, dynamic>) {
                  name = s['name']?.toString() ?? '';
                  percentage = s['percentage']?.toString() ?? '';
                }

                return _ShareChip(name: name, percentage: percentage);
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}

class _CostLine extends StatelessWidget {
  const _CostLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF0F172A),
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComponentsPanel extends StatelessWidget {
  const _ComponentsPanel({required this.components});

  final List<AdminCostComponent> components;

  @override
  Widget build(BuildContext context) {
    if (components.isEmpty) {
      return const _SectionCard(
        title: 'Components',
        icon: Icons.extension_outlined,
        child: _EmptyNote(text: 'No components available.'),
      );
    }

    return _SectionCard(
      title: 'Components',
      icon: Icons.extension_outlined,
      trailing: _CountPill(count: components.length),
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth;

          int crossAxisCount = 5;
          if (w < 520) crossAxisCount = 2;
          else if (w < 760) crossAxisCount = 3;
          else if (w < 980) crossAxisCount = 4;

          final parentH = MediaQuery.sizeOf(context).height * 0.62;

          return SizedBox(
            height: parentH,
            child: Scrollbar(
              thumbVisibility: true,
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.zero,
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        childAspectRatio: 0.88,
                      ),
                      delegate: SliverChildBuilderDelegate(
                            (context, index) {
                          final comp = components[index];
                          final url = (comp.imageUrl.isNotEmpty
                              ? comp.imageUrl.first.imgUrl
                              : '')
                              .trim();

                          return _ComponentTile(
                            name: comp.componentName,
                            imageUrl: url,
                          );
                        },
                        childCount: components.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ComponentTile extends StatelessWidget {
  const _ComponentTile({required this.name, required this.imageUrl});

  final String name;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 44,
                width: 44,
                child: FutureBuilder<Uint8List?>(
                  future: _getImageBytes(imageUrl),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.5)),
                      );
                    }
                    if (snapshot.hasData && snapshot.data != null) {
                      return Image.memory(
                        snapshot.data!,
                        height: 45,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                      );
                    }
                    return const Icon(Icons.devices_other, size: 30);
                  },
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12.2,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
    if (imgValue == null) return null;

    final imgStr = imgValue.toString().trim();
    if (kDebugMode) {
      print("imgStr ===> $imgStr");
    }

    // If it's already a URL, let Image.network handle elsewhere or return null.
    if (imgStr.startsWith('http://') || imgStr.startsWith('https://')) {
      return null;
    }

    // your helper: fetch by id/base64
    return await Base64ImageHelper.fetchImageBytesById(imgStr);
  }

}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
    this.trailing,
  });

  final String title;
  final IconData icon;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            offset: Offset(0, 6),
            color: Color(0x14000000),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _CardIcon(icon: Icons.star_outline_rounded),
              // replace icon below with provided icon
              const SizedBox(width: 10),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Icon(icon, size: 18, color: const Color(0xFFB45309)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _CardIcon extends StatelessWidget {
  const _CardIcon({required this.icon});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink(); // (kept for compatibility)
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF9CA3AF),
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _CountPill extends StatelessWidget {
  const _CountPill({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        border: Border.all(color: const Color(0xFFBFDBFE)),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        '$count',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w900,
          color: Color(0xFF0F172A),
        ),
      ),
    );
  }
}

class _KpiRow extends StatelessWidget {
  const _KpiRow({required this.items});
  final List<_Kpi> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _KpiCard(kpi: items[0])),
        const SizedBox(width: 10),
        Expanded(child: _KpiCard(kpi: items[1])),
      ],
    );
  }
}

class _Kpi {
  final String label;
  final String value;
  final Color chipColor;
  final Color chipBorder;
  const _Kpi({
    required this.label,
    required this.value,
    required this.chipColor,
    required this.chipBorder,
  });
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.kpi});
  final _Kpi kpi;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: kpi.chipColor,
        border: Border.all(color: kpi.chipBorder),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              kpi.label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          Text(
            kpi.value,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShareChip extends StatelessWidget {
  final String name;
  final String percentage;

  const _ShareChip({
    required this.name,
    required this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    final n = name.trim().isEmpty ? '-' : name.trim();
    final p = percentage.trim().isEmpty ? '0' : percentage.trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            n,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF38BDF8),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              "$p%",
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

double _toDouble(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

int _toInt(dynamic v) {
  if (v == null) return 0;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(v.toString()) ?? 0;
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = text.trim().isEmpty ? '—' : text.trim();
    return Text(
      t,
      style: const TextStyle(fontSize: 11.2, fontWeight: FontWeight.w800),
    );
  }
}

class _DeviceThumb extends StatelessWidget {
  const _DeviceThumb({required this.url});
  final String url;

  @override
  Widget build(BuildContext context) {
    final u = url.trim();
    if (u.isEmpty) {
      return _noImg();
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 44,
        width: 44,
        child: FutureBuilder<Uint8List?>(
          future: _getImageBytes(u),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.5)),
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              return Image.memory(snapshot.data!, fit: BoxFit.contain);
            }

            // if URL, fallback to network image
            if (u.startsWith('http://') || u.startsWith('https://')) {
              return Image.network(
                u,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const Icon(Icons.devices_other, size: 26),
              );
            }

            return const Icon(Icons.devices_other, size: 26);
          },
        ),
      ),
    );
  }

  Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
    if (imgValue == null) return null;
    final imgStr = imgValue.toString().trim();

    // ID -> fetch
    if (!imgStr.startsWith('http://') && !imgStr.startsWith('https://')) {
      return Base64ImageHelper.fetchImageBytesById(imgStr);
    }

    // URL: handled by Image.network fallback
    return null;
  }

  Widget _noImg() => Container(
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFE5E7EB)),
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
    ),
    child: const Text('N/A', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
  );
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isSearch, this.onRetry});
  final bool isSearch;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 50),
              Icon(Icons.devices_other_outlined, size: 120, color: theme.colorScheme.onSurface.withOpacity(0.25)),
              const SizedBox(height: 16),
              Text(
                isSearch ? 'No matches found' : 'No Edge Devices found',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isSearch ? 'Try a different keyword or clear the search.' : 'No device cost data available yet.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.7)),
                textAlign: TextAlign.center,
              ),
              if (!isSearch && onRetry != null) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

