import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart'; // 🆕 shimmer
import '../../Helper/helper.dart';
import '../../Models/Site/site_Model.dart';
import '../../Riverpod/site_Notifier/site_Details.dart';

class SitesListWebUI extends ConsumerStatefulWidget {
  const SitesListWebUI({super.key});
  @override
  ConsumerState<SitesListWebUI> createState() => _SitesListWebUIState();
}

class _SitesListWebUIState extends ConsumerState<SitesListWebUI> {
  final ScrollController _scroll = ScrollController();
  final TextEditingController _search = TextEditingController(); // 🆕 Search controller

  List<SiteModel> _allSites = const []; // 🆕 Original data
  List<SiteModel> _filteredSites = const []; // 🆕 Filtered/View data

  int _pageSize = 12; // 🆕 Initial page size
  final List<int> _availableRows = const [8, 12, 20]; // 🆕 Page size options
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _search.addListener(_applyFilter); // Listen for search text changes
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.removeListener(_applyFilter);
    _search.dispose();
    super.dispose();
  }

  // 🆕 Filtering logic
  void _applyFilter() {
    final q = _search.text.trim().toLowerCase();

    // Filter by siteName
    final data = q.isEmpty
        ? _allSites
        : _allSites.where((s) => (s.siteName ?? '').toLowerCase().contains(q)).toList();

    // Update view and reset to first page
    setState(() {
      _filteredSites = data;
      _pageIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final siteAsync = ref.watch(getSiteListNotifier(Helper.userId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // ← added background scaffold color
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Header (UI-only upgraded)
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sites',
                      style: GoogleFonts.inter(
                        fontSize: 16.0, // ← made heading bigger
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'List of Sites on the platform',
                      style: GoogleFonts.inter(
                        color: const Color(0xFF64748B),
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 50),
                Row(
                  children: [
                    SizedBox(
                      width: 320,
                      child: TextField(
                        controller: _search,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8)),
                          hintText: 'Search Site Name...',
                          hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
                          border: const OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFFE5E7EB)),
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          enabledBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFFE5E7EB)),
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          focusedBorder: const OutlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF2563EB)),
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                        ),
                        style: GoogleFonts.inter(color: const Color(0xFF0F172A)),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: siteAsync.when(
                // 🆕 Shimmer loading grid that mirrors final card layout
                loading: () {
                  final cols = _calcCols(context);
                  return _ShimmerGrid(controller: _scroll, cols: cols);
                },
                error: (e, _) => Center(child: Text('Failed to load sites: $e')),
                data: (sitedata) {
                  final List<SiteModel> loaded = sitedata is List<SiteModel>
                      ? sitedata
                      : (sitedata as List).map((x) => x is SiteModel
                      ? x
                      : SiteModel.fromJson(Map<String, dynamic>.from(x))).toList();

                  // 🆕 Must update _allSites and apply filter on fresh data
                  _allSites = loaded;
                  _applyFilter(); // This calls setState and updates _filteredSites

                  final all = _filteredSites;
                  final pageCount = all.isEmpty ? 1 : ((all.length - 1) ~/ _pageSize) + 1;
                  final start = _pageIndex * _pageSize;
                  final end = math.min(start + _pageSize, all.length);
                  final slice = start < all.length ? all.sublist(start, end) : const <SiteModel>[];

                  if (slice.isEmpty) {
                    return const _EmptyBox();
                  }

                  final cols = _calcCols(context);

                  return Column(
                    children: [
                      Expanded(
                        child: Scrollbar(
                          controller: _scroll,
                          thumbVisibility: true,
                          child: GridView.builder(
                            controller: _scroll,
                            padding: const EdgeInsets.only(bottom: 8),
                            itemCount: slice.length,
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: cols,
                              mainAxisExtent: 176, // was ~152; give room for the new layout
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                            itemBuilder: (_, i) => _CompanyCard(site: slice[i]),
                          ),
                        ),
                      ),
                      // Pagination bar (UI-only polish)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '${start + 1}-$end of ${all.length}', // 🆕 Show count
                            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B), fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(width: 16),

                          const SizedBox(width: 6),
                          // Only show page numbers if there are more than 1 page
                          if (pageCount > 1) ...List.generate(pageCount, (i) {
                            final sel = i == _pageIndex;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: ChoiceChip(
                                label: Text(
                                  '${i + 1}',
                                  style: GoogleFonts.inter(
                                    fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                                    color: sel ? Colors.white : const Color(0xFF0F172A),
                                  ),
                                ),
                                selected: sel,
                                onSelected: (v) => setState(() => _pageIndex = i),
                                visualDensity: VisualDensity.compact,
                                selectedColor: const Color(0xFF2563EB),
                                backgroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  side: BorderSide(color: sel ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB)),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(width: 6),
                        ],
                      ),
                      const SizedBox(height: 6),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _calcCols(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    int cols = 4;
    if (w < 1400) cols = 4;
    if (w < 1000) cols = 2;
    return cols;
  }
}

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({required this.site});
  final SiteModel site;

  @override
  Widget build(BuildContext context) {
    final name = (site.siteName ?? '').trim().isNotEmpty ? site.siteName!.trim() : '—';
    final addr = (site.siteAddress.district ?? '').trim().isNotEmpty
        ? site.siteAddress.district!.trim()
        : '—';

    final rooms   = site.roomCount   ?? 0;
    final devices = site.deviceCount ?? 0;
    final active  = site.isActive ?? true;

    final accent = _accentFor(name);

    return Material(
      color: Colors.white,
      elevation: 0,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () {}, // your navigation stays here
        splashColor: const Color(0x112563EB),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: const [
              BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 2)),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top row: logo + title + "category"
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AccentAvatar(
                    text: name.isNotEmpty ? name[0].toUpperCase() : 'S',
                    gradient: accent.gradient,
                    borderColor: accent.border,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.0,
                            color: const Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 2),
                        // "Category" line
                        Text(
                          'Location',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF9AA3B2),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Two info lines
              Text(
                addr == '—' ? '—' : 'Address · $addr',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFF475569),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Devices · $devices  •  Rooms · $rooms',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFF475569),
                  fontWeight: FontWeight.w500,
                ),
              ),

              const Spacer(),

              // Bottom row: big number
              Row(
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: devices.toString(),
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            height: 1.0,
                            color: const Color(0xFF5B21B6), // deep purple
                          ),
                        ),
                        TextSpan(
                          text: ' devices',
                          style: GoogleFonts.inter(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentAvatar extends StatelessWidget {
  const _AccentAvatar({required this.text, required this.gradient, required this.borderColor});
  final String text;
  final Gradient gradient;
  final Color borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: gradient,
        border: Border.all(color: borderColor),
        boxShadow: const [
          BoxShadow(color: Color(0x12000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: const Color(0xFF1F1147),
        ),
      ),
    );
  }
}

class _AccentTheme {
  const _AccentTheme(this.gradient, this.border);
  final Gradient gradient;
  final Color border;
}

_AccentTheme _accentFor(String key) {
  final idx = (key.hashCode & 0x7FFFFFFF) % 6;
  switch (idx) {
    case 0:
      return _AccentTheme(
        const LinearGradient(colors: [Color(0xFFFDE7FF), Color(0xFFE8E7FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        const Color(0xFFDCD7FF),
      );
    case 1:
      return _AccentTheme(
        const LinearGradient(colors: [Color(0xFFE0FBFF), Color(0xFFE7F0FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        const Color(0xFFCFE7FF),
      );
    case 2:
      return _AccentTheme(
        const LinearGradient(colors: [Color(0xFFE6FFF4), Color(0xFFE9FFF9)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        const Color(0xFFCCF5E5),
      );
    case 3:
      return _AccentTheme(
        const LinearGradient(colors: [Color(0xFFFFF0E1), Color(0xFFFFF4E7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        const Color(0xFFFFE2C6),
      );
    case 4:
      return _AccentTheme(
        const LinearGradient(colors: [Color(0xFFFFE6EA), Color(0xFFFFEEF1)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        const Color(0xFFFFD3DC),
      );
    default:
      return _AccentTheme(
        const LinearGradient(colors: [Color(0xFFEFF8FF), Color(0xFFEAF2FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        const Color(0xFFD7E7FF),
      );
  }
}

class _EmptyBox extends StatelessWidget {
  const _EmptyBox();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Container(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5E7EB)),
            boxShadow: const [
              BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 3)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Gradient icon badge (same vibe as your cards)
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFD8B4FE), Color(0xFFB39DFF)], // soft purple
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(color: Color(0x1A7C3AED), blurRadius: 10, offset: Offset(0, 4)),
                  ],
                ),
                child: const Icon(Icons.search_off_rounded, size: 32, color: Color(0xFF4C1D95)),
              ),
              const SizedBox(height: 16),
              Text(
                'No results found',
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Try adjusting your search or filters.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  color: const Color(0xFF64748B),
                  height: 1.25,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------------
/// Shimmer loading grid that matches card layout
/// ---------------------------------------------------------------------------
class _ShimmerGrid extends StatelessWidget {
  const _ShimmerGrid({required this.controller, required this.cols, this.itemCount = 8});
  final ScrollController controller;
  final int cols;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: controller,
      thumbVisibility: true,
      child: GridView.builder(
        controller: controller,
        padding: const EdgeInsets.only(bottom: 8),
        itemCount: itemCount,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: cols,
          mainAxisExtent: 176,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
        ),
        itemBuilder: (_, __) => const _ShimmerCard(),
      ),
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE5E7EB),
      highlightColor: const Color(0xFFF3F4F6),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 2)),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // top row avatar + title lines
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // avatar box
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5E7EB)),
                  ),
                ),
                const SizedBox(width: 12),
                // title + subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _bar(width: 180, height: 16),
                      const SizedBox(height: 8),
                      _bar(width: 80, height: 12),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _bar(width: 200, height: 13),
            const SizedBox(height: 6),
            _bar(width: 160, height: 13),
            const Spacer(),
            _bar(width: 100, height: 20),
          ],
        ),
      ),
    );
  }

  static Widget _bar({double width = double.infinity, double height = 12}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFFE5E7EB),
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
