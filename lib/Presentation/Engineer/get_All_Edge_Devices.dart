import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';
import 'dart:io' as io;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fiotplatform_web/Presentation/Engineer/system_Integrator_List.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../Helper/Route_Helper.dart';
import '../../Helper/animated_Loading.dart';
import '../../Helper/helper.dart';
import '../../Helper/helper_ShowDialog.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Device/SNMP_Device_Model.dart';
import '../../Models/Device/trend_Config_Model.dart';
import '../../Models/Engineer/component_Model.dart';
import '../../Models/all_Edge_Device_Cost.dart' hide ImageModel;
import '../../Riverpod/Images/image_upload.dart';
import '../../Riverpod/engineer_Notifier/engineer_Add.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';
import '../../Riverpod/engineer_Notifier/subscription_Add.dart';
import 'add_Edge_Device.dart';
import 'device_Cost_Set.dart' hide LoginDialogType;
import 'package:fiotplatform_web/Presentation/Engineer/stock_Devices/insert_Device_Stock.dart';
import 'package:fiotplatform_web/Presentation/Engineer/subscrition_Add_Screen.dart';

import 'new_screen.dart';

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

class EdgeDevicesTable extends ConsumerStatefulWidget {
  const EdgeDevicesTable({super.key});

  @override
  ConsumerState<EdgeDevicesTable> createState() => _EdgeDevicesTableState();
}

class _EdgeDevicesTableState extends ConsumerState<EdgeDevicesTable> {

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _sortColumnName = 'edgeId';
  bool _sortAscending = true;
  List<String>? _filterTexts;
  List<String> _selectedRowKeys = [];
  int _rowsPerPage = 5;

