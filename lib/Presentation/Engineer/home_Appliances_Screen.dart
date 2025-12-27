import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_web_data_table/web_data_table.dart';

import '../../Helper/Route_Helper.dart';
import '../../Helper/animated_Loading.dart';
import '../../Helper/helper.dart';
import '../../Helper/helper_ShowDialog.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Engineer/home_Appliances_Model.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';
import '../../Riverpod/engineer_Notifier/subscription_Add.dart';
import 'add_Home_Appliances.dart';

// -----------------------------------------------------------------------------
// ✅ BREADCRUMB NAV (same as your component screen)
// -----------------------------------------------------------------------------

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

class ApplianceTableWebDataTable extends ConsumerStatefulWidget {
  const ApplianceTableWebDataTable({super.key});

  @override
  ConsumerState<ApplianceTableWebDataTable> createState() => _ApplianceTableWebDataTableState();
}

class _ApplianceTableWebDataTableState extends ConsumerState<ApplianceTableWebDataTable> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  // WebDataTable state
  String _sortColumnName = 'applianceId';
  bool _sortAscending = true;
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

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    final asyncList = ref.watch(GetAllAppliances);

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          Row(
            children: [
              const Text(
                'Home Appliances',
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
                    label: "Home Appliances",
                    icon: Icons.devices_other_rounded,
                    onTap: null,
                  ),
                  BreadcrumbItem(
                    label: "Dashboard",
                    icon: Icons.home_rounded,
                    onTap: () => Navigator.pushNamed(context, Routes.engineer),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              InkWell(
                onTap: () => _openAddDialog(context),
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
                      SizedBox(width: 6),
                      Text(
                        "Add Appliance",
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          Expanded(
            child: asyncList.when(
              loading: () => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children:  [
                  Center(
                    child: LoadingHelperload.loaderWidget(),
                  ),
                ],
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Failed to load: $e', style: kCellStyle),
              ),
              data: (response) {

                final items = response.data;

                // ✅ rows must match column names exactly
                final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                  final a = items[i];
                  return {
                    'applianceId': a.applianceId.toString(),
                    'sno': i + 1,
                    'statusImages': a.status,   // List<ApplianceStatus>
                    'applianceName': a.applianceName,
                    'category': a.category,
                    'statusList': a.status,     // List<ApplianceStatus>
                    'action': a,
                  };
                });
                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // ✅ ensure enough width so ACTION column is visible
                          final double tableWidth = math.max(constraints.maxWidth, 1000);

                          return SizedBox(
                            width: constraints.maxWidth,
                            height: constraints.maxHeight,
                            child: Scrollbar(
                              controller: _horizontalController,
                              thumbVisibility: true,
                              notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                              child: SingleChildScrollView(
                                controller: _horizontalController,
                                scrollDirection: Axis.horizontal,
                                child: SizedBox(
                                  width: tableWidth,
                                  height: constraints.maxHeight,
                                  child: Scrollbar(
                                    controller: _verticalController,
                                    thumbVisibility: true,
                                    notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
                                    child: SingleChildScrollView(
                                      controller: _verticalController,
                                      scrollDirection: Axis.vertical,
                                      child: WebDataTable(
                                        header: Row(
                                          children: [
                                            SizedBox(
                                              width: isMobile ? 160 : 360,
                                              height: 42,
                                              child: TextField(
                                                controller: _searchCtrl,
                                                decoration: InputDecoration(
                                                  prefixIcon: const Icon(Icons.search, color: Colors.black54),
                                                  hintText: "Search name / category...",
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                                  ),
                                                  enabledBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                    borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                                  ),
                                                  focusedBorder: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                    borderSide: const BorderSide(color: Color(0xFFF1B04C)),
                                                  ),
                                                ),
                                                onChanged: (v) {
                                                  setState(() {
                                                    _filterTexts = v.trim().isEmpty
                                                        ? null
                                                        : v.trim().split(RegExp(r"\s+"));
                                                  });
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                        actions: const [],
                                        headingRowHeight: 40,
                                        dataRowHeight: 60,
                                        rowsPerPage: _rowsPerPage,
                                        source: WebDataTableSource(
                                          sortColumnName: _sortColumnName,
                                          sortAscending: _sortAscending,
                                          filterTexts: _filterTexts,

                                          // ✅ IMPORTANT: this key must exist in rows map
                                          primaryKeyName: 'applianceId',

                                          // ✅ keep as List<String>
                                          selectedRowKeys: _selectedRowKeys,

                                          columns: [
                                            WebDataColumn(
                                              name: 'sno',
                                              label: _headerCell(text: 'S.NO'),
                                              dataCell: (value) => DataCell(
                                                Text(value.toString(), style: const TextStyle(fontWeight: FontWeight.w900)),
                                              ),
                                              filterText: (_) => '',
                                            ),

                                            WebDataColumn(
                                              name: 'statusImages',
                                              label: _headerCell(text: 'STATUS IMAGES'),
                                              sortable: false,
                                              dataCell: (value) {
                                                final statuses = value is List ? value.cast<ApplianceStatus>() : <ApplianceStatus>[];
                                                return DataCell(
                                                  SizedBox(width: 170, child: ApplianceStatusImagesCell(statuses: statuses)),
                                                );
                                              },
                                              filterText: (_) => '',
                                            ),

                                            WebDataColumn(
                                              name: 'applianceName',
                                              label: _headerCell(text: 'APPLIANCE NAME'),
                                              sortable: true,
                                              dataCell: (value) => DataCell(
                                                SizedBox(
                                                  width: 180,
                                                  child: Text(
                                                    (value ?? '').toString(),
                                                    overflow: TextOverflow.ellipsis,
                                                    style: const TextStyle(fontWeight: FontWeight.w800),
                                                  ),
                                                ),
                                              ),
                                              filterText: (v) => (v ?? '').toString(),
                                            ),

                                            WebDataColumn(
                                              name: 'category',
                                              label: _headerCell(text: 'CATEGORY'),
                                              sortable: true,
                                              dataCell: (value) => DataCell(
                                                SizedBox(
                                                  width: 120,
                                                  child: Container(
                                                    height: 30,
                                                    width: 45,
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFF6E7685),
                                                      border: Border.all(color: const Color(0xFF6E7685)),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: Center(
                                                      child: Text(
                                                        (value == null || (value is String && value.isEmpty)) ? '—' : value.toString(),
                                                        style: const TextStyle(fontWeight: FontWeight.bold,color: Colors.white,fontSize: 10),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              filterText: (v) => (v ?? '').toString(),
                                            ),

                                            WebDataColumn(
                                              name: 'statusList',
                                              label: _headerCell(text: 'STATUS LIST'),
                                              sortable: false,
                                              dataCell: (value) {
                                                final list = value is List ? value.cast<ApplianceStatus>() : <ApplianceStatus>[];
                                                return DataCell(
                                                  SizedBox(width: 250, child: ApplianceStatusChipCell(items: list)),
                                                );
                                              },
                                              filterText: (v) => _safeToText(v),
                                            ),

                                            // ✅ ACTION column works now
                                            WebDataColumn(
                                              name: 'action',
                                              label: _headerCell(text: 'ACTION'),
                                              sortable: false,
                                              dataCell: (value) {
                                                final item = value as ApplianceModel;

                                                return DataCell(
                                                  Row(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      _iconButton(
                                                        icon: LucideIcons.pencil,
                                                        tooltip: "Update",
                                                        color: const Color(0xFFF1B04C),
                                                        onPressed: () async {
                                                          final confirm = await showDialog<bool>(
                                                            context: context,
                                                            barrierDismissible: false,
                                                            builder: (_) => AddApplianceDialog(
                                                              onSaved: () {},
                                                              initial: item,
                                                            ),
                                                          );
                                                          if (confirm == true && mounted) {
                                                            ref.invalidate(GetAllAppliances);
                                                          }
                                                        },
                                                      ),
                                                      const SizedBox(width: 10),
                                                      _iconButton(
                                                        icon: LucideIcons.trash2,
                                                        tooltip: "Delete",
                                                        color: const Color(0xFFEF4444),
                                                        onPressed: () async {
                                                          final confirm = await showDialog<bool>(
                                                            context: context,
                                                            barrierDismissible: false,
                                                            builder: (_) => DeleteApplianceDialog(
                                                              applianceId: item.applianceId,
                                                            ),
                                                          );
                                                          if (confirm == true && mounted) {
                                                            ref.invalidate(GetAllAppliances);
                                                          }
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              filterText: (_) => '',
                                            ),
                                          ],

                                          // ✅ rows here
                                          rows: rows,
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

  void _openAddDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddApplianceDialog(
        onSaved: () {
          ref.invalidate(GetAllAppliances);
        },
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

// -----------------------------------------------------------------------------
// ✅ DELETE DIALOG (same logic pattern as your old code)
// -----------------------------------------------------------------------------

class DeleteApplianceDialog extends ConsumerStatefulWidget {
  const DeleteApplianceDialog({super.key, required this.applianceId});
  final int applianceId;

  @override
  ConsumerState<DeleteApplianceDialog> createState() => _DeleteApplianceDialogState();
}

class _DeleteApplianceDialogState extends ConsumerState<DeleteApplianceDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      backgroundColor: Colors.white,
      title: const Text('Delete Appliance?'),
      content: const Text('This action cannot be undone.'),
      actionsPadding: const EdgeInsets.only(right: 16, bottom: 12),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel', style: TextStyle(color: Colors.black)),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0EA5E9),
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

    final notifier = ref.read(SubscriptionAddNotifier.notifier);

    try {
      final ok = await notifier.DeleteHomeAppliances(widget.applianceId);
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
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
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
    bool barrierDismissible = false,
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
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  onPrimary();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  minimumSize: const Size.fromHeight(44),
                ),
                child: Text(primaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// ✅ CELLS
// -----------------------------------------------------------------------------

class ApplianceStatusImagesCell extends StatelessWidget {
  final List<ApplianceStatus> statuses;
  const ApplianceStatusImagesCell({super.key, required this.statuses});

  @override
  Widget build(BuildContext context) {
    final urls = statuses.map((s) => (s.image).trim()).where((u) => u.isNotEmpty).toList();
    if (urls.isEmpty) return const Text('—');

    // show max 3 preview images (compact)
    final show = urls.take(3).toList();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: show.map((u) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 42,
            height: 42,
            color: const Color(0xFFF8FAFC),
            child: FutureBuilder<Uint8List?>(
              future: _getImageBytes(u),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.6)),
                  );
                }
                if (snapshot.hasData && snapshot.data != null) {
                  return Image.memory(snapshot.data!, fit: BoxFit.contain);
                }
                return const Icon(Icons.image_outlined, size: 18, color: Color(0xFF64748B));
              },
            ),
          ),
        );
      }).toList(),
    );
  }
}

class ApplianceStatusChipCell extends StatelessWidget {
  final List<ApplianceStatus> items;
  const ApplianceStatusChipCell({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const Text('—');

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((st) {
        final label = st.statusName.isEmpty ? '-' : st.statusName;
        final activeColor = st.isActive ? const Color(0xFF10B981) : const Color(0xFF9CA3AF);

        return Tooltip(
          message: label,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: activeColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: activeColor.withOpacity(0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.circle, size: 8, color: activeColor),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

// -----------------------------------------------------------------------------
// ✅ Shared helpers
// -----------------------------------------------------------------------------

Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
  if (imgValue == null) return null;

  final imgStr = imgValue.toString().trim();
  if (imgStr.isEmpty) return null;

  if (kDebugMode) {
    // ignore: avoid_print
    print("imgStr ===> $imgStr");
  }

  // If it's already a URL, we skip bytes fetching (avoid CORS). Use Image.network if needed.
  if (imgStr.startsWith('http://') || imgStr.startsWith('https://')) return null;

  return await Base64ImageHelper.fetchImageBytesById(imgStr);
}

String _safeToText(dynamic v) {
  if (v == null) return 'null';
  if (v is String || v is num || v is bool) return v.toString();
  try {
    return jsonEncode(v);
  } catch (_) {
    return v.toString();
  }
}
