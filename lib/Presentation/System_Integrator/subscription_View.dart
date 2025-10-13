// subcription_view.dart
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:animate_do/animate_do.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../Models/systemIntegrator/subscription_System_Integrator.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';

class SubcriptionView extends ConsumerStatefulWidget {
  const SubcriptionView({super.key});

  @override
  ConsumerState<SubcriptionView> createState() => _SubcriptionViewState();
}

class _SubcriptionViewState extends ConsumerState<SubcriptionView> {
  // rows per page
  int _rowsPerPage = 13;
  final List<int> _availableRows = const [5, 8, 12, 20];

  // data
  List<SubscriptionData> _allSites = const [];
  List<SubscriptionData> _filteredSites = const [];

  // ui state
  final TextEditingController _search = TextEditingController();
  final ScrollController _hCtrl = ScrollController();
  final ScrollController _vCtrl = ScrollController();

  int _pageIndex = 0;
  int _animationStamp = 0;

  // selection (global indices across pages)
  final Set<int> _selectedGlobalIndices = {};


  @override
  void initState() {
    super.initState();
    _search.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _search.removeListener(_applyFilter);
    _search.dispose();
    _hCtrl.dispose();
    _vCtrl.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final q = _search.text.trim().toLowerCase();
    final data = q.isEmpty
        ? _allSites
        : _allSites.where((s) {
      final mac = (s.macAddress ?? '').toLowerCase();
      final order = (s.orderId ?? '').toLowerCase();
      return mac.contains(q) || order.contains(q);
    }).toList();

    setState(() {
      _filteredSites = data;
      _pageIndex = 0;
      _animationStamp++;
      _selectedGlobalIndices.clear();
    });
  }

  List<SubscriptionData> _pageItems() {
    final start = _pageIndex * _rowsPerPage;
    if (start >= _filteredSites.length) return const [];
    final end = math.min(start + _rowsPerPage, _filteredSites.length);
    return _filteredSites.sublist(start, end);
  }

  void _goToPage(int page) {
    final maxPage = (_filteredSites.length / _rowsPerPage).ceil().clamp(1, 999999);
    final newPage = page.clamp(0, maxPage - 1);
    if (newPage != _pageIndex) {
      setState(() {
        _pageIndex = newPage;
        _animationStamp++;
        _selectedGlobalIndices.clear();
      });
    }
  }

