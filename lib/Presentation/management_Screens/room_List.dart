import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Helper/helper.dart';
import '../../Models/Room/room_Model.dart';
import '../../Riverpod/room_Notifier/room_Details.dart';

class RoomsListScreen extends ConsumerStatefulWidget {
  const RoomsListScreen({super.key});
  @override
  ConsumerState<RoomsListScreen> createState() => __RoomsListScreenState();
}

class __RoomsListScreenState extends ConsumerState<RoomsListScreen> {
  final _search = TextEditingController();
  //final _source = _RoomsDataSource(const <RoomModel>[]);
  List<RoomModel> _all = const [];

  // 🆕 we keep a filtered view for ListView
  List<RoomModel> _view = const [];

  final ScrollController _vCtrl = ScrollController();
  final ScrollController _hCtrl = ScrollController();

  int _rowsPerPage = 5; // we reuse this as page size
  final List<int> _availableRows = const [5, 10, 20];

  // 🆕 simple pagination index for card list
  int _pageIndex = 0;

  @override
  void initState() {
    super.initState();
    _search.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _search.removeListener(_applyFilter);
    _search.dispose();
    _vCtrl.dispose();
    _hCtrl.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final q = _search.text.trim().toLowerCase();
    final data = q.isEmpty
        ? _all
        : _all.where((r) => (r.roomName).toLowerCase().contains(q)).toList();

    // keep DataTable source updated (logic unchanged)
    //_source.setData(data);

    // 🆕 update card list view & reset to first page
    setState(() {
      _view = data;
      _pageIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final roomsAsync = ref.watch(getAllRoomNotifier(Helper.userId));
    return roomsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Failed to load rooms: $e')),
      data: (roomData) {
        final List<RoomModel> loaded = roomData is List<RoomModel>
            ? roomData
            : (roomData as List)
            .map((x) => x is RoomModel ? x : RoomModel.fromJson(Map<String, dynamic>.from(x)))
            .toList();

        _all = loaded;
        // ensure filter applies after fresh data
        _applyFilter();

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Card(
            clipBehavior: Clip.antiAlias,
            elevation: 0.8,
            child: Column(
              children: [

                Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rooms',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'List of Rooms on the platform',
                            style: GoogleFonts.inter(
                              color: const Color(0xFF64748B),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(width: 50),
                      SizedBox(
                        width: 320,
                        child: TextField(
                          controller: _search,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: 'Search Room',
                            hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
                            border: const OutlineInputBorder(),
                            isDense: true,
                          ),
                          style: GoogleFonts.inter(),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final total = _view.length;
                      final pageCount = total == 0 ? 1 : ((total - 1) ~/ _rowsPerPage) + 1;
                      final start = _pageIndex * _rowsPerPage;
                      final end = math.min(start + _rowsPerPage, total);
                      final slice = start < total ? _view.sublist(start, end) : const <RoomModel>[];

                      if (slice.isEmpty) {
                        return Center(
                          child: Text('No rooms found', style: GoogleFonts.inter(color: const Color(0xFF64748B))),
                        );
                      }

                      final w = constraints.maxWidth;
                      int cols = 4;
                      if (w < 1400) cols = 4;
                      if (w < 1000) cols = 2;

                      return Column(
                        children: [
                          // grid
                          Expanded(
                            child: GridView.builder(
                              controller: _vCtrl,
                              padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                              itemCount: slice.length,
                              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisSpacing: 14,
                                crossAxisSpacing: 14,
                                mainAxisExtent: 158, // height similar to the mock
                              ),
                              itemBuilder: (context, i) => _RoomTileCard(room: slice[i]),
                            ),
                          ),

                          // pagination bar (same logic, styled)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 6, 12, 12),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                _PgBtn(
                                  label: 'previous',
                                  onTap: _pageIndex == 0 ? null : () => setState(() => _pageIndex--),
                                ),
                                const SizedBox(width: 6),
                                ...List.generate(pageCount, (i) {
                                  final sel = i == _pageIndex;
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 3),
                                    child: ChoiceChip(
                                      label: Text('${i + 1}', style: GoogleFonts.inter(fontWeight: sel ? FontWeight.w800 : FontWeight.w600)),
                                      selected: sel,
                                      onSelected: (_) => setState(() => _pageIndex = i),
                                      visualDensity: VisualDensity.compact,
                                    ),
                                  );
                                }),
                                const SizedBox(width: 6),
                                _PgBtn(
                                  label: 'next',
                                  onTap: _pageIndex >= pageCount - 1 ? null : () => setState(() => _pageIndex++),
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
            ),
          ),
        );
      },
    );
  }
}

class _RoomTileCard extends StatefulWidget {
  const _RoomTileCard({required this.room});
  final RoomModel room;

  @override
  State<_RoomTileCard> createState() => _RoomTileCardState();
}

class _RoomTileCardState extends State<_RoomTileCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.room;
    final name = (r.roomName).trim().isNotEmpty ? r.roomName : '—';
    final Site = (r.siteName).trim().isNotEmpty ? r.siteName : '—';

    final int devices = (() { try { return (r as dynamic).deviceCount as int? ?? 0; } catch (_) { return 0; } })();
    final bool isActive = (() { try { return (r as dynamic).isActive as bool? ?? true; } catch (_) { return true; } })();
    //final String address = (() { try { return (r as dynamic) as String? ?? '—'; } catch (_) { return '—'; } })();

    final theme = _accentFor(name);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit:  (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        transform: _hover ? (Matrix4.identity()..translate(0.0, -3.0)) : Matrix4.identity(),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            if (_hover)
              const BoxShadow(color: Color(0x22000000), blurRadius: 16, offset: Offset(0, 10))
            else
              const BoxShadow(color: Color(0x12000000), blurRadius: 8, offset: Offset(0, 2)),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          splashColor: const Color(0x11A855F7),
          child: Stack(
            children: [
              // status chip (top-right)
              Positioned(
                right: 10,
                top: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isActive ? const Color(0xFFFF6D00) : const Color(0xFFB0B8C4),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isActive ? 'active' : 'inactive',
                    style: GoogleFonts.inter(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800),
                  ),
                ),
              ),

              // body
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // title row with accent badge
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _AccentBadge(text: name.isNotEmpty ? name[0].toUpperCase() : 'R', theme: theme),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.1, color: const Color(0xFF0F172A)),
                              ),
                              const SizedBox(height: 2),
                              Text('Room', style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w600, color: const Color(0xFF9AA3B2))),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // address
                    Row(
                      children: [
                        const Icon(Icons.place_outlined, size: 16, color: Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            Site,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF475569), fontWeight: FontWeight.w500),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // devices
                    Row(
                      children: [
                        const Icon(Icons.devices_other, size: 16, color: Color(0xFF64748B)),
                        const SizedBox(width: 6),
                        Text('$devices devices', style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF0F172A), fontWeight: FontWeight.w700)),
                      ],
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


