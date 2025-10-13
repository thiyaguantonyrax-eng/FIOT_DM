import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Helper/helper.dart';
import '../../Models/Device/DeviceAlert_Model.dart';
import '../../Riverpod/room_Notifier/room_Details.dart';

class DeviceAlertsCards extends ConsumerStatefulWidget {
  const DeviceAlertsCards({super.key});

  @override
  ConsumerState<DeviceAlertsCards> createState() => _DeviceAlertsCardsState();
}

class _DeviceAlertsCardsState extends ConsumerState<DeviceAlertsCards> {
  final _searchCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  List<AlertData> _all = const [];
  List<AlertData> _page = const [];

  // Pagination
  final List<int> _pageSizes = const [8, 12, 24, 48];
  int _pageSize = 12;
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _searchCtrl.removeListener(_applyFilter);
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _applyFilter() {
    _pageIndex = 0;
    _rebuildPage();
    setState(() {});
  }

  List<AlertData> _filtered() {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _all;
    return _all.where((d) {
      final n = (d.alertName ?? '').toLowerCase();
      final p = (d.priority ?? '').toLowerCase();
      final t = (d.type ?? '').toLowerCase();
      final r = _pickRemarks(d).toLowerCase();
      final dt = _dateTimeText(d.date, d.time).toLowerCase();
      return n.contains(q) || p.contains(q) || t.contains(q) || r.contains(q) || dt.contains(q);
    }).toList();
  }

  void _rebuildPage() {
    final base = _filtered();
    final start = _pageIndex * _pageSize;
    final end = math.min(start + _pageSize, base.length);
    _page = (start < end) ? base.sublist(start, end) : const [];
  }

  static String _dateTimeText(String? d, String? t) {
    final sd = (d ?? '').trim();
    final st = (t ?? '').trim();
    if (sd.isEmpty && st.isEmpty) return '-';
    if (sd.isEmpty) return st;
    if (st.isEmpty) return sd;
    return '$sd  •  $st';
  }

  static String _pickRemarks(AlertData d) {
    // Map your field: prefer 'remarks'; fall back to 'historic' if you don’t have remarks.
    final r = (d.historic ?? d.historic ?? '').trim();
    return r.isEmpty ? '-' : r;
  }

