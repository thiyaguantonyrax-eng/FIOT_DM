import 'dart:math' as math;
import 'package:fiotplatform_web/Helper/Route_Helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Helper/helper.dart';
import '../../Helper/helper_ShowDialog.dart';
import '../../Models/systemIntegrator/system_Integrator_Model.dart';
import '../../Riverpod/systemIntegrator/system_Integrator_Assign_Notifier.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';
import 'client_Assign.dart';

class SystemIntegratorWebUI1 extends ConsumerStatefulWidget {
  const SystemIntegratorWebUI1({super.key});

  @override
  ConsumerState<SystemIntegratorWebUI1> createState() =>
      _SystemIntegratorWebUIState();
}

class _SystemIntegratorWebUIState
    extends ConsumerState<SystemIntegratorWebUI1> {
  final ScrollController _hCtrl = ScrollController();
  final TextEditingController _search = TextEditingController();

  List<IntegratorData> _allSites = const [];

  final List<int> _availableRows = const [8, 12, 20];
  int _rowsPerPage = 12; // default
  late _ClientVMSimpleSource _source;

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  // Search + pagination
  final TextEditingController _searchCtrl = TextEditingController();
  static const int _pageSize = 20;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _source = _ClientVMSimpleSource(items: const [], context: context);
  }

  @override
  void dispose() {
    _hCtrl.dispose();
    _search.dispose();
    super.dispose();
  }

  List<ClientVM> _buildFilteredVMs() {
    final q = _search.text.trim().toLowerCase();
    final Iterable<IntegratorData> src = q.isEmpty
        ? _allSites
        : _allSites.where(
          (s) => (s.integratorName ?? '').toLowerCase().contains(q),
    );

    final items = <ClientVM>[];
    for (final integ in src) {
      final clients = integ.clients ?? const [];
      if (clients.isEmpty) {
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

    const kFontSize = 13.0;

    const kCellStyle = TextStyle(fontSize: kFontSize, color: Color(0xFF0F172A));
    const kCellStyle1 = TextStyle(fontSize: kFontSize, color: Colors.white);

    const kHeaderTextStyle = TextStyle(
      fontSize: kFontSize,
      fontWeight: FontWeight.w700,
      color: Color(0xFF0F172A),
    );

    final siteAsync = ref.watch(getSystemIntegratorNotifier(int.parse(Helper.Engineerid)));

    return siteAsync.when(
      data: (systemdata) {
        // ───────────── Search + Filter ─────────────
        final q = _searchCtrl.text.trim().toLowerCase();

        print("client list===${systemdata.length}");

        final filtered = q.isEmpty
            ? systemdata
            : systemdata.where((a) {
          final integrator = (a.integratorName ?? '').toLowerCase();

          // If a has a list of clients
          final clients = a.clients ?? const [];

          final clientMatch = clients.any((c) {
            final name = (c.userName ?? '').toLowerCase();
            final mobile = (c.mobileNo ?? '').toLowerCase();
            final email = (c.emailId ?? '').toLowerCase();
            return name.contains(q) ||
                mobile.contains(q) ||
                email.contains(q);
          });

          return integrator.contains(q) || clientMatch;
        }).toList();

        // ───────────── Pagination ─────────────
        final total = filtered.length;

        print("Total Data===${total}");

        final totalPages = (total / _pageSize).ceil();
        final currentPage =
        totalPages == 0 ? 0 : _page.clamp(0, totalPages - 1);
        if (currentPage != _page) {
          _page = currentPage;
        }

        final start = currentPage * _pageSize;
        final end = (start + _pageSize).clamp(0, total);
        final pageItems = filtered.sublist(start, end);

        return Column(
          children: [
            // ───────────── Header + Search + Add ─────────────
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Client Lists',
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Manage your customers linked to each System Integrator.',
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
                      controller: _searchCtrl, // ✅ use same controller
                      onChanged: (_) {
                        setState(() {
                          _page = 0; // go back to first page on search
                        });
                      },
                      decoration: InputDecoration(
                        isDense: true,
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 18,
                          color: Color(0xFF94A3B8),
                        ),
                        hintText: 'Search client, email, mobile...',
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
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(right: 10.0),
                    child: _FilledBlueButton(
                      label: 'Add',
                      icon: Icons.add_rounded,
                      onTap: () async {
                        final result = await showDialog<bool>(
                          context: context,
                          builder: (_) => AssignUsersDialog(
                            integratorId: int.parse(Helper.Engineerid),
                          ),
                        );
                        if (result == true && mounted) {
                          setState(() {});
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // ───────────── Table + Pagination ─────────────
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Column(
                    children: [
                      // Scrollable table area
                      Expanded(
                        child: Scrollbar(
                          controller: _verticalController,
                          thumbVisibility: true,
                          child: SingleChildScrollView(
                            controller: _verticalController,
                            padding:
                            const EdgeInsets.only(bottom: 12),
                            child: Scrollbar(
                              controller: _horizontalController,
                              thumbVisibility: true,
                              notificationPredicate: (notif) =>
                              notif.metrics.axis ==
                                  Axis.horizontal,
                              child: SingleChildScrollView(
                                controller: _horizontalController,
                                scrollDirection: Axis.horizontal,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minWidth: constraints.maxWidth,
                                  ),
                                  child: Theme(
                                    data: Theme.of(context).copyWith(
                                      dataTableTheme:
                                      const DataTableThemeData(
                                        headingRowColor:
                                        WidgetStatePropertyAll(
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
                                              Icon(Icons.person_outline, size: 18, color: Colors.white),
                                              SizedBox(width: 6),
                                              Text('User Name', style: kCellStyle1),
                                            ],
                                          ),
                                        ),
                                        DataColumn(
                                          label: Row(
                                            children: const [
                                              Icon(Icons.phone_android_outlined, size: 18, color: Colors.white),
                                              SizedBox(width: 6),
                                              Text('Mobile', style: kCellStyle1),
                                            ],
                                          ),
                                        ),
                                        DataColumn(
                                          label: Row(
                                            children: const [
                                              Icon(Icons.email_outlined, size: 18, color: Colors.white),
                                              SizedBox(width: 6),
                                              Text('Email', style: kCellStyle1),
                                            ],
                                          ),
                                        ),
                                        DataColumn(
                                          label: Row(
                                            children: const [
                                              Icon(Icons.more_vert, size: 18, color: Colors.white),
                                              SizedBox(width: 6),
                                              Text('Action', style: kCellStyle1),
                                            ],
                                          ),
                                        ),
                                      ],

                                      // 🔹 Each client = one row
                                      rows: () {
                                        // 1) Flatten all clients from pageItems
                                        final flatClients = <dynamic>[];

                                        for (final a in pageItems) {
                                          final clients = a.clients ?? [];
                                          flatClients.addAll(clients);
                                        }

                                        // 2) Build row per client
                                        return List.generate(flatClients.length, (rowIndex) {
                                          final c = flatClients[rowIndex];

                                          final userName = c.userName ?? '—';
                                          final mobile = (c.mobileNo == null || c.mobileNo.isEmpty)
                                              ? '—'
                                              : c.mobileNo;
                                          final email = (c.emailId == null || c.emailId.isEmpty)
                                              ? '—'
                                              : c.emailId;

                                          return DataRow.byIndex(
                                            index: rowIndex,
                                            cells: [
                                              // S.No
                                              DataCell(
                                                SizedBox(
                                                  width: 40,
                                                  child: Text(
                                                    '${rowIndex + 1}',
                                                    style: kCellStyle,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),

                                              // User Name (single client)
                                              DataCell(
                                                SizedBox(
                                                  width: 220,
                                                  child: Text(
                                                    userName,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),

                                              // Mobile (single client)
                                              DataCell(
                                                SizedBox(
                                                  width: 160,
                                                  child: Text(
                                                    mobile,
                                                    style: kCellStyle,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),

                                              // Email (single client)
                                              DataCell(
                                                SizedBox(
                                                  width: 160,
                                                  child: Text(
                                                    email,
                                                    style: kCellStyle,
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ),

                                              // Action – open dashboard for this client
                                              DataCell(
                                                Align(
                                                  alignment: Alignment.centerLeft,
                                                  child: _SquareIconButton(
                                                    icon: Icons.arrow_forward_ios_rounded,
                                                    tooltip: 'Open client dashboard',
                                                    onTap: () {
                                                      try {
                                                        Helper.userId = '${c.userId}';
                                                        Navigator.pushNamed(context, Routes.dashboard);
                                                      } catch (_) {
                                                        // Optional: show snackbar / log
                                                      }
                                                    },
                                                  ),
                                                ),
                                              ),
                                            ],
                                          );
                                        });
                                      }(),
                                    )
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Footer with range + Prev/Next
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(
                            top: BorderSide(
                                color: Color(0xFFE2E8F0)),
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
                                  ? () => setState(
                                    () => _page -= 1,
                              )
                                  : null,
                              icon:
                              const Icon(Icons.chevron_left),
                              label: const Text(
                                'Prev',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                            const SizedBox(width: 6),
                            TextButton.icon(
                              onPressed: currentPage <
                                  totalPages - 1
                                  ? () => setState(
                                    () => _page += 1,
                              )
                                  : null,
                              icon:
                              const Icon(Icons.chevron_right),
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
        child: Text('Failed to load clients: $e'),
      ),
    );
  }

  OutlineInputBorder _outline({bool blue = false}) => OutlineInputBorder(
    borderSide: BorderSide(
        color: blue ? const Color(0xFF2563EB) : const Color(0xFFE5E7EB)),
    borderRadius: const BorderRadius.all(Radius.circular(8)),
  );

  void openAssignUsersDialog(BuildContext context, int id) {
    showDialog(
      context: context,
      builder: (_) => AssignUsersDialog(integratorId: id),
    );
  }
}

class _ClientVMSimpleSource extends DataTableSource {
  final List<ClientVM> items;
  final BuildContext context;

  _ClientVMSimpleSource({required this.items, required this.context});

  @override
  DataRow? getRow(int index) {
    if (index < 0 || index >= items.length) return null;
    final vm = items[index];

    return DataRow.byIndex(
      color: MaterialStateProperty.resolveWith<Color?>((states) {
        if (states.contains(MaterialState.selected)) {
          return Colors.white; // selected row
        }
        // zebra effect
        return index.isEven ? Colors.white :  Colors.white;
      }),
      index: index,
      cells: [
        DataCell(Text('${index + 1}',
            style: GoogleFonts.inter(fontWeight: FontWeight.w500))),
        DataCell(Text(vm.integratorName,
            style: GoogleFonts.inter(fontWeight: FontWeight.w700))),
        DataCell(Text(vm.title.isEmpty ? '—' : vm.title)),
        DataCell(Text(vm.mobile.isEmpty ? '—' : vm.mobile)),
        DataCell(Text(vm.email.isEmpty ? '—' : vm.email)),
        DataCell(
          Align(
            alignment: Alignment.centerLeft,
            child: _SquareIconButton(
              icon: Icons.arrow_forward_ios_rounded,
              tooltip: 'Open client dashboard',
              onTap: () {
                final c = vm.client;
                if (c == null) return;
                try {
                  Helper.userId = '${c.userId}';
                  Navigator.pushNamed(context, Routes.dashboard);
                } catch (_) {}
              },
            ),
          ),
        ),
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

class _FilledBlueButton extends StatelessWidget {
  const _FilledBlueButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF7C3AED),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              Icon(icon, size: 18, color: Colors.white),
              const SizedBox(width: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton(
      {required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFF7C3AED),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: const SizedBox(
            width: 34,
            height: 34,
            child:
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white),
          ),
        ),
      ),
    );
  }
}


class DeleteClientDialog extends ConsumerStatefulWidget {
  const DeleteClientDialog({super.key, required this.vendorId});
  final String vendorId;

  @override
  ConsumerState<DeleteClientDialog> createState() =>
      _DeleteClientDialogState();
}

class _DeleteClientDialogState extends ConsumerState<DeleteClientDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Client?'),
      content: const Text('This action cannot be undone.'),
      actionsPadding: const EdgeInsets.only(right: 16, bottom: 12),
      actions: [
        TextButton(
          onPressed:
          _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          onPressed: _isSubmitting ? null : _delete,
          child: _isSubmitting
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('Delete'),
        ),
      ],
    );
  }

  Future<void> _delete() async {
    setState(() => _isSubmitting = true);

    final notifier = ref.read(SystemIntegConfigNotifier.notifier);

    try {
      final ok = await notifier.DeleteAssignClient(widget.vendorId);
      if (!mounted) return;

      final m = ok.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("success")) {
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: 'Delete Successful',
          message: '',
          primaryText: 'Continue',
          onPrimary: () {},
        );
        if (!mounted) return;
        Navigator.of(context).pop(true); // tell caller to refresh
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
        fg = const Color(0xFFF1B04C);
        icon = Icons.warning_rounded;
        break;
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
            Text(title,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
            if (smallDetail != null) ...[
              const SizedBox(height: 8),
              Text(
                smallDetail,
                textAlign: TextAlign.center,
                style:
                const TextStyle(color: Colors.black38, fontSize: 12),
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
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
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
                          : (type == LoginDialogType.failed
                          ? const Color(0xFFDC2626)
                          : Colors.black),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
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