  void _toggleSelectSingle(int globalIndex, bool? selected) {
    setState(() {
      if (selected == true) {
        _selectedGlobalIndices.add(globalIndex);
      } else {
        _selectedGlobalIndices.remove(globalIndex);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final subscription = ref.watch(getSubscritionNotifier);

    return subscription.when(
      data: (subscripdata) {
        final list = subscripdata ?? <SubscriptionData>[];

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (!listEquals(list, _allSites)) {
            setState(() {
              _allSites = List<SubscriptionData>.from(list);
              _filteredSites = List<SubscriptionData>.from(list);
              _pageIndex = 0;
              _animationStamp++;
              _selectedGlobalIndices.clear();
            });
          }
        });

        final pageItems = _pageItems();
        final startIndex = _pageIndex * _rowsPerPage;
        final total = _filteredSites.length;
        final endIndex = math.min(startIndex + pageItems.length, total);

        // unified column widths (header & rows share these)
        const double colSno = 72.0;   // S.NO
        const double colMac = 260.0;  // MAC
        const double colOrder = 380.0;// ORDER ID
        const double colPrice = 160.0;// SUBSCRIPTION PRICE
        const double colDate = 220.0; // SUBSCRIPTION DATE
        const double colActions = 56.0; // action icon
        const double minTableWidth =
            colSno + colMac + colOrder + colPrice + colDate + colActions + 24;

        return LayoutBuilder(
          builder: (context, constraints) {
            final tableWidth = math.max(constraints.maxWidth, minTableWidth);

            return Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [

                  buildSummaryCardsFrom(total),

                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
                    child: _buildActionBar(total),
                  ),

                  // table
                  Expanded(
                    child: Scrollbar(
                      controller: _hCtrl,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _hCtrl,
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minWidth: minTableWidth, maxWidth: tableWidth),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: const Color(0xFFE5E7EB)),
                            ),
                            child: SingleChildScrollView(
                              child: Column(
                                children: [
                                  _HeaderRow(
                                    colSno: colSno,
                                    colMac: colMac,
                                    colOrder: colOrder,
                                    colPrice: colPrice,
                                    colDate: colDate,
                                    colActions: colActions,
                                  ),
                                  ConstrainedBox(
                                    constraints: BoxConstraints(
                                      maxHeight: MediaQuery.of(context).size.height,
                                      minHeight: MediaQuery.of(context).size.height,
                                    ),
                                    child: Scrollbar(
                                      controller: _vCtrl,
                                      thumbVisibility: true,
                                      child: ListView.separated(
                                        controller: _vCtrl,
                                        padding: const EdgeInsets.symmetric(vertical: 6),
                                        itemCount: pageItems.length,
                                        separatorBuilder: (_, __) =>
                                        const Divider(height: 0, color: Color(0xFFEEF2F7)),
                                        itemBuilder: (context, idx) {
                                          final s = pageItems[idx];
                                          final globalIndex = startIndex + idx;
                                          final selected = _selectedGlobalIndices.contains(globalIndex);
                                          return _AnimatedTableRow(
                                            key: ValueKey('row_${_animationStamp}_$globalIndex'),
                                            indexOnPage: idx,
                                            globalIndex: globalIndex,
                                            data: s,
                                            colSno: colSno,
                                            colMac: colMac,
                                            colOrder: colOrder,
                                            colPrice: colPrice,
                                            colDate: colDate,
                                            colActions: colActions,
                                            selected: selected,
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  _FooterBar(
                                    startIndex: startIndex,
                                    endIndex: endIndex,
                                    total: total,
                                    rowsPerPage: _rowsPerPage,
                                    availableRows: _availableRows,
                                    onRowsChanged: (v) {
                                      setState(() {
                                        _rowsPerPage = v;
                                        _pageIndex = 0;
                                        _animationStamp++;
                                        _selectedGlobalIndices.clear();
                                      });
                                    },
                                    onPrev: _pageIndex == 0 ? null : () => _goToPage(_pageIndex - 1),
                                    onNext: (startIndex + pageItems.length) >= total
                                        ? null
                                        : () => _goToPage(_pageIndex + 1),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Failed to load: $e')),
    );
  }

  Widget _buildActionBar(int total) {
    return Row(
      children: [
        SizedBox(
          width: 320,
          height: 44,
          child: TextField(
            controller: _search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: Colors.black45),
              hintText: 'Search by MAC or Order ID',
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF2563EB)),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildSummaryCardsFrom(int total) {
    final cards = _buildSummaryData(total);

    return LayoutBuilder(
      builder: (context, c) {
        final isNarrow = c.maxWidth < 900;
        final crossAxisCount = isNarrow ? 1 : cards.length.clamp(1, 4);

        return Wrap(
          runSpacing: 14,
          spacing: 12,
          children: List.generate(cards.length, (i) {
            final card = cards[i];
            final width = isNarrow ? c.maxWidth : (c.maxWidth - (12.0 * (crossAxisCount - 1))) / crossAxisCount;
            return SizedBox(
              width: width,
              child: FadeInUp(
                delay: Duration(milliseconds: 120 * i),
                duration: const Duration(milliseconds: 650),
                child: SummaryStatCard(data: card),
              ),
            );
          }),
        );
      },
    );
  }

  List<SummaryCardData> _buildSummaryData(int total) => [
    SummaryCardData(
      title: 'Total Subscriptions',
      count: total,
      icon: Icons.subscriptions_rounded,
      gradient: [Color(0xAA555555), Color(0x638F8E8E)],
      backgroundImage: 'assets/images/img.png', // ⬅️ optional image
    ),
  ];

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


class SummaryStatCard extends StatefulWidget {
  const SummaryStatCard({super.key, required this.data});
  final SummaryCardData data;

  @override
  State<SummaryStatCard> createState() => _SummaryStatCardState();
}

class _SummaryStatCardState extends State<SummaryStatCard> with SingleTickerProviderStateMixin {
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

    // lift + tilt on hover (web)
    final lift = _hover ? 10.0 : 0.0;
    final tilt = _hover ? 0.004 : 0.0; // small perspective

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001)
          ..rotateX(tilt)
          ..rotateY(-tilt)
          ..translate(0.0, -lift),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(_hover ? 0.18 : 0.10),
              blurRadius: _hover ? 18 : 12,
              offset: Offset(0, _hover ? 10 : 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Stack(
            children: [
              // Background image (optional)
              if (d.backgroundImage != null)
                Positioned.fill(
                  child: Image.asset(
                    d.backgroundImage!,
                    fit: BoxFit.cover,
                    color: Colors.white.withOpacity(0.06),
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),

              // Gradient overlay
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: d.gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),

              // Subtle noise/shine sweep (first appear)
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _shineCtrl,
                  builder: (context, _) {
                    final t = CurvedAnimation(parent: _shineCtrl, curve: Curves.easeOutCubic).value;
                    final dx = -0.6 + 1.8 * t; // sweep across
                    return FractionalTranslation(
                      translation: Offset(dx, 0),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Colors.white.withOpacity(0.00),
                              Colors.white.withOpacity(0.20),
                              Colors.white.withOpacity(0.00),
                            ],
                            stops: const [0.35, 0.5, 0.65],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // icon bubble
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(_hover ? 0.28 : 0.22),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white.withOpacity(0.28)),
                      ),
                      child: Icon(d.icon, color: Colors.white, size: 30),
                    ),
                    const SizedBox(width: 12),
                    // texts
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
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          _AnimatedCounter(
                            target: d.count,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                            duration: const Duration(milliseconds: 900),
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
      ),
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
    // You can switch to intl if you prefer: NumberFormat.decimalPattern().format(i)
    final s = i.toString();
    // quick thin-space thousands separator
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
    height: 1.0,
    letterSpacing: .2,
    fontWeight: FontWeight.w700,
    color: Colors.white,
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
    required this.colActions,
  });

  final double colSno, colMac, colOrder, colPrice, colDate, colActions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        height: 40,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xAA555555), Color(0x638F8E8E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Row(
            children: [
              SizedBox(width: colSno,   child: const Text('S.NO', style: _Tbl.hdr)),
              SizedBox(
                width: colMac,
                child: const Text('MAC', style: _Tbl.hdr, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              SizedBox(
                width: colOrder,
                child:
                const Text('ORDER ID', style: _Tbl.hdr, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
              SizedBox(
                width: colPrice,
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Text('SUBSCRIPTION PRICE',
                      style: _Tbl.hdr, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              SizedBox(
                width: colDate,
                child: const Align(
                  alignment: Alignment.centerRight,
                  child: Text('SUBSCRIPTION DATE',
                      style: _Tbl.hdr, maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
              ),
              SizedBox(width: colActions),
            ],
          ),
        ),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(12)),
      ),
      child: Row(
        children: [
          Text(
            total == 0 ? 'No records' : 'Showing ${startIndex + 1} – $endIndex of $total',
            style: TextStyle(fontSize: 13),
          ),
          const Spacer(),
          const Text('Rows per page:',style: TextStyle(fontSize: 13),),
          const SizedBox(width: 8),
          IconButton(tooltip: 'Previous page', icon: const Icon(Icons.chevron_left), onPressed: onPrev),
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: IconButton(tooltip: 'Next page', icon: const Icon(Icons.chevron_right), onPressed: onNext),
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
    required this.colActions,
    required this.selected,
  });

  final int indexOnPage, globalIndex;
  final SubscriptionData data;

  final double colSno, colMac, colOrder, colPrice, colDate, colActions;

  final bool selected;

  @override
  State<_AnimatedTableRow> createState() => _AnimatedTableRowState();
}

class _AnimatedTableRowState extends State<_AnimatedTableRow> with SingleTickerProviderStateMixin {
  bool _hover = false;

  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 320))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.data;

    final sn = '${widget.globalIndex + 1}';
    final mac = (s.macAddress.trim().isNotEmpty ?? false) ? s.macAddress : '—';
    final ord = (s.orderId.trim().isNotEmpty ?? false) ? s.orderId : '—';
    final prc = _Tbl.fmtPrice(s.subscriptionPrice);
    final date = _Tbl.fmtIso(s.subscriptionDate.toString());

    final zebra = widget.indexOnPage.isEven ? const Color(0xFFFBFCFE) : Colors.white;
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            child: Row(
              children: [
                SizedBox(width: widget.colSno, child: Text(sn, style: _Tbl.cellRight)),

                SizedBox(
                  width: widget.colMac,
                  child: Tooltip(
                    message: mac,
                    waitDuration: const Duration(milliseconds: 500),
                    child: Text(mac, maxLines: 1, overflow: TextOverflow.fade, style: _Tbl.cell),
                  ),
                ),

                SizedBox(
                  width: widget.colOrder,
                  child: Tooltip(
                    message: ord,
                    waitDuration: const Duration(milliseconds: 500),
                    child: Text(ord, maxLines: 1, overflow: TextOverflow.fade, style: _Tbl.cell),
                  ),
                ),

                SizedBox(
                  width: widget.colPrice,
                  child: Align(
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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
                      style: date == '—' ? _Tbl.cellMuted : _Tbl.cellRight,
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
