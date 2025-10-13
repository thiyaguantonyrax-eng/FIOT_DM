import 'dart:math' as math;
import 'package:fiotplatform_web/Helper/Route_Helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Helper/helper.dart';
import '../../Models/systemIntegrator/system_Integrator_Model.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';
import 'client_Assign.dart';

class SystemIntegratorWebUI1 extends ConsumerStatefulWidget {
  const SystemIntegratorWebUI1({super.key});
  @override
  ConsumerState<SystemIntegratorWebUI1> createState() =>
      _SystemIntegratorWebUIState();
}

class _SystemIntegratorWebUIState extends ConsumerState<SystemIntegratorWebUI1> {
  final ScrollController _scroll = ScrollController();
  final ScrollController _hCtrl = ScrollController();
  final TextEditingController _search = TextEditingController();

  List<IntegratorData> _allSites = const [];

  // PaginatedDataTable config
  final List<int> _availableRows = const [8, 12, 20];
  int _rowsPerPage = 12; // default
  // Data source is reconstructed every build from current data + filter
  late _ClientVMSimpleSource _source;

  @override
  void initState() {
    super.initState();
    _source = _ClientVMSimpleSource(items: const [],context:context);
    _search.addListener(() => setState(() {})); // rebuild on search text changes
  }

  @override
  void dispose() {
    _scroll.dispose();
    _hCtrl.dispose();
    _search.removeListener(() {});
    _search.dispose();
    super.dispose();
  }

