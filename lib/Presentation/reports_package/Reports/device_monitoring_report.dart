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

  Set<int> _selectedItems = {};
  bool _selectAll = false;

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
        _selectedItems.clear();
        _selectAll = false;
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
      if (_selectedItems.isEmpty || _selectedItems.contains(device['deviceId'])) {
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
        content: Text('Exported ${_selectedItems.isEmpty ? rows.length - 1 : _selectedItems.length} records'),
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
      return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFEF4444))));
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Color(0xFFEF4444)),
            const SizedBox(height: 16),
            Text('Error loading data', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A))),
            const SizedBox(height: 8),
            Text(_error!, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B))),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _fetchData, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white), child: const Text('Retry')),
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
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              _StatCard(title: 'Total Devices', value: total.toString(), icon: Icons.devices_outlined, color: const Color(0xFF64748B)),
              const SizedBox(width: 16),
              _StatCard(title: 'Live Devices', value: liveCount.toString(), icon: Icons.check_circle_outline, color: const Color(0xFF10B981)),
              const SizedBox(width: 16),
              _StatCard(title: 'Offline Devices', value: offlineCount.toString(), icon: Icons.cancel_outlined, color: const Color(0xFFEF4444)),
              const SizedBox(width: 16),
              _StatCard(title: 'Uptime', value: total > 0 ? '${((liveCount / total) * 100).toStringAsFixed(1)}%' : '0%', icon: Icons.trending_up, color: const Color(0xFF3B82F6)),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _exportToCSV,
                icon: const Icon(Icons.file_download, size: 20),
                label: Text(
                  _selectedItems.isEmpty ? 'Export All' : 'Export Selected (${_selectedItems.length})',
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
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
          child: TabBar(
            controller: _statusTabController,
            labelColor: const Color(0xFFEF4444),
            unselectedLabelColor: const Color(0xFF64748B),
            indicator: const BoxDecoration(),
            labelStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w700),
            onTap: (_) {
              setState(() {
                _selectedItems.clear();
                _selectAll = false;
              });
            },
            tabs: [
              _buildTab('Live Devices', liveCount, const Color(0xFF10B981)),
              _buildTab('Offline Devices', offlineCount, const Color(0xFFEF4444)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: TabBarView(
              controller: _statusTabController,
              children: [
                _DeviceTable(
                  devices: liveDevices,
                  isLive: true,
                  selectedItems: _selectedItems,
                  selectAll: _selectAll,
                  onSelectAll: (val) {
                    setState(() {
                      _selectAll = val ?? false;
                      if (_selectAll) {
                        _selectedItems.addAll(liveDevices.map((e) => e['deviceId'] as int));
                      } else {
                        _selectedItems.clear();
                      }
                    });
                  },
                  onSelectItem: (id, val) {
                    setState(() {
                      if (val ?? false) {
                        _selectedItems.add(id);
                      } else {
                        _selectedItems.remove(id);
                      }
                      _selectAll = _selectedItems.length == liveDevices.length;
                    });
                  },
                ),
                _DeviceTable(
                  devices: offlineDevices,
                  isLive: false,
                  selectedItems: _selectedItems,
                  selectAll: _selectAll,
                  onSelectAll: (val) {
                    setState(() {
                      _selectAll = val ?? false;
                      if (_selectAll) {
                        _selectedItems.addAll(offlineDevices.map((e) => e['deviceId'] as int));
                      } else {
                        _selectedItems.clear();
                      }
                    });
                  },
                  onSelectItem: (id, val) {
                    setState(() {
                      if (val ?? false) {
                        _selectedItems.add(id);
                      } else {
                        _selectedItems.remove(id);
                      }
                      _selectAll = _selectedItems.length == offlineDevices.length;
                    });
                  },
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildTab(String title, int count, Color color) {
    return Tab(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 8),
            Text(title),
            const SizedBox(width: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)), child: Text(count.toString(), style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white))),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  const _StatCard({required this.title, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
        child: Row(
          children: [
            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: color, size: 24)),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B), fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value, style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceTable extends StatelessWidget {
  final List devices;
  final bool isLive;
  final Set<int> selectedItems;
  final bool selectAll;
  final ValueChanged<bool?> onSelectAll;
  final void Function(int, bool?) onSelectItem;

  const _DeviceTable({
    required this.devices,
    required this.isLive,
    required this.selectedItems,
    required this.selectAll,
    required this.onSelectAll,
    required this.onSelectItem,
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
              SizedBox(width: 50, child: Checkbox(value: selectAll, onChanged: onSelectAll, activeColor: statusColor)),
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
            final deviceId = device['deviceId'] as int;
            return _DeviceRow(
              device: device,
              statusColor: statusColor,
              statusText: statusText,
              isEven: index % 2 == 0,
              isSelected: selectedItems.contains(deviceId),
              onSelect: (val) => onSelectItem(deviceId, val),
            );
          }),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
          child: Row(
            children: [
              if (selectedItems.isNotEmpty)
                Text('${selectedItems.length} selected', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: statusColor)),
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
  final bool isSelected;
  final ValueChanged<bool?> onSelect;

  const _DeviceRow({
    required this.device,
    required this.statusColor,
    required this.statusText,
    required this.isEven,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isSelected ? statusColor.withOpacity(0.05) : (isEven ? const Color(0xFFF8FAFC) : Colors.white),
        border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          SizedBox(width: 50, child: Checkbox(value: isSelected, onChanged: onSelect, activeColor: statusColor)),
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
        decoration: BoxDecoration(color: isActive ? const Color(0xFFEF4444) : Colors.transparent, borderRadius: BorderRadius.circular(6)),
        child: Text(number, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isActive ? Colors.white : const Color(0xFF64748B))),
      ),
    );
  }
}