import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:csv/csv.dart';
import 'dart:html' as html;
import '../../../Services/api_service.dart';
import '../../../Helper/helper.dart';

class DeviceMonitoringReport extends ConsumerStatefulWidget {
  const DeviceMonitoringReport({super.key});

  @override
  ConsumerState<DeviceMonitoringReport> createState() => _DeviceMonitoringReportState();
}

class _DeviceMonitoringReportState extends ConsumerState<DeviceMonitoringReport>
    with SingleTickerProviderStateMixin {
  late TabController _statusTabController;
  bool _isLoading = true;
  Map<String, dynamic>? _reportData;
  String? _error;

  int _hoveredTabIndex = -1;

  @override
  void initState() {
    super.initState();
    _statusTabController = TabController(length: 2, vsync: this);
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

      final response = await apiService.getDeviceLiveReport(
        vendorId: vendorId,
      );

      setState(() {
        _reportData = {
          'total': response.data.total,
          'liveCount': response.data.liveCount,
          'offlineCount': response.data.offlineCount,
          'liveDevices': response.data.liveDevices.map((device) => {
            'deviceId': device.deviceId,
            'deviceName': device.deviceName,
            'edgeId': device.edgeId,
            'productName': device.productName,
            'productCode': device.productCode,
            'macId': device.macId,
            'ipAddress': device.ipAddress,
            'isLive': device.isLive,
            'lastCommunicationOn': device.lastCommunicationOn,
          }).toList(),
          'offlineDevices': response.data.offlineDevices.map((device) => {
            'deviceId': device.deviceId,
            'deviceName': device.deviceName,
            'edgeId': device.edgeId,
            'productName': device.productName,
            'productCode': device.productCode,
            'macId': device.macId,
            'ipAddress': device.ipAddress,
            'isLive': device.isLive,
            'lastCommunicationOn': device.lastCommunicationOn,
          }).toList(),
        };
        _isLoading = false;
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

    List<List<dynamic>> rows = [];
    rows.add(['Status', 'Device Name', 'Product Name', 'Product Code', 'MAC Address', 'IP Address', 'Last Communication']);

    final currentTab = _statusTabController.index;
    List devices = currentTab == 0 ? _reportData!['liveDevices'] as List : _reportData!['offlineDevices'] as List;

    for (var device in devices) {
      rows.add([
        device['isLive'] == true ? 'Live' : 'Offline',
        device['deviceName'] ?? 'N/A',
        device['productName'] ?? 'N/A',
        device['productCode'] ?? 'N/A',
        device['macId'] ?? 'N/A',
        device['ipAddress'] ?? 'N/A',
        device['lastCommunicationOn'] ?? 'N/A',
      ]);
    }

    String csv = const ListToCsvConverter().convert(rows);
    final bytes = utf8.encode(csv);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', 'device_monitoring_report_${DateTime.now().millisecondsSinceEpoch}.csv')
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

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF3B82F6))));
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Color(0xFF3B82F6)),
            const SizedBox(height: 16),
            Text('Error loading data', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A))),
            const SizedBox(height: 8),
            Text(_error!, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B))),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _fetchData, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF3B82F6), foregroundColor: Colors.white), child: const Text('Retry')),
          ],
        ),
      );
    }

    final total = _reportData!['total'];
    final liveCount = _reportData!['liveCount'];
    final offlineCount = _reportData!['offlineCount'];
    final liveDevices = _reportData!['liveDevices'] as List;
    final offlineDevices = _reportData!['offlineDevices'] as List;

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
              // Total Devices
              Row(
                children: [
                  const Icon(Icons.devices_outlined, color: Color(0xFF64748B), size: 20),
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
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
              // const SizedBox(width: 32),
              // // Live Devices
              // Row(
              //   children: [
              //     Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF10B981), shape: BoxShape.circle)),
              //     const SizedBox(width: 8),
              //     Text(
              //       'Live Devices: ',
              //       style: GoogleFonts.inter(
              //         fontSize: 14,
              //         fontWeight: FontWeight.w600,
              //         color: const Color(0xFF64748B),
              //       ),
              //     ),
              //     Text(
              //       liveCount.toString(),
              //       style: GoogleFonts.inter(
              //         fontSize: 18,
              //         fontWeight: FontWeight.w800,
              //         color: const Color(0xFF10B981),
              //       ),
              //     ),
              //   ],
              // ),
              const SizedBox(width: 2),
              // Tabs
              Expanded(
                child: TabBar(
                  controller: _statusTabController,
                  isScrollable: true, // 👈 enables left alignment
                  padding: EdgeInsets.zero, // removes center padding
                  labelPadding: const EdgeInsets.only(right: 24), // spacing between tabs

                  labelColor: const Color(0xFF3B82F6),
                  unselectedLabelColor: const Color(0xFF64748B),

                  indicator: const UnderlineTabIndicator(
                    borderSide: BorderSide(color: Color(0xFF3B82F6), width: 3),
                    insets: EdgeInsets.symmetric(horizontal: 8),
                  ),

                  labelStyle: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),

                  tabs: [
                    _buildTab('Live Devices', liveCount, const Color(0xFF3B82F6), 0),
                    _buildTab('Offline Devices', offlineCount, const Color(0xFF3B82F6), 1),
                  ],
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
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: TabBarView(
              controller: _statusTabController,
              children: [
                _DeviceTable(devices: liveDevices, isLive: true),
                _DeviceTable(devices: offlineDevices, isLive: false),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildTab(String title, int count, Color color, int index) {
    final isSelected = _statusTabController.index == index;
    final isHovered = _hoveredTabIndex == index;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredTabIndex = index),
      onExit: (_) => setState(() => _hoveredTabIndex = -1),
      child: Tab(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: isHovered ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      color: isHovered ? Colors.white : color,
                      shape: BoxShape.circle
                  )
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isHovered ? Colors.white : (isSelected ? const Color(0xFF3B82F6) : const Color(0xFF64748B)),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                      color: isHovered ? Colors.white.withOpacity(0.3) : color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12)
                  ),
                  child: Text(
                      count.toString(),
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: isHovered ? Colors.white : color,
                      )
                  )
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceTable extends StatelessWidget {
  final List devices;
  final bool isLive;

  const _DeviceTable({
    required this.devices,
    required this.isLive,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isLive ? const Color(0xFF10B981) : const Color(0xFFEF4444);
    final statusText = isLive ? 'Live' : 'Offline';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0)))),
          child: Row(
            children: [
              _HeaderCell('Status', flex: 1),
              _HeaderCell('Device Name', flex: 2),
              _HeaderCell('Product Name', flex: 2),
              _HeaderCell('Product Code', flex: 2),
              _HeaderCell('MAC Address', flex: 2),
              _HeaderCell('IP Address', flex: 2),
              _HeaderCell('Last Communication', flex: 2),
            ],
          ),
        ),
        Expanded(
          child: devices.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(isLive ? Icons.check_circle_outline : Icons.cancel_outlined, size: 48, color: Colors.grey.shade400), const SizedBox(height: 12), Text('No $statusText devices', style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B)))]))
              : ListView.builder(itemCount: devices.length, itemBuilder: (context, index) {
            final device = devices[index];
            return _DeviceRow(
              device: device,
              statusColor: statusColor,
              statusText: statusText,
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
  final Map<String, dynamic> device;
  final Color statusColor;
  final String statusText;
  final bool isEven;

  const _DeviceRow({
    required this.device,
    required this.statusColor,
    required this.statusText,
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
          Expanded(flex: 1, child: Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: statusColor, shape: BoxShape.circle)), const SizedBox(width: 8), Expanded(child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(999)), child: Text(statusText, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: statusColor))))])),
          _DataCell(device['deviceName'] ?? 'N/A', flex: 2),
          _DataCell(device['productName'] ?? 'N/A', flex: 2),
          _DataCell(device['productCode'] ?? 'N/A', flex: 2),
          _DataCell(device['macId'] ?? 'N/A', flex: 2),
          _DataCell(device['ipAddress'] ?? 'N/A', flex: 2),
          _DataCell(device['lastCommunicationOn'] ?? 'N/A', flex: 2),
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