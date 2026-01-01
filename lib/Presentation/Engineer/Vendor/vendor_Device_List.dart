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
import '../../../Models/Engineer/vendors/vendor_Device_Model.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import '../../Vendor/vendor_All_Product/edit_Vendor_Device_Dialog.dart';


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
    const kCellStyle = TextStyle(fontSize: 13.0, color: Color(0xFF0F172A));

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    final asyncList = ref.watch(getAllVendorsDevices);

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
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
                final items = response.data;

                if (items.isEmpty) {
                  return const Center(
                    child: Text(
                      'No devices found',
                      style: TextStyle(color: Colors.grey),
                    ),
                  );
                }

                final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                  final d = items[i];

                  return {
                    'sno': i + 1,
                    'primaryKey': '${_getVendorDeviceName(d)}_${_getProductName(d)}_$i',
                    'image': _getImg(d),
                    'vendorDeviceName': _getVendorDeviceName(d),
                    'productName': _getProductName(d),
                    'status': d,
                    'action': d,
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
                                              hintText: "Search vendor/product...",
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
                                                borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 2),
                                              ),
                                            ),
                                            onChanged: (v) {
                                              setState(() {
                                                _filterTexts = v.trim().isEmpty ? null : v.trim().split(RegExp(r"\s+"));
                                              });
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        if (_filterTexts != null)
                                          TextButton.icon(
                                            onPressed: () {
                                              _searchCtrl.clear();
                                              setState(() => _filterTexts = null);
                                            },
                                            icon: const Icon(Icons.clear, size: 16),
                                            label: const Text('Clear', style: TextStyle(fontSize: 12)),
                                          ),
                                        const Spacer(),
                                      ],
                                    ),
                                    actions: const [],
                                    headingRowHeight: 40,
                                    dataRowHeight: 60,
                                    rowsPerPage: _rowsPerPage,
                                    source: WebDataTableSource(
                                      sortColumnName: _sortColumnName,
                                      sortAscending: _sortAscending,
                                      filterTexts: _filterTexts,
                                      primaryKeyName: 'primaryKey',
                                      selectedRowKeys: _selectedRowKeys,
                                      columns: [
                                        WebDataColumn(
                                          name: 'sno',
                                          label: _headerCell(text: 'S.NO'),
                                          sortable: false,
                                          dataCell: (value) => DataCell(
                                            Align(
                                              alignment: Alignment.center,
                                              child: Text(
                                                (value ?? '').toString(),
                                                style: const TextStyle(fontWeight: FontWeight.w700),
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
                                            final imgVal = (value ?? '').toString();
                                            return DataCell(
                                              Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 6),
                                                child: _ThumbSmart(imgValue: imgVal),
                                              ),
                                            );
                                          },
                                          filterText: (_) => '',
                                        ),
                                        WebDataColumn(
                                          name: 'vendorDeviceName',
                                          label: _headerCell(text: 'DEVICE NAME'),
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
                                          name: 'status',
                                          label: _headerCell(text: 'STATUS'),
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
                                        WebDataColumn(
                                          name: 'action',
                                          label: _headerCell(text: 'ACTION'),
                                          sortable: false,
                                          dataCell: (value) {
                                            final device = value as VendorDevice;
                                            return DataCell(
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    _iconButton(
                                                      icon: LucideIcons.eye,
                                                      tooltip: "View Details",
                                                      color: const Color(0xFF0EA5E9),
                                                      onPressed: () => _showDeviceDetails(context, device),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    _iconButton(
                                                      icon: LucideIcons.pencil,
                                                      tooltip: "Edit",
                                                      color: const Color(0xFFF59E0B),
                                                      onPressed: () => _showEditDialog(context, device),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    _iconButton(
                                                      icon: device.isActive ? LucideIcons.toggleRight : LucideIcons.toggleLeft,
                                                      tooltip: device.isActive ? "Deactivate" : "Activate",
                                                      color: device.isActive ? const Color(0xFF10B981) : const Color(0xFF6B7280),
                                                      onPressed: () => _toggleDeviceStatus(context, device),
                                                    ),
                                                    const SizedBox(width: 8),
                                                    _iconButton(
                                                      icon: LucideIcons.trash2,
                                                      tooltip: "Delete",
                                                      color: const Color(0xFFEF4444),
                                                      onPressed: () => _confirmDelete(context, device),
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

  void _showDeviceDetails(BuildContext context, VendorDevice device) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Device Details',
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => _VendorDeviceDetailsDialog(device: device),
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

class _VendorDeviceDetailsDialog extends StatelessWidget {
  const _VendorDeviceDetailsDialog({required this.device});

  final VendorDevice device;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final isMobile = w < 720;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          constraints: BoxConstraints(
            maxWidth: 860,
            maxHeight: MediaQuery.sizeOf(context).height * 0.86,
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
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogHeader(
                  title: device.vendorDeviceName,
                  subtitle: 'Product: ${device.productName}',
                ),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFFF8FAFC),
                                const Color(0xFFFFFFFF),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                      SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _QuickBadgesRow(device: device),
                            const SizedBox(height: 14),

                            if (device.img.isNotEmpty) ...[
                              Center(
                                child: Container(
                                  width: 160,
                                  height: 160,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16),
                                    child: _ThumbSmart(imgValue: device.img),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                            ],

                            _SectionCard(
                              title: 'Basic Information',
                              icon: Icons.info_outline_rounded,
                              child: _InfoGrid(
                                columns: isMobile ? 1 : 2,
                                children: [
                                  _InfoItem('Device ID', device.vendorDeviceId.toString()),
                                  _InfoItem('Device Name', device.vendorDeviceName),
                                  _InfoItem('Product Name', device.productName),
                                  _InfoItem('Product Code', device.productCode),
                                  _InfoItem('Edge ID', device.edgeId),
                                  _InfoItem('Vendor ID', device.vendorId.toString()),
                                  _InfoItem('Status', device.isActive ? 'Active' : 'Inactive'),
                                  _InfoItem('Created By', device.createdBy),
                                  _InfoItem('Created Date', device.createdDate, span: 2),
                                ],
                              ),
                            ),

                            if (device.sensors.isNotEmpty) ...[
                              const SizedBox(height: 12),
                              _SectionCard(
                                title: 'Sensors (${device.sensors.length})',
                                icon: Icons.sensors_rounded,
                                child: Column(
                                  children: device.sensors.map((sensor) {
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 10),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF8FAFC),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                      ),
                                      child: _InfoGrid(
                                        columns: isMobile ? 1 : 2,
                                        children: [
                                          _InfoItem('Sensor ID', sensor.sensorId.toString()),
                                          _InfoItem('Component', sensor.componentName),
                                          _InfoItem('Unit', sensor.unit),
                                          _InfoItem('Sequence', sensor.sequenceNo.toString()),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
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
      widget.imgValue.startsWith('http://') || widget.imgValue.startsWith('https://');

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