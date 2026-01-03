import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';
import '../../Helper/helper.dart';
import '../../Models/Product_buy_Model/get_Order_ById_Model.dart';
import '../../Riverpod/user_Notifier/Profile_View.dart';

/// Local UI state
final _searchQueryProvider = StateProvider.autoDispose<String>((_) => '');
final _statusFilterProvider = StateProvider.autoDispose<_OrderFilter>((_) => _OrderFilter.all);

enum _OrderFilter { all, neww, pending, shipped, delivered, cancelled }

extension on _OrderFilter {
  String get label => switch (this) {
    _OrderFilter.all => 'All',
    _OrderFilter.neww => 'New',
    _OrderFilter.pending => 'Pending',
    _OrderFilter.shipped => 'Shipped',
    _OrderFilter.delivered => 'Delivered',
    _OrderFilter.cancelled => 'Cancelled',
  };
}

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});
 // final String userId;

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen> {
  final _inr = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
  final _date = DateFormat('dd MMM yyyy, hh:mm a');

  @override
  Widget build(BuildContext context) {
    // Cap text scale so web zoom doesn’t explode fonts
    final ts = MediaQuery.textScaleFactorOf(context).clamp(0.9, 1.1);
    final width = MediaQuery.sizeOf(context).width;

    // Subtle breakpoints
    const maxW = 1100.0;
    final pad = width < 600 ? 12.0 : 20.0;

    final async = ref.watch(getOrderByIdNotifier(Helper.userId));

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaleFactor: ts),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Orders'),
          centerTitle: false,
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxW),
            child: Padding(
              padding: EdgeInsets.all(pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Toolbar(inr: _inr),
                  const SizedBox(height: 12),
                  Expanded(
                    child: async.when(
                      loading: () => const _LoadingList(),
                      error: (e, st) => _ErrorView(
                        message: e.toString(),
                        onRetry: () =>
                            ref.refresh(getOrderByIdNotifier(Helper.userId)),
                      ),
                      data: (resp) {
                        final search = ref.watch(_searchQueryProvider);
                        final filter = ref.watch(_statusFilterProvider);

                        List<EkartOrder1> orders = resp;

                        // Filter by status
                        orders = switch (filter) {
                          _OrderFilter.all => orders,
                          _OrderFilter.neww =>
                              orders.where((o) => _eq(o.orderStatus, 'New')).toList(),
                          _OrderFilter.pending => orders
                              .where((o) => _eq(o.paymentStatus, 'Pending'))
                              .toList(),
                          _OrderFilter.shipped => orders
                              .where((o) => _eq(o.orderStatus, 'Shipped'))
                              .toList(),
                          _OrderFilter.delivered => orders
                              .where((o) => _eq(o.orderStatus, 'Delivered'))
                              .toList(),
                          _OrderFilter.cancelled => orders
                              .where((o) => _eq(o.orderStatus, 'Cancelled'))
                              .toList(),
                        };

                        // Search by OrderId
                        if (search.trim().isNotEmpty) {
                          final q = search.trim().toLowerCase();
                          orders = orders
                              .where((o) => o.orderId.toLowerCase().contains(q))
                              .toList();
                        }

                        if (orders.isEmpty) {
                          return const _EmptyView();
                        }

                        return _OrderList(
                          orders: orders,
                          inr: _inr,
                          date: _date,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static bool _eq(String a, String b) => a.toLowerCase() == b.toLowerCase();
}

/// ---------------------------------------------------------------------------
/// TOOLBAR: Search + Status Filters
/// ---------------------------------------------------------------------------
class _Toolbar extends ConsumerWidget {
  const _Toolbar({required this.inr});
  final NumberFormat inr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_statusFilterProvider);
    final controller = TextEditingController(text: ref.read(_searchQueryProvider));

    return Material(
      elevation: 0,
      borderRadius: BorderRadius.circular(16),
      color: Theme.of(context).colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Search
            ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 240, maxWidth: 420),
              child: TextField(
                controller: controller,
                onChanged: (v) => ref.read(_searchQueryProvider.notifier).state = v,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: 'Search by Order ID',
                  isDense: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 8),
            // Filters
            _FilterChip(filter: _OrderFilter.all),
            _FilterChip(filter: _OrderFilter.neww),
            _FilterChip(filter: _OrderFilter.pending),
            _FilterChip(filter: _OrderFilter.shipped),
            _FilterChip(filter: _OrderFilter.delivered),
            _FilterChip(filter: _OrderFilter.cancelled),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends ConsumerWidget {
  const _FilterChip({required this.filter});
  final _OrderFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(_statusFilterProvider);
    final selected = current == filter;

    return ChoiceChip(
      label: Text(filter.label),
      selected: selected,
      onSelected: (_) => ref.read(_statusFilterProvider.notifier).state = filter,
    );
  }
}

/// ---------------------------------------------------------------------------
/// ORDER LIST
/// ---------------------------------------------------------------------------
class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders, required this.inr, required this.date});
  final List<EkartOrder1> orders;
  final NumberFormat inr;
  final DateFormat date;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final twoCol = w >= 1050;
    final crossAxisCount = twoCol ? 2 : 1;
    final gap = 14.0;

    return GridView.builder(
      itemCount: orders.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: gap,
        mainAxisSpacing: gap,
        childAspectRatio: twoCol ? 1.65 : 1.15,
      ),
      itemBuilder: (_, i) => _OrderCard(order: orders[i], inr: inr, date: date),
    );
  }
}

