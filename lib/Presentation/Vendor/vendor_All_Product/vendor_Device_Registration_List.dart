import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../Models/Vendor/get_Vendor_Device_Model.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import '../../Engineer/Vendor/device_Vendor_Register.dart';

class DeviceApprovalTableScreen extends ConsumerStatefulWidget {
  const DeviceApprovalTableScreen({super.key});

  @override
  ConsumerState<DeviceApprovalTableScreen> createState() =>
      _DeviceApprovalTableScreenState();
}

class _DeviceApprovalTableScreenState
    extends ConsumerState<DeviceApprovalTableScreen> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _sortColumnName = 'deviceId';
  bool _sortAscending = true;
  List<String>? _filterTexts;
  List<String> _selectedRowKeys = [];
  int _rowsPerPage = 10;

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    // ✅ CHANGE THIS to your actual provider that returns DeviceApprovalRoot
    final asyncRoot = ref.watch(getAllVendorDevicesRegister);

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ===== Title row =====
            Row(
              children: [
                const Text(
                  'Vendor Device List',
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
                      label: "Vendor Device List",
                      icon: Icons.verified_rounded,
                      onTap: null,
                    ),
                    BreadcrumbItem(
                      label: "Dashboard",
                      icon: Icons.home_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Add button row
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: () async {
                    final result =
                    await showVendorDeviceRegisterDialog(context);
                    if (result != null && mounted) {
                      ref.invalidate(getAllVendorDevicesRegister);
                    }
                  },
                  child: Container(
                    height: 40,
                    width: 210,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0EA5E9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, color: Colors.white),
                        SizedBox(width: 6),
                        Text(
                          "Add Vendor Device",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Expanded(
              child: asyncRoot.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => _EmptyState(
                  title: "Failed to load",
                  subtitle: e.toString(),
                  icon: Icons.error_outline,
                  onRefresh: () => ref.invalidate(getAllVendorDevicesRegister),
                ),
                data: (root) {
                  final items = root.data;

                  if (items.isEmpty) {
                    return _EmptyState(
                      title: "No approvals found",
                      subtitle: "No device requests available.",
                      icon: Icons.devices_other_rounded,
                      onRefresh: () => ref.invalidate(getAllVendorDevicesRegister),
                    );
                  }

                  final rows = List<Map<String, dynamic>>.generate(items.length,
                          (i) {
                        final d = items[i];
                        return {
                          'sno': i + 1,
                          'deviceId': d.deviceId,
                          'deviceName': d.deviceName,
                          'model': d.model,
                          'manufacturer': d.manufacturer,
                          'version': d.version,
                          'status': d.status,
                          'requestedDate': d.requestedDate,
                          'flag': d.flag,
                          'isActive': d.isActive,
                          'action': d,
                        };
                      });

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final double tableWidth =
                      math.max(constraints.maxWidth, 1800);

                      return Scrollbar(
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
                                        width: isMobile ? 180 : 360,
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
                                            "Search device / model / manufacturer / status...",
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
                                                  : v.trim()
                                                  .split(RegExp(r"\s+"));
                                            });
                                          },
                                        ),
                                      ),
                                      const Spacer(),
                                      _miniButton(
                                        label: "Refresh",
                                        icon: Icons.refresh_rounded,
                                        onTap: () =>
                                            ref.invalidate(getAllVendorDevicesRegister),
                                      ),
                                    ],
                                  ),
                                  actions: const [],
                                  headingRowHeight: 40,
                                  dataRowHeight: 54,
                                  rowsPerPage: _rowsPerPage,
                                  source: WebDataTableSource(
                                    filterTexts: _filterTexts,
                                    primaryKeyName: 'deviceId',
                                    selectedRowKeys: _selectedRowKeys,
                                    columns: [
                                      WebDataColumn(
                                        name: 'sno',
                                        label: _headerCell(text: 'S.NO'),
                                        sortable: true,
                                        filterText: (_) => '',
                                        dataCell: (v) => DataCell(
                                          Text(
                                            v.toString(),
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w900),
                                          ),
                                        ),
                                      ),
                                      WebDataColumn(
                                        name: 'deviceName',
                                        label: _headerCell(text: 'DEVICE'),
                                        sortable: true,
                                        filterText: (v) => (v ?? '').toString(),
                                        dataCell: (v) => DataCell(
                                          SizedBox(
                                            width: 220,
                                            child: Text(
                                              (v ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                      ),
                                      WebDataColumn(
                                        name: 'model',
                                        label: _headerCell(text: 'MODEL'),
                                        sortable: true,
                                        filterText: (v) => (v ?? '').toString(),
                                        dataCell: (v) => DataCell(
                                          SizedBox(
                                            width: 170,
                                            child: Text(
                                              (v ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                      ),
                                      WebDataColumn(
                                        name: 'manufacturer',
                                        label:
                                        _headerCell(text: 'MANUFACTURER'),
                                        sortable: true,
                                        filterText: (v) => (v ?? '').toString(),
                                        dataCell: (v) => DataCell(
                                          SizedBox(
                                            width: 220,
                                            child: Text(
                                              (v ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                      ),
                                      WebDataColumn(
                                        name: 'version',
                                        label: _headerCell(text: 'VERSION'),
                                        sortable: true,
                                        filterText: (v) => (v ?? '').toString(),
                                        dataCell: (v) => DataCell(
                                          SizedBox(
                                            width: 120,
                                            child: Text(
                                              (v ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w800),
                                            ),
                                          ),
                                        ),
                                      ),
                                      WebDataColumn(
                                        name: 'status',
                                        label: _headerCell(text: 'STATUS'),
                                        sortable: true,
                                        filterText: (v) => (v ?? '').toString(),
                                        dataCell: (v) => DataCell(
                                          _statusPill((v ?? '').toString()),
                                        ),
                                      ),
                                      WebDataColumn(
                                        name: 'requestedDate',
                                        label:
                                        _headerCell(text: 'REQUESTED DATE'),
                                        sortable: true,
                                        filterText: (v) => (v ?? '').toString(),
                                        dataCell: (v) => DataCell(
                                          SizedBox(
                                            width: 180,
                                            child: Text(
                                              (v ?? '—').toString(),
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w700),
                                            ),
                                          ),
                                        ),
                                      ),
                                      /*WebDataColumn(
                                        name: 'flag',
                                        label: _headerCell(text: 'FLAG'),
                                        sortable: true,
                                        filterText: (v) => (v ?? '').toString(),
                                        dataCell: (v) => DataCell(
                                          SizedBox(
                                            width: 80,
                                            child: Text(
                                              (v ?? 0).toString(),
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.w900),
                                            ),
                                          ),
                                        ),
                                      ),*/
                                      /*WebDataColumn(
                                        name: 'isActive',
                                        label: _headerCell(text: 'ACTIVE'),
                                        sortable: true,
                                        filterText: (v) => (v ?? '').toString(),
                                        dataCell: (v) => DataCell(
                                          _boolPill(v == true),
                                        ),
                                      ),*/
                                      WebDataColumn(
                                        name: 'action',
                                        label: _headerCell(text: 'ACTION'),
                                        sortable: false,
                                        filterText: (_) => '',
                                        dataCell: (v) {
                                          final DeviceApprovalData d = v;
                                          return DataCell(
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                _iconButton(
                                                  icon: LucideIcons.eye,
                                                  tooltip: "View Details",
                                                  color: const Color(0xFF0EA5E9),
                                                  onPressed: () => _showDetails(context, d),
                                                ),
                                                const SizedBox(width: 10),
                                                _iconButton(
                                                  icon: LucideIcons.download,
                                                  tooltip: "Open Datasheet",
                                                  color: const Color(0xFF16A34A),
                                                  onPressed: () {
                                                    final url = d.datasheetURL;
                                                    if (url.trim().isEmpty) {
                                                      ScaffoldMessenger.of(context)
                                                          .showSnackBar(
                                                        const SnackBar(
                                                            content: Text(
                                                                "Datasheet URL not available")),
                                                      );
                                                      return;
                                                    }
                                                    _openUrlWeb(url);
                                                  },
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                    rows: rows,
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
      ),
    );
  }

  void _showDetails(BuildContext context, DeviceApprovalData d) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          width: 620,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                blurRadius: 30,
                offset: const Offset(0, 18),
                color: Colors.black.withOpacity(0.18),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Device Approval Details",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              _kv("Device ID", d.deviceId.toString()),
              _kv("Device Name", d.deviceName),
              _kv("Model", d.model),
              _kv("Manufacturer", d.manufacturer),
              _kv("Version", d.version),
              _kv("Status", d.status),
              _kv("Flag", d.flag.toString()),
              _kv("Requested", d.requestedDate),
              _kv("Reviewed By", d.reviewedBy),
              _kv("Approved By", d.approvedBy),
              _kv("Verified By", d.verifiedBy),
              _kv("Remarks", d.remarks),
              if (d.attachements != null) ...[
                _kv("Attachment", d.attachements!.fileName),
                _kv("Attachment URL", d.attachements!.fileURL),
              ],
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Close"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kv(String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(
              k,
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              v.isEmpty ? '—' : v,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF334155),
              ),
            ),
          ),
        ],
      ),
    );
  }

}

Widget _statusPill(String status) {
  final s = status.trim().toLowerCase();
  Color color;
  if (s.contains('approve')) {
    color = const Color(0xFF16A34A);
  } else if (s.contains('reject')) {
    color = const Color(0xFFEF4444);
  } else if (s.contains('verify')) {
    color = const Color(0xFF0EA5E9);
  } else if (s.contains('review')) {
    color = const Color(0xFFF59E0B);
  } else {
    color = const Color(0xFF64748B);
  }

  return Align(
    alignment: Alignment.centerLeft,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Text(
        status.isEmpty ? '—' : status,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    ),
  );
}

Widget _boolPill(bool v) {
  final color = v ? const Color(0xFF16A34A) : const Color(0xFFEF4444);
  final text = v ? "Yes" : "No";
  return Align(
    alignment: Alignment.centerLeft,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.22)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    ),
  );
}

Widget _headerCell({required String text}) {
  return Text(
    text,
    style: const TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w900,
      color: Color(0xFF0F172A),
    ),
  );
}

Widget _miniButton({
  required String label,
  required IconData icon,
  required VoidCallback onTap,
}) {
  return ElevatedButton.icon(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFFF1B04C),
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    onPressed: onTap,
    icon: Icon(icon, size: 18),
    label: Text(label, style: const TextStyle(fontWeight: FontWeight.w900)),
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

void _openUrlWeb(String url) {
   launchUrl(Uri.parse(url), mode: LaunchMode.inAppWebView);
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.title,
    required this.subtitle,
    required this.onRefresh,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final VoidCallback onRefresh;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 520,
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF0EA5E9).withOpacity(0.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, size: 36, color: const Color(0xFF0EA5E9)),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 42,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0EA5E9),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                ),
                onPressed: onRefresh,
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: const Text(
                  "Refresh",
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;

  const BreadcrumbItem({required this.label, this.onTap, this.icon});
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

