import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:csv/csv.dart';
import 'dart:html' as html;
import '../../../Services/api_service.dart';
import '../../../Helper/helper.dart';

class DeviceRegistrationReport extends ConsumerStatefulWidget {
  const DeviceRegistrationReport({super.key});

  @override
  ConsumerState<DeviceRegistrationReport> createState() =>
      _DeviceRegistrationReportState();
}

class _DeviceRegistrationReportState
    extends ConsumerState<DeviceRegistrationReport>
    with TickerProviderStateMixin {
  late TabController _statusTabController;
  bool _isLoading = true;
  Map<String, dynamic>? _reportData;
  String? _error;

  int _hoveredTabIndex = -1;

  @override
  void initState() {
    super.initState();
    _statusTabController = TabController(length: 0, vsync: this);
    _fetchData();
  }

  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final apiService = ref.read(apiProvider);
      final vendorId = int.tryParse(Helper.userId ?? '2') ?? 2;

      final response = await apiService.getDeviceRegistrationStatusReport(
        vendorId: vendorId,
      );

      final groups = response.data.groups;

      setState(() {
        _reportData = {
          'total': response.data.total,
          'vendorId': response.data.vendorId,
          'groups': groups.map((g) => {
            'status': g.status,
            'count': g.count,
            'items': g.items.map((item) => {
              'DeviceId': item.deviceId,
              'DeviceName': item.deviceName,
              'Model': item.model,
              'Manufacturer': item.manufacturer,
              'Version': item.version,
              'DatasheetURL': item.datasheetURL,
              'RequestedDate': item.requestedDate,
              'Status': item.status,
              'Remarks': item.remarks,
              'IsActive': item.isActive,
            }).toList(),
          }).toList(),
        };
        _isLoading = false;
        if (_statusTabController.length > 0) {
          _statusTabController.dispose();
        }
        _statusTabController = TabController(
          length: groups.length,
          vsync: this,
        );
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _exportToCSV() {
    if (_reportData == null) return;

    final groups = _reportData!['groups'] as List;
    List<List<dynamic>> rows = [];

    rows.add([
      'Device Name',
      'Model',
      'Manufacturer',
      'Version',
      'Requested Date',
      'Status',
      'Remarks'
    ]);

    for (var group in groups) {
      final items = group['items'] as List;
      for (var item in items) {
        rows.add([
          item['DeviceName'] ?? 'N/A',
          item['Model'] ?? 'N/A',
          item['Manufacturer'] ?? 'N/A',
          item['Version'] ?? 'N/A',
          item['RequestedDate'] ?? 'N/A',
          item['Status'] ?? 'N/A',
          item['Remarks'] ?? 'N/A',
        ]);
      }
    }

    String csv = const ListToCsvConverter().convert(rows);
    final bytes = utf8.encode(csv);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', 'device_registration_report_${DateTime.now().millisecondsSinceEpoch}.csv')
      ..click();
    html.Url.revokeObjectUrl(url);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported ${rows.length - 1} records'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  @override
  void dispose() {
    _statusTabController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'approved':
        return const Color(0xFF10B981);
      case 'rejected':
        return const Color(0xFFEF4444);
      case 'verified':
        return const Color(0xFF3B82F6);
      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6)),
        ),
      );
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Color(0xFFEF4444)),
            const SizedBox(height: 16),
            Text(
              'Error loading data',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _error!,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _fetchData,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final groups = _reportData!['groups'] as List;
    final total = _reportData!['total'];

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0))
          ),
          child: Row(
            children: [
              // Total Devices Section
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.devices, color: Color(0xFF3B82F6), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Total Devices: ',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                    Text(
                      total.toString(),
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF3B82F6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              // Tabs
              Expanded(
                child: MouseRegion(
                  child: TabBar(
                    controller: _statusTabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelColor: const Color(0xFF3B82F6),
                    unselectedLabelColor: const Color(0xFF64748B),
                    indicator: const UnderlineTabIndicator(
                      borderSide: BorderSide(color: Color(0xFF3B82F6), width: 3),
                      insets: EdgeInsets.symmetric(horizontal: 16),
                    ),
                    labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
                    tabs: List.generate(groups.length, (index) {
                      final group = groups[index];
                      final status = group['status'];
                      final count = group['count'];
                      final isSelected = _statusTabController.index == index;
                      final isHovered = _hoveredTabIndex == index;
                      return MouseRegion(
                        onEnter: (_) => setState(() => _hoveredTabIndex = index),
                        onExit: (_) => setState(() => _hoveredTabIndex = -1),
                        child: Tab(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              // 👇 ONLY hover background
                              color: isHovered
                                  ? const Color(0xFF3B82F6).withOpacity(0.12)
                                  : Colors.transparent,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  status,
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: _getStatusColor(status),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    count.toString(),
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );


                      // return MouseRegion(
                      //   onEnter: (_) => setState(() => _hoveredTabIndex = index),
                      //   onExit: (_) => setState(() => _hoveredTabIndex = -1),
                      //   child: Tab(
                      //     child: Container(
                      //       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      //
                      //       // 👇 Background ONLY on hover
                      //       decoration: BoxDecoration(
                      //         color: isHovered
                      //             ? const Color(0xFF3B82F6).withOpacity(0.1) // hover full color
                      //             : Colors.transparent,
                      //
                      //         // 👇 Underline ONLY when selected
                      //         border: Border(
                      //           bottom: BorderSide(
                      //             color: isSelected
                      //                 ? const Color(0xFF3B82F6)
                      //                 : Colors.transparent,
                      //             width: 2,
                      //           ),
                      //         ),
                      //       ),
                      //
                      //       child: Row(
                      //         mainAxisSize: MainAxisSize.min,
                      //         children: [
                      //           Text(
                      //             status,
                      //             style: GoogleFonts.inter(
                      //               fontWeight: FontWeight.w600,
                      //               color: isSelected
                      //                   ? const Color(0xFF3B82F6)
                      //                   : Colors.black,
                      //             ),
                      //           ),
                      //           const SizedBox(width: 8),
                      //           Container(
                      //             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      //             decoration: BoxDecoration(
                      //               color: _getStatusColor(status),
                      //               borderRadius: BorderRadius.circular(12),
                      //             ),
                      //             child: Text(
                      //               count.toString(),
                      //               style: GoogleFonts.inter(
                      //                 fontSize: 12,
                      //                 fontWeight: FontWeight.w700,
                      //                 color: Colors.white,
                      //               ),
                      //             ),
                      //           ),
                      //         ],
                      //       ),
                      //     ),
                      //   ),
                      // );

                    }),
                  ),
                ),
              ),
              const SizedBox(width: 24),
              // Export Button
              ElevatedButton.icon(
                onPressed: _exportToCSV,
                icon: const Icon(Icons.file_download, size: 20),
                label: Text(
                  'Export All',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  elevation: 0,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: TabBarView(
              controller: _statusTabController,
              children: groups.map((group) {
                final items = group['items'] as List;
                return _DeviceTable(
                  items: items,
                  status: group['status'],
                  statusColor: _getStatusColor(group['status']),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _DeviceTable extends StatelessWidget {
  final List items;
  final String status;
  final Color statusColor;

  const _DeviceTable({
    required this.items,
    required this.status,
    required this.statusColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0)))),
          child: Row(
            children: [
              _HeaderCell('Device Name', flex: 2),
              _HeaderCell('Model', flex: 2),
              _HeaderCell('Manufacturer', flex: 2),
              _HeaderCell('Version', flex: 1),
              _HeaderCell('Requested Date', flex: 2),
              _HeaderCell('Status', flex: 1),
              _HeaderCell('Remarks', flex: 2),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400), const SizedBox(height: 12), Text('No devices with $status status', style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B)))]))
              : ListView.builder(itemCount: items.length, itemBuilder: (context, index) {
            final item = items[index];
            return _DeviceRow(
              item: item,
              statusColor: statusColor,
              isEven: index % 2 == 0,
            );
          }),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
          child: Row(
            children: [
              const Spacer(),
              Text('1 of 1 pages', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B))),
              const SizedBox(width: 16),
              _PaginationButton(icon: Icons.first_page, onTap: () {}),
              _PaginationButton(icon: Icons.chevron_left, onTap: () {}),
              _PageNumber(number: '1', isActive: true, onTap: () {}),
              _PaginationButton(icon: Icons.chevron_right, onTap: () {}),
              _PaginationButton(icon: Icons.last_page, onTap: () {}),
            ],
          ),
        ),
      ],
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final int flex;
  const _HeaderCell(this.text, {this.flex = 1});

  @override
  Widget build(BuildContext context) => Expanded(flex: flex, child: Text(text, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: const Color(0xFF0F172A))));
}