class _OrderCard extends StatefulWidget {
  const _OrderCard({required this.order, required this.inr, required this.date});
  final EkartOrder1 order;
  final NumberFormat inr;
  final DateFormat date;

  @override
  State<_OrderCard> createState() => _OrderCardState();
}

class _OrderCardState extends State<_OrderCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final o = widget.order;

    final statusStyle = _statusStyle(context, o.orderStatus);
    final payBadge = _payBadgeColor(context, o.paymentStatus);

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: Order ID + Status + Actions
            Row(
              children: [
                Flexible(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _Pill(text: o.orderId, icon: Icons.tag),
                      _Pill(
                        text: o.orderStatus,
                        bg: statusStyle.bg,
                        fg: statusStyle.fg,
                        icon: statusStyle.icon,
                      ),
                      _Pill(
                        text: o.paymentStatus,
                        bg: payBadge.bg,
                        fg: payBadge.fg,
                        icon: Icons.payments_outlined,
                      ),
                      if (o.isActive)
                        const _Pill(text: 'Active', icon: Icons.check_circle, bg: Color(0xFFE8F5E9), fg: Color(0xFF1B5E20)),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    TextButton.icon(
                      onPressed: () {
                        setState(() => _expanded = !_expanded);
                      },
                      icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
                      label: Text(_expanded ? 'Hide items' : 'View items'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        // TODO: Hook up invoice download
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Invoice download not implemented')),
                        );
                      },
                      icon: const Icon(Icons.description_outlined),
                      label: const Text('Invoice'),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Totals + Date + Address
            LayoutBuilder(
              builder: (ctx, c) {
                final wide = c.maxWidth > 680;
                return Wrap(
                  spacing: 24,
                  runSpacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    _Kvp('Total', widget.inr.format(o.totalPrice),
                        big: true, emphasize: true),
                    _Kvp('Price', widget.inr.format(o.price)),
                    _Kvp('Shipping', widget.inr.format(o.shipping)),
                    if (o.discount > 0) _Kvp('Discount', '-${widget.inr.format(o.discount)}'),
                    _Kvp('Placed on', widget.date.format(o.orderPlacedOn.toLocal())),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: wide ? 420 : 560),
                      child: _Kvp('Address', o.address, maxLines: 2),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 10),

            // Items (collapsible)
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: _DeviceTable(devices: o.deviceList),
              crossFadeState: _expanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 220),
            ),

            if (!_expanded && o.deviceList.isNotEmpty) ...[
              Row(
                children: [
                  Icon(Icons.inventory_2_outlined, size: 18, color: Theme.of(context).hintColor),
                  const SizedBox(width: 6),
                  Text('${o.deviceList.length} item(s)', style: TextStyle(color: Theme.of(context).hintColor)),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Device list table
class _DeviceTable extends StatelessWidget {
  const _DeviceTable({required this.devices});
  final List<DeviceItem1> devices;

  @override
  Widget build(BuildContext context) {
    if (devices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text('No items added for this order.',
            style: TextStyle(color: Theme.of(context).hintColor)),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowHeight: 40,
        dataRowMinHeight: 40,
        dataRowMaxHeight: 56,
        border: TableBorder.symmetric(
          inside: BorderSide(color: Theme.of(context).dividerColor),
        ),
        columns: const [
          DataColumn(label: Text('Edge ID')),
          DataColumn(label: Text('Product')),
          DataColumn(label: Text('Manufacturer')),
          DataColumn(label: Text('Qty')),
          DataColumn(label: Text('Price')),
          DataColumn(label: Text('Subtotal')),
        ],
        rows: devices.map((d) {
          final subtotal = d.price * d.quantity;
          return DataRow(
            cells: [
              DataCell(Text('${d.edgeId}')),
              DataCell(Text(d.productName)),
              DataCell(Text(d.manufacturer)),
              DataCell(Text('${d.quantity}')),
              DataCell(Text(NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(d.price))),
              DataCell(Text(NumberFormat.currency(locale: 'en_IN', symbol: '₹').format(subtotal))),
            ],
          );
        }).toList(),
      ),
    );
  }
}

/// Small badge chip
class _Pill extends StatelessWidget {
  const _Pill({
    required this.text,
    this.icon,
    this.bg,
    this.fg,
  });

  final String text;
  final IconData? icon;
  final Color? bg;
  final Color? fg;

  @override
  Widget build(BuildContext context) {
    final bgc = bg ?? Theme.of(context).colorScheme.surfaceContainerHighest;
    final fgc = fg ?? Theme.of(context).colorScheme.onSurface.withOpacity(0.8);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bgc,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: fgc),
            const SizedBox(width: 6),
          ],
          Text(text, style: TextStyle(fontSize: 12.5, color: fgc, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

/// Label + value pair
class _Kvp extends StatelessWidget {
  const _Kvp(this.label, this.value, {this.big = false, this.emphasize = false, this.maxLines});
  final String label;
  final String value;
  final bool big;
  final bool emphasize;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: Theme.of(context).hintColor,
      fontWeight: FontWeight.w500,
    );
    final valueStyle = (big
        ? Theme.of(context).textTheme.titleLarge
        : Theme.of(context).textTheme.titleMedium)
        ?.copyWith(
      fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: labelStyle),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: maxLines,
            overflow: maxLines != null ? TextOverflow.ellipsis : null,
            style: valueStyle,
          ),
        ],
      ),
    );
  }
}

