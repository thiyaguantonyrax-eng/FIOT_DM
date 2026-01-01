// vendor_devices_webdatatable.dart
//
// ✅ Complete CRUD implementation with View, Edit, Delete, and Toggle Status
// ✅ Uses your existing patterns and components
// ✅ All actions fully implemented

import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:fiotplatform_web/Presentation/Vendor/vendor_All_Product/edit_Vendor_Device_Dialog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../Helper/image_Helper.dart';
import '../../../Helper/Route_Helper.dart';
import '../../../Helper/helper.dart';
import '../../../Models/Engineer/vendors/vendor_Device_Model.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import '../../Helper/animated_Loading.dart';

// -----------------------------------------------------------------------------
// Breadcrumb
// -----------------------------------------------------------------------------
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

class VendorDevicesTableWebDataTable extends ConsumerStatefulWidget {
  const VendorDevicesTableWebDataTable({super.key});

  @override
  ConsumerState<VendorDevicesTableWebDataTable> createState() =>
      _VendorDevicesTableWebDataTableState();
}

class _VendorDevicesTableWebDataTableState
    extends ConsumerState<VendorDevicesTableWebDataTable> {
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
    const kCellStyle = TextStyle(fontSize: 13, color: Color(0xFF0F172A));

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
                children: [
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
                      'pk': _safePk(d, i),
                      'sno': i + 1,
                      'img': _getImg(d),
                      'vendorDeviceName': _getVendorDeviceName(d),
                      'productName': _getProductName(d),
                      'status': d, // for status badge
                      'raw': d, // for actions
                    };
                  },
                );

                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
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
                                                width: isMobile ? 170 : 360,
                                                height: 42,
                                                child: TextField(
                                                  controller: _searchCtrl,
                                                  style: const TextStyle(fontSize: 13, color: Colors.black),
                                                  decoration: InputDecoration(
                                                    prefixIcon: const Icon(Icons.search, color: Colors.black54),
                                                    hintText: "Search vendor device / product...",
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
                                          dataRowHeight: 60,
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
                                                label: _headerCell('IMAGE'),
                                                sortable: false,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.center,
                                                    child: SizedBox(
                                                      width: 90,
                                                      child: ImageIdCell(
                                                        imgId: (value ?? '').toString(),
                                                        size: 44,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (_) => '',
                                              ),
                                              WebDataColumn(
                                                name: 'vendorDeviceName',
                                                label: _headerCell('VENDOR DEVICE NAME'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 280,
                                                      child: Text(
                                                        (value ?? '-').toString(),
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
                                                label: _headerCell('PRODUCT NAME'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 260,
                                                      child: Text(
                                                        (value ?? '-').toString(),
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              // Status Column
                                              WebDataColumn(
                                                name: 'status',
                                                label: _headerCell('STATUS'),
                                                sortable: true,
                                                dataCell: (value) {
                                                  final device = value as VendorDevice;
                                                  final isActive = device.isActive;

                                                  return DataCell(
                                                    Align(
                                                      alignment: Alignment.centerLeft,
                                                      child: Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                                        decoration: BoxDecoration(
                                                          color: isActive
                                                              ? const Color(0xFF10B981).withOpacity(0.1)
                                                              : const Color(0xFFEF4444).withOpacity(0.1),
                                                          borderRadius: BorderRadius.circular(8),
                                                        ),
                                                        child: Text(
                                                          isActive ? 'Active' : 'Inactive',
                                                          style: TextStyle(
                                                            color: isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                                            fontWeight: FontWeight.w700,
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                                filterText: (v) {
                                                  final device = v as VendorDevice;
                                                  return device.isActive ? 'Active' : 'Inactive';
                                                },
                                              ),
                                              // Action Column
                                              WebDataColumn(
                                                name: 'raw',
                                                label: _headerCell('ACTION'),
                                                sortable: false,
                                                dataCell: (value) {
                                                  final device = value as VendorDevice;
                                                  return DataCell(
                                                    Align(
                                                      alignment: Alignment.centerLeft,
                                                      child: _actionCell(device),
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

  Widget _actionCell(VendorDevice device) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // View Details
        _iconButton(
          icon: LucideIcons.eye,
          tooltip: "View Details",
          color: const Color(0xFF0EA5E9),
          onPressed: () => _showDeviceDetails(context, device),
        ),
        const SizedBox(width: 8),

        // Edit
        // _iconButton(
        //   icon: LucideIcons.pencil,
        //   tooltip: "Edit",
        //   color: const Color(0xFFF59E0B),
        //   onPressed: () => _showEditDialog(context, device),
        // ),
        // const SizedBox(width: 8),
        //
        // // Toggle Status
        // // _iconButton(
        // //   icon: device.isActive ? LucideIcons.toggleRight : LucideIcons.toggleLeft,
        // //   tooltip: device.isActive ? "Deactivate" : "Activate",
        // //   color: device.isActive ? const Color(0xFF10B981) : const Color(0xFF6B7280),
        // //   onPressed: () => _toggleDeviceStatus(context, device),
        // // ),
        // // const SizedBox(width: 8),
        //
        // // Delete
        // _iconButton(
        //   icon: LucideIcons.trash2,
        //   tooltip: "Delete",
        //   color: const Color(0xFFEF4444),
        //   onPressed: () => _confirmDelete(context, device),
        // ),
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

  // ==================== ACTION HANDLERS ====================

  void _showDeviceDetails(BuildContext context, VendorDevice device) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Device Details',
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => VendorDeviceDetailsDialog(device: device),
      transitionBuilder: (context, anim, sec, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, VendorDevice device) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => EditVendorDeviceDialog(device: device),
    );

    if (result == true && mounted) {
      ref.invalidate(getAllVendorsDevices);
    }
  }

  void _toggleDeviceStatus(BuildContext context, VendorDevice device) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(
              device.isActive ? LucideIcons.toggleLeft : LucideIcons.toggleRight,
              color: device.isActive ? const Color(0xFFEF4444) : const Color(0xFF10B981),
            ),
            const SizedBox(width: 12),
            Text(device.isActive ? 'Deactivate Device?' : 'Activate Device?'),
          ],
        ),
        content: Text(
          'Are you sure you want to ${device.isActive ? 'deactivate' : 'activate'} '
              '"${device.vendorDeviceName}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: device.isActive ? const Color(0xFFEF4444) : const Color(0xFF10B981),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              Helper.showOverlayMessage(context, "Updating status...");

              try {
                await ref.read(toggleVendorDeviceStatusProvider({
                  'id': device.vendorDeviceId,
                  'isActive': !device.isActive,
                }).future);

                if (context.mounted) {
                  Helper.showOverlaySuccessMessage(context, 'Status updated successfully!');
                }
              } catch (e) {
                if (context.mounted) {
                  Helper.showOverlayErrorMessage(context, 'Failed to update status: $e');
                }
              }
            },
            child: Text(device.isActive ? 'Deactivate' : 'Activate'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, VendorDevice device) async {
    final confirm = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DeleteVendorDeviceDialog(device: device),
    );

    if (confirm == true && mounted) {
      ref.invalidate(getAllVendorsDevices);
    }
  }
}

// ==================== DETAIL DIALOG ====================


/// Modern Vendor Device Details Dialog
/// Matches the theme from vendor_device_details_view
class VendorDeviceDetailsDialog extends StatelessWidget {
  const VendorDeviceDetailsDialog({
    super.key,
    required this.device,
  });

  final VendorDevice device;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final isMobile = w < 1024;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Container(
        constraints: BoxConstraints(
          maxWidth: 900,
          maxHeight: MediaQuery.sizeOf(context).height * 0.9,
        ),
        decoration: BoxDecoration(
          color: const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 24,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Dark Header
            _buildHeader(context),

            // Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: isMobile
                    ? Column(
                  children: [
                    _buildLeftColumn(isMobile),
                    const SizedBox(height: 20),
                    _buildRightColumn(),
                  ],
                )
                    : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: _buildLeftColumn(isMobile)),
                    const SizedBox(width: 20),
                    Expanded(flex: 5, child: _buildRightColumn()),
                  ],
                ),
              ),
            ),

            // Footer
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    // Status color
    Color statusColor = device.isActive
        ? const Color(0xFF10B981)
        : const Color(0xFF6B7280);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: const BoxDecoration(
        color: Color(0xFF2D3748),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.devices_other_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.vendorDeviceName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  'Product: ${device.productName}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: statusColor,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  device.isActive ? Icons.check_circle : Icons.cancel,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Text(
                  device.isActive ? 'Active' : 'Inactive',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            tooltip: 'Close',
          ),
        ],
      ),
    );
  }

  Widget _buildLeftColumn(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Device Image
        if (device.img.isNotEmpty) ...[
          _buildCard(
            child: Center(
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                  color: const Color(0xFFF9FAFB),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ImageIdCell(imgId: device.img, size: 200),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Basic Information
        _buildSectionCard(
          title: 'Basic Information',
          icon: Icons.info_outline_rounded,
          child: Column(
            children: [
              _infoRow('Device ID', 'VD-${device.vendorDeviceId}'),
              _infoRow('Device Name', device.vendorDeviceName),
              _infoRow('Product Name', device.productName),
              _infoRow('Product Code', device.productCode),
              _infoRow('Edge ID', device.edgeId),
              _infoRow('Vendor ID', device.vendorId.toString()),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Creation Details
        _buildSectionCard(
          title: 'Creation Details',
          icon: Icons.calendar_today_rounded,
          child: Column(
            children: [
              _infoRow('Created By', device.createdBy),
              _infoRow('Created Date', _formatDate(device.createdDate)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRightColumn() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quick Stats
        _buildCard(
          child: Row(
            children: [
              Expanded(
                child: _buildStatChip(
                  icon: Icons.sensors_rounded,
                  label: 'Sensors',
                  value: device.sensors.length.toString(),
                  color: const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatChip(
                  icon: Icons.check_circle_outline_rounded,
                  label: 'Status',
                  value: device.isActive ? 'Active' : 'Inactive',
                  color: device.isActive ? const Color(0xFF10B981) : const Color(0xFF6B7280),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Sensors Section
        if (device.sensors.isNotEmpty)
          _buildSectionCard(
            title: 'Sensors (${device.sensors.length})',
            icon: Icons.sensors_rounded,
            child: Column(
              children: device.sensors.asMap().entries.map((entry) {
                final index = entry.key;
                final sensor = entry.value;
                return Container(
                  margin: EdgeInsets.only(
                    bottom: index < device.sensors.length - 1 ? 12 : 0,
                  ),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B82F6).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.memory_rounded,
                              color: Color(0xFF3B82F6),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              sensor.componentName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF111827),
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3B82F6).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '#${sensor.sequenceNo}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF3B82F6),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _sensorInfoItem(
                              'Sensor ID',
                              sensor.sensorId.toString(),
                            ),
                          ),
                          Expanded(
                            child: _sensorInfoItem(
                              'Unit',
                              sensor.unit,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          )
        else
          _buildCard(
            child: _emptyState('No sensors configured'),
          ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE5E7EB)),
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, size: 18),
            label: const Text('Close'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF374151),
              side: const BorderSide(color: Color(0xFFD1D5DB)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widgets

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(icon, size: 20, color: const Color(0xFF6B7280)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF111827),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE5E7EB)),
          Padding(
            padding: const EdgeInsets.all(18),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B7280),
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value.isEmpty ? 'N/A' : value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sensorInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF9CA3AF),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value.isEmpty ? 'N/A' : value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
      ],
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.folder_open_rounded,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(String date) {
    if (date.isEmpty) return 'N/A';
    try {
      final parsedDate = DateTime.parse(date);
      return DateFormat('dd MMM yyyy, hh:mm a').format(parsedDate);
    } catch (e) {
      return date;
    }
  }
}

// ==================== DELETE DIALOG ====================

class _DeleteVendorDeviceDialog extends ConsumerStatefulWidget {
  const _DeleteVendorDeviceDialog({required this.device});
  final VendorDevice device;

  @override
  ConsumerState<_DeleteVendorDeviceDialog> createState() => _DeleteVendorDeviceDialogState();
}

class _DeleteVendorDeviceDialogState extends ConsumerState<_DeleteVendorDeviceDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: const [
          Icon(Icons.delete_outline, color: Color(0xFFEF4444)),
          SizedBox(width: 12),
          Text('Delete Device?'),
        ],
      ),
      content: Text(
        'Are you sure you want to delete "${widget.device.vendorDeviceName}"? '
            'This action cannot be undone.',
      ),
      actionsPadding: const EdgeInsets.only(right: 16, bottom: 12),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel', style: TextStyle(fontSize: 12)),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFEF4444),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          onPressed: _isSubmitting ? null : _delete,
          child: _isSubmitting
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
          )
              : const Text('Delete'),
        ),
      ],
    );
  }

  Future<void> _delete() async {
    setState(() => _isSubmitting = true);
    try {
      await ref.read(deleteVendorDeviceProvider(widget.device.vendorDeviceId).future);

      if (!mounted) return;
      Navigator.of(context).pop(true);

      Helper.showOverlaySuccessMessage(context, 'Device deleted successfully!');
    } catch (e) {
      if (!mounted) return;
      Helper.showOverlayErrorMessage(context, 'Failed to delete: $e');
      Navigator.of(context).pop(false);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }
}

// ==================== DIALOG COMPONENTS ====================

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.title, this.subtitle});
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 24, 54, 20),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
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
                    fontWeight: FontWeight.w600,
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

class _QuickBadgesRow extends StatelessWidget {
  const _QuickBadgesRow({required this.device});
  final VendorDevice device;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      _MiniChip(
        icon: Icons.badge_outlined,
        label: 'ID: ${device.vendorDeviceId}',
      ),
      _MiniChip(
        icon: Icons.qr_code_2_rounded,
        label: device.productCode.isEmpty ? 'No Code' : device.productCode,
      ),
      _MiniChip(
        icon: device.isActive ? Icons.check_circle : Icons.cancel,
        label: device.isActive ? 'Active' : 'Inactive',
        color: device.isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
      ),
    ];

    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label, this.color});
  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? const Color(0xFF334155);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: chipColor),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: chipColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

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
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.children, required this.columns});

  final List<_InfoItem> children;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final double gap = 12;
    return LayoutBuilder(
      builder: (context, c) {
        final col = math.max(1, columns);
        final itemW = (c.maxWidth - (gap * (col - 1))) / col;

        return Wrap(
          spacing: gap,
          runSpacing: 10,
          children: children.map((it) {
            final span = math.max(1, math.min(col, it.span));
            final width = span == col ? c.maxWidth : (itemW * span) + gap * (span - 1);

            return SizedBox(
              width: width,
              child: _DetailRow(label: it.label, value: it.value),
            );
          }).toList(),
        );
      },
    );
  }
}

class _InfoItem {
  final String label;
  final String? value;
  final int span;
  const _InfoItem(this.label, this.value, {this.span = 1});
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final display = (value == null || value!.trim().isEmpty) ? '-' : value!.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.2,
            fontWeight: FontWeight.w700,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          display,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13.2,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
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
                  size: 120, color: theme.colorScheme.onSurface.withOpacity(0.25)),
              const SizedBox(height: 16),
              Text(
                isSearch ? 'No matches found' : 'No vendor devices found',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                  isSearch
                      ? 'Try a different keyword or clear the search.'
                      : 'You have not added any Vendor Devices yet.'
              ,style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.7)),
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

  if (imgStr.startsWith('http://') || imgStr.startsWith('https://')) {
    return null;
  }

  return await Base64ImageHelper.fetchImageBytesById(imgStr);
}

// -----------------------------------------------------------------------------
// Safe getters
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

String _safePk(dynamic device, int index) {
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

  return 'row_$index';
}