  bool hide = true;

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const kCellStyle = TextStyle(fontSize: 12.5, color: Color(0xFF0F172A));
    final asyncPayload = ref.watch(getAllEdgeDeviceCost);

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          Row(
            children: [
              const Text(
                'Edge Devices',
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
                    label: "Edge Devices",
                    icon: Icons.devices_other_rounded,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _primaryButton(
                label: "Add Edge Device",
                icon: Icons.add,
                onTap: () => _openAddEdgeDialog(context, ref),
              ),
            ],
          ),

          Expanded(
            child: asyncPayload.when(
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
              data: (payload) {
                // payload.data should be a list of your edge device models
                final items = (payload as dynamic).data as List<dynamic>;



                // Build rows for WebDataTable (NO BUSINESS LOGIC CHANGED)
                final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                  final d = items[i];
                  final edgeId = ((d.edgeId ?? 0).toString());

                  return {
                    'sno': i + 1,
                    'edgeId': edgeId,
                    'img': d.img ?? "",
                    'productName': d.productName ?? "",
                    'productCode': d.productCode ?? "",
                    'configType': d.configType ?? "",
                    'components': d,
                    'actions': d,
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
                                          width: isMobile ? 150 : 340,
                                          height: 42,
                                          child: TextField(
                                            controller: _searchCtrl,
                                            style: const TextStyle(fontSize: 13, color: Colors.black),
                                            decoration: InputDecoration(
                                              prefixIcon: const Icon(Icons.search, color: Colors.black54),
                                              hintText: "Search product name...",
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
                                            ),
                                            onChanged: (v) {
                                              setState(() {
                                                _filterTexts = v.trim().isEmpty ? null : v.trim().split(RegExp(r"\s+"));
                                              });
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                                    actions: const [],
                                    headingRowHeight: 40,
                                    dataRowHeight: 64,
                                    rowsPerPage: _rowsPerPage,
                                    source: WebDataTableSource(
                                      sortColumnName: _sortColumnName,
                                      sortAscending: _sortAscending,
                                      filterTexts: _filterTexts,
                                      primaryKeyName: 'edgeId',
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
                                                width: 90,
                                                child: DeviceThumbCell(urlOrId: (value ?? '').toString()),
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
                                                width: 260,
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
                                          name: 'productCode',
                                          label: _headerCell(text: 'PRODUCT CODE'),
                                          sortable: true,
                                          dataCell: (value) => DataCell(
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: SizedBox(
                                                width: 160,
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
                                          name: 'configType',
                                          label: _headerCell(text: 'CONFIG TYPE'),
                                          sortable: true,
                                          dataCell: (value) => DataCell(
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: SizedBox(
                                                width: 80,
                                                child: _Badge((value ?? '').toString()),
                                              ),
                                            ),
                                          ),
                                          filterText: (v) => (v ?? '').toString(),
                                        ),

                                        WebDataColumn(
                                          name: 'actions',
                                          label: _headerCell(text: 'ACTION'),
                                          sortable: false,
                                          dataCell: (value) {

                                            final d = value as dynamic;

                                            return DataCell(
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Tooltip(
                                                      message: 'Cost & Trend',
                                                      waitDuration: const Duration(milliseconds: 400),
                                                      child: InkWell(
                                                        borderRadius: BorderRadius.circular(10),
                                                        onTap: () {
                                                          hide = false;

                                                          Helper.ProductName = d.productName;
                                                          Helper.currentEdgeDevId = d.edgeId;
                                                          Helper.ProductDescription = d.Description;

                                                          showRightSideSheet(
                                                            context: context,
                                                            child: ClientConfigurationScreen(
                                                              imageIdOrUrl: d,
                                                              components: (d.components as List<AdminCostComponent>? ?? const []),
                                                              costdetail: d.costDetails,
                                                            ),
                                                          );
                                                        },
                                                        child: Container(
                                                          width: 40,
                                                          height: 40,
                                                          alignment: Alignment.center,
                                                          decoration: BoxDecoration(
                                                            color: const Color(0xFFE0F2FE),
                                                            borderRadius: BorderRadius.circular(12),
                                                          ),
                                                          child: const Icon(
                                                            Icons.remove_red_eye_outlined,
                                                            size: 18,
                                                            color: Color(0xFF1D4ED8),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 10),
                                                    _iconButton(
                                                      icon: LucideIcons.pencil,
                                                      tooltip: "Update",
                                                      color: const Color(0xFFF59E0B),
                                                      onPressed: () async {
                                                        final confirm = await showDialog<bool>(
                                                          context: context,
                                                          barrierDismissible: false,
                                                          builder: (_) => AddEdgeDeviceDialog(
                                                            onSaved: () {},
                                                            initial: d,
                                                          ),
                                                        );
                                                        if (confirm == true && mounted) {
                                                          ref.invalidate(getAllEdgeDeviceCost);
                                                        }
                                                      },
                                                    ),
                                                    const SizedBox(width: 10),
                                                    _iconButton(
                                                      icon: LucideIcons.trash2,
                                                      tooltip: "Delete",
                                                      color: const Color(0xFFEF4444),
                                                      onPressed: () async {
                                                        final confirm = await showDialog<bool>(
                                                          context: context,
                                                          barrierDismissible: false,
                                                          builder: (_) => DeleteEdgeDeviceDialog(edgeId: d.edgeId ?? 0),
                                                        );
                                                        if (confirm == true && mounted) {
                                                          ref.invalidate(getAllEdgeDeviceCost);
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

  Future<T?> showRightSideSheet<T>({
    required BuildContext context,
    required Widget child,
    double widthFactor = 0.95,
    bool barrierDismissible = true,
    bool showHeader = true,
  }) {
    final w = MediaQuery.of(context).size.width;
    final sheetWidth = (w * widthFactor).clamp(440.0, 1600.0);

    return showGeneralDialog<T>(
      context: context,
      barrierLabel: "right_sheet",
      barrierDismissible: barrierDismissible,
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (ctx, a1, a2) {
        final h = MediaQuery.of(ctx).size.height;

        return Align(
          alignment: Alignment.centerRight,
          child: Material(
            type: MaterialType.transparency,
            child: SizedBox(
              width: sheetWidth,
              height: h,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                ),
                child: DecoratedBox(
                  decoration: const BoxDecoration(color: Colors.white),
                  child: SafeArea(
                    child: Column(
                      children: [
                        if (showHeader) _RightSheetHeader(ctx: ctx),
                        Expanded(
                          child: child, // ✅ let child handle its own scroll
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, anim, sec, widget) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return SlideTransition(
          position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(curved),
          child: widget,
        );
      },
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

  Widget _primaryButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF0EA5E9),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w900,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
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

  void _openAddEdgeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEdgeDeviceDialog(
        onSaved: () => ref.invalidate(getEdgeDevice),
      ),
    );
  }

  void AddSnmpDeviceDialog1(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddSnmpDeviceDialog(
        onSaved: () => ref.invalidate(getEdgeDevice),
      ),
    );
  }

  Future<void> _openAddStockDialog(BuildContext context, WidgetRef ref) async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StockInsertDialog(
          onSubmit: (stockModel) {
            debugPrint('Created stock for product: ${stockModel.productName}');
          },
        );
      },
    );
  }

  Future<void> showClientConfigurationDialog(
      BuildContext context, {
        required List<AdminCostComponent> components,
        CostDetails? costdetail,
        String? image,
      }) {

    bool secureName = false;

    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setState) {
            return DefaultTabController(
              length: 3,
              child: Dialog(
                backgroundColor: Colors.white,
                insetPadding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 32,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final maxWidth = constraints.maxWidth;
                    return ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 840),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 18,
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  FutureBuilder<Uint8List?>(
                                    future: _getImageBytes(image),
                                    builder: (context, snapshot) {
                                      if (snapshot.hasData && snapshot.data != null) {
                                        return Image(
                                          image: MemoryImage(snapshot.data!),
                                          height: 45,
                                          fit: BoxFit.contain,
                                        );
                                      }
                                      return Icon(Icons.devices_other,size: 30);
                                    },
                                  ),
                                  const SizedBox(width: 10),
                                  const Expanded(
                                    child: Text(
                                      'Configurations',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Close',
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    icon: const Icon(
                                      Icons.close,
                                      size: 20,
                                      color: Color(0xFF64748B),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Divider(height: 1),
                              const SizedBox(height: 5),
                              const TabBar(
                                labelColor: Color(0xFFF1C77D),
                                unselectedLabelColor: Color(0xFF64748B),
                                indicatorColor: Color(0xFFF1C77D),
                                labelStyle: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                                unselectedLabelStyle: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                                tabs: [
                                  Tab(
                                    icon: Icon(Icons.currency_rupee_outlined, size: 18),
                                    text: 'Device Cost',
                                  ),
                                  Tab(
                                    icon: Icon(Icons.show_chart_outlined, size: 18),
                                    text: 'Configuration',
                                  ),
                                  Tab(
                                    icon: Icon(Icons.subscriptions, size: 18),
                                    text: 'Subscription',
                                  ),
                                ],
                              ),
                              // TabBarView
                              Expanded(
                                child: SizedBox(
                                  height: maxWidth > 640 ? 520 : 560,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Color(0xFFF9FAFB),
                                      borderRadius: BorderRadius.all(Radius.circular(12)),
                                    ),
                                    child: TabBarView(
                                      children: [
                                        DeviceCostDialog(
                                          initialData: costdetail,   // can be null (Add) or non-null (Edit)
                                          onSaved: () {},
                                        ),
                                        TrendConfigurationTab(components: components),
                                        SubscritionAddScreen(),
                                      ],
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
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

  void _showComponentsDialog({required BuildContext context, required List<AdminCostComponent> components}) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720, maxHeight: 560),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // HEADER
                  Row(
                    children: [
                      const Icon(Icons.widgets_outlined,
                          color: Color(0xFF1E293B), size: 22),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          "Components",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: Color(0xFF475569)),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),
                  const Divider(height: 1),

                  const SizedBox(height: 12),

                  if (components.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text(
                        "No components available.",
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ) else
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.only(top: 6),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,          // ⭐ 4 components per row
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.3,      // adjust height/width ratio
                        ),
                        itemCount: components.length,
                        itemBuilder: (context, index) {
                          final c = components[index];
                          final url =
                          (c.imageUrl.isNotEmpty ? c.imageUrl.first.imgUrl : "").trim();

                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Color(0xFFE2E8F0), width: 1),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x08000000),
                                  blurRadius: 4,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  // Image
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(40),
                                    child: Container(
                                      width: 48,
                                      height: 48,
                                      color: Color(0xFFF1F5F9),
                                      child: url.isEmpty
                                          ? const Icon(
                                        Icons.image_not_supported_outlined,
                                        size: 22,
                                        color: Color(0xFF94A3B8),
                                      )
                                          : FutureBuilder<Uint8List?>(
                                        future: _getImageBytes(url),
                                        builder: (context, snapshot) {
                                          if (snapshot.hasData && snapshot.data != null) {
                                            return Image(
                                              image: MemoryImage(snapshot.data!),
                                              height: 45,
                                              fit: BoxFit.contain,
                                            );
                                          }
                                          return Icon(Icons.devices_other,size: 30);
                                        },
                                      ),
                                    ),
                                  ),

                                  const SizedBox(height: 10),

                                  // Name
                                  Text(
                                    c.componentName,
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    )

                ],
              ),
            ),
          ),
        );
      },
    );
  }

}

class _RightSheetHeader extends StatelessWidget {
  const _RightSheetHeader({required this.ctx});
  final BuildContext ctx;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              Helper.ProductName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          IconButton(
            tooltip: "Close",
            onPressed: () => Navigator.of(ctx).pop(),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }
}

class DeleteEdgeDeviceDialog extends ConsumerStatefulWidget {
  const DeleteEdgeDeviceDialog({super.key, required this.edgeId});
  final int edgeId;

  @override
  ConsumerState<DeleteEdgeDeviceDialog> createState() => _DeleteEdgeDeviceDialogState();
}

class _DeleteEdgeDeviceDialogState extends ConsumerState<DeleteEdgeDeviceDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      backgroundColor: Colors.white,
      title: const Text('Delete Edge Device?'),
      content: const Text('This action cannot be undone.'),
      actionsPadding: const EdgeInsets.only(right: 16, bottom: 12),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel', style: TextStyle(color: Colors.black)),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0EA5E9),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          onPressed: _isSubmitting ? null : _delete,
          child: _isSubmitting
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Delete'),
        ),
      ],
    );
  }

  Future<void> _delete() async {
    setState(() => _isSubmitting = true);

    final notifier = ref.read(EngineerNotifier.notifier);

    try {
      final ok = await notifier.DeleteEdgeDevice(widget.edgeId);
      if (!mounted) return;

      final m = ok.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("success")) {
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: 'Delete Successful',
          message: '',
          primaryText: 'Continue',
          onPrimary: () {},
        );
        if (!mounted) return;
        refresh();
        Navigator.of(context).pop(true);
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void refresh() async {
    ref.refresh(getAllEdgeDeviceCost);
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
        fg = const Color(0xFFF1B04C);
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
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            if (smallDetail != null) ...[
              const SizedBox(height: 8),
              Text(smallDetail, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black38, fontSize: 12)),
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
                      backgroundColor: type == LoginDialogType.success
                          ? Colors.black
                          : (type == LoginDialogType.failed ? const Color(0xFFDC2626) : Colors.black),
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

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = text.trim();
    return Container(
      height: 30,
      width: 40,
      decoration: BoxDecoration(
        color: const Color(0xFF6E7685),
        border: Border.all(color: const Color(0xFF6E7685)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          t.isEmpty ? '—' : t,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold,color: Colors.white),
        ),
      ),
    );
  }
}

class DeviceThumbCell extends StatelessWidget {
  const DeviceThumbCell({super.key, required this.urlOrId});
  final String urlOrId;

  bool _isHttp(String s) => s.startsWith('http://') || s.startsWith('https://');

  @override
  Widget build(BuildContext context) {
    final u = urlOrId.trim();
    if (u.isEmpty) return _noImg();

    if (_isHttp(u)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: CachedNetworkImage(
          imageUrl: u,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          placeholder: (_, __) => const Center(
            child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.5)),
          ),
          errorWidget: (_, __, ___) => const Icon(Icons.broken_image, size: 22),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: FutureBuilder<Uint8List?>(
        future: _getImageBytes(u),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.5)),
            );
          }
          if (snapshot.hasData && snapshot.data != null) {
            return Image.memory(snapshot.data!, width: 44,height: 44, filterQuality: FilterQuality.high);
          }
          return const Icon(Icons.devices_other, size: 22);
        },
      ),
    );
  }

  Future<Uint8List?> _getImageBytes(String imgId) async {
    try {
      return await Base64ImageHelper.fetchImageBytesById(imgId);
    } catch (_) {
      return null;
    }
  }

  Widget _noImg() => Container(
    width: 44,
    height: 44,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFE5E7EB)),
      borderRadius: BorderRadius.circular(12),
      color: Colors.white,
    ),
    child: const Text('N/A', style: TextStyle(fontSize: 11)),
  );
}