/// Loading placeholder (lightweight shimmer-like)
class _LoadingList extends StatelessWidget {
  const _LoadingList();

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    final hi = Theme.of(context).colorScheme.surfaceContainerHigh;

    Widget block([double h = 18, double w = 120]) => Container(
      width: w, height: h,
      decoration: BoxDecoration(
        color: hi,
        borderRadius: BorderRadius.circular(8),
      ),
    );

    return ListView.separated(
      itemCount: 6,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (_, __) => Container(
        decoration: BoxDecoration(
          color: base,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Theme.of(context).dividerColor),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [block(20, 140), const SizedBox(width: 8), block(20, 80), const Spacer(), block(36, 120)]),
            const SizedBox(height: 12),
            Row(children: [block(), const SizedBox(width: 12), block(), const SizedBox(width: 12), block(18, 220)]),
          ],
        ),
      ),
    );
  }
}

/// Error view
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 40, color: Colors.redAccent),
                const SizedBox(height: 10),
                const Text('Failed to load orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(message, textAlign: TextAlign.center, style: TextStyle(color: Theme.of(context).hintColor)),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Empty view
class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 48),
            const SizedBox(height: 8),
            const Text('No orders yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('When you place an order, it will appear here.',
                style: TextStyle(color: Theme.of(context).hintColor)),
          ],
        ),
      ),
    );
  }
}

/// Status color helpers
({Color bg, Color fg, IconData icon}) _statusStyle(BuildContext context, String status) {
  final s = status.toLowerCase();
  if (s == 'new') return (bg: const Color(0xFFE3F2FD), fg: const Color(0xFF0D47A1), icon: Icons.fiber_new_outlined);
  if (s == 'shipped') return (bg: const Color(0xFFE8F5E9), fg: const Color(0xFF1B5E20), icon: Icons.local_shipping_outlined);
  if (s == 'delivered') return (bg: const Color(0xFFE8F5E9), fg: const Color(0xFF1B5E20), icon: Icons.check_circle);
  if (s == 'cancelled') return (bg: const Color(0xFFFFEBEE), fg: const Color(0xFFB71C1C), icon: Icons.cancel_outlined);
  return (bg: Theme.of(context).colorScheme.surfaceContainerHighest, fg: Theme.of(context).colorScheme.onSurface, icon: Icons.info_outline);
}

({Color bg, Color fg}) _payBadgeColor(BuildContext context, String paymentStatus) {
  final s = paymentStatus.toLowerCase();
  if (s == 'paid') return (bg: const Color(0xFFE8F5E9), fg: const Color(0xFF1B5E20));
  if (s == 'pending') return (bg: const Color(0xFFFFF8E1), fg: const Color(0xFF8D6E63));
  if (s == 'failed') return (bg: const Color(0xFFFFEBEE), fg: const Color(0xFFB71C1C));
  return (bg: Theme.of(context).colorScheme.surfaceContainerHighest, fg: Theme.of(context).colorScheme.onSurface);
}
