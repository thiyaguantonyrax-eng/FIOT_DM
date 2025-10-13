import 'dart:math' as math;
import 'package:fiotplatform_web/Presentation/Engineer/system_Integrator_Registration.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Helper/helper.dart';
import '../../Models/systemIntegrator/system_Integrator_Model.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';
import '../System_Integrator/showdialog.dart';
class SystemIntegratorTableWeb extends ConsumerStatefulWidget {
  const SystemIntegratorTableWeb({super.key});

  @override
  ConsumerState<SystemIntegratorTableWeb> createState() => _SystemIntegratorTableWebState();
}

class _SystemIntegratorTableWebState extends ConsumerState<SystemIntegratorTableWeb> {
  final TextEditingController _search = TextEditingController();

  List<IntegratorData> _all = const [];
  List<IntegratorData> _filtered = const [];

  int _rowsPerPage = 12;
  final List<int> _rowsOptions = const [8, 12, 20, 30];
  int? _sortColumnIndex;
  bool _sortAscending = true;

  @override
  void initState() {
    super.initState();
    _search.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _search.removeListener(_applyFilter);
    _search.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final q = _search.text.trim().toLowerCase();
    final res = q.isEmpty
        ? _all
        : _all.where((x) {
      final name = (x.integratorName ?? '').toLowerCase();
      final email = (x.emailId ?? '').toLowerCase();
      final mobile = (x.mobileNo ?? '').toLowerCase();
      return name.contains(q) || email.contains(q) || mobile.contains(q);
    }).toList();

    setState(() {
      _filtered = res;
    });
  }