  // Build filtered ClientVM list without setState
  List<ClientVM> _buildFilteredVMs() {
    final q = _search.text.trim().toLowerCase();
    final Iterable<IntegratorData> src = q.isEmpty
        ? _allSites
        : _allSites.where((s) => (s.integratorName ?? '').toLowerCase().contains(q));

    final items = <ClientVM>[];
    for (final integ in src) {
      final clients = integ.clients ?? const [];
      if (clients.isEmpty) {
        // Show a placeholder row for the integrator (no clients)
        items.add(ClientVM(integ, null));
      } else {
        for (final c in clients) {
          items.add(ClientVM(integ, c));
        }
      }
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final siteAsync = ref.watch(getSystemIntegratorNotifier(Helper.systemIntegID));

    return siteAsync.when(
      data: (systemdata) {
        final List<IntegratorData> loaded = systemdata is List<IntegratorData>
            ? systemdata
            : (systemdata as List)
            .map((x) => x is IntegratorData
            ? x
            : IntegratorData.fromJson(Map<String, dynamic>.from(x)))
            .toList();

        _allSites = loaded;

        // Build VMs from current data + search text
        final vms = _buildFilteredVMs();
        _source = _ClientVMSimpleSource(items: vms,context: context);

        final normalizedRowsPerPage = _availableRows.contains(_rowsPerPage)
            ? _rowsPerPage
            : _availableRows.first;

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 0.8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            child: Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'System Integrator',
                            style: GoogleFonts.inter(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                              color: const Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'List of System Integrator on the platform',
                            style: GoogleFonts.inter(
                              color: const Color(0xFF64748B),
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          SizedBox(
                            width: 320,
                            child: TextField(
                              controller: _search,
                              decoration: InputDecoration(
                                prefixIcon: const Icon(Icons.search, color: Color(0xFF94A3B8)),
                                hintText: 'Search System Integrator Name...',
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
                                contentPadding:
                                const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                              ),
                              style: GoogleFonts.inter(color: const Color(0xFF0F172A)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          InkWell(
                            onTap: () async {
                              final result = await showDialog<bool>(
                                context: context,
                                builder: (_) => const ProviderScope(child: ClientAssignDialog()),
                              );
                              if (result == true) {
                                setState(() {}); // refresh list
                              }
                            },
                            child: const CircleAvatar(
                              backgroundColor: Colors.black,
                              child: Icon(Icons.add, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Table
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final wide = constraints.maxWidth >= 1200;
                        final mid = constraints.maxWidth >= 900 && constraints.maxWidth < 1200;
                        final columnSpacing = wide ? 56.0 : (mid ? 48.0 : 36.0);
                        final horizontalMargin = wide ? 18.0 : 14.0;

                        const minWidth = 1000.0;
                        final tableWidth = math.max(minWidth, constraints.maxWidth);

                        return Scrollbar(
                          controller: _hCtrl,
                          thumbVisibility: true,
                          notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                          child: SingleChildScrollView(
                            controller: _hCtrl,
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: tableWidth,
                              height: constraints.maxHeight,
                              child: DataTableTheme(
                                data: DataTableThemeData(
                                  headingRowColor: MaterialStateProperty.all(const Color(0xAA555555)),
                                  headingTextStyle: const TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                                  dataTextStyle:
                                  const TextStyle(fontSize: 12, color: Colors.black87),
                                  dividerThickness: 0.5,
                                ),
                                child: SingleChildScrollView(
                                  child: PaginatedDataTable(
                                    headingRowHeight: 40,
                                    dataRowMinHeight: 48,
                                    dataRowMaxHeight: 56,
                                    columnSpacing: columnSpacing,
                                    horizontalMargin: horizontalMargin,
                                    showCheckboxColumn: false,
                                    columns: const [
                                      DataColumn(label: Center(child: Text('S.No'))),
                                      DataColumn(label: Center(child: Text('Integrator Name'))),
                                      DataColumn(label: Center(child: Text('Client Name'))),
                                      DataColumn(label: Center(child: Text('Mobile No'))),
                                      DataColumn(label: Center(child: Text('Password'))),
                                      DataColumn(label: Center(child: Text('Email ID'))),
                                      DataColumn(label: Center(child: Text('Actions'))),
                                    ],
                                    source: _source,
                                    rowsPerPage: normalizedRowsPerPage,
                                    availableRowsPerPage: _availableRows,
                                    onRowsPerPageChanged: (v) {
                                      if (v != null && _availableRows.contains(v)) {
                                        setState(() => _rowsPerPage = v);
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Failed to load sites: $e')),
    );
  }
}

/// ---------- Data Source (table) ----------

class _ClientVMSimpleSource extends DataTableSource {
  final List<ClientVM> items;

  BuildContext context;

  _ClientVMSimpleSource({required this.items, required this.context});

  @override
  DataRow? getRow(int index) {


    if (index < 0 || index >= items.length) return null;
    final vm = items[index];

    return DataRow.byIndex(
      index: index,
      cells: [
        DataCell(Center(child: Text('${index + 1}'))),
        DataCell(Text(vm.integratorName)),
        DataCell(Text(vm.title)),
        DataCell(Text(vm.mobile)),
        DataCell(SelectableText(vm.password.isNotEmpty ? vm.password : '—')),
        DataCell(Text(vm.email)),
        DataCell(Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios,size: 15,),
              onPressed: () {
                Helper.userId = vm.integ.clients[index].userId.toString();
                Navigator.pushNamed(context, Routes.dashboard);
              },
              tooltip: 'Action',
            ),
          ],
        )),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => items.length;
  @override
  int get selectedRowCount => 0;

}

/// ---------- View Models / Cards (reused) ----------

class ClientVM {
  final IntegratorData integ;
  final dynamic client; // replace with a strong type if available

  ClientVM(this.integ, this.client);

  String get integratorName => (integ.integratorName ?? '').toString();

  String get title =>
      client == null ? '(no client assigned)' : (client.userName ?? '').toString();

  String get mobile =>
      client == null ? '' : (client.mobileNo ?? '').toString();

  String get email =>
      client == null ? '' : (client.emailId ?? '').toString();

  String get password =>
      client == null ? '' : (client.password ?? '').toString();
}

class ClientCard extends StatefulWidget {
  final ClientVM vm;
  final int index;
  const ClientCard({super.key, required this.vm, required this.index});

  @override
  State<ClientCard> createState() => _ClientCardState();
}

class _ClientCardState extends State<ClientCard> with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  bool _hover = false;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
    final delay = (math.min(widget.index, 10) * 40);
    Future.delayed(Duration(milliseconds: delay), _ac.forward);
    _fade = CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic);
    _slide = Tween(begin: const Offset(0, .08), end: Offset.zero)
        .chain(CurveTween(curve: Curves.easeOutCubic))
        .animate(_ac);
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  void _copy(String value, String label) {
    if (value.trim().isEmpty) return;
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(milliseconds: 1200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: FadeTransition(
        opacity: _fade,
        child: SlideTransition(
          position: _slide,
          child: InkWell(
            onTap: () {},
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              transform: Matrix4.identity()..translate(0.0, _hover ? -2.0 : 0.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFE5E7EB)),
                boxShadow: [
                  BoxShadow(
                    color: _hover ? const Color(0x1A000000) : const Color(0x0F000000),
                    blurRadius: _hover ? 16 : 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, size: 18, color: Color(0xFF4338CA)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          vm.title.isEmpty ? 'Client' : vm.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        color: Colors.white,
                        icon: const Icon(Icons.more_vert),
                        offset: const Offset(0, 40),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        onSelected: (value) async {
                          if (value == 'edit') {
                            // TODO: edit
                          } else if (value == 'delete') {
                            // TODO: delete
                          }
                        },
                        itemBuilder: (BuildContext context) => [
                          PopupMenuItem<String>(
                            value: 'edit',
                            child: SizedBox(
                              width: 85,
                              height: 45,
                              child: Row(
                                children: const [
                                  Icon(Icons.edit, size: 16, color: Colors.redAccent),
                                  SizedBox(width: 10),
                                  Text("Edit", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: 'delete',
                            child: SizedBox(
                              width: 85,
                              height: 45,
                              child: Row(
                                children: const [
                                  Icon(Icons.delete, size: 16, color: Colors.orangeAccent),
                                  SizedBox(width: 10),
                                  Text("Delete", style: TextStyle(fontSize: 12)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  _row('Password', vm.password,
                      onCopy: vm.password.isNotEmpty ? () => _copy(vm.password, 'Password') : null),
                  const SizedBox(height: 8),
                  _row('Mobile', vm.mobile,
                      onCopy: vm.mobile.isNotEmpty ? () => _copy(vm.mobile, 'Mobile') : null),
                  const SizedBox(height: 8),
                  _row('Email', vm.email,
                      onCopy: vm.email.isNotEmpty ? () => _copy(vm.email, 'Email') : null),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {VoidCallback? onCopy}) {
    final hasValue = value.trim().isNotEmpty;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            child: Text(label, style: const TextStyle(fontSize: 10, color: Color(0xFF475569))),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              hasValue ? value : '—',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: _hover ? const Color(0xFF2563EB) : const Color(0xFF0F172A),
              ),
            ),
          ),
        ],
      ),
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
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFD8B4FE), Color(0xFFB39DFF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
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
