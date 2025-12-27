import 'dart:math' as math;
import 'dart:ui' show FontFeature;
import 'package:animate_do/animate_do.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../Models/systemIntegrator/subscription_System_Integrator.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';

class SubcriptionView extends ConsumerStatefulWidget {
  const SubcriptionView({super.key});

  @override
  ConsumerState<SubcriptionView> createState() => _SubcriptionViewState();
}

class _SubcriptionViewState extends ConsumerState<SubcriptionView> {
  final ScrollController _hCtrl = ScrollController();
  final ScrollController _vCtrl = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  List<SubscriptionData> _allSites = [];
  List<SubscriptionData> _filteredSites = [];

  int _rowsPerPage = 20;
  int _pageIndex = 0;
  int _animationStamp = 0;

  final List<int> _availableRows = [5, 10, 20, 50];
  final Set<int> _selectedGlobalIndices = {};

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();


  @override
  void dispose() {
    _hCtrl.dispose();
    _vCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _applySearch() {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) {
      _filteredSites = List<SubscriptionData>.from(_allSites);
    } else {
      _filteredSites = _allSites.where((s) {
        final mac = (s.macAddress ?? '').toLowerCase();
        final order = (s.orderId ?? '').toLowerCase();
        final price = (s.subscriptionPrice?.toString() ?? '').toLowerCase();
        return mac.contains(q) || order.contains(q) || price.contains(q);
      }).toList();
    }

    _pageIndex = 0;
    _animationStamp++;
    _selectedGlobalIndices.clear();
  }

  List<SubscriptionData> _pageItems() {
    final start = _pageIndex * _rowsPerPage;
    final end = math.min(start + _rowsPerPage, _filteredSites.length);
    if (start >= _filteredSites.length) return [];
    return _filteredSites.sublist(start, end);
  }

  void _goToPage(int page) {
    setState(() {
      _pageIndex = page;
      _animationStamp++;
      _selectedGlobalIndices.clear();
    });
  }

