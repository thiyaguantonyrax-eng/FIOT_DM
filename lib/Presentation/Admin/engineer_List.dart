import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../Helper/Route_Helper.dart';
import '../../Helper/animated_Loading.dart';
import '../../Helper/helper.dart';
import '../../Models/Engineer/getAllEngineer.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';
import '../../Riverpod/engineer_Notifier/engineer_Register.dart';
import 'engineer_Regis.dart';

/// ===============================================================
///  ADMIN ENGINEER LIST (UI same like ComponentTable WebDataTable)
///  ✅ Uses WebDataTable
///  ✅ Search in header
///  ✅ Breadcrumb
///  ✅ Add Engineer button
///  ✅ Edit/Delete actions
///  ✅ Empty state
/// ===============================================================

class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap; // null = current page
  final IconData? icon;

  const BreadcrumbItem({
    required this.label,
    this.onTap,
    this.icon,
  });
}

class BreadcrumbNav extends StatelessWidget {
  final List<BreadcrumbItem> items;
  final Color bgColor;
  final Color borderColor;
  final Color activeColor;
  final Color inactiveColor;

  const BreadcrumbNav({
    super.key,
    required this.items,
    this.bgColor = Colors.white,
    this.borderColor = const Color(0xFFE2E8F0),
    this.activeColor = const Color(0xFF0EA5E9),
    this.inactiveColor = const Color(0xFF64748B),
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: List.generate(items.length, (i) {
        final item = items[i];
        final isLast = i == 0;
        final textColor = isLast ? activeColor : inactiveColor;

        final crumb = InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: isLast ? null : item.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.label,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: isLast ? FontWeight.w900 : FontWeight.w700,
                    fontSize: 12.8,
                  ),
                ),
              ],
            ),
          ),
        );

        if (isLast) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              crumb,
              Icon(Icons.chevron_left_rounded, size: 18, color: inactiveColor),
            ],
          );
        }

        return crumb;
      }),
    );
  }
}

class AdminEngineerTableWeb extends ConsumerStatefulWidget {
  const AdminEngineerTableWeb({super.key});

  @override
  ConsumerState<AdminEngineerTableWeb> createState() =>
      _AdminEngineerTableWebState();
}

class _AdminEngineerTableWebState extends ConsumerState<AdminEngineerTableWeb> {
  // controllers (keep same as your WebDataTable pattern)
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  final TextEditingController _searchCtrl = TextEditingController();

  // WebDataTable state
  List<String>? _filterTexts;
  List<String> _selectedRowKeys = [];
  int _rowsPerPage = 5;

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const kFontSize = 13.0;
    const kCellStyle = TextStyle(fontSize: kFontSize, color: Color(0xFF0F172A));