  void _sort<T>(Comparable<T> Function(IntegratorData d) getField, int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _sortAscending = ascending;
      _filtered.sort((a, b) {
        final aVal = getField(a);
        final bVal = getField(b);
        return ascending ? Comparable.compare(aVal, bVal) : Comparable.compare(bVal, aVal);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final asyncList = ref.watch(getSystemIntegratorAllNotifier);

    final themeText = GoogleFonts.inter;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 0.8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Engineer',
                              style: themeText(
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.2,
                                color: const Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Manage integrators and their assigned clients',
                              style: themeText(
                                fontSize: 13.5,
                                color: const Color(0xFF64748B),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),

                      Row(
                        children: [
                          SizedBox(
                            width: 320,
                            child: TextField(
                              controller: _search,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8)),
                                hintText: 'Search name / email / mobile…',
                                hintStyle: themeText(color: const Color(0xFF94A3B8)),
                                border: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFFE5E7EB)),
                                  borderRadius: BorderRadius.all(Radius.circular(10)),
                                ),
                                enabledBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFFE5E7EB)),
                                  borderRadius: BorderRadius.all(Radius.circular(10)),
                                ),
                                focusedBorder: const OutlineInputBorder(
                                  borderSide: BorderSide(color: Color(0xFF2563EB), width: 1.2),
                                  borderRadius: BorderRadius.all(Radius.circular(10)),
                                ),
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                              ),
                              style: themeText(color: const Color(0xFF0F172A)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          InkWell(
                            onTap: () async {
                              final result = await showDialog<bool>(
                                context: context,
                                builder: (_) => ProviderScope(
                                  child: IntegratorRegisterDialog(),
                                ),
                              );
                              if (result == true) {
                                print('saved');
                              }
                            },
                            child: CircleAvatar(
                                backgroundColor: Colors.black,
                                child: Icon(Icons.add,color: Colors.white,)),
                          )
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  Expanded(
                    child: asyncList.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, st) => Center(
                        child: Text('Failed to load: $e', style: themeText(fontSize: 14, color: Colors.red)),
                      ),
                      data: (data) {
                        final list = data is List<IntegratorData>
                            ? data
                            : (data as List)
                            .map((x) => x is IntegratorData
                            ? x
                            : IntegratorData.fromJson(Map<String, dynamic>.from(x))).toList();

                        _all = list;
                        if (_filtered.isEmpty && _search.text.isEmpty) {
                          _filtered = _all;
                        } else {
                          _applyFilter();
                        }

                        final width = MediaQuery.of(context).size.width;
                        final config = _ResponsiveConfig.fromWidth(width);

                        final source = _IntegratorDataSource(
                          rows: _filtered,
                          config: config,
                          onAssignClients: (id) {
                            Helper.systemIntegID = id;
                            openAssignUsersDialog(context, id);
                          },
                          onView: (row) {
                            // TODO: Navigate to profile or details page
                          },
                          textStyle: themeText(fontSize: 13, color: const Color(0xFF0F172A)),
                          secondaryTextStyle: themeText(fontSize: 12, color: const Color(0xFF475569)),
                          badgeTextStyle: themeText(fontSize: 11, fontWeight: FontWeight.w700),
                        );

                        final columns = <DataColumn>[
                          DataColumn(
                            label: _headerLabel('Name'),
                            onSort: (i, asc) => _sort<String>((d) => d.integratorName.toLowerCase() ?? '', i, asc),
                          ),
                          if (config.showClients)
                            DataColumn(
                              numeric: true,
                              label: _headerLabel('Clients'),
                              onSort: (i, asc) => _sort<num>((d) => (d.clients as List?)?.length ?? 0, i, asc),
                            ),
                          if (config.showMobile)
                            DataColumn(
                              label: _headerLabel('Mobile'),
                              onSort: (i, asc) => _sort<String>((d) => d.mobileNo ?? '', i, asc),
                            ),
                          if (config.showEmail)
                            DataColumn(
                              label: _headerLabel('Email'),
                              onSort: (i, asc) => _sort<String>((d) => d.emailId.toLowerCase() ?? '', i, asc),
                            ),
                          DataColumn(label: _headerLabel('Actions')),
                        ];

                        // Wrap table in horizontal scroll for small screens
                        final minTableWidth = config.minWidth;
                        return Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final tableWidth = math.max(minTableWidth, constraints.maxWidth);
                              return Scrollbar(
                                thumbVisibility: true,
                                child: SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: SizedBox(
                                    width: tableWidth,
                                    child: Theme(
                                      data: Theme.of(context).copyWith(
                                        dataTableTheme: DataTableThemeData(
                                          headingRowColor: MaterialStateProperty.all(const Color(0xFFF1F5F9)), // ✅ MaterialStateProperty
                                          headingTextStyle: themeText(
                                            fontWeight: FontWeight.w700,
                                            color: const Color(0xFF0F172A),
                                            fontSize: 12.5,
                                          ),
                                          dataTextStyle: themeText(fontSize: 13, color: const Color(0xFF0F172A)),
                                        ),
                                      ),
                                      child: SingleChildScrollView(
                                        child: PaginatedDataTable(
                                          header: const SizedBox.shrink(), // ✅ must be non-null if actions is used
                                          columns: columns,
                                          source: source,
                                          rowsPerPage: _rowsPerPage,
                                          availableRowsPerPage: _rowsOptions,
                                          onRowsPerPageChanged: (v) {
                                            if (v != null) setState(() => _rowsPerPage = v);
                                          },
                                          sortColumnIndex: _sortColumnIndex,
                                          sortAscending: _sortAscending,
                                          showCheckboxColumn: false,
                                          columnSpacing: config.columnSpacing,
                                          horizontalMargin: config.horizontalMargin,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                          ,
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

  // ---------- UI helpers ----------

  Widget _headerLabel(String text) => Text(text.toUpperCase(), style: GoogleFonts.inter(letterSpacing: 0.3));
}

// ======================= DataTable Source =======================

class _IntegratorDataSource extends DataTableSource {
  _IntegratorDataSource({
    required this.rows,
    required this.config,
    required this.onAssignClients,
    required this.onView,
    required this.textStyle,
    required this.secondaryTextStyle,
    required this.badgeTextStyle,
  });

  final List<IntegratorData> rows;
  final _ResponsiveConfig config;
  final void Function(int integratorId) onAssignClients;
  final void Function(IntegratorData row) onView;

  final TextStyle textStyle;
  final TextStyle secondaryTextStyle;
  final TextStyle badgeTextStyle;

  @override
  DataRow? getRow(int index) {
    if (index >= rows.length) return null;
    final row = rows[index];

    final name = row.integratorName ?? '-';
    final mobile = row.mobileNo ?? '-';
    final email = row.emailId ?? '-';
    final clients = (row.clients as List?) ?? const [];
    final count = clients.length;

    final accent = _accentFor(name);

    // Cells, in the same order as defined in columns
    final cells = <DataCell>[
      // Name (avatar + name + muted id)
      DataCell(
        Row(
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: textStyle.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text('ID: ${row.integratorId}', style: secondaryTextStyle),
                ],
              ),
            ),
          ],
        ),
      ),

      if (config.showClients)
        DataCell(
          Align(
            alignment: Alignment.center,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Text('$count', style: badgeTextStyle),
            ),
          ),
        ),

      if (config.showMobile)
        DataCell(
          Text(mobile, style: textStyle),
        ),

      if (config.showEmail)
        DataCell(
          Text(email, style: textStyle),

        ),

      // Actions
      DataCell(
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            _ChipBtn(
              icon: Icons.person_add_alt_1_rounded,
              label: 'Assign',
              onTap: () => onAssignClients(row.integratorId ?? 0),
            ),
            _ChipBtn(
              icon: Icons.visibility_outlined,
              label: 'View',
              onTap: () => onView(row),
            ),
            PopupMenuButton<String>(
              tooltip: 'More actions',
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'reset', child: Text('Reset Password')),
                const PopupMenuItem(value: 'deactivate', child: Text('Deactivate')),
              ],
              onSelected: (v) {
                // TODO: hook up actions
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: const Icon(Icons.more_horiz, size: 18),
              ),
            )
          ],
        ),
      ),
    ];

    return DataRow.byIndex(index: index, cells: cells);
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => rows.length;

  @override
  int get selectedRowCount => 0;
}