  @override
  Widget build(BuildContext context) {

    const kFontSize = 13.0;
    const kCellStyle = TextStyle(fontSize: kFontSize, color: Color(0xFF0F172A));
    const kCellStyle1 = TextStyle(fontSize: kFontSize, color: Colors.white);

    const kHeaderTextStyle = TextStyle(
      fontSize: kFontSize,
      fontWeight: FontWeight.w700,
      color: Color(0xFF0F172A),
    );

    final subscription = ref.watch(getSubscritionNotifier);

    return Scaffold(
      backgroundColor: Colors.white,
      body: subscription.when(
        data: (subscripdata) {
          final list = subscripdata ?? <SubscriptionData>[];

          // ───────────── Search + Filter ─────────────
          final q = _searchCtrl.text.trim().toLowerCase();

          final filtered = q.isEmpty
              ? list
              : list.where((s) {
            // TODO: adjust to your actual field names
            final mac = (s.macAddress ?? '').toLowerCase();
            final orderId = (s.orderId ?? '').toLowerCase();
            final priceStr = (s.subscriptionPrice ?? '').toString().toLowerCase();
            final dateStr = (s.subscriptionDate ?? '').toString().toLowerCase();

            return mac.contains(q) ||
                orderId.contains(q) ||
                priceStr.contains(q) ||
                dateStr.contains(q);
          }).toList();

          final total = filtered.length;
          final totalPages = (total / _rowsPerPage).ceil();

          final currentPage =
          totalPages == 0 ? 0 : _pageIndex.clamp(0, totalPages - 1);
          if (currentPage != _pageIndex) {
            _pageIndex = currentPage;
          }

          final start = currentPage * _rowsPerPage;
          final end = math.min(start + _rowsPerPage, total);
          final pageItems = filtered.sublist(start, end);

          return Column(
            children: [
              // ───────────── Header + Search ─────────────
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Subscriptions',
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Track subscription orders linked to your devices.',
                          style: GoogleFonts.inter(
                            fontSize: 10,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    SizedBox(
                      width: 260,
                      child: TextField(
                        controller: _searchCtrl,
                        onChanged: (_) {
                          setState(() {
                            _pageIndex = 0; // go back to first page on search
                          });
                        },
                        decoration: InputDecoration(
                          isDense: true,
                          prefixIcon: const Icon(
                            Icons.search,
                            size: 18,
                            color: Color(0xFF94A3B8),
                          ),
                          hintText: 'Search mac, order id, price…',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 12,
                            color: const Color(0xFF94A3B8),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF9FAFB),
                          border: _outline(),
                          enabledBorder: _outline(),
                          focusedBorder: _outline(blue: true),
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 10,
                          ),
                        ),
                        style: GoogleFonts.inter(fontSize: 12),
                      ),
                    ),
                    // If you want an "Add" button for subscriptions, you can add here
                    // const SizedBox(width: 8),
                    // _FilledBlueButton(...),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // ───────────── Table + Pagination (same pattern as Client Lists) ─────────────
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    return Column(
                      children: [
                        Expanded(
                          child: Scrollbar(
                            controller: _verticalController,
                            thumbVisibility: true,
                            child: SingleChildScrollView(
                              controller: _verticalController,
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Scrollbar(
                                controller: _horizontalController,
                                thumbVisibility: true,
                                notificationPredicate: (notif) =>
                                notif.metrics.axis == Axis.horizontal,
                                child: SingleChildScrollView(
                                  controller: _horizontalController,
                                  scrollDirection: Axis.horizontal,
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minWidth: constraints.maxWidth,
                                    ),
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                        dataTableTheme: const DataTableThemeData(
                                          headingRowColor: WidgetStatePropertyAll(
                                            Color(0xFF8B5CF6),
                                          ),
                                          headingRowHeight: 40,
                                        ),
                                      ),
                                      child: DataTable(
                                        headingTextStyle: kHeaderTextStyle,
                                        dataTextStyle: kCellStyle,
                                        columns: [
                                          DataColumn(
                                            label: Row(
                                              children: const [
                                                Icon(Icons.format_list_numbered, size: 18, color: Colors.white),
                                                SizedBox(width: 6),
                                                Text('S.No', style: kCellStyle1),
                                              ],
                                            ),
                                          ),
                                          DataColumn(
                                            label: Row(
                                              children: const [
                                                Icon(Icons.memory_outlined, size: 18, color: Colors.white),
                                                SizedBox(width: 6),
                                                Text('MAC', style: kCellStyle1),
                                              ],
                                            ),
                                          ),
                                          DataColumn(
                                            label: Row(
                                              children: const [
                                                Icon(Icons.receipt_long_outlined, size: 18, color: Colors.white),
                                                SizedBox(width: 6),
                                                Text('Order ID', style: kCellStyle1),
                                              ],
                                            ),
                                          ),
                                          DataColumn(
                                            label: Row(
                                              children: const [
                                                Icon(Icons.currency_rupee_outlined, size: 18, color: Colors.white),
                                                SizedBox(width: 6),
                                                Text('Price', style: kCellStyle1),
                                              ],
                                            ),
                                          ),
                                          DataColumn(
                                            label: Row(
                                              children: const [
                                                Icon(Icons.date_range_outlined, size: 18, color: Colors.white),
                                                SizedBox(width: 6),
                                                Text('Subscription Date', style: kCellStyle1),
                                              ],
                                            ),
                                          ),
                                        ],
                                        rows: List<DataRow>.generate(
                                          pageItems.length, (rowIndex) {
                                            final idx = start + rowIndex;
                                            final s = pageItems[rowIndex];

                                            final mac = s.macAddress ?? '—';
                                            final orderId = s.orderId ?? '—';
                                            final priceLabel = s.subscriptionPrice != null ? '${s.subscriptionPrice}' : '—';
                                            final dateLabel = s.subscriptionDate ?? '—'; // format with DateFormat if DateTime

                                            return DataRow.byIndex(
                                              index: rowIndex,
                                              cells: [
                                                DataCell(
                                                  SizedBox(
                                                    width: 40,
                                                    child: Text(
                                                      '${idx + 1}',
                                                      style: kCellStyle,
                                                      overflow:
                                                      TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    width: 200,
                                                    child: Text(
                                                      mac,
                                                      style: const TextStyle(
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                      overflow:
                                                      TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    width: 180,
                                                    child: Text(
                                                      orderId,
                                                      style: const TextStyle(
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                      overflow:
                                                      TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    width: 120,
                                                    child: Text(
                                                      priceLabel,
                                                      style: kCellStyle,
                                                      overflow:
                                                      TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                                DataCell(
                                                  SizedBox(
                                                    width: 200,
                                                    child: Text(
                                                      dateLabel.toString(),
                                                      style: kCellStyle,
                                                      overflow:
                                                      TextOverflow.ellipsis,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // Footer with range + Prev/Next (same as Client Lists)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: const BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Color(0xFFE2E8F0)),
                            ),
                            color: Color(0xFFFCFCFD),
                          ),
                          child: Row(
                            children: [
                              Text(
                                total == 0
                                    ? '0 of 0'
                                    : '${start + 1}–$end of $total',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              const Spacer(),
                              TextButton.icon(
                                onPressed: currentPage > 0
                                    ? () => setState(() => _pageIndex -= 1)
                                    : null,
                                icon: const Icon(Icons.chevron_left),
                                label: const Text(
                                  'Prev',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                              const SizedBox(width: 6),
                              TextButton.icon(
                                onPressed: currentPage < totalPages - 1
                                    ? () => setState(() => _pageIndex += 1)
                                    : null,
                                icon: const Icon(Icons.chevron_right),
                                label: const Text(
                                  'Next',
                                  style: TextStyle(fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        error: (e, _) => Center(
          child: Text('Failed to load subscriptions: $e'),
        ),
      ),
    );
  }

  OutlineInputBorder _outline({bool blue = false}) => OutlineInputBorder(
    borderSide: BorderSide(
        color: blue ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB)),
    borderRadius: const BorderRadius.all(Radius.circular(8)),
  );

  /// Top page header (title + subtitle + search + Add button)
  Widget _buildPageHeader(BuildContext context, int total) {
    return LayoutBuilder(
      builder: (context, c) {
        final isNarrow = c.maxWidth < 720;

        final titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Subscription List',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Manage subscriptions linked to each client. Total: $total',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7280),
              ),
            ),
          ],
        );

        final actions = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: isNarrow ? c.maxWidth : 320,
              height: 40,
              child: TextField(
                controller: _searchCtrl,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon:
                  const Icon(Icons.search, color: Colors.black45, size: 20),
                  hintText: 'Search MAC, order ID…',
                  hintStyle:
                  const TextStyle(fontSize: 13, color: Colors.black45),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(999),
                    borderSide: const BorderSide(color: Color(0xFF7C3AED)),
                  ),
                ),
              ),
            ),
          ],
        );

        if (isNarrow) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: 14),
              actions,
            ],
          );
        }

        return Row(
          children: [
            Expanded(child: titleBlock),
            const SizedBox(width: 24),
            actions,
          ],
        );
      },
    );
  }
}

class SummaryCardData {
  final String title;
  final int count;
  final IconData icon;
  final List<Color> gradient;
  final String? backgroundImage; // assets/...  (optional)

  const SummaryCardData({
    required this.title,
    required this.count,
    required this.icon,
    required this.gradient,
    this.backgroundImage,
  });
}

// (You’re not currently using SummaryStatCard, but I left it here in case
// you want stats later. You can safely remove this whole widget if unused.)
class SummaryStatCard extends StatefulWidget {
  const SummaryStatCard({super.key, required this.data});
  final SummaryCardData data;

  @override
  State<SummaryStatCard> createState() => _SummaryStatCardState();
}

class _SummaryStatCardState extends State<SummaryStatCard>
    with SingleTickerProviderStateMixin {
  bool _hover = false;
  late final AnimationController _shineCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..forward();

  @override
  void dispose() {
    _shineCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.data;

    return Row(
      children: [
        Container(
          width: MediaQuery.sizeOf(context).width / 4,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF7A7DE8).withOpacity(.10),
                const Color(0xFF7A7DE8).withOpacity(.6),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Stack(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(_hover ? 0.28 : 0.22),
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.black.withOpacity(0.28)),
                      ),
                      child:
                      Icon(d.icon, color: Colors.black, size: 30),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Opacity(
                            opacity: 0.95,
                            child: Text(
                              d.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          _AnimatedCounter(
                            target: d.count,
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                            duration:
                            const Duration(milliseconds: 900),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Text(""),
      ],
    );
  }
}

class _AnimatedCounter extends StatelessWidget {
  const _AnimatedCounter({
    required this.target,
    required this.style,
    required this.duration,
  });

  final int target;
  final TextStyle style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target.toDouble()),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (_, value, __) {
        final text = _format(value);
        return Text(text, style: style);
      },
    );
  }

  String _format(double v) {
    final i = v.round();
    final s = i.toString();
    final buf = StringBuffer();
    for (int idx = 0; idx < s.length; idx++) {
      buf.write(s[idx]);
      final left = s.length - idx - 1;
      if (left > 0 && left % 3 == 0) buf.write('\u2009');
    }
    return buf.toString();
  }
}

class _Tbl {
  static const hdr = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.bold,
    color: Colors.black,
  );

  static const cell = TextStyle(
    fontSize: 12,
    height: 1.2,
    color: Color(0xFF111827),
  );

  static const cellRight = TextStyle(
    fontSize: 12,
    height: 1.2,
    color: Color(0xFF111827),
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const cellMuted = TextStyle(
    fontSize: 12,
    height: 1.2,
    color: Color(0xFF6B7280),
  );

  static final currency = NumberFormat.decimalPattern();
  static String fmtPrice(num? n) => n == null ? '—' : currency.format(n);

  static String fmtIso(String? s) {
    if (s == null || s.trim().isEmpty) return '—';
    try {
      final dt = DateTime.parse(s).toLocal();
      return DateFormat('yyyy-MM-dd  HH:mm').format(dt);
    } catch (_) {
      return s;
    }
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({
    required this.colSno,
    required this.colMac,
    required this.colOrder,
    required this.colPrice,
    required this.colDate,
  });

  final double colSno, colMac, colOrder, colPrice, colDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Color(0xFFF9FAFB),
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5E7EB)),
        ),
      ),
      child: Row(
        children: [
          SizedBox(width: colSno, child: const Text('S.NO', style: _Tbl.hdr)),
          SizedBox(
            width: colMac,
            child: const Text(
              'MAC',
              style: _Tbl.hdr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: colOrder,
            child: const Text(
              'ORDER ID',
              style: _Tbl.hdr,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(
            width: colPrice,
            child: const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'SUBSCRIPTION PRICE',
                style: _Tbl.hdr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          SizedBox(
            width: colDate,
            child: const Align(
              alignment: Alignment.centerRight,
              child: Text(
                'SUBSCRIPTION DATE',
                style: _Tbl.hdr,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterBar extends StatelessWidget {
  const _FooterBar({
    required this.startIndex,
    required this.endIndex,
    required this.total,
    required this.rowsPerPage,
    required this.availableRows,
    required this.onRowsChanged,
    required this.onPrev,
    required this.onNext,
  });

  final int startIndex, endIndex, total;
  final int rowsPerPage;
  final List<int> availableRows;
  final ValueChanged<int> onRowsChanged;
  final VoidCallback? onPrev, onNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Text(
            total == 0
                ? 'No records'
                : 'Showing ${startIndex + 1} – $endIndex of $total',
            style: const TextStyle(fontSize: 13),
          ),
          const Spacer(),
          const Text(
            'Rows per page:',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: rowsPerPage,
            underline: const SizedBox.shrink(),
            iconSize: 18,
            items: availableRows
                .map(
                  (v) => DropdownMenuItem<int>(
                value: v,
                child: Text(
                  '$v',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            )
                .toList(),
            onChanged: (v) {
              if (v != null) onRowsChanged(v);
            },
          ),
          const SizedBox(width: 16),
          IconButton(
            tooltip: 'Previous page',
            icon: const Icon(Icons.chevron_left),
            onPressed: onPrev,
          ),
          IconButton(
            tooltip: 'Next page',
            icon: const Icon(Icons.chevron_right),
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}

class _AnimatedTableRow extends StatefulWidget {
  const _AnimatedTableRow({
    super.key,
    required this.indexOnPage,
    required this.globalIndex,
    required this.data,
    required this.colSno,
    required this.colMac,
    required this.colOrder,
    required this.colPrice,
    required this.colDate,
    required this.selected,
  });

  final int indexOnPage, globalIndex;
  final SubscriptionData data;

  final double colSno, colMac, colOrder, colPrice, colDate;

  final bool selected;

  @override
  State<_AnimatedTableRow> createState() => _AnimatedTableRowState();
}

class _AnimatedTableRowState extends State<_AnimatedTableRow> with SingleTickerProviderStateMixin {
  bool _hover = false;

  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.data;

    final sn = '${widget.globalIndex + 1}';

    final macRaw = (s.macAddress ?? '').trim();
    final ordRaw = (s.orderId ?? '').trim();

    final mac = macRaw.isEmpty ? '—' : macRaw;
    final ord = ordRaw.isEmpty ? '—' : ordRaw;

    final prc = _Tbl.fmtPrice(s.subscriptionPrice);
    final date = _Tbl.fmtIso(s.subscriptionDate.toString());

    final zebra =
    widget.indexOnPage.isEven ? const Color(0xFFFBFCFE) : Colors.white;
    final bg = widget.selected
        ? const Color(0xFFE6FFFA)
        : (_hover ? const Color(0xFFF1F5F9) : zebra);

    return FadeTransition(
      opacity: CurvedAnimation(parent: _c, curve: Curves.easeOutCubic),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Material(
          color: bg,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                SizedBox(
                  width: widget.colSno,
                  child: Text(sn, style: _Tbl.cellRight),
                ),
                SizedBox(
                  width: widget.colMac,
                  child: Tooltip(
                    message: mac,
                    waitDuration: const Duration(milliseconds: 500),
                    child: Text(
                      mac,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      style: _Tbl.cell,
                    ),
                  ),
                ),
                SizedBox(
                  width: widget.colOrder,
                  child: Tooltip(
                    message: ord,
                    waitDuration: const Duration(milliseconds: 500),
                    child: Text(
                      ord,
                      maxLines: 1,
                      overflow: TextOverflow.fade,
                      style: _Tbl.cell,
                    ),
                  ),
                ),
                SizedBox(
                  width: widget.colPrice,
                  child: Align(
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.blue.shade100),
                      ),
                      child: Text(
                        prc,
                        style: _Tbl.cellRight.copyWith(
                          color: Colors.blue.shade800,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: widget.colDate,
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      date,
                      style: date == '—'
                          ? _Tbl.cellMuted
                          : _Tbl.cellRight,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
}