class _DeviceRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final Color statusColor;
  final bool isEven;

  const _DeviceRow({
    required this.item,
    required this.statusColor,
    required this.isEven,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isEven ? const Color(0xFFF8FAFC) : Colors.white,
        border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          _DataCell(item['DeviceName'] ?? 'N/A', flex: 2),
          _DataCell(item['Model'] ?? 'N/A', flex: 2),
          _DataCell(item['Manufacturer'] ?? 'N/A', flex: 2),
          _DataCell(item['Version'] ?? 'N/A', flex: 1),
          _DataCell(item['RequestedDate'] ?? 'N/A', flex: 2),
          Expanded(flex: 1, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(999)), child: Text(item['Status'] ?? 'N/A', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: statusColor)))),
          _DataCell(item['Remarks'] ?? 'N/A', flex: 2),
        ],
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  final String text;
  final int flex;
  const _DataCell(this.text, {this.flex = 1});

  @override
  Widget build(BuildContext context) => Expanded(flex: flex, child: Text(text, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w500), maxLines: 2, overflow: TextOverflow.ellipsis));
}

class _PaginationButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _PaginationButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => IconButton(onPressed: onTap, icon: Icon(icon, size: 20), color: const Color(0xFF64748B), padding: EdgeInsets.zero, constraints: const BoxConstraints(minWidth: 32, minHeight: 32));
}

class _PageNumber extends StatelessWidget {
  final String number;
  final bool isActive;
  final VoidCallback onTap;
  const _PageNumber({required this.number, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        width: 32,
        height: 32,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: isActive ? const Color(0xFF3B82F6) : Colors.transparent, borderRadius: BorderRadius.circular(6)),
        child: Text(number, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isActive ? Colors.white : const Color(0xFF64748B))),
      ),
    );
  }
}