// ======================= Responsive config =======================

class _ResponsiveConfig {
  final bool showClients;
  final bool showMobile;
  final bool showEmail;
  final double minWidth;
  final double columnSpacing;
  final double horizontalMargin;

  const _ResponsiveConfig({
    required this.showClients,
    required this.showMobile,
    required this.showEmail,
    required this.minWidth,
    required this.columnSpacing,
    required this.horizontalMargin,
  });

  factory _ResponsiveConfig.fromWidth(double w) {
    // Desktop: all columns
    if (w >= 1280) {
      return const _ResponsiveConfig(
        showClients: true,
        showMobile: true,
        showEmail: true,
        minWidth: 1020,
        columnSpacing: 48,
        horizontalMargin: 18,
      );
    }
    // Tablet: hide email
    if (w >= 920) {
      return const _ResponsiveConfig(
        showClients: true,
        showMobile: true,
        showEmail: false,
        minWidth: 860,
        columnSpacing: 40,
        horizontalMargin: 16,
      );
    }
    // Narrow: only name + clients + actions
    if (w >= 640) {
      return const _ResponsiveConfig(
        showClients: true,
        showMobile: false,
        showEmail: false,
        minWidth: 720,
        columnSpacing: 36,
        horizontalMargin: 14,
      );
    }
    // Very small: just name + actions
    return const _ResponsiveConfig(
      showClients: false,
      showMobile: false,
      showEmail: false,
      minWidth: 640,
      columnSpacing: 30,
      horizontalMargin: 12,
    );
  }
}

// ======================= Small UI atoms =======================

class _PrimaryBtn extends StatelessWidget {
  const _PrimaryBtn({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF2563EB),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 18),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  fontSize: 13.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChipBtn extends StatelessWidget {
  const _ChipBtn({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: StadiumBorder(side: BorderSide(color: const Color(0xFFE2E8F0))),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: const Color(0xFF334155)),
              const SizedBox(width: 6),
              Text(label, style: GoogleFonts.inter(fontSize: 12.5, fontWeight: FontWeight.w700)),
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
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        gradient: gradient,
        border: Border.all(color: borderColor),
        boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w800, color: const Color(0xFF1F1147)),
      ),
    );
  }
}

// ======================= Accent + utils =======================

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

String _initials(String s) {
  final parts = s.trim().split(RegExp(r'\s+')).where((e) => e.isNotEmpty).toList();
  if (parts.isEmpty) return 'SI';
  if (parts.length == 1) return parts.first.characters.take(2).toString().toUpperCase();
  return (parts.first.characters.first + parts.last.characters.first).toUpperCase();
}


void openAssignUsersDialog(BuildContext context, int id) {
  showDialog(
    context: context,
    builder: (_) => ProviderScope(
      child: AssignUsersDialog(integratorId: id),
    ),
  );
}