class _AccentBadge extends StatelessWidget {
  const _AccentBadge({required this.text, required this.theme});
  final String text;
  final _AccentTheme theme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: theme.gradient,
        border: Border.all(color: theme.border),
        boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      alignment: Alignment.center,
      child: Text(text, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w800, color: theme.textOnBadge)),
    );
  }
}

class _AccentTheme {
  const _AccentTheme({
    required this.gradient,
    required this.border,
    required this.textOnBadge,
    required this.pillBg,
    required this.pillBorder,
    required this.pillDot,
    required this.pillText,
    required this.bigNumber,
  });

  final Gradient gradient;
  final Color border;
  final Color textOnBadge;
  final Color pillBg, pillBorder, pillDot, pillText, bigNumber;
}

_AccentTheme _accentFor(String key) {
  final i = (key.hashCode & 0x7fffffff) % 6;
  switch (i) {
    case 0:
      return _AccentTheme(
        gradient: const LinearGradient(colors: [Color(0xFFFDE7FF), Color(0xFFE8E7FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: const Color(0xFFDCD7FF),
        textOnBadge: const Color(0xFF1F1147),
        pillBg: const Color(0xFFEFFCF3),
        pillBorder: const Color(0xFFB7F0CF),
        pillDot: const Color(0xFF16A34A),
        pillText: const Color(0xFF065F46),
        bigNumber: const Color(0xFF5B21B6),
      );
    case 1:
      return _AccentTheme(
        gradient: const LinearGradient(colors: [Color(0xFFE0FBFF), Color(0xFFE7F0FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: const Color(0xFFCFE7FF),
        textOnBadge: const Color(0xFF0B2850),
        pillBg: const Color(0xFFEFF6FF),
        pillBorder: const Color(0xFFC7DAFE),
        pillDot: const Color(0xFF2563EB),
        pillText: const Color(0xFF1E3A8A),
        bigNumber: const Color(0xFF3730A3),
      );
    case 2:
      return _AccentTheme(
        gradient: const LinearGradient(colors: [Color(0xFFE6FFF4), Color(0xFFE9FFF9)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: const Color(0xFFCCF5E5),
        textOnBadge: const Color(0xFF0E3B2E),
        pillBg: const Color(0xFFF0FDF4),
        pillBorder: const Color(0xFFBBF7D0),
        pillDot: const Color(0xFF22C55E),
        pillText: const Color(0xFF166534),
        bigNumber: const Color(0xFF047857),
      );
    case 3:
      return _AccentTheme(
        gradient: const LinearGradient(colors: [Color(0xFFFFF0E1), Color(0xFFFFF4E7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: const Color(0xFFFFE2C6),
        textOnBadge: const Color(0xFF5E2A00),
        pillBg: const Color(0xFFFFFBEB),
        pillBorder: const Color(0xFFFDE68A),
        pillDot: const Color(0xFFF59E0B),
        pillText: const Color(0xFF7C2D12),
        bigNumber: const Color(0xFFB45309),
      );
    case 4:
      return _AccentTheme(
        gradient: const LinearGradient(colors: [Color(0xFFFFE6EA), Color(0xFFFFEEF1)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: const Color(0xFFFFD3DC),
        textOnBadge: const Color(0xFF4A0019),
        pillBg: const Color(0xFFFFF1F2),
        pillBorder: const Color(0xFFFBCFE8),
        pillDot: const Color(0xFFE11D48),
        pillText: const Color(0xFF9F1239),
        bigNumber: const Color(0xFF9D174D),
      );
    default:
      return _AccentTheme(
        gradient: const LinearGradient(colors: [Color(0xFFEFF8FF), Color(0xFFEAF2FF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
        border: const Color(0xFFD7E7FF),
        textOnBadge: const Color(0xFF10223E),
        pillBg: const Color(0xFFF5F3FF),
        pillBorder: const Color(0xFFE9D5FF),
        pillDot: const Color(0xFF7C3AED),
        pillText: const Color(0xFF5B21B6),
        bigNumber: const Color(0xFF5B21B6),
      );
  }
}


class _PgBtn extends StatelessWidget {
  const _PgBtn({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        visualDensity: VisualDensity.compact,
        side: const BorderSide(color: Color(0xFFE5E7EB)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        foregroundColor: const Color(0xFF0F172A),
        textStyle: GoogleFonts.inter(fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }
}

