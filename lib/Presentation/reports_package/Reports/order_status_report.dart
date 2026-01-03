import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:csv/csv.dart';
import 'dart:html' as html;
import '../../../Services/api_service.dart';
import '../../../Helper/helper.dart';

class OrderStatusReport extends ConsumerStatefulWidget {
  const OrderStatusReport({super.key});

  @override
  ConsumerState<OrderStatusReport> createState() => _OrderStatusReportState();
}

class _OrderStatusReportState extends ConsumerState<OrderStatusReport>
    with TickerProviderStateMixin {
  late TabController _statusTabController;
  bool _isLoading = true;
  Map<String, dynamic>? _reportData;
  String? _error;

  Set<int> _selectedItems = {};
  bool _selectAll = false;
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

      final response = await apiService.getVendorOrderStatusReport(
        vendorId: vendorId,
      );

      final groups = response.data.groups;

      setState(() {
        _reportData = {
          'totalOrders': response.data.totalOrders,
          'vendorId': response.data.vendorId,
          'groups': groups.map((g) => {
            'orderStatus': g.orderStatus,
            'count': g.count,
            'orders': g.orders.map((order) => {
              'EkartId': order.ekartId,
              'UserId': order.userId,
              'OrderId': order.orderId,
              'Price': order.price,
              'Shipping': order.shipping,
              'TotalPrice': order.totalPrice,
              'PaymentStatus': order.paymentStatus,
              'OrderStatus': order.orderStatus,
              'OrderPlacedOn': order.orderPlacedOn,
              'Address': order.address,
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

    final groups = _reportData!['groups'] as List;
    List<List<dynamic>> rows = [];

    rows.add(['Order ID', 'Date', 'Price', 'Shipping', 'Total', 'Payment Status', 'Order Status', 'Address']);

    for (var group in groups) {
      final orders = group['orders'] as List;
      for (var order in orders) {
        if (_selectedItems.isEmpty || _selectedItems.contains(order['EkartId'])) {
          rows.add([
            order['OrderId'] ?? 'N/A',
            _formatDate(order['OrderPlacedOn'] ?? 'N/A'),
            '\$${order['Price'] ?? 0}',
            '\$${order['Shipping'] ?? 0}',
            '\$${order['TotalPrice'] ?? 0}',
            order['PaymentStatus'] ?? 'N/A',
            order['OrderStatus'] ?? 'N/A',
            order['Address'] ?? 'N/A',
          ]);
        }
      }
    }

    String csv = const ListToCsvConverter().convert(rows);
    final bytes = utf8.encode(csv);
    final blob = html.Blob([bytes]);
    final url = html.Url.createObjectUrlFromBlob(blob);
    final anchor = html.AnchorElement(href: url)
      ..setAttribute('download', 'order_status_report_${DateTime.now().millisecondsSinceEpoch}.csv')
      ..click();
    html.Url.revokeObjectUrl(url);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Exported ${_selectedItems.isEmpty ? rows.length - 1 : _selectedItems.length} records'),
        backgroundColor: const Color(0xFF10B981),
      ),
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return DateFormat('MM/dd/yyyy').format(date);
    } catch (e) {
      return dateStr;
    }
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
      case 'shipped':
        return const Color(0xFF3B82F6);
      case 'delivered':
        return const Color(0xFF10B981);
      case 'rejected':
      case 'cancelled':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF64748B);
    }
  }

  Color _getPaymentStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF10B981);
      case 'pending':
        return const Color(0xFFF59E0B);
      case 'failed':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF64748B);
    }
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
            const Icon(Icons.error_outline, size: 48, color: Color(0xFFEF4444)),
            const SizedBox(height: 16),
            Text('Error loading data', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF0F172A))),
            const SizedBox(height: 8),
            Text(_error!, style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B))),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _fetchData, style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6), foregroundColor: Colors.white), child: const Text('Retry')),
          ],
        ),
      );
    }

    final groups = _reportData!['groups'] as List;
    final total = _reportData!['totalOrders'];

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
              // Total Orders Section
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shopping_bag_outlined, color: Color(0xFF3B82F6), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Total Orders: ',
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
                    onTap: (index) {
                      setState(() {
                        _selectedItems.clear();
                        _selectAll = false;
                      });
                    },
                    tabs: List.generate(groups.length, (index) {
                      final group = groups[index];
                      final status = group['orderStatus'];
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
                      //       decoration: BoxDecoration(
                      //         // 👇 ONLY hover background
                      //         color: isHovered
                      //             ? const Color(0xFF3B82F6).withOpacity(0.12)
                      //             : Colors.transparent,
                      //       ),
                      //       child: Row(
                      //         mainAxisSize: MainAxisSize.min,
                      //         children: [
                      //           Text(
                      //             status,
                      //             style: GoogleFonts.inter(
                      //               fontWeight: FontWeight.w600,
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
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
            child: TabBarView(
              controller: _statusTabController,
              children: groups.map((group) {
                final orders = group['orders'] as List;
                return _OrderTable(
                  orders: orders,
                  status: group['orderStatus'],
                  statusColor: _getStatusColor(group['orderStatus']),
                  paymentStatusColor: _getPaymentStatusColor,
                  formatDate: _formatDate,
                  selectedItems: _selectedItems,
                  selectAll: _selectAll,
                  onSelectAll: (val) {
                    setState(() {
                      _selectAll = val ?? false;
                      if (_selectAll) {
                        _selectedItems.addAll(orders.map((e) => e['EkartId'] as int));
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
                      _selectAll = _selectedItems.length == orders.length;
                    });
                  },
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

class _OrderTable extends StatelessWidget {
  final List orders;
  final String status;
  final Color statusColor;
  final Color Function(String) paymentStatusColor;
  final String Function(String) formatDate;
  final Set<int> selectedItems;
  final bool selectAll;
  final ValueChanged<bool?> onSelectAll;
  final void Function(int, bool?) onSelectItem;

  const _OrderTable({
    required this.orders,
    required this.status,
    required this.statusColor,
    required this.paymentStatusColor,
    required this.formatDate,
    required this.selectedItems,
    required this.selectAll,
    required this.onSelectAll,
    required this.onSelectItem,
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
              // SizedBox(width: 50, child: Checkbox(value: selectAll, onChanged: onSelectAll, activeColor: const Color(0xFF8B5CF6))),
              _HeaderCell('Order ID', flex: 2),
              _HeaderCell('Date', flex: 2),
              _HeaderCell('Price', flex: 1),
              _HeaderCell('Shipping', flex: 1),
              _HeaderCell('Total', flex: 1),
              _HeaderCell('Payment', flex: 2),
              _HeaderCell('Status', flex: 2),
              _HeaderCell('Address', flex: 3),
            ],
          ),
        ),
        Expanded(
          child: orders.isEmpty
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade400), const SizedBox(height: 12), Text('No orders with $status status', style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF64748B)))]))
              : ListView.builder(itemCount: orders.length, itemBuilder: (context, index) {
            final order = orders[index];
            final ekartId = order['EkartId'] as int;
            return _OrderRow(
              order: order,
              statusColor: statusColor,
              paymentStatusColor: paymentStatusColor,
              formatDate: formatDate,

              isEven: index % 2 == 0,
              isSelected: selectedItems.contains(ekartId),
              onSelect: (val) => onSelectItem(ekartId, val),
            );
          }),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE2E8F0)))),
          child: Row(
            children: [
              if (selectedItems.isNotEmpty)
                Text('${selectedItems.length} selected', style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF3B82F6))),
              const Spacer(),
              Text('1 of 1 pages', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF3B82F6))),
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

