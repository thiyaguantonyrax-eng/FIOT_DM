import 'dart:math' as math;
import 'dart:ui';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../Helper/Route_Helper.dart';
import '../../../Helper/helper.dart';
import '../../../Helper/image_Helper.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';

class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap;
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

class VendorDevicesTableScreen extends ConsumerStatefulWidget {
  const VendorDevicesTableScreen({super.key});

  @override
  ConsumerState<VendorDevicesTableScreen> createState() => _VendorDevicesTableScreenState();

}

class _VendorDevicesTableScreenState extends ConsumerState<VendorDevicesTableScreen> {

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _sortColumnName = 'vendorDeviceName';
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
    const kCellStyle =
    TextStyle(fontSize: 13.0, color: Color(0xFF0F172A));

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    final asyncList = ref.watch(getAllVendorsDevices); // your provider

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          Row(
            children: [
              const Text(
                'Vendors Devices',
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
                    label: "Vendors Devices",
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
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Failed to load: $e', style: kCellStyle),
              ),
              data: (response) {
                final items = response.data; // ✅ same as your vendor list response

                if (items.isEmpty) {
                  return const Center(
                    child: Text(
                      'No devices found',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                // ✅ rows for WebDataTable
                final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                  final d = items[i];

                  return {
                    'sno': i + 1,
                    'primaryKey': '${_getVendorDeviceName(d)}_${_getProductName(d)}_$i',
                    'image': _getImg(d), // may be id or url
                    'vendorDeviceName': _getVendorDeviceName(d),
                    'productName': _getProductName(d),
                    'action': d,
                  };
                });

                return LayoutBuilder(
                  builder: (context, constraints) {
                    final double tableWidth = math.max(constraints.maxWidth, 1100);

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
                                                color: Colors.black),
                                            decoration: InputDecoration(
                                              prefixIcon: const Icon(Icons.search,
                                                  color: Colors.black54),
                                              hintText:
                                              "Search vendor/product...",
                                              filled: true,
                                              fillColor: Colors.white,
                                              contentPadding:
                                              const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 10),
                                              border: OutlineInputBorder(
                                                borderRadius:
                                                BorderRadius.circular(12),
                                                borderSide: const BorderSide(
                                                    color: Color(0xFFE2E8F0)),
                                              ),
                                              enabledBorder: OutlineInputBorder(
                                                borderRadius:
                                                BorderRadius.circular(12),
                                                borderSide: const BorderSide(
                                                    color: Color(0xFFE2E8F0)),
                                              ),
                                              focusedBorder: OutlineInputBorder(
                                                borderRadius:
                                                BorderRadius.circular(12),
                                                borderSide: const BorderSide(
                                                    color: Color(0xFF0EA5E9)),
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
                                          onTap: () => _openAddDeviceDialog(context),
                                          child: Container(
                                            height: 40,
                                            width: 200,
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF0EA5E9),
                                              borderRadius:
                                              BorderRadius.circular(8),
                                            ),
                                            child: const Row(
                                              mainAxisAlignment:
                                              MainAxisAlignment.center,
                                              children: [
                                                Icon(Icons.add,
                                                    color: Colors.white),
                                                SizedBox(width: 5),
                                                Text(
                                                  "Add Device",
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
                                      filterTexts: _filterTexts,
                                      primaryKeyName: 'primaryKey',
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
                                                style: const TextStyle(
                                                    fontWeight: FontWeight.w800),
                                              ),
                                            ),
                                          ),
                                          filterText: (_) => '',
                                        ),
                                        WebDataColumn(
                                          name: 'image',
                                          label: _headerCell(text: 'IMAGE'),
                                          sortable: false,
                                          dataCell: (value) {
                                            final img = (value ?? '').toString();
                                            return DataCell(
                                              Align(
                                                alignment: Alignment.center,
                                                child: SizedBox(
                                                  width: 70,
                                                  child: _ThumbSmart(imgValue: img),
                                                ),
                                              ),
                                            );
                                          },
                                          filterText: (_) => '',
                                        ),
                                        WebDataColumn(
                                          name: 'vendorDeviceName',
                                          label: _headerCell(text: 'VENDOR DEVICE NAME'),
                                          sortable: true,
                                          dataCell: (value) => DataCell(
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: SizedBox(
                                                width: 280,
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
                                          name: 'productName',
                                          label: _headerCell(text: 'PRODUCT NAME'),
                                          sortable: true,
                                          dataCell: (value) => DataCell(
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: SizedBox(
                                                width: 280,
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
                                          name: 'action',
                                          label: _headerCell(text: 'ACTION'),
                                          sortable: false,
                                          dataCell: (value) {
                                            final device = value;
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
                                                        // TODO: open update dialog
                                                        if (kDebugMode) {
                                                          debugPrint("Update: ${_getVendorDeviceName(device)}");
                                                        }
                                                      },
                                                    ),
                                                    const SizedBox(width: 10),
                                                    _iconButton(
                                                      icon: LucideIcons.trash2,
                                                      tooltip: "Delete",
                                                      color: const Color(0xFFEF4444),
                                                      onPressed: () async {
                                                        // TODO: confirm + delete API call
                                                        if (kDebugMode) {
                                                          debugPrint("Delete: ${_getVendorDeviceName(device)}");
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openAddDeviceDialog(BuildContext context) {
    // TODO: show your Add Vendor Device dialog here
    // Example:
    // showDialog(context: context, builder: (_) => AddVendorDeviceDialog(...));
    Helper.showOverlayErrorMessage(context, "Add Device dialog not wired yet");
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
}

class _ThumbSmart extends StatefulWidget {
  const _ThumbSmart({required this.imgValue});
  final String imgValue;

  @override
  State<_ThumbSmart> createState() => _ThumbSmartState();
}

class _ThumbSmartState extends State<_ThumbSmart> {
  Uint8List? _bytes;
  bool _loading = false;

  bool get _isHttp =>
      widget.imgValue.startsWith('http://') ||
          widget.imgValue.startsWith('https://');

  @override
  void initState() {
    super.initState();
    _tryLoad();
  }

  @override
  void didUpdateWidget(covariant _ThumbSmart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imgValue != widget.imgValue) {
      _bytes = null;
      _loading = false;
      _tryLoad();
    }
  }

  Future<void> _tryLoad() async {
    final v = widget.imgValue.trim();
    if (v.isEmpty || _isHttp) return;

    setState(() => _loading = true);
    try {
      final bytes = await Base64ImageHelper.fetchImageBytesById(v);
      if (!mounted) return;
      setState(() {
        _bytes = bytes;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final v = widget.imgValue.trim();
    if (v.isEmpty) return const _BrokenThumb();

    if (_isHttp) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          v,
          height: 44,
          width: 44,
          fit: BoxFit.contain,
          loadingBuilder: (ctx, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 1.5),
              ),
            );
          },
          errorBuilder: (ctx, _, __) => const _BrokenThumb(),
        ),
      );
    }

    if (_loading) {
      return const Center(
        child: SizedBox(
          width: 16,
          height: 16,
          child: CircularProgressIndicator(strokeWidth: 1.5),
        ),
      );
    }

    if (_bytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          _bytes!,
          height: 44,
          width: 44,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
        ),
      );
    }

    return const _BrokenThumb();
  }
}

class _BrokenThumb extends StatelessWidget {
  const _BrokenThumb();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFE5E7EB),
      child: SizedBox(
        height: 44,
        width: 44,
        child: Center(child: Icon(Icons.broken_image_outlined, size: 18)),
      ),
    );
  }
}

String _getImg(dynamic device) {
  if (device == null) return '';
  if (device is Map) return (device['img'] ?? '').toString();
  try {
    final v = (device as dynamic).img;
    return (v ?? '').toString();
  } catch (_) {
    return '';
  }
}

String _getVendorDeviceName(dynamic device) {
  if (device == null) return '';
  if (device is Map) return (device['vendorDeviceName'] ?? '').toString();
  try {
    final v = (device as dynamic).vendorDeviceName;
    return (v ?? '').toString();
  } catch (_) {
    return '';
  }
}

String _getProductName(dynamic device) {
  if (device == null) return '';
  if (device is Map) return (device['productName'] ?? '').toString();
  try {
    final v = (device as dynamic).productName;
    return (v ?? '').toString();
  } catch (_) {
    return '';
  }
}

enum AnimatedDialogStyle { zoomFade, slideUp }

Future<T?> showAnimatedDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  AnimatedDialogStyle style = AnimatedDialogStyle.zoomFade,
  bool barrierDismissible = true,
  Color barrierColor = const Color(0xCC0B1220),
  Duration duration = const Duration(milliseconds: 260),
  Curve curve = Curves.easeOutCubic,
  Curve reverseCurve = Curves.easeInCubic,
  bool blurBackground = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: barrierColor,
    transitionDuration: duration,
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (ctx, anim, sec, __) {
      final a = CurvedAnimation(parent: anim, curve: curve, reverseCurve: reverseCurve);
      final dialog = Builder(builder: builder);

      Widget child;
      switch (style) {
        case AnimatedDialogStyle.slideUp:
          child = SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero).animate(a),
            child: FadeTransition(opacity: a, child: dialog),
          );
          break;
        case AnimatedDialogStyle.zoomFade:
        default:
          child = ScaleTransition(
            scale: Tween<double>(begin: .98, end: 1).animate(a),
            child: FadeTransition(opacity: a, child: dialog),
          );
      }

      return Stack(
        children: [
          if (blurBackground)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8 * a.value, sigmaY: 8 * a.value),
                child: const SizedBox.expand(),
              ),
            ),
          Center(child: child),
        ],
      );
    },
  );
}
