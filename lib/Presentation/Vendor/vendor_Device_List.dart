// vendor_devices_webdatatable.dart
//
// ✅ Converts your VendorDevicesTable (DataTable + manual pagination)
//    into WebDataTable UI format like your ComponentTable screen.
//
// NOTE:
// - Keeps your Base64ImageHelper logic (image id -> bytes).
// - Uses getAllVendorsDevices Riverpod provider.
// - Adds search box, rows-per-page, scrollbars, and ACTION column.
// - You can plug your own Edit/Delete dialogs inside _actionCell().

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../Helper/image_Helper.dart';
import '../../../Helper/Route_Helper.dart';
import '../../../Helper/helper.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import '../../Helper/animated_Loading.dart';
import '../Engineer/Vendor/device_Vendor_Register.dart'; // showVendorDeviceRegisterDialog

// -----------------------------------------------------------------------------
// Breadcrumb (same pattern you used)
// -----------------------------------------------------------------------------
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
        final isLast = i == 0; // your logic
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

class VendorDevicesTableWebDataTable extends ConsumerStatefulWidget {
  const VendorDevicesTableWebDataTable({super.key});

  @override
  ConsumerState<VendorDevicesTableWebDataTable> createState() =>
      _VendorDevicesTableWebDataTableState();
}