class _OrderRow extends StatelessWidget {
  final Map<String, dynamic> order;
  final Color statusColor;
  final Color Function(String) paymentStatusColor;
  final String Function(String) formatDate;
  final bool isEven;
  final bool isSelected;
  final ValueChanged<bool?> onSelect;

  const _OrderRow({
    required this.order,
    required this.statusColor,
    required this.paymentStatusColor,
    required this.formatDate,
    required this.isEven,
    required this.isSelected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final paymentStatus = order['PaymentStatus'] ?? 'N/A';
    final payColor = paymentStatusColor(paymentStatus);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF3B82F6).withOpacity(0.05) : (isEven ? const Color(0xFFF8FAFC) : Colors.white),
        border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: Row(
        children: [
          // SizedBox(width: 50, child: Checkbox(value: isSelected, onChanged: onSelect, activeColor: const Color(0xFF8B5CF6))),
          _DataCell(order['OrderId'] ?? 'N/A', flex: 2),
          _DataCell(formatDate(order['OrderPlacedOn'] ?? 'N/A'), flex: 2),
          _DataCell('\$${order['Price'] ?? 0}', flex: 1),
          _DataCell('\$${order['Shipping'] ?? 0}', flex: 1),
          _DataCell('\$${order['TotalPrice'] ?? 0}', flex: 1),
          Expanded(flex: 2, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: payColor.withOpacity(0.1), borderRadius: BorderRadius.circular(999)), child: Text(paymentStatus, textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: payColor)))),
          Expanded(flex: 2, child: Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6), decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(999)), child: Text(order['OrderStatus'] ?? 'N/A', textAlign: TextAlign.center, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: statusColor)))),
          _DataCell(order['Address'] ?? 'N/A', flex: 3),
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
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: isActive ? const Color(0xFF3B82F6) : Colors.transparent, borderRadius: BorderRadius.circular(6)),
        child: Text(number, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w700, color: isActive ? Colors.white : const Color(0xFF64748B))),
      ),
    );
  }
}