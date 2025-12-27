import 'dart:math' as math;
import 'package:fiotplatform_web/Presentation/Engineer/system_Integrator_Registration.dart';
import 'package:fiotplatform_web/Riverpod/systemIntegrator/system_Integrator_Assign_Notifier.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../Helper/helper.dart';
import '../../Models/systemIntegrator/system_Integrator_Model.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';
import '../System_Integrator/showdialog.dart';
import '../password_Screen.dart';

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

  late final ScrollController _tableHCtrl;

  @override
  void initState() {
    super.initState();
    _tableHCtrl = ScrollController();
    _search.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _search.removeListener(_applyFilter);
    _search.dispose();
    _tableHCtrl.dispose();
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
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text(
                      'System Integrator',
                      style: themeText(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: const Color(0xFF0F172A),
                      ),
                    ),

                    Spacer(),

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
                          child: Container(
                            height: 40,
                              width: 120,
                              decoration: BoxDecoration(
                                  color: Color(0xFFF59E0B),
                                  borderRadius: BorderRadius.circular(5)
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  Icon(Icons.add,color: Colors.white),
                                  Text("Add",style: TextStyle(color: Colors.white))
                                ],
                              )),
                        )
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                asyncList.when(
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
                      context:context,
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
                        label: _headerLabel('S.No'),
                        //onSort: (i, asc) => _sort<String>((d) => d.integratorName.toLowerCase() ?? '', i, asc),
                      ),
                      DataColumn(
                        label: _headerLabel('Name'),
                        //onSort: (i, asc) => _sort<String>((d) => d.integratorName.toLowerCase() ?? '', i, asc),
                      ),
                      if (config.showClients)
                        DataColumn(
                          numeric: true,
                          label: _headerLabel('Clients'),
                          //onSort: (i, asc) => _sort<num>((d) => (d.clients as List?)?.length ?? 0, i, asc),
                        ),
                      if (config.showMobile)
                        DataColumn(
                          label: _headerLabel('Mobile'),
                          //onSort: (i, asc) => _sort<String>((d) => d.mobileNo ?? '', i, asc),
                        ),
                      if (config.showEmail)
                        DataColumn(
                          label: _headerLabel('Email'),
                          //onSort: (i, asc) => _sort<String>((d) => d.emailId.toLowerCase() ?? '', i, asc),
                        ),
                      DataColumn(label: _headerLabel('Actions')),
                    ];

                    final minTableWidth = config.minWidth;

                    return LayoutBuilder(
                      builder: (context, constraints) {
                        final tableWidth = math.max(minTableWidth, constraints.maxWidth);

                        return Scrollbar(
                          controller: _tableHCtrl,                 // ✅ Attach same controller
                          thumbVisibility: true,
                          notificationPredicate: (notif) =>
                          notif.metrics.axis == Axis.horizontal, // ✅ Only listen to horizontal
                          child: SingleChildScrollView(
                            controller: _tableHCtrl,                 // ✅ Same controller here
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.only(bottom: 12),
                            primary: false,                           // ✅ Don’t use PrimaryScrollController
                            child: SizedBox(
                              width: tableWidth,
                              child: Theme(
                                data: Theme.of(context).copyWith(
                                  dataTableTheme: DataTableThemeData(
                                    // Tip: this should be MaterialStateProperty, not WidgetStateProperty
                                    headingRowColor: MaterialStateProperty.all(const Color(0xFFF59E0B),),
                                    headingTextStyle: themeText(
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF0F172A),
                                      fontSize: 12.5,
                                    ),
                                    dataTextStyle: themeText(fontSize: 13, color: const Color(0xFF0F172A)),
                                  ),
                                ),
                                // ❌ Remove the extra inner SingleChildScrollView (not needed)
                                child: PaginatedDataTable(
                                  headingRowHeight: 45,
                                  columns: columns,
                                  source: source,
                                  rowsPerPage: _rowsPerPage,
                                  availableRowsPerPage: _rowsOptions,
                                  sortColumnIndex: _sortColumnIndex,
                                  sortAscending: _sortAscending,
                                  showCheckboxColumn: false,
                                  columnSpacing: config.columnSpacing,
                                  horizontalMargin: config.horizontalMargin,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

  }

  Widget _headerLabel(String text) => Text(text.toUpperCase(), style:TextStyle(color: Colors.white));

}

class _IntegratorDataSource extends DataTableSource {

  _IntegratorDataSource({
    required this.context,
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

  BuildContext context;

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

    final cells = <DataCell>[
      // Name (avatar + name + muted id)

      DataCell(
        Text('${index + 1}', style: textStyle),
      ),

      DataCell(
        Text(name, style: textStyle.copyWith(fontWeight: FontWeight.w700)),
      ),

      if (config.showClients)
        DataCell(
          Align(
            alignment: Alignment.centerRight,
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


      DataCell(
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [

                _ChipBtn(
                  icon: Icons.person_add_alt_1_rounded,
                  label: 'Assign',
                  onTap: () => onAssignClients(row.integratorId ?? 0),
                ),
                SizedBox(width: 25),

                _iconButton(
                  icon: LucideIcons.pencil,
                  tooltip: "Edit",
                  color: Colors.amber.shade700,
                  onPressed:() async {
                    final result = await showDialog<bool>(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) => IntegratorRegisterDialog(
                        initialData: {
                          'IntegratorId'  : row.integratorId,
                          'IntegratorName': row.integratorName,
                          'MobileNo'      : row.mobileNo,
                          'EmailId'       : row.emailId,
                          'RoleName'      : row.roleName ?? 'System Integrator',
                          'Password'      : row.password,
                        },
                      ),
                    );
                  },
                ),
                SizedBox(width: 8),

                _iconButton(
                  icon: LucideIcons.delete,
                  tooltip: "Delete",
                  color: Colors.red.shade600,
                  onPressed:() async {
                    final confirm = await showDialog<bool>(
                        context: context,
                        builder: (_) => DeleteIntegratorDialog(integratorId:row.integratorId)
                    );

                    if (confirm == true) {
                      // TODO: call your delete API/action here,
                      // then refresh the table / invalidate provider
                      debugPrint('Integrator deleted.');
                    }
                  },
                ),
              ],
            ),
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

Widget _iconButton({
  required IconData icon,
  required String tooltip,
  required Color color,
  required VoidCallback onPressed,
}) {
  return Tooltip(
    message: tooltip,
    waitDuration: const Duration(milliseconds: 500),
    child: InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
    ),
  );
}

class DeleteIntegratorDialog extends ConsumerStatefulWidget {
  const DeleteIntegratorDialog({super.key, required this.integratorId});
  final int integratorId;

  @override
  ConsumerState<DeleteIntegratorDialog> createState() => _DeleteIntegratorDialogState();
}

class _DeleteIntegratorDialogState extends ConsumerState<DeleteIntegratorDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete integrator?'),
      content: const Text('This action cannot be undone.'),
      actionsPadding: const EdgeInsets.only(right: 16, bottom: 12),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          onPressed: _isSubmitting ? null : _delete,
          child: _isSubmitting
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Delete'),
        ),
      ],
    );
  }

  Future<void> _delete() async {
    setState(() => _isSubmitting = true);

    // Cache notifier before awaits (safer if the widget unmounts)
    final notifier = ref.read(SystemIntegConfigNotifier.notifier);

    try {
      final ok = await notifier.DeleteIntegrator(widget.integratorId); // <-- pass the ID
      if (!mounted) return;

      final m = ok.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false); // caller won’t refresh
      } else if (m.contains("success")) {
        showLoginSuccessDialog(context);
        refresh();
        Future.delayed(Duration(seconds: 1),(){
          Navigator.pop(context);
        });
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
        // keep dialog open for user to fix inputs
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
        // keep dialog open
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void refresh() async {
    return await ref.refresh(getSystemIntegratorAllNotifier);
  }

  Future<void> showLoginSuccessDialog(BuildContext context) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.success,
      title: 'Delete Successful',
      message: '',
      primaryText: 'Continue',
      onPrimary: () {},
    );
  }

  Future<void> _showLoginDialog({
    required BuildContext context,
    required LoginDialogType type,
    required String title,
    required String message,
    required String primaryText,
    required VoidCallback onPrimary,
    String? secondaryText,
    VoidCallback? onSecondary,
    bool barrierDismissible = false,
    String? smallDetail,
  }) {
    Color bg, fg;
    IconData icon;
    switch (type) {
      case LoginDialogType.success:
        bg = const Color(0xFFEFFAF1);
        fg = const Color(0xFF16A34A);
        icon = Icons.check_rounded;
        break;
      case LoginDialogType.failed:
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFFDC2626);
        icon = Icons.close_rounded;
        break;
      case LoginDialogType.error:
        bg = const Color(0xFFFFF7ED);
        fg = const Color(0xFFF59E0B);
        icon = Icons.warning_rounded;
        break;
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: fg),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
            if (smallDetail != null) ...[
              const SizedBox(height: 8),
              Text(
                smallDetail,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black38, fontSize: 12),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                if (secondaryText != null && onSecondary != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onSecondary();
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE5E7EB)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(secondaryText),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onPrimary();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: type == LoginDialogType.success
                          ? Colors.black
                          : (type == LoginDialogType.failed ? const Color(0xFFDC2626) : Colors.black),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: Text(primaryText),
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

void openAssignUsersDialog(BuildContext context, int id) {
  showDialog(
    context: context,
    builder: (_) => ProviderScope(
      child: AssignUsersDialog(integratorId: id),
    ),
  );
}