  @override
  Widget build(BuildContext context) {
    // Replace with your provider
    final asyncAlerts = ref.watch(getDevicesAlertsByUser(Helper.currentMobileNo));

    return asyncAlerts.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Failed to load: $e')),
      data: (resp) {
        _all = resp.data ?? const <AlertData>[];
        _rebuildPage();

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            clipBehavior: Clip.antiAlias,
            elevation: 0.8,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [

                  Row(
                    children: [
                      Text(
                        'Alerts',
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: const Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(width: 50),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                        child: Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 320,
                              child: TextField(
                                controller: _searchCtrl,
                                decoration: const InputDecoration(
                                  prefixIcon: Icon(Icons.search),
                                  hintText: 'Search alerts (name, priority, type, remarks, date)',
                                  border: OutlineInputBorder(),
                                  isDense: true,
                                ),
                              ),
                            ),

                          ],
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 1),

                  // Body
                  Expanded(
                    child: Scrollbar(
                      thumbVisibility: true,
                      controller: _scrollCtrl,
                      child: SingleChildScrollView(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
                        child: LayoutBuilder(
                          builder: (context, c) {
                            final width = c.maxWidth;

                            // Responsive columns (web)
                            int cols;
                            if (width >= 1400) {
                              cols = 4;
                            } else if (width >= 1100) {
                              cols = 3;
                            } else if (width >= 800) {
                              cols = 3;
                            } else {
                              cols = 1;
                            }

                            if (_page.isEmpty) {
                              final hasAny = _all.isNotEmpty;
                              final q = _searchCtrl.text.trim();
                              return _EmptyView(
                                title: hasAny ? 'No results' : 'No alerts yet',
                                subtitle: hasAny
                                    ? (q.isEmpty ? 'Try another search.' : 'No matches for “$q”.')
                                    : 'Alerts will appear here once they are generated.',
                              );
                            }

                            // Use mainAxisExtent to avoid chip overflow
                            return GridView.builder(
                              shrinkWrap: true,
                              primary: false,
                              itemCount: _page.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                crossAxisSpacing: 14,
                                mainAxisSpacing: 14,
                                mainAxisExtent: 150, // SAFE HEIGHT -> prevents overflow
                              ),
                              itemBuilder: (context, i) {
                                final d = _page[i];
                                return _AlertCard(
                                  title: d.alertName ?? '-',
                                  priority: d.priority ?? '-',
                                  type: d.type ?? '-',
                                  remarks: _pickRemarks(d),
                                  dateTime: _dateTimeText(d.date, d.time),
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  // Footer - pagination
                  _Pager(
                    total: _filtered().length,
                    pageSize: _pageSize,
                    pageIndex: _pageIndex,
                    onPageChanged: (idx) {
                      setState(() {
                        _pageIndex = idx;
                        _rebuildPage();
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/* -------------------- UI Pieces -------------------- */

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.title,
    required this.priority,
    required this.type,
    required this.remarks,
    required this.dateTime,
  });

  final String title;
  final String priority;
  final String type;
  final String remarks;
  final String dateTime;

  @override
  Widget build(BuildContext context) {
    final (pBg, pBd, pInk, pIcon) = _priorityStyle(priority);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(blurRadius: 10, spreadRadius: -6, offset: Offset(0, 8), color: Color(0x13000000)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Header row: Title + Date
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Date & Time',
                      style: TextStyle(fontSize: 11, color: Color(0xFF6B7280), fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(dateTime,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF111827), fontWeight: FontWeight.w700)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Chips row: Priority, Type, Remarks
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _SoftChip(
                  icon: pIcon,
                  label: priority.isEmpty ? '-' : priority,
                  bg: pBg, bd: pBd, ink: pInk,
                ),
                _SoftChip(
                  icon: Icons.category_outlined,
                  label: type.isEmpty ? '-' : type,
                  bg: const Color(0xFFEFF6FF),
                  bd: const Color(0xFFBFDBFE),
                  ink: const Color(0xFF1D4ED8),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Returns (bg, border, ink, icon)
  static (Color, Color, Color, IconData) _priorityStyle(String p) {
    final s = p.toLowerCase();
    if (s.contains('high') || s.contains('critical')) {
      return (const Color(0xFFFFF1F2), const Color(0xFFFECACA), const Color(0xFFB91C1C), Icons.priority_high);
    } else if (s.contains('medium')) {
      return (const Color(0xFFFFFBEB), const Color(0xFFFDE68A), const Color(0xFF92400E), Icons.error_outline);
    } else if (s.contains('low')) {
      return (const Color(0xFFECFDF5), const Color(0xFFA7F3D0), const Color(0xFF065F46), Icons.low_priority);
    }
    return (const Color(0xFFF3F4F6), const Color(0xFFE5E7EB), const Color(0xFF374151), Icons.help_outline);
  }
}

class _SoftChip extends StatelessWidget {
  const _SoftChip({
    required this.icon,
    required this.label,
    required this.bg,
    required this.bd,
    required this.ink,
  });

  final IconData icon;
  final String label;
  final Color bg, bd, ink;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: bd),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: ink),
          const SizedBox(width: 6),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ink)),
        ],
      ),
    );
  }
}

class _PageSizePicker extends StatelessWidget {
  const _PageSizePicker({required this.sizes, required this.value, required this.onChanged});

  final List<int> sizes;
  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('Rows:', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(width: 8),
        SizedBox(
          height: 36,
          child: DropdownButton<int>(
            value: value,
            onChanged: (v) => v == null ? null : onChanged(v),
            items: sizes.map((e) => DropdownMenuItem(value: e, child: Text('$e'))).toList(),
          ),
        ),
      ],
    );
  }
}

class _Pager extends StatelessWidget {
  const _Pager({
    required this.total,
    required this.pageSize,
    required this.pageIndex,
    required this.onPageChanged,
  });

  final int total, pageSize, pageIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final pageCount = total == 0 ? 1 : ((total - 1) ~/ pageSize) + 1;
    final canPrev = pageIndex > 0;
    final canNext = pageIndex < pageCount - 1;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE5E7EB)))),
      child: Row(
        children: [
          Text('Showing page ${pageIndex + 1} of $pageCount'),
          const Spacer(),
          TextButton.icon(
            onPressed: canPrev ? () => onPageChanged(pageIndex - 1) : null,
            icon: const Icon(Icons.chevron_left),
            label: const Text('Prev'),
          ),
          const SizedBox(width: 6),
          TextButton.icon(
            onPressed: canNext ? () => onPageChanged(pageIndex + 1) : null,
            icon: const Icon(Icons.chevron_right),
            label: const Text('Next'),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.title, required this.subtitle});
  final String title, subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48),
      alignment: Alignment.center,
      child: Column(
        children: [
          const Icon(Icons.notifications_none, size: 54, color: Color(0xFF9CA3AF)),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280))),
        ],
      ),
    );
  }
}
