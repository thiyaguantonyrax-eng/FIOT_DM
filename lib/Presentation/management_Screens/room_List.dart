import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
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
  List<RoomModel> _all = const [];
  List<RoomModel> _view = const [];

  final ScrollController _vCtrl = ScrollController();
  final ScrollController _hCtrl = ScrollController();

  int _rowsPerPage = 8;
  final List<int> _availableRows = const [8, 16, 32];

  int _pageIndex = 0;
  bool _isMobile = false;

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

    setState(() {
      _view = data;
      _pageIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    _isMobile = size.width < 768;

    final roomsAsync = ref.watch(getAllRoomNotifier(Helper.userId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Padding(
          padding: _isMobile
              ? const EdgeInsets.all(8.0)
              : const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: _isMobile ? 16 : 24),
              Expanded(
                child: roomsAsync.when(
                  loading: () => _buildLoadingState(),
                  error: (e, st) => _buildErrorState(e.toString()),
                  data: (roomData) {
                    final List<RoomModel> loaded = roomData is List<RoomModel>
                        ? roomData
                        : (roomData as List)
                        .map((x) => x is RoomModel
                        ? x
                        : RoomModel.fromJson(
                        Map<String, dynamic>.from(x)))
                        .toList();

                    _all = loaded;
                    _applyFilter();

                    return _buildRoomList();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Icon
        Container(
          width: _isMobile ? 36 : 44,
          height: _isMobile ? 36 : 44,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(_isMobile ? 10 : 12),
          ),
          child: Icon(
            Icons.meeting_room_rounded,
            color: Colors.white,
            size: _isMobile ? 18 : 22,
          ),
        ),

        SizedBox(width: _isMobile ? 10 : 14),

        // Title + subtitle
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Rooms Management',
                style: GoogleFonts.inter(
                  fontSize: _isMobile ? 13 : 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                  color: const Color(0xFF111827),
                ),
              ),
              SizedBox(height: _isMobile ? 2 : 4),
              Text(
                'Manage and monitor all your rooms in one place',
                style: GoogleFonts.inter(
                  fontSize: _isMobile ? 11 : 13,
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),

        Spacer(),

        // Search bar on the same row (right side)
        Flexible(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              // prevent overflowing on small screens
              maxWidth: _isMobile ? 180 : 280,
            ),
            child: _buildSearchBar(),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_isMobile ? 10 : 14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0x0D000000),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: _isMobile ? 8 : 14,
        vertical: _isMobile ? 6 : 10,
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: const Color(0xFF9CA3AF),
                  size: _isMobile ? 18 : 20,
                ),
                suffixIcon: _search.text.isNotEmpty
                    ? IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: const Color(0xFF9CA3AF),
                    size: _isMobile ? 14 : 16,
                  ),
                  onPressed: () {
                    _search.clear();
                    _applyFilter();
                  },
                ) : null,
                hintText: 'Search rooms...',
                hintStyle: GoogleFonts.inter(
                  color: const Color(0xFF9CA3AF),
                  fontSize: _isMobile ? 11 : 12,
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
              style: GoogleFonts.inter(
                fontSize: _isMobile ? 11 : 12,
                color: const Color(0xFF111827),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomList() {
    final total = _view.length;
    final pageCount = total == 0 ? 1 : ((total - 1) ~/ _rowsPerPage) + 1;
    final start = _pageIndex * _rowsPerPage;
    final end = math.min(start + _rowsPerPage, total);
    final slice = start < total ? _view.sublist(start, end) : const <RoomModel>[];

    if (slice.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      children: [
        _buildStatsBar(total),
        SizedBox(height: _isMobile ? 12 : 16),
        Expanded(
          child: GridView.builder(
            controller: _vCtrl,
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _isMobile ? 1 : _getColumnCount(),
              mainAxisSpacing: _isMobile ? 10 : 14,
              crossAxisSpacing: _isMobile ? 10 : 14,
              childAspectRatio: _isMobile ? 2.1 : 3.1,
              mainAxisExtent: _isMobile ? null : 190,
            ),
            itemCount: slice.length,
            itemBuilder: (context, index) => _RoomCard(
              room: slice[index],
              index: index,
              isMobile: _isMobile,
            ),
          ),
        ),
        SizedBox(height: _isMobile ? 12 : 16),
        if (pageCount > 1) _buildPagination(pageCount),
      ],
    );
  }

  Widget _buildStatsBar(int total) {
    final activeCount = _all.where((r) {
      try {
        return (r as dynamic).isActive as bool? ?? true;
      } catch (_) {
        return true;
      }
    }).length;

    final deviceCount = _all.fold<int>(0, (sum, r) {
      try {
        return sum + ((r as dynamic).deviceCount as int? ?? 0);
      } catch (_) {
        return sum;
      }
    });

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: _isMobile ? 10 : 16,
        vertical: _isMobile ? 8 : 12,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_isMobile ? 10 : 14),
      ),
      child: _isMobile
          ? Column(
        children: [
          _StatItem(
            label: 'Total Rooms',
            value: total.toString(),
            icon: Icons.meeting_room_outlined,
            color: const Color(0xFF4F46E5),
            isMobile: _isMobile,
          ),
          SizedBox(height: 8),
          _StatItem(
            label: 'Active',
            value: activeCount.toString(),
            icon: Icons.check_circle_outline,
            color: const Color(0xFF10B981),
            isMobile: _isMobile,
          ),
          SizedBox(height: 8),
          _StatItem(
            label: 'Devices',
            value: deviceCount.toString(),
            icon: Icons.devices_other,
            color: const Color(0xFFF59E0B),
            isMobile: _isMobile,
          ),
        ],
      )
          : Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          _StatItem(
            label: 'Total Rooms',
            value: total.toString(),
            icon: Icons.meeting_room_outlined,
            color: const Color(0xFF4F46E5),
            isMobile: _isMobile,
          ),
          SizedBox(width: 16),
          Container(
            height: 28,
            width: 1,
            color: const Color(0xFFD1D5DB),
          ),
          SizedBox(width: 16),
          _StatItem(
            label: 'Active',
            value: activeCount.toString(),
            icon: Icons.check_circle_outline,
            color: const Color(0xFF10B981),
            isMobile: _isMobile,
          ),
          SizedBox(width: 16),
          Container(
            height: 28,
            width: 1,
            color: const Color(0xFFD1D5DB),
          ),
          SizedBox(width: 16),
          _StatItem(
            label: 'Devices',
            value: deviceCount.toString(),
            icon: Icons.devices_other,
            color: const Color(0xFFF59E0B),
            isMobile: _isMobile,
          ),
        ],
      ),
    );

  }

  Widget _buildEmptyState() {
    return Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: _isMobile ? 260 : 380),
        padding: EdgeInsets.all(_isMobile ? 20 : 26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_isMobile ? 14 : 18),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0D000000),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _isMobile ? 70 : 90,
              height: _isMobile ? 70 : 90,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF3F4F6), Color(0xFFE5E7EB)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.meeting_room_outlined,
                size: 36,
                color: Color(0xFF9CA3AF),
              ),
            ),
            SizedBox(height: _isMobile ? 12 : 18),
            Text(
              'No rooms found',
              style: GoogleFonts.inter(
                fontSize: _isMobile ? 16 : 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF111827),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'Try adjusting your search',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: _isMobile ? 12 : 13,
                color: const Color(0xFF6B7280),
              ),
            ),
            SizedBox(height: _isMobile ? 16 : 22),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(_isMobile ? 8 : 10),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {},
                  borderRadius: BorderRadius.circular(_isMobile ? 8 : 10),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _isMobile ? 18 : 22,
                      vertical: _isMobile ? 9 : 11,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: _isMobile ? 6 : 8),
                        Text(
                          'Create Room',
                          style: GoogleFonts.inter(
                            fontSize: _isMobile ? 13 : 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPagination(int pageCount) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: _isMobile ? 10 : 16,
        vertical: _isMobile ? 8 : 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(_isMobile ? 10 : 12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Row(
            children: [
              Text(
                'Rows:',
                style: GoogleFonts.inter(
                  fontSize: _isMobile ? 11 : 12,
                  color: const Color(0xFF6B7280),
                ),
              ),
              const SizedBox(width: 4),
              DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _rowsPerPage,
                  onChanged: (value) {
                    setState(() {
                      _rowsPerPage = value!;
                      _pageIndex = 0;
                    });
                  },
                  items: _availableRows.map((value) {
                    return DropdownMenuItem<int>(
                      value: value,
                      child: Text(
                        value.toString(),
                        style: GoogleFonts.inter(
                          fontSize: _isMobile ? 11 : 12,
                          color: const Color(0xFF111827),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            '${_pageIndex * _rowsPerPage + 1}-${math.min((_pageIndex + 1) * _rowsPerPage, _view.length)} of ${_view.length}',
            style: GoogleFonts.inter(
              fontSize: _isMobile ? 11 : 12,
              color: const Color(0xFF6B7280),
            ),
          ),
          SizedBox(width: _isMobile ? 8 : 12),
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                IconButton(
                  onPressed: _pageIndex == 0
                      ? null
                      : () => setState(() => _pageIndex--),
                  icon: Icon(
                    Icons.chevron_left_rounded,
                    color: _pageIndex == 0
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFF374151),
                    size: _isMobile ? 18 : 20,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: _isMobile ? 6 : 8,
                    vertical: _isMobile ? 4 : 6,
                  ),
                ),
                Container(
                  width: 1,
                  height: _isMobile ? 20 : 24,
                  color: const Color(0xFFE5E7EB),
                ),
                IconButton(
                  onPressed: _pageIndex >= pageCount - 1
                      ? null
                      : () => setState(() => _pageIndex++),
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: _pageIndex >= pageCount - 1
                        ? const Color(0xFFD1D5DB)
                        : const Color(0xFF374151),
                    size: _isMobile ? 18 : 20,
                  ),
                  padding: EdgeInsets.symmetric(
                    horizontal: _isMobile ? 6 : 8,
                    vertical: _isMobile ? 4 : 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- LOADING / ERROR ----------------

  Widget _buildLoadingState() {
    final shimmerCount = _isMobile ? 4 : 8;

    return Column(
      children: [
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: _isMobile ? 10 : 16,
            vertical: _isMobile ? 8 : 12,
          ),
          decoration: BoxDecoration(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(_isMobile ? 10 : 14),
          ),
          child: Shimmer.fromColors(
            baseColor: const Color(0xFFE5E7EB),
            highlightColor: const Color(0xFFF3F4F6),
            child: _isMobile
                ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ShimmerStatItem(isMobile: _isMobile),
                const SizedBox(height: 8),
                _ShimmerStatItem(isMobile: _isMobile),
                const SizedBox(height: 8),
                _ShimmerStatItem(isMobile: _isMobile),
              ],
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ShimmerStatItem(isMobile: _isMobile),
                SizedBox(width: _isMobile ? 12 : 16),
                Container(
                  height: _isMobile ? 24 : 28,
                  width: 1,
                  color: const Color(0xFFE5E7EB),
                ),
                SizedBox(width: _isMobile ? 12 : 16),
                _ShimmerStatItem(isMobile: _isMobile),
                SizedBox(width: _isMobile ? 12 : 16),
                Container(
                  height: _isMobile ? 24 : 28,
                  width: 1,
                  color: const Color(0xFFE5E7EB),
                ),
                SizedBox(width: _isMobile ? 12 : 16),
                _ShimmerStatItem(isMobile: _isMobile),
              ],
            ),
          ),
        ),
        SizedBox(height: _isMobile ? 12 : 16),
        Expanded(
          child: GridView.builder(
            padding: EdgeInsets.zero,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _isMobile ? 1 : _getColumnCount(),
              mainAxisSpacing: _isMobile ? 10 : 14,
              crossAxisSpacing: _isMobile ? 10 : 14,
              childAspectRatio: _isMobile ? 2.1 : 3.1,
              mainAxisExtent: _isMobile ? null : 150,
            ),
            itemCount: shimmerCount,
            itemBuilder: (context, index) =>
                _ShimmerRoomCard(isMobile: _isMobile),
          ),
        ),
      ],
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Container(
        constraints: BoxConstraints(maxWidth: _isMobile ? 260 : 380),
        padding: EdgeInsets.all(_isMobile ? 20 : 26),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(_isMobile ? 14 : 18),
          border: Border.all(color: const Color(0xFFFEE2E2)),
          boxShadow: [
            BoxShadow(
              color: const Color(0x0D000000),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: _isMobile ? 56 : 72,
              height: _isMobile ? 56 : 72,
              decoration: const BoxDecoration(
                color: Color(0xFFFEE2E2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                size: 32,
                color: Color(0xFFDC2626),
              ),
            ),
            SizedBox(height: _isMobile ? 12 : 16),
            Text(
              'Failed to load',
              style: GoogleFonts.inter(
                fontSize: _isMobile ? 15 : 16,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFDC2626),
              ),
            ),
            SizedBox(height: 4),
            Text(
              error.length > 80 ? '${error.substring(0, 80)}...' : error,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                fontSize: _isMobile ? 11 : 12,
                color: const Color(0xFF6B7280),
              ),
            ),
            SizedBox(height: _isMobile ? 12 : 16),
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFDC2626), Color(0xFFEF4444)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    ref.refresh(getAllRoomNotifier(Helper.userId));
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _isMobile ? 18 : 22,
                      vertical: _isMobile ? 9 : 11,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.refresh_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                        SizedBox(width: _isMobile ? 6 : 8),
                        Text(
                          'Retry',
                          style: GoogleFonts.inter(
                            fontSize: _isMobile ? 13 : 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _getColumnCount() {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1800) return 6;
    if (width >= 1400) return 5;
    if (width >= 1200) return 4;
    if (width >= 900) return 3;
    return 2;
  }
}

class _RoomCard extends StatefulWidget {
  const _RoomCard({
    required this.room,
    required this.index,
    required this.isMobile,
  });

  final RoomModel room;
  final int index;
  final bool isMobile;

  @override
  State<_RoomCard> createState() => __RoomCardState();
}

class __RoomCardState extends State<_RoomCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final r = widget.room;
    final name = (r.roomName).trim().isNotEmpty ? r.roomName : '—';
    final site = (r.siteName).trim().isNotEmpty ? r.siteName : '—';

    final int devices = (() {
      try {
        return (r as dynamic).deviceCount as int? ?? 0;
      } catch (_) {
        return 0;
      }
    })();

    final bool isActive = (() {
      try {
        return (r as dynamic).isActive as bool? ?? true;
      } catch (_) {
        return true;
      }
    })();

    final theme = _accentFor(widget.index);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      transform: Matrix4.identity()..translate(0.0, _hover ? -2.0 : 0.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(widget.isMobile ? 12 : 14),
        border: Border.all(
          color: _hover
              ? theme.primary.withOpacity(0.2)
              : const Color(0xFFE5E7EB),
          width: _hover ? 1.3 : 1,
        ),
        boxShadow: _hover
            ? [
          BoxShadow(
            color: theme.primary.withOpacity(0.08),
            blurRadius: 14,
            spreadRadius: 1,
            offset: const Offset(0, 3),
          ),
        ] : [
          const BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: Padding(
          padding: widget.isMobile ? const EdgeInsets.all(10) : const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: widget.isMobile ? 36 : 42,
                    height: widget.isMobile ? 36 : 42,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          theme.primary.withOpacity(0.1),
                          theme.secondary.withOpacity(0.1),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius:
                      BorderRadius.circular(widget.isMobile ? 10 : 12),
                      border: Border.all(
                        color: theme.primary.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'R',
                        style: GoogleFonts.inter(
                          fontSize: widget.isMobile ? 15 : 17,
                          fontWeight: FontWeight.w800,
                          color: theme.primary,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: widget.isMobile ? 8 : 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: widget.isMobile ? 13 : 14,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF111827),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Room',
                          style: GoogleFonts.inter(
                            fontSize: widget.isMobile ? 10 : 11,
                            color: const Color(0xFF6B7280),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: widget.isMobile ? 8 : 10,
                      vertical: widget.isMobile ? 3 : 4,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFFD1FAE5)
                          : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            color: isActive
                                ? const Color(0xFF10B981)
                                : const Color(0xFF9CA3AF),
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: widget.isMobile ? 3 : 4),
                        Text(
                          isActive ? 'Active' : 'Inactive',
                          style: GoogleFonts.inter(
                            fontSize: widget.isMobile ? 9 : 10,
                            fontWeight: FontWeight.w600,
                            color: isActive
                                ? const Color(0xFF065F46)
                                : const Color(0xFF4B5563),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: widget.isMobile ? 10 : 12),

              // Site info
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: widget.isMobile ? 14 : 15,
                    color: const Color(0xFF6B7280),
                  ),
                  SizedBox(width: widget.isMobile ? 6 : 8),
                  Expanded(
                    child: Text(
                      site,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: widget.isMobile ? 11 : 12,
                        color: const Color(0xFF374151),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: widget.isMobile ? 10 : 12),

              // Devices info
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.isMobile ? 8 : 10,
                  vertical: widget.isMobile ? 7 : 8,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      theme.primary.withOpacity(0.05),
                      theme.secondary.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius:
                  BorderRadius.circular(widget.isMobile ? 8 : 10),
                  border: Border.all(
                    color: theme.primary.withOpacity(0.1),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: widget.isMobile ? 28 : 32,
                      height: widget.isMobile ? 28 : 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                        BorderRadius.circular(widget.isMobile ? 6 : 8),
                        border: Border.all(
                          color: theme.primary.withOpacity(0.2),
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.devices_other,
                          size: widget.isMobile ? 14 : 16,
                          color: theme.primary,
                        ),
                      ),
                    ),
                    SizedBox(width: widget.isMobile ? 8 : 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Devices',
                          style: GoogleFonts.inter(
                            fontSize: widget.isMobile ? 10 : 11,
                            color: const Color(0xFF6B7280),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '$devices',
                          style: GoogleFonts.inter(
                            fontSize: widget.isMobile ? 15 : 16,
                            fontWeight: FontWeight.w800,
                            color: theme.primary,
                          ),
                        ),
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

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.isMobile,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 10 : 12,
        vertical: isMobile ? 6 : 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: isMobile ? 26 : 30,
            height: isMobile ? 26 : 30,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
            ),
            child: Center(
              child: Icon(
                icon,
                color: color,
                size: isMobile ? 14 : 16,
              ),
            ),
          ),
          SizedBox(width: isMobile ? 6 : 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: isMobile ? 10 : 11,
                  color: const Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: isMobile ? 13 : 14,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF111827),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ShimmerStatItem extends StatelessWidget {
  const _ShimmerStatItem({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE5E7EB),
      highlightColor: const Color(0xFFF3F4F6),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isMobile ? 10 : 12,
          vertical: isMobile ? 6 : 8,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: isMobile ? 26 : 30,
              height: isMobile ? 26 : 30,
              decoration: BoxDecoration(
                color: const Color(0xFFE5E7EB),
                borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
              ),
            ),
            SizedBox(width: isMobile ? 6 : 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 50,
                  height: 9,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  width: 30,
                  height: 13,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ShimmerRoomCard extends StatelessWidget {
  const _ShimmerRoomCard({required this.isMobile});

  final bool isMobile;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color(0xFFE5E7EB),
      highlightColor: const Color(0xFFF3F4F6),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(isMobile ? 12 : 14),
          border: Border.all(color: const Color(0xFFE5E7EB)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        padding: isMobile ? const EdgeInsets.all(10) : const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: isMobile ? 36 : 42,
                  height: isMobile ? 36 : 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(isMobile ? 10 : 12),
                  ),
                ),
                SizedBox(width: isMobile ? 8 : 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: isMobile ? 14 : 16,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 40,
                        height: isMobile ? 9 : 10,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 58,
                  height: 18,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE5E7EB),
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 10 : 12),
            Row(
              children: [
                Container(
                  width: isMobile ? 14 : 16,
                  height: isMobile ? 14 : 16,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE5E7EB),
                    shape: BoxShape.circle,
                  ),
                ),
                SizedBox(width: isMobile ? 6 : 8),
                Expanded(
                  child: Container(
                    height: isMobile ? 11 : 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: isMobile ? 10 : 12),
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 8 : 10,
                vertical: isMobile ? 7 : 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(isMobile ? 8 : 10),
              ),
              child: Row(
                children: [
                  Container(
                    width: isMobile ? 28 : 32,
                    height: isMobile ? 28 : 32,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(isMobile ? 6 : 8),
                    ),
                  ),
                  SizedBox(width: isMobile ? 8 : 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 50,
                        height: 9,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 30,
                        height: isMobile ? 13 : 14,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Container(
                    width: isMobile ? 26 : 30,
                    height: isMobile ? 26 : 30,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5E7EB),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- COLORS ----------------

class _ColorScheme {
  const _ColorScheme({
    required this.primary,
    required this.secondary,
  });

  final Color primary;
  final Color secondary;
}

_ColorScheme _accentFor(int index) {
  final schemes = [
    const _ColorScheme(
      primary: Color(0xFF4F46E5),
      secondary: Color(0xFF818CF8),
    ),
    const _ColorScheme(
      primary: Color(0xFF059669),
      secondary: Color(0xFF10B981),
    ),
    const _ColorScheme(
      primary: Color(0xFFDC2626),
      secondary: Color(0xFFEF4444),
    ),
    const _ColorScheme(
      primary: Color(0xFF7C3AED),
      secondary: Color(0xFFA78BFA),
    ),
    const _ColorScheme(
      primary: Color(0xFFEA580C),
      secondary: Color(0xFFF97316),
    ),
    const _ColorScheme(
      primary: Color(0xFF0EA5E9),
      secondary: Color(0xFF38BDF8),
    ),
    const _ColorScheme(
      primary: Color(0xFF8B5CF6),
      secondary: Color(0xFFA78BFA),
    ),
    const _ColorScheme(
      primary: Color(0xFFD97706),
      secondary: Color(0xFFF59E0B),
    ),
  ];
  return schemes[index % schemes.length];
}