class AddSnmpDeviceDialog extends ConsumerStatefulWidget {
  const AddSnmpDeviceDialog({super.key, required this.onSaved});
  final VoidCallback onSaved;

  @override
  ConsumerState<AddSnmpDeviceDialog> createState() => _AddSnmpDeviceDialogState();
}

class _AddSnmpDeviceDialogState extends ConsumerState<AddSnmpDeviceDialog> {
  final _formKey = GlobalKey<FormState>();

  final _deviceTypeCtrl = TextEditingController();
  final _deviceNameCtrl = TextEditingController();
  final _manufacturerCtrl = TextEditingController();
  final _modelCtrl = TextEditingController();
  final _ipCtrl = TextEditingController(text: '192.168.1.25'); // optional IP field

  final List<_CompDraft> _components = [];

  Uint8List? _imageBytes;
  String? _imageName;

  bool _submitting = false;

  static const double kFontSize = 12.0;
  static const kHeaderBg = Color(0xFFF3F4F6);
  static const kText = TextStyle(fontSize: kFontSize);
  static const kCellStyle = TextStyle(
    fontSize: kFontSize,
    color: Color(0xFF0F172A),
    fontWeight: FontWeight.bold,
  );
  static const kHint = Color(0xFF64748B);

  @override
  void dispose() {
    _deviceTypeCtrl.dispose();
    _deviceNameCtrl.dispose();
    _manufacturerCtrl.dispose();
    _modelCtrl.dispose();
    _ipCtrl.dispose();
    super.dispose();
  }

