import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:csv/csv.dart';
import 'dart:html' as html;
import '../../../Services/api_service.dart';
import '../../../Helper/helper.dart';

class StockReport extends ConsumerStatefulWidget {
  const StockReport({super.key});

  @override
  ConsumerState<StockReport> createState() => _StockReportState();
}

class _StockReportState extends ConsumerState<StockReport>
    with SingleTickerProviderStateMixin {
  late TabController _stockTabController;
  bool _isLoading = true;
  Map<String, dynamic>? _reportData;
  String? _error;

  Set<int> _selectedItems = {};
  bool _selectAll = false;

  @override
  void initState() {
    super.initState();
    _stockTabController = TabController(length: 4, vsync: this);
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

      final response = await apiService.getStockReport(
        vendorId: vendorId,
      );

      setState(() {
        _reportData = {
          'summary': {
            'totalProducts': response.data.summary.totalProducts,
            'availableStockCount': response.data.summary.availableStockCount,
            'lowStockCount': response.data.summary.lowStockCount,
            'outOfStockCount': response.data.summary.outOfStockCount,
            'totalQuantity': response.data.summary.totalQuantity,
          },
          'availableStock': response.data.availableStock.map((item) => {
            'edgeId': item.edgeId,
            'productId': item.productId,
            'productGroupName': item.productGroupName,
            'productName': item.productName,
            'partNo': item.partNo,
            'productCode': item.productCode,
            'manufacturer': item.manufacturer,
            'quantity': item.quantity,
            'minStockQuantity': item.minStockQuantity,
            'isLowStock': item.isLowStock,
            'isAvailable': item.isAvailable,
          }).toList(),
          'lowStock': response.data.lowStock.map((item) => {
            'edgeId': item.edgeId,
            'productName': item.productName,
            'partNo': item.partNo,
            'productCode': item.productCode,
            'manufacturer': item.manufacturer,
            'quantity': item.quantity,
            'minStockQuantity': item.minStockQuantity,
            'isLowStock': item.isLowStock,
            'isAvailable': item.isAvailable,
          }).toList(),
          'outOfStock': response.data.outOfStock.map((item) => {
            'edgeId': item.edgeId,
            'productName': item.productName,
            'partNo': item.partNo,
            'productCode': item.productCode,
            'manufacturer': item.manufacturer,
            'quantity': item.quantity,
            'minStockQuantity': item.minStockQuantity,
            'isLowStock': item.isLowStock,
            'isAvailable': item.isAvailable,
          }).toList(),
          'allStock': response.data.allStock.map((item) => {
            'edgeId': item.edgeId,
            'productName': item.productName,
            'partNo': item.partNo,
            'productCode': item.productCode,
            'manufacturer': item.manufacturer,
            'quantity': item.quantity,
            'minStockQuantity': item.minStockQuantity,
            'isLowStock': item.isLowStock,
            'isAvailable': item.isAvailable,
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
    rows.add(['Product Name', 'Part No', 'Product Code', 'Manufacturer', 'Quantity', 'Min Stock', 'Status']);

    final currentTab = _stockTabController.index;
    List items = [];

    switch (currentTab) {
      case 0:
        items = _reportData!['allStock'] as List;
        break;
      case 1:
        items = _reportData!['availableStock'] as List;
        break;
      case 2:
        items = _reportData!['lowStock'] as List;
        break;
      case 3:
        items = _reportData!['outOfStock'] as List;
        break;
    }

    for (var item in items) {
      if (_selectedItems.isEmpty || _selectedItems.contains(item['edgeId'])) {
        String status = 'In Stock';
        if (item['isAvailable'] == false) status = 'Out of Stock';
        else if (item['isLowStock'] == true) status = 'Low Stock';

        rows.add([
          item['productName'] ?? 'N/A',
          item['partNo'] ?? 'N/A',
          item['productCode'] ?? 'N/A',
          item['manufacturer'] ?? 'N/A',
          item['quantity']?.toString() ?? '0',
          item['minStockQuantity']?.toString() ?? '0',
          status,
        ]);
      }
    }

    String csv = const ListToCsvConverter().convert(rows);
    final bytes = utf8.encode(csv);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', 'stock_report_${DateTime.now().millisecondsSinceEpoch}.csv')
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
    _stockTabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF59E0B))));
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
            ElevatedButton(onPressed: _fetchData, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.white), child: const Text('Retry')),
          ],
        ),
      );
    }

    final summary = _reportData!['summary'];
    final availableStock = _reportData!['availableStock'] as List;
    final lowStock = _reportData!['lowStock'] as List;
    final outOfStock = _reportData!['outOfStock'] as List;
    final allStock = _reportData!['allStock'] as List;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              _StatCard(title: 'Total Products', value: summary['totalProducts'].toString(), icon: Icons.inventory_2_outlined, color: const Color(0xFFF59E0B)),
              const SizedBox(width: 16),
              _StatCard(title: 'Available Stock', value: summary['availableStockCount'].toString(), icon: Icons.check_circle_outline, color: const Color(0xFF10B981)),
              const SizedBox(width: 16),
              _StatCard(title: 'Low Stock', value: summary['lowStockCount'].toString(), icon: Icons.warning_amber_outlined, color: const Color(0xFFF59E0B)),
              const SizedBox(width: 16),
              _StatCard(title: 'Out of Stock', value: summary['outOfStockCount'].toString(), icon: Icons.remove_circle_outline, color: const Color(0xFFEF4444)),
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
            controller: _stockTabController,
            labelColor: const Color(0xFFF59E0B),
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
              _buildTab('All Stock', allStock.length, const Color(0xFFF59E0B)),
              _buildTab('Available', availableStock.length, const Color(0xFF10B981)),
              _buildTab('Low Stock', lowStock.length, const Color(0xFFF59E0B)),
              _buildTab('Out of Stock', outOfStock.length, const Color(0xFFEF4444)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: TabBarView(
              controller: _stockTabController,
              children: [
                _StockTable(
                  items: allStock,
                  title: 'All Stock',
                  selectedItems: _selectedItems,
                  selectAll: _selectAll,
                  onSelectAll: (val) {
                    setState(() {
                      _selectAll = val ?? false;
                      if (_selectAll) {
                        _selectedItems.addAll(allStock.map((e) => e['edgeId'] as int));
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
                      _selectAll = _selectedItems.length == allStock.length;
                    });
                  },
                ),
                _StockTable(
                  items: availableStock,
                  title: 'Available Stock',
                  selectedItems: _selectedItems,
                  selectAll: _selectAll,
                  onSelectAll: (val) {
                    setState(() {
                      _selectAll = val ?? false;
                      if (_selectAll) {
                        _selectedItems.addAll(availableStock.map((e) => e['edgeId'] as int));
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
                      _selectAll = _selectedItems.length == availableStock.length;
                    });
                  },
                ),
                _StockTable(
                  items: lowStock,
                  title: 'Low Stock',
                  selectedItems: _selectedItems,
                  selectAll: _selectAll,
                  onSelectAll: (val) {
                    setState(() {
                      _selectAll = val ?? false;
                      if (_selectAll) {
                        _selectedItems.addAll(lowStock.map((e) => e['edgeId'] as int));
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
                      _selectAll = _selectedItems.length == lowStock.length;
                    });
                  },
                ),
                _StockTable(
                  items: outOfStock,
                  title: 'Out of Stock',
                  selectedItems: _selectedItems,
                  selectAll: _selectAll,
                  onSelectAll: (val) {
                    setState(() {
                      _selectAll = val ?? false;
                      if (_selectAll) {
                        _selectedItems.addAll(outOfStock.map((e) => e['edgeId'] as int));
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
                      _selectAll = _selectedItems.length == outOfStock.length;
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

class _StockTable extends StatelessWidget {
  final List items;
  final String title;
  final Set<int> selectedItems;
  final bool selectAll;
  final ValueChanged<bool?> onSelectAll;
  final void Function(int, bool?) onSelectItem;

  const _StockTable({
    required this.items,
    required this.title,
    required this.selectedItems,
    required this.selectAll,
    required this.onSelectAll,
    required this.onSelectItem,
  });

  Color _getStockStatusColor(Map<String, dynamic> item) {
    if (item['isAvailable'] == false) return const Color(0xFFEF4444);
    if (item['isLowStock'] == true) return const Color(0xFFF59E0B);
    return const Color(0xFF10B981);
  }

  String _getStockStatusText(Map<String, dynamic> item) {
    if (item['isAvailable'] == false) return 'Out of Stock';
    if (item['isLowStock'] == true) return 'Low Stock';
    return 'In Stock';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0)))),
          child: Row(
            children: [
              SizedBox(width: 50, child: Checkbox(value: selectAll, onChanged: onSelectAll, activeColor: const Color(0xFFF59E0B))),
              _HeaderCell('Product Name', flex: 2),
              _HeaderCell('Part No', flex: 2),
              _HeaderCell('Product Code', flex: 2),
              _HeaderCell('Manufacturer', flex: 2),
              _HeaderCell('Quantity', flex: 1),
              _HeaderCell('Min Stock', flex: 1),
              _HeaderCell('Status', flex: 1),
            ],
          ),
        ),
        Expanded(
          child: items.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400), const SizedBox(height: 12), Text('No items in $title', style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B)))]))
              : ListView.builder(itemCount: items.length, itemBuilder: (context, index) {
            final item = items[index];
            final edgeId = item['edgeId'] as int;
            return _StockRow(
              item: item,
              isEven: index % 2 == 0,
              statusColor: _getStockStatusColor(item),
              statusText: _getStockStatusText(item),
              isSelected: selectedItems.contains(edgeId),
              onSelect: (val) => onSelectItem(edgeId, val),
            );
          }),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
          child: Row(
            children: [
              if (selectedItems.isNotEmpty)
                Text('${selectedItems.length} selected', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFFF59E0B))),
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

class _StockRow extends StatelessWidget {
  final Map<String, dynamic> item;
  final bool isEven;
  final Color statusColor;
  final String statusText;
  final bool isSelected;
  final ValueChanged<bool?> onSelect;

  const _StockRow({
    required this.item,
    required this.isEven,
    required this.statusColor,
    required this.statusText,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFF59E0B).withOpacity(0.05) : (isEven ? const Color(0xFFF8FAFC) : Colors.white),
        border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          SizedBox(width: 50, child: Checkbox(value: isSelected, onChanged: onSelect, activeColor: const Color(0xFFF59E0B))),
          _DataCell(item['productName'] ?? 'N/A', flex: 2),
          _DataCell(item['partNo'] ?? 'N/A', flex: 2),
          _DataCell(item['productCode'] ?? 'N/A', flex: 2),
          _DataCell(item['manufacturer'] ?? 'N/A', flex: 2),
          _DataCell(item['quantity']?.toString() ?? '0', flex: 1),
          _DataCell(item['minStockQuantity']?.toString() ?? '0', flex: 1),
          Expanded(flex: 1, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(999)), child: Text(statusText, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: statusColor)))),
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
        decoration: BoxDecoration(color: isActive ? const Color(0xFFF59E0B) : Colors.transparent, borderRadius: BorderRadius.circular(6)),
        child: Text(number, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isActive ? Colors.white : const Color(0xFF64748B))),
      ),
    );
  }
}