class _VendorDevicesTableWebDataTableState
    extends ConsumerState<VendorDevicesTableWebDataTable> {
  // Scrollbar controllers (same as your ComponentTable)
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
    const kCellStyle =
    TextStyle(fontSize: 13, color: Color(0xFF0F172A));

    final asyncList = ref.watch(getAllVendorsDevices);

    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 900;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title + Breadcrumb
          Row(
            children: [
              const Text(
                'Vendor Devices',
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
                    label: "Vendor Devices",
                    icon: Icons.devices_other_outlined,
                    onTap: null,
                  ),
                  BreadcrumbItem(
                    label: "Dashboard",
                    icon: Icons.home_rounded,
                    onTap: () => Navigator.pushNamed(context, Routes.vendor),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          Expanded(
            child: asyncList.when(
              loading: () => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children:  [
                  Center(
                    child: LoadingHelperload.loaderWidget(),
                  ),
                ],
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Failed to load: $e', style: kCellStyle),
              ),
              data: (response) {

                final items = response.data;

                if (items.isEmpty) {
                  return _EmptyState(
                    isSearch: _searchCtrl.text.trim().isNotEmpty,
                    onRetry: () => ref.invalidate(getAllVendorsDevices),
                  );
                }

                final rows = List<Map<String, dynamic>>.generate(
                  items.length,
                      (i) {
                    final d = items[i];
                    return {
                      'pk': _safePk(d, i), // ✅ primary key
                      'sno': i + 1,
                      'img': _getImg(d),
                      'vendorDeviceName': _getVendorDeviceName(d),
                      'productName': _getProductName(d),
                      'raw': d, // keep original item for actions
                    };
                  },
                );

                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // ✅ finite table width
                          final double tableWidth =
                          math.max(constraints.maxWidth, 1050);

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
                                                width: isMobile ? 170 : 360,
                                                height: 42,
                                                child: TextField(
                                                  controller: _searchCtrl,
                                                  style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.black),
                                                  decoration: InputDecoration(
                                                    prefixIcon: const Icon(
                                                        Icons.search,
                                                        color: Colors.black54),
                                                    hintText:
                                                    "Search vendor device / product...",
                                                    filled: true,
                                                    fillColor: Colors.white,
                                                    contentPadding:
                                                    const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 12,
                                                        vertical: 10),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          12),
                                                      borderSide:
                                                      const BorderSide(
                                                          color: Color(
                                                              0xFFE2E8F0)),
                                                    ),
                                                    enabledBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          12),
                                                      borderSide:
                                                      const BorderSide(
                                                          color: Color(
                                                              0xFFE2E8F0)),
                                                    ),
                                                    focusedBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          12),
                                                      borderSide:
                                                      const BorderSide(
                                                          color: Color(
                                                              0xFF0EA5E9)),
                                                    ),
                                                  ),
                                                  onChanged: (v) {
                                                    setState(() {
                                                      _filterTexts =
                                                      v.trim().isEmpty
                                                          ? null
                                                          : v
                                                          .trim()
                                                          .split(RegExp(
                                                          r"\s+"));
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
                                            primaryKeyName: 'pk',
                                            selectedRowKeys: _selectedRowKeys,
                                            columns: [
                                              WebDataColumn(
                                                name: 'sno',
                                                label: _headerCell('S.NO'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment:
                                                    Alignment.centerLeft,
                                                    child: Text(
                                                      value.toString(),
                                                      style: const TextStyle(
                                                          fontWeight:
                                                          FontWeight.w800),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (_) => '',
                                              ),
                                              WebDataColumn(
                                                name: 'img',
                                                label: _headerCell('IMAGE'),
                                                sortable: false,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.center,
                                                    child: SizedBox(
                                                      width: 90,
                                                      child: ImageIdCell(
                                                        imgId: (value ?? '')
                                                            .toString(),
                                                        size: 44,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (_) => '',
                                              ),
                                              WebDataColumn(
                                                name: 'vendorDeviceName',
                                                label: _headerCell(
                                                    'VENDOR DEVICE NAME'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment:
                                                    Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 280,
                                                      child: Text(
                                                        (value ?? '-')
                                                            .toString(),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                            FontWeight
                                                                .w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) =>
                                                    (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'productName',
                                                label:
                                                _headerCell('PRODUCT NAME'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment:
                                                    Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 260,
                                                      child: Text(
                                                        (value ?? '-')
                                                            .toString(),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                            FontWeight
                                                                .w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) =>
                                                    (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'raw',
                                                label: _headerCell('ACTION'),
                                                sortable: false,
                                                dataCell: (value) {
                                                  final item = value;
                                                  return DataCell(
                                                    Align(
                                                      alignment:
                                                      Alignment.centerLeft,
                                                      child:
                                                      _actionCell(item),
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
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCell(String text) {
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

  Widget _actionCell(dynamic item) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _iconButton(
          icon: LucideIcons.eye,
          tooltip: "View",
          color: const Color(0xFF0EA5E9),
          onPressed: () {
            // TODO: open details dialog if you want
            // showDialog(...);
          },
        ),
        const SizedBox(width: 10),
        _iconButton(
          icon: LucideIcons.pencil,
          tooltip: "Edit",
          color: const Color(0xFFF59E0B),
          onPressed: () async {
            // TODO: open edit dialog (your own)
            // if (confirm == true) ref.invalidate(getAllVendorsDevices);
          },
        ),
        const SizedBox(width: 10),
        _iconButton(
          icon: LucideIcons.trash2,
          tooltip: "Delete",
          color: const Color(0xFFEF4444),
          onPressed: () async {
            // TODO: open delete confirmation (your own)
            // if (confirm == true) ref.invalidate(getAllVendorsDevices);
          },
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
      waitDuration: const Duration(milliseconds: 450),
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

// -----------------------------------------------------------------------------
// Empty State
// -----------------------------------------------------------------------------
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
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 70),
              Icon(Icons.devices_other_outlined,
                  size: 120,
                  color: theme.colorScheme.onSurface.withOpacity(0.25)),
              const SizedBox(height: 16),
              Text(
                isSearch ? 'No matches found' : 'No vendor devices found',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isSearch
                    ? 'Try a different keyword or clear the search.'
                    : 'You haven’t added any Vendor Devices yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7)),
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

// -----------------------------------------------------------------------------
// Image cell (ID -> bytes)
// -----------------------------------------------------------------------------
class ImageIdCell extends StatelessWidget {
  final String imgId;
  final double size;
  const ImageIdCell({super.key, required this.imgId, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final id = imgId.trim();
    if (id.isEmpty) {
      return _broken(size);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: size,
        width: size,
        child: FutureBuilder<Uint8List?>(
          future: _getImageBytes(id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 1.5),
                ),
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              return Image.memory(
                snapshot.data!,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              );
            }

            return _broken(size);
          },
        ),
      ),
    );
  }

  Widget _broken(double s) {
    return ColoredBox(
      color: const Color(0xFFE5E7EB),
      child: Center(
        child: Icon(Icons.broken_image_outlined, size: s * 0.40),
      ),
    );
  }
}

Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
  if (imgValue == null) return null;

  final imgStr = imgValue.toString().trim();
  if (kDebugMode) {
    // ignore: avoid_print
    print("imgStr ===> $imgStr");
  }

  // If it is a URL, return null (you can extend if needed)
  if (imgStr.startsWith('http://') || imgStr.startsWith('https://')) {
    return null;
  }

  return await Base64ImageHelper.fetchImageBytesById(imgStr);
}

// -----------------------------------------------------------------------------
// Safe getters for dynamic model/map
// -----------------------------------------------------------------------------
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

// ✅ WebDataTable needs a stable primary key (string)
String _safePk(dynamic device, int index) {
  // Try common id fields first
  try {
    final d = device as dynamic;
    final id = d.vendorDeviceId ?? d.id ?? d.deviceId ?? d._id;
    if (id != null) return id.toString();
  } catch (_) {}

  if (device is Map) {
    for (final key in ['vendorDeviceId', 'id', 'deviceId', '_id']) {
      final v = device[key];
      if (v != null && v.toString().isNotEmpty) return v.toString();
    }
  }

  // fallback (still stable enough for list rendering)
  return 'row_$index';
}

// -----------------------------------------------------------------------------
// Optional Animated Dialog helper (your same function if needed later)
// -----------------------------------------------------------------------------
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
      final a =
      CurvedAnimation(parent: anim, curve: curve, reverseCurve: reverseCurve);
      final dialog = Builder(builder: builder);

      Widget child;
      switch (style) {
        case AnimatedDialogStyle.slideUp:
          child = SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero)
                .animate(a),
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
                filter: ImageFilter.blur(
                    sigmaX: 8 * a.value, sigmaY: 8 * a.value),
                child: const SizedBox.expand(),
              ),
            ),
          Center(child: child),
        ],
      );
    },
  );
}