  Future<(Uint8List bytes, String filename)?> _pickImageBytes() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true,
    );
    if (res == null || res.files.isEmpty) return null;

    final file = res.files.first;
    final name = file.name;

    if (file.bytes != null) {
      return (file.bytes!, name);
    }
    if (!kIsWeb && file.path != null) {
      final bytes = await io.File(file.path!).readAsBytes();
      return (bytes, name);
    }
    return null;
  }

  void _removeComponentDraft(int i) {
    setState(() => _components.removeAt(i));
  }

  bool _validate() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return false;

    for (final c in _components) {
      if (!c.isValid()) {
        _snack('Each component needs a name. Remove empty ones.');
        return false;
      }
    }
    return true;
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _uploadImageThenSubmit(Uint8List bytes, String filename, String userId) async {
    try {
      final result = await ref.read(imageUploadNotifier.notifier).imageUploadBytes(bytes, filename, userId);

      final url = _extractUrl(result);
      final uid = _extractUserId(result);

      debugPrint("SNMP IMAGE URL === $url");

      if (url == null || url.isEmpty) {
        Helper.showOverlayErrorMessage(context, "Image upload failed.");
        return;
      }

      Helper.userId = uid ?? Helper.userId;
      Helper.profileImage = url;

      await _save(); // submit immediately after successful upload
    } catch (e, s) {
      debugPrint('Image upload exception: $e\n$s');
      Helper.showOverlayErrorMessage(context, "Upload Failed");
    }
  }

  String? _extractUrl(dynamic result) {
    try {
      final v = (result as dynamic).url;
      if (v is String && v.isNotEmpty) return v;
    } catch (_) {}

    if (result is Map) {
      for (final k in const ['Data', 'Url', 'URL', 'FilePath', 'filePath']) {
        final v = result[k];
        if (v is String && v.isNotEmpty) return v;
      }
    }

    try {
      final raw = (result as dynamic).raw;
      if (raw is Map) {
        for (final k in const ['Data', 'Url', 'URL', 'FilePath', 'filePath']) {
          final v = raw[k];
          if (v is String && v.isNotEmpty) return v;
        }
      }
    } catch (_) {}

    return null;
  }

  String? _extractUserId(dynamic result) {
    try {
      final v = (result as dynamic).userId;
      if (v != null) return v.toString();
    } catch (_) {}

    if (result is Map && result['UserId'] != null) {
      return result['UserId'].toString();
    }

    try {
      final raw = (result as dynamic).raw;
      if (raw is Map && raw['UserId'] != null) {
        return raw['UserId'].toString();
      }
    } catch (_) {}

    return null;
  }

  Future<void> _save() async {
    if (!_validate()) return;
    setState(() => _submitting = true);

    try {
      // Build SNMP component list from drafts
      final compModels = <ComponentModel>[];
      for (final d in _components) {
        compModels.add(
          ComponentModel(
            componentId: d.id ?? 0,
            componentName: d.name.text.trim(),
            sensorUnit: d.unit.text.trim(),
            convertUnit: d.units,
            imageUrl: (d.imageName == null || d.imageName!.isEmpty) ? [] : [ImageModel(imgUrl: d.imageName!)],
          ),
        );
      }

      final model = SnmpDevicePostModel(
        snmpEdgeId: 0,
        edgeId: 25,
        deviceType: _deviceTypeCtrl.text.trim(),
        deviceName: _deviceNameCtrl.text.trim(),
        manufacturer: _manufacturerCtrl.text.trim(),
        modelNo: _modelCtrl.text.trim(),
        isActive: true,
        ipAddress: _ipCtrl.text.trim(),
        img: Helper.profileImage,
        components: compModels,
      );

      final ok = await ref.read(EngineerNotifier.notifier).AddSnmpDevice(model);
      if (!mounted) return;

      final m = ok.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("successfully")) {
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: 'SNMP Device Added Successfully',
          message: '',
          primaryText: 'Continue',
          onPrimary: () {},
        );
        if (!mounted) return;
        Navigator.of(context).pop(true); // tell caller to refresh
        refresh();
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (mounted) _snack('Failed: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void refresh() async {
    return await ref.refresh(getEdgeDevice);
  }

  void _openComponentPicker(BuildContext context) {
    showDialog<List<Component>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ComponentPickerDialog(),
    ).then((selected) {
      if (!mounted || selected == null || selected.isEmpty) return;

      final existingNames = _components.map((e) => e.name.text.trim().toLowerCase()).toSet();

      setState(() {
        for (final c in selected) {
          final name = c.componentName.trim();
          if (name.isEmpty || existingNames.contains(name.toLowerCase())) {
            continue;
          }

          final draft = _CompDraft()
            ..id = c.componentId
            ..name.text = name
            ..unit.text = c.sensorUnit
            ..units.addAll(
              c.convertUnit.map((e) => e.toString().trim()).where((s) => s.isNotEmpty),
            );

          if (c.imageUrl.isNotEmpty && c.imageUrl.first.imgUrl.trim().isNotEmpty) {
            draft.imageName = c.imageUrl.first.imgUrl.trim();
          }

          _components.add(draft);
          existingNames.add(name.toLowerCase());
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.9, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(
            opacity: value.clamp(0.0, 1.0),
            child: child,
          ),
        );
      },
      child: Dialog(
        backgroundColor: Colors.white,
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 860),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 🔶 Header with yellow/orange gradient
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.router_outlined,
                          size: 22,
                          color: Colors.purple,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) {
                              return  LinearGradient(
                                colors: [
                                  Color(0xFF0B3B6A), // Navy
                                  Color(0xFFF1C94D), // FIOT Yellow
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ).createShader(bounds);
                            },
                            child: Text(
                              'Add SNMP Device',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.4,
                                color: Colors.white, // required
                              ),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Register a new snmp device with components',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.black,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Colors.black,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                // 🧩 Content (LOGIC UNCHANGED — only added colored title icons)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: LayoutBuilder(
                      builder: (context, c) {
                        final isNarrow = c.maxWidth < 680;
                        final colW = isNarrow ? double.infinity : (c.maxWidth - 16) / 2;
                        return Column(
                          children: [
                            Row(
                              children: [
                                SizedBox(
                                  width: colW,
                                  child: _LabeledField(
                                    label: 'Image',
                                    icon: Icons.image_outlined,
                                    iconColor: const Color(0xFFF97316),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            OutlinedButton.icon(
                                              style: FilledButton.styleFrom(
                                                side: const BorderSide(
                                                  color: Color(0xFFF97316),
                                                  width: 1.4,
                                                ),
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                backgroundColor: const Color(0xFFF97316),
                                              ),
                                              onPressed: _submitting
                                                  ? null
                                                  : () async {
                                                final res = await _pickImageBytes();
                                                if (res != null) {
                                                  final (bytes, name) = res;
                                                  setState(() {
                                                    _imageBytes = bytes;
                                                    _imageName = name;
                                                  });
                                                }
                                              },
                                              icon: const Icon(
                                                Icons.file_upload_outlined,
                                                size: 18,
                                                color: Colors.white,
                                              ),
                                              label: const Text(
                                                'Choose Image',
                                                style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                  fontSize: 11,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                _imageName ?? 'No file selected',
                                                style: kCellStyle.copyWith(color: kHint, fontSize: 11),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            if (_imageBytes != null)
                                              IconButton(
                                                tooltip: 'Clear image',
                                                onPressed: _submitting
                                                    ? null
                                                    : () {
                                                  setState(() {
                                                    _imageBytes = null;
                                                    _imageName = null;
                                                  });
                                                },
                                                icon: const Icon(Icons.close_rounded, size: 18),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        if (_imageBytes != null)
                                          ClipRRect(
                                            borderRadius: BorderRadius.circular(10),
                                            child: Image.memory(
                                              _imageBytes!,
                                              width: 160,
                                              height: 100,
                                              fit: BoxFit.cover,
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Fields
                            Wrap(
                              spacing: 16,
                              runSpacing: 12,
                              children: [
                                SizedBox(
                                  width: colW,
                                  child: _Labeled(
                                    'Device Type',
                                    icon: Icons.category_outlined,
                                    iconColor: const Color(0xFF2563EB),
                                    TextFormField(
                                      cursorColor: Colors.black,
                                      controller: _deviceTypeCtrl,
                                      style: kText,
                                      decoration: _input('e.g. SNMP'),
                                      validator: (v) =>
                                      (v == null || v.trim().isEmpty) ? 'Enter Device Type' : null,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: colW,
                                  child: _Labeled(
                                    'Device Name',
                                    icon: Icons.badge_outlined,
                                    iconColor: const Color(0xFF7C3AED),
                                    TextFormField(
                                      cursorColor: Colors.black,
                                      controller: _deviceNameCtrl,
                                      style: kText,
                                      decoration: _input('e.g. UPS'),
                                      validator: (v) =>
                                      (v == null || v.trim().isEmpty) ? 'Enter Device Name' : null,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: colW,
                                  child: _Labeled(
                                    'Manufacturer',
                                    icon: Icons.factory_outlined,
                                    iconColor: const Color(0xFF16A34A),
                                    TextFormField(
                                      cursorColor: Colors.black,
                                      controller: _manufacturerCtrl,
                                      style: kText,
                                      decoration: _input('e.g. Honeywell'),
                                      validator: (v) => (v == null || v.trim().isEmpty)
                                          ? 'Enter Manufacturer'
                                          : null,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: colW,
                                  child: _Labeled(
                                    'Model No',
                                    icon: Icons.confirmation_number_outlined,
                                    iconColor: const Color(0xFFF59E0B),
                                    TextFormField(
                                      cursorColor: Colors.black,
                                      controller: _modelCtrl,
                                      style: kText,
                                      decoration: _input('e.g. HTM-90X'),
                                      validator: (v) =>
                                      (v == null || v.trim().isEmpty) ? 'Enter Model No' : null,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: colW,
                                  child: _Labeled(
                                    'IP Address',
                                    icon: Icons.language_outlined,
                                    iconColor: const Color(0xFF0EA5E9),
                                    TextFormField(
                                      cursorColor: Colors.black,
                                      controller: _ipCtrl,
                                      style: kText,
                                      decoration: _input('e.g. 192.168.1.25 (optional)'),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Components header
                            Row(
                              children: [
                                Row(
                                  children: const [
                                    Icon(Icons.extension_outlined, size: 18, color: Color(0xFF22C55E)),
                                    SizedBox(width: 6),
                                    Text(
                                      'Components',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF111827),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '${_components.length}',
                                    style: const TextStyle(
                                      fontSize: 10,
                                      color: Color(0xFFE6950A),
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                FilledButton.icon(
                                  onPressed: () => _openComponentPicker(context),
                                  icon: const Icon(Icons.add, size: 20, color: Colors.white),
                                  label: const Text(
                                    'Add Component',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF0EA5E9),
                                    side: const BorderSide(
                                      color: Color(0xFF0EA5E9),
                                      width: 1.4,
                                    ),
                                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),

                            // Components list
                            Column(
                              children: _components.asMap().entries.map((entry) {
                                final i = entry.key;
                                final d = entry.value;
                                return _ComponentCard(
                                  draft: d,
                                  onRemove: () => _removeComponentDraft(i),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 16),

                            // Footer buttons
                            Row(
                              children: [
                                const Spacer(),
                                TextButton(
                                  onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                    foregroundColor: const Color(0xFF6B7280),
                                  ),
                                  child: const Text(
                                    'Cancel',
                                    style: TextStyle(
                                      color: Color(0xFF111827),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    backgroundColor: const Color(0xFFF97316),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 11,
                                    ),
                                    elevation: 2,
                                  ),
                                  onPressed: _submitting
                                      ? null
                                      : () async {
                                    setState(() => _submitting = true);
                                    try {
                                      if (_imageBytes != null && _imageName != null) {
                                        await _uploadImageThenSubmit(
                                          _imageBytes!,
                                          _imageName!,
                                          Helper.userId,
                                        );
                                      } else {
                                        await _save();
                                      }
                                    } finally {
                                      if (mounted) {
                                        setState(() => _submitting = false);
                                      }
                                    }
                                  },
                                  icon: _submitting
                                      ? const SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                      : const Icon(Icons.save_outlined),
                                  label: const Text(
                                    'Save',
                                    style: TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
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

  InputDecoration _input(String hint) => InputDecoration(
    focusedBorder: const OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFF0EA5E9)),
      borderRadius: BorderRadius.all(Radius.circular(8)),
    ),
    hintText: hint,
    hintStyle: const TextStyle(color: Colors.blueGrey, fontSize: 11, fontWeight: FontWeight.bold),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );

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
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            if (smallDetail != null) ...[
              const SizedBox(height: 8),
              Text(smallDetail, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black38, fontSize: 12)),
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
                      backgroundColor: type == LoginDialogType.success
                          ? Colors.black
                          : (type == LoginDialogType.failed ? const Color(0xFFDC2626) : Colors.black),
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

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.child,
    this.icon,
    this.iconColor,
  });

  final String label;
  final Widget child;
  final IconData? icon;
  final Color? iconColor;

  static const double kFontSize = 12.0;
  static const kLabelStyle = TextStyle(
    fontSize: kFontSize,
    fontWeight: FontWeight.w800,
    color: Color(0xFF0F172A),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: iconColor ?? const Color(0xFFF97316)),
              const SizedBox(width: 6),
            ],
            Text(label, style: kLabelStyle),
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.child, {this.icon, this.iconColor});

  final String label;
  final Widget child;
  final IconData? icon;
  final Color? iconColor;

  static const kLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.bold,
    color: Color(0xFF0E0D0D),
  );

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: iconColor ?? const Color(0xFFF97316)),
            const SizedBox(width: 6),
          ],
          Text(label, style: kLabel),
        ],
      ),
      const SizedBox(height: 6),
      child,
    ]);
  }
}

class _CategoryPicker extends StatefulWidget {
  const _CategoryPicker({required this.initial, required this.onChanged});
  final Set<String> initial;
  final ValueChanged<Set<String>> onChanged;
  @override
  State<_CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<_CategoryPicker> {
  late Set<String> _selected;
  static const _options = ['Controller', 'Monitoring'];
  @override
  void initState() { super.initState(); _selected = {...widget.initial}; }
  void _toggle(String v) {
    setState(() {
      if (_selected.contains(v)) { _selected.remove(v); } else { _selected.add(v); }
    });
    widget.onChanged(_selected);
  }
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: _options.map((o) {
        final on = _selected.contains(o);
        return InkWell(
          onTap: () => _toggle(o),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: on ? const Color(0xFFEEF2FF) : Colors.white,
              border: Border.all(color: on ? const Color(0xFF0EA5E9) : const Color(0xFF0EA5E9)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(on ? Icons.check_circle : Icons.circle_outlined, size: 16,
                  color: on ? const Color(0xFF0EA5E9) : const Color(0xFF0EA5E9)),
              const SizedBox(width: 6),
              Text(o, style: const TextStyle(fontSize: 12.5)),
            ]),
          ),
        );
      }).toList(),
    );
  }
}

class _CompDraft {
  int? id;
  final TextEditingController name = TextEditingController();
  final TextEditingController unit = TextEditingController();
  final List<String> units = [];
  Uint8List? imageBytes; // local picked bytes or from API
  String? imageName;     // can be URL or server Id

  bool isValid() => name.text.trim().isNotEmpty;
}

class _ComponentCard extends StatefulWidget {
  const _ComponentCard({
    required this.draft,
    required this.onRemove,
    super.key,
  });

  final _CompDraft draft;
  final VoidCallback onRemove;

  @override
  State<_ComponentCard> createState() => _ComponentCardState();
}

class _ComponentCardState extends State<_ComponentCard> {
  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;

    final labelStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.bold,
      color: Colors.black,
    );

    final valueStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 12,
      color: const Color(0xFF111827),
    );

    final mutedStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 12,
      color: const Color(0xFF9CA3AF),
    );

    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Component Name
            Expanded(
              flex: 2,
              child: _DataCell(
                title: 'Component',
                labelStyle: labelStyle,
                child: Text(
                  draft.name.text.trim().isEmpty
                      ? '-'
                      : draft.name.text.trim(),
                  style: valueStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            // Sensor Unit
            Expanded(
              flex: 2,
              child: _DataCell(
                title: 'Sensor Unit',
                labelStyle: labelStyle,
                child: Text(
                  draft.unit.text.trim().isEmpty
                      ? '-'
                      : draft.unit.text.trim(),
                  style: valueStyle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            // Convert Units
            Expanded(
              flex: 3,
              child: _DataCell(
                title: 'Convert Units',
                labelStyle: labelStyle,
                child: draft.units.isEmpty
                    ? Text('-', style: mutedStyle)
                    : Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: draft.units.map((u) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: const Color(0xFFF97316),
                        ),
                      ),
                      child: Text(
                        u,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF374151),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Image thumbnail
            SizedBox(
              width: 80,
              child: _DataCell(
                title: 'Image',
                labelStyle: labelStyle,
                child: _buildImageThumb(),
              ),
            ),

            // Delete button
            IconButton(
              onPressed: widget.onRemove,
              tooltip: 'Remove component',
              icon: const Icon(
                Icons.delete_outline,
                color: Color(0xFFDC2626),
              ),
            ),
          ],
        ),
        Divider(color: Colors.grey.shade300,height: 1,thickness: 1.0)
      ],
    );
  }

  /// Builds the small image thumbnail cell.
  Widget _buildImageThumb() {
    final draft = widget.draft;

    return Builder(
      builder: (context) {
        // 1. Direct bytes available (already picked or loaded)
        if (draft.imageBytes != null) {
          return Image.memory(
            draft.imageBytes!,
            fit: BoxFit.cover,
          );
        }

        // 2. No info at all
        if (draft.imageName == null ||
            draft.imageName!.trim().isEmpty) {
          return const Icon(
            Icons.image_outlined,
            size: 26,
            color: Color(0xFF9CA3AF),
          );
        }

        final img = draft.imageName!.trim();

        // 3. It's a URL -> use network image directly
        if (img.startsWith('http://') || img.startsWith('https://')) {
          return Image.network(
            img,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(
              Icons.broken_image_outlined,
              size: 24,
              color: Color(0xFF9CA3AF),
            ),
          );
        }

        // 4. Treat as Id -> fetch bytes from server using helper
        return FutureBuilder<Uint8List?>(
          future: _getImageBytes(img),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 1.6),
                ),
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              return Image.memory(
                snapshot.data!,
                height: 50,
                width: 50,
              );
            }

            return const Icon(
              Icons.image_not_supported_outlined,
              size: 24,
              color: Color(0xFF9CA3AF),
            );
          },
        );
      },
    );
  }

  /// Fetch by image Id from your backend (Base64ImageHelper is your existing helper).
  Future<Uint8List?> _getImageBytes(String imageId) async {
    try {
      return await Base64ImageHelper.fetchImageBytesById(imageId);
    } catch (e) {
      debugPrint('Error fetching image for id $imageId: $e');
      return null;
    }
  }
}

class _DataCell extends StatelessWidget {
  const _DataCell({
    required this.title,
    required this.child,
    required this.labelStyle,
  });

  final String title;
  final Widget child;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: labelStyle?.copyWith(
            fontSize: 11.5,
            color: const Color(0xFF6B7280),
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}

class TrendConfigurationTab extends ConsumerStatefulWidget {

  final List<AdminCostComponent> components;

  const TrendConfigurationTab({
    super.key,
    required this.components,
  });

  @override
  ConsumerState<TrendConfigurationTab> createState() =>
      _TrendConfigurationTabState();
}

class _TrendConfigurationTabState extends ConsumerState<TrendConfigurationTab> {
  String _chartType = 'Line';
  final List<String> _chartTypes = const ['Line', 'Bar', 'Pie'];

  final Set<int> _selectedComponentIds = {}; // not used yet
  bool secureName = false;

  bool isSaving = false;

  int _configId = 0;
  bool _trendActive = true;

  @override
  Widget build(BuildContext context) {

    return SingleChildScrollView(
      padding: const EdgeInsets.only(right: 4, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Security',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'When enabled, client / device names will be masked or partially hidden on screens.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch.adaptive(
                value: secureName,
                activeColor: const Color(0xFF0EA5E9),
                onChanged: (val) {
                  setState(() => secureName = val);
                  // TODO: if security config must also be saved to API,
                  // extend TrendConfigModel or create another config call.
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Trend View Configuration',
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            value: _chartType,
            decoration: InputDecoration(
              labelText: 'Chart Type',
              isDense: true,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            items: _chartTypes
                .map(
                  (t) => DropdownMenuItem<String>(
                value: t,
                child: Text(t),
              ),
            )
                .toList(),
            onChanged: (v) {
              if (v == null) return;
              setState(() => _chartType = v);
            },
          ),

          const SizedBox(height: 24),

      Align(
        alignment: Alignment.centerRight,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF0EA5E9),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          onPressed: isSaving ? null : _saveTrendConfig,
          icon: isSaving
              ? const SizedBox(
            height: 16,
            width: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Icon(Icons.save_outlined, size: 18),
          label: Text(
            isSaving ? 'Saving...' : 'Save Trend Config',
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ),

      ],
      ),
    );
  }

  Future<void> _saveTrendConfig() async {
    setState(() => isSaving = true);

    try {
      final model = TrendConfigModel(
        configId: _configId, // existing or 0 for new
        configData: ConfigData(
          edgeId : Helper.currentEdgeDevId.toString(),
          chartType: _chartType,
        ),
        isActive: _trendActive,
      );

      // Call API through notifier
      final notifier = ref.read(SubscriptionAddNotifier.notifier);
      final result = await notifier.AddDeviceTrends(model);

      print("Trend Config ====${model}");

      if (!mounted) return;

      final r = result.toLowerCase();

      if (r.contains("wrong")) {
        Helper.showOverlayErrorMessage(
          context,
          "Please try again",
        );
      }
      else if (r.contains("successfully")) {
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: 'Trend Configuration Saved',
          message: '',
          primaryText: 'Continue',
          onPrimary: () {},
        );

        if (!mounted) return;

        // close dialog / return to parent view
        Navigator.of(context).pop(true);
      }
      else if (r.contains("already exists")) {
        Helper.showOverlayErrorMessage(
          context,
          "Trend configuration already exists",
        );
      }
      else {
        Helper.showOverlayErrorMessage(
          context,
          "Operation failed",
        );
      }
    } catch (e) {
      if (mounted) {
        Helper.showOverlayErrorMessage(context, "Error: $e");
      }
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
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
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration:
              BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: fg),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
            if (smallDetail != null) ...[
              const SizedBox(height: 8),
              Text(
                smallDetail,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black38,
                  fontSize: 12,
                ),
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
                        side:
                        const BorderSide(color: Color(0xFFE5E7EB)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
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
                          : Colors.black),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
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

class _EmptyIntegrators extends StatelessWidget {
  const _EmptyIntegrators({required this.isSearch, this.onRetry});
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
              const SizedBox(height: 80),
              Icon(Icons.group_off_outlined, size: 120, color: theme.colorScheme.onSurface.withOpacity(0.25)),
              const SizedBox(height: 16),
              Text(
                isSearch ? 'No matches found' : 'No Edge Device found',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isSearch ? 'Try a different keyword or clear the search.' : 'You haven’t added any Edge Device yet.',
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