    final asyncList = ref.watch(getAllEngineer);

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title + Breadcrumb
          Row(
            children: [
              const Text(
                'Engineers',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 30,
                ),
              ),
              const Spacer(),
              BreadcrumbNav(
                items: [
                  const BreadcrumbItem(
                    label: "Engineers",
                    icon: Icons.engineering_outlined,
                    onTap: null,
                  ),
                  BreadcrumbItem(
                    label: "Dashboard",
                    icon: Icons.home_rounded,
                    onTap: () => Navigator.pushNamed(context, Routes.admin),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Add button row (same style like ComponentTable)
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () async {
                  final result = await showDialog<bool>(
                    context: context,
                    barrierDismissible: false,
                    builder: (_) => const EnginnerRegisterDialog(),
                  );
                  if (result == true && mounted) {
                    ref.invalidate(getAllEngineer);
                  }
                },
                child: Container(
                  height: 40,
                  width: 200,
                  decoration: BoxDecoration(
                    color: const Color(0xFF0EA5E9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: Colors.white),
                      SizedBox(width: 5),
                      Text(
                        "Add Engineer",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          Expanded(
            child: asyncList.when(
              loading: () => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Center(child: LoadingHelperload.loaderWidget()),
                ],
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Failed to load: $e', style: kCellStyle),
              ),
              data: (resp) {
                final items = resp.data;

                if (items.isEmpty) {
                  return _EmptyState(
                    isSearch: _searchCtrl.text.trim().isNotEmpty,
                    icon: Icons.engineering_outlined,
                    title: _searchCtrl.text.trim().isNotEmpty
                        ? 'No matches found'
                        : 'No engineers found',
                    subTitle: _searchCtrl.text.trim().isNotEmpty
                        ? 'Try a different keyword or clear the search.'
                        : 'You haven’t added any Engineers yet.',
                    onRetry: () => ref.invalidate(getAllEngineer),
                  );
                }

                // Build rows for WebDataTable
                final rows = List<Map<String, dynamic>>.generate(items.length,
                        (i) {
                      final e = items[i];
                      return {
                        'sno': i + 1,
                        'engineerId': e.engineerId,
                        'engineerName': e.engineerName,
                        'mobileNo': e.mobileNo,
                        'emailId': e.emailId,
                        'roleName': e.roleName,
                        'password': e.password,
                        'action': e, // pass whole object for actions
                      };
                    });

                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final double tableWidth =
                          math.max(constraints.maxWidth, 1100);

                          return SingleChildScrollView(
                            child: SizedBox(
                              width: constraints.maxWidth,
                              height: constraints.maxHeight,
                              child: Scrollbar(
                                controller: _horizontalController,
                                thumbVisibility: true,
                                notificationPredicate: (n) =>
                                n.metrics.axis == Axis.horizontal,
                                child: SingleChildScrollView(
                                  controller: _horizontalController,
                                  scrollDirection: Axis.horizontal,
                                  child: SizedBox(
                                    width: tableWidth,
                                    height: constraints.maxHeight,
                                    child: Scrollbar(
                                      controller: _verticalController,
                                      thumbVisibility: true,
                                      notificationPredicate: (n) =>
                                      n.metrics.axis == Axis.vertical,
                                      child: SingleChildScrollView(
                                        controller: _verticalController,
                                        scrollDirection: Axis.vertical,
                                        child: WebDataTable(
                                          header: Row(
                                            children: [
                                              SizedBox(
                                                width: isMobile ? 170 : 360,
                                                height: 42,
                                                child: TextField(
                                                  controller: _searchCtrl,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.black,
                                                  ),
                                                  decoration: InputDecoration(
                                                    prefixIcon: const Icon(
                                                      Icons.search,
                                                      color: Colors.black54,
                                                    ),
                                                    hintText:
                                                    "Search engineer name / mobile / email...",
                                                    filled: true,
                                                    fillColor: Colors.white,
                                                    contentPadding:
                                                    const EdgeInsets
                                                        .symmetric(
                                                      horizontal: 12,
                                                      vertical: 10,
                                                    ),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          12),
                                                      borderSide:
                                                      const BorderSide(
                                                        color:
                                                        Color(0xFFE2E8F0),
                                                      ),
                                                    ),
                                                    enabledBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          12),
                                                      borderSide:
                                                      const BorderSide(
                                                        color:
                                                        Color(0xFFE2E8F0),
                                                      ),
                                                    ),
                                                    focusedBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          12),
                                                      borderSide:
                                                      const BorderSide(
                                                        color:
                                                        Color(0xFF0EA5E9),
                                                      ),
                                                    ),
                                                    suffixIcon: _searchCtrl
                                                        .text.isEmpty
                                                        ? null
                                                        : IconButton(
                                                      icon: const Icon(
                                                          Icons.clear),
                                                      onPressed: () {
                                                        _searchCtrl
                                                            .clear();
                                                        setState(() {
                                                          _filterTexts =
                                                          null;
                                                        });
                                                      },
                                                    ),
                                                  ),
                                                  onChanged: (v) {
                                                    setState(() {
                                                      _filterTexts = v.trim()
                                                          .isEmpty
                                                          ? null
                                                          : v.trim().split(
                                                          RegExp(r"\s+"));
                                                    });
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                          actions: const [],
                                          headingRowHeight: 40,
                                          dataRowHeight: 50,
                                          rowsPerPage: _rowsPerPage,
                                          source: WebDataTableSource(
                                            filterTexts: _filterTexts,
                                            primaryKeyName: 'engineerId',
                                            selectedRowKeys: _selectedRowKeys,
                                            columns: [
                                              WebDataColumn(
                                                name: 'sno',
                                                label:
                                                _headerCell(text: 'S.NO'),
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment:
                                                    Alignment.centerLeft,
                                                    child: Text(
                                                      value.toString(),
                                                      style: const TextStyle(
                                                          fontWeight:
                                                          FontWeight.w800),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (_) => '',
                                              ),
                                              WebDataColumn(
                                                name: 'engineerName',
                                                label: _headerCell(
                                                    text: 'ENGINEER NAME'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment:
                                                    Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 260,
                                                      child: Text(
                                                        (value ?? '')
                                                            .toString()
                                                            .trim()
                                                            .isEmpty
                                                            ? '—'
                                                            : value.toString(),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                            FontWeight
                                                                .w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) =>
                                                    (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'mobileNo',
                                                label: _headerCell(
                                                    text: 'MOBILE NO'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment:
                                                    Alignment.centerLeft,
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 12,
                                                        vertical: 8,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFFF1F5F9),
                                                        borderRadius:
                                                        BorderRadius
                                                            .circular(999),
                                                        border: Border.all(
                                                          color: const Color(
                                                              0xFFE2E8F0),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        (value == null ||
                                                            (value is String &&
                                                                value
                                                                    .trim()
                                                                    .isEmpty))
                                                            ? '—'
                                                            : _fmtMobile(value
                                                            .toString()),
                                                        style: const TextStyle(
                                                            fontWeight:
                                                            FontWeight
                                                                .w800),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) =>
                                                    (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'emailId',
                                                label:
                                                _headerCell(text: 'EMAIL'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment:
                                                    Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 280,
                                                      child: Text(
                                                        (value ?? '')
                                                            .toString()
                                                            .trim()
                                                            .isEmpty
                                                            ? '—'
                                                            : value.toString(),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                            fontWeight:
                                                            FontWeight
                                                                .w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) =>
                                                    (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'roleName',
                                                label: _headerCell(
                                                    text: 'ROLE'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment:
                                                    Alignment.centerLeft,
                                                    child: Container(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        horizontal: 10,
                                                        vertical: 6,
                                                      ),
                                                      decoration: BoxDecoration(
                                                        color: const Color(
                                                            0xFF0EA5E9)
                                                            .withOpacity(0.10),
                                                        borderRadius:
                                                        BorderRadius
                                                            .circular(999),
                                                        border: Border.all(
                                                          color: const Color(
                                                              0xFF0EA5E9)
                                                              .withOpacity(
                                                              0.25),
                                                        ),
                                                      ),
                                                      child: Text(
                                                        (value ?? '')
                                                            .toString()
                                                            .trim()
                                                            .isEmpty
                                                            ? '—'
                                                            : value.toString(),
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                          FontWeight.w800,
                                                          color:
                                                          Color(0xFF0F172A),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) =>
                                                    (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'action',
                                                label: _headerCell(
                                                    text: 'ACTION'),
                                                sortable: false,
                                                dataCell: (value) {
                                                  final eng =
                                                  value as EngineerAll;
                                                  return DataCell(
                                                    Align(
                                                      alignment:
                                                      Alignment.centerLeft,
                                                      child: Row(
                                                        mainAxisSize:
                                                        MainAxisSize.min,
                                                        children: [
                                                          _iconButton(
                                                            icon: LucideIcons
                                                                .pencil,
                                                            tooltip: "Edit",
                                                            color: const Color(
                                                                0xFFF59E0B),
                                                            onPressed:
                                                                () async {
                                                              final result =
                                                              await showDialog<
                                                                  bool>(
                                                                context:
                                                                context,
                                                                barrierDismissible:
                                                                false,
                                                                builder: (_) =>
                                                                    EnginnerRegisterDialog(
                                                                      initialData: {
                                                                        'EngineerId':
                                                                        eng.engineerId,
                                                                        'EngineerName':
                                                                        eng.engineerName,
                                                                        'MobileNo':
                                                                        eng.mobileNo,
                                                                        'EmailId':
                                                                        eng.emailId,
                                                                        'RoleName':
                                                                        eng.roleName,
                                                                        'Password':
                                                                        eng.password,
                                                                      },
                                                                    ),
                                                              );
                                                              if (result ==
                                                                  true &&
                                                                  mounted) {
                                                                ref.invalidate(
                                                                    getAllEngineer);
                                                              }
                                                            },
                                                          ),
                                                          const SizedBox(
                                                              width: 10),
                                                          _iconButton(
                                                            icon: LucideIcons
                                                                .trash2,
                                                            tooltip: "Delete",
                                                            color: const Color(
                                                                0xFFEF4444),
                                                            onPressed:
                                                                () async {
                                                              final confirm =
                                                              await showDialog<
                                                                  bool>(
                                                                context:
                                                                context,
                                                                barrierDismissible:
                                                                false,
                                                                builder: (_) =>
                                                                    DeleteEnginnerDialog(
                                                                      enginnerId: eng
                                                                          .engineerId ??
                                                                          0,
                                                                    ),
                                                              );
                                                              if (confirm ==
                                                                  true &&
                                                                  mounted) {
                                                                ref.invalidate(
                                                                    getAllEngineer);
                                                              }
                                                            },
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  );
                                                },
                                                filterText: (_) => '',
                                              ),
                                            ],
                                            rows: rows,
                                          ),
                                        ),
                                      ),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _headerCell({required String text}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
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
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }
}

/// ======================= EMPTY UI =======================
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.isSearch,
    required this.icon,
    required this.title,
    required this.subTitle,
    this.onRetry,
  });

  final bool isSearch;
  final IconData icon;
  final String title;
  final String subTitle;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 80),
              Icon(icon,
                  size: 120,
                  color: theme.colorScheme.onSurface.withOpacity(0.25)),
              const SizedBox(height: 16),
              Text(
                title,
                style:
                theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                subTitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7)),
                textAlign: TextAlign.center,
              ),
              if (!isSearch && onRetry != null) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// ======================= DELETE DIALOG (YOUR SAME LOGIC) =======================
/// Keeping your exact delete flow, just reusing it here.
/// If you already have DeleteEnginnerDialog in another file, you can remove this duplicate.
class DeleteEnginnerDialog extends ConsumerStatefulWidget {
  const DeleteEnginnerDialog({super.key, required this.enginnerId});
  final int enginnerId;

  @override
  ConsumerState<DeleteEnginnerDialog> createState() =>
      _DeleteEnginnerDialogState();
}

class _DeleteEnginnerDialogState extends ConsumerState<DeleteEnginnerDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete Engineer ?'),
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

    final notifier = ref.read(EngineerRegisterNotifier.notifier);

    try {
      final ok = await notifier.DeleteEnginner(widget.enginnerId);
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
        Navigator.of(context).pop(true);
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
        fg = const Color(0xFFF59E0B);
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
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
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

String _fmtMobile(String raw) {
  final s = raw.replaceAll(RegExp(r'\D'), '');
  if (s.length == 10) return '${s.substring(0, 5)} ${s.substring(5)}';
  return raw;
}

String safeToText(dynamic v) {
  if (v == null) return 'null';
  if (v is String || v is num || v is bool) return v.toString();
  try {
    return jsonEncode(v);
  } catch (_) {
    return v.toString();
  }
}

enum LoginDialogType { success, failed, error }

/// OPTIONAL: if you want same animated dialog helper like your ComponentTable file
enum AnimatedDialogStyle { zoomFade, slideUp }

Future<T?> showAnimatedDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  AnimatedDialogStyle style = AnimatedDialogStyle.zoomFade,
  bool barrierDismissible = true,
  Color barrierColor = const Color(0xCC0B1220),
  Duration duration = const Duration(milliseconds: 260),
  Curve curve = Curves.easeOutCubic,
  Curve reverseCurve = Curves.easeInCubic,
  bool blurBackground = true,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: barrierColor,
    transitionDuration: duration,
    pageBuilder: (_, __, ___) => const SizedBox.shrink(),
    transitionBuilder: (ctx, anim, sec, __) {
      final a = CurvedAnimation(parent: anim, curve: curve, reverseCurve: reverseCurve);
      final dialog = Builder(builder: builder);

      Widget child;
      switch (style) {
        case AnimatedDialogStyle.slideUp:
          child = SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, .06), end: Offset.zero).animate(a),
            child: FadeTransition(opacity: a, child: dialog),
          );
          break;
        case AnimatedDialogStyle.zoomFade:
        default:
          child = ScaleTransition(
            scale: Tween<double>(begin: .98, end: 1).animate(a),
            child: FadeTransition(opacity: a, child: dialog),
          );
      }

      return Stack(
        children: [
          if (blurBackground)
            Positioned.fill(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 8 * a.value, sigmaY: 8 * a.value),
                child: const SizedBox.expand(),
              ),
            ),
          Center(child: child),
        ],
      );
    },
  );
}
