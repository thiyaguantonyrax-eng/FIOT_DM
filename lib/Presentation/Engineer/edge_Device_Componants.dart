import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui';
import 'dart:typed_data';
import 'package:fiotplatform_web/Presentation/Engineer/show_Dialog_Add.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import '../../Helper/Route_Helper.dart';
import '../../Helper/animated_Loading.dart';
import '../../Helper/helper.dart';
import '../../Helper/helper_ShowDialog.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Engineer/component_Model.dart';
import '../../Riverpod/engineer_Notifier/engineer_Add.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';
import 'package:flutter/foundation.dart';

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

class ComponentTable extends ConsumerStatefulWidget {
  const ComponentTable({super.key, this.components});
  final List<Component>? components;

  @override
  ConsumerState<ComponentTable> createState() => _ComponentTableState();
}

class _ComponentTableState extends ConsumerState<ComponentTable> {
  // Controllers to satisfy Scrollbar requirements (keeping your code)
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  final TextEditingController _searchCtrl = TextEditingController();

  // ---- WebDataTable required state ----
  String _sortColumnName = 'componentId';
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

    final AsyncValue<List<Component>> asyncList = widget.components != null
        ? AsyncValue.data(widget.components!)
        : ref.watch(getEdgeComponents).whenData((resp) => resp.data);

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text(
                'Components',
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
                    label: "Components",
                    icon: Icons.table_chart_rounded,
                    onTap: null, // current page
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
                      SizedBox(width: 5),
                      Text(
                        "Add Component",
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
              data: (items) {

                if (items.isEmpty) {
                  return _EmptyIntegrators(
                    isSearch: _searchCtrl.text.trim().isNotEmpty,
                    onRetry: () => ref.invalidate(getEdgeComponents),
                  );
                }

                final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                  final c = items[i];
                  return {
                    'sno': i + 1, // ✅ SERIAL NUMBER ONLY
                    'componentId': c.componentId,
                    'imageUrl': c.imageUrl.map((e) => e.imgUrl).toList(),
                    'componentName': c.componentName,
                    'sensorUnit': c.sensorUnit,
                    'convertUnit': c.convertUnit,
                    'action': c,
                  };
                });
                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // give a FIXED (finite) table width to avoid unbounded width crash
                          // increase 1400 if you have more/wider columns
                          final double tableWidth = math.max(constraints.maxWidth, 1000);
                          return SingleChildScrollView(
                            child: SizedBox(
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
                                    width: tableWidth,                 // ✅ MUST be finite
                                    height: constraints.maxHeight,     // ✅ MUST be finite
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
                                                width: isMobile ? 150 : 340,
                                                height: 42,
                                                child: TextField(
                                                  controller: _searchCtrl,
                                                  style: const TextStyle(fontSize: 13, color: Colors.black),
                                                  decoration: InputDecoration(
                                                    prefixIcon: const Icon(Icons.search, color: Colors.black54),
                                                    hintText: "Search component name...",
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
                                                      borderSide: const BorderSide(color: Color(0xFF0EA5E9)),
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
                                          dataRowHeight: 62,
                                          rowsPerPage: _rowsPerPage,
                                          source: WebDataTableSource(
                                            filterTexts: _filterTexts,
                                            primaryKeyName: 'componentId',
                                            selectedRowKeys: _selectedRowKeys,
                                            columns: [
                                              WebDataColumn(
                                                name: 'sno',
                                                label: _headerCell(text: 'S.NO'),
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: Text(
                                                      value.toString(),
                                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (_) => '',
                                              ),
                                              WebDataColumn(
                                                name: 'imageUrl',
                                                label: _headerCell(text: 'IMAGE'),
                                                sortable: false,
                                                dataCell: (value) {
                                                  final urls = (value is List)
                                                      ? value.map((e) => e.toString()).toList()
                                                      : <String>[];
                                                  return DataCell(
                                                    Align(
                                                      alignment: Alignment.center,
                                                      child: SizedBox(
                                                        width: 88,
                                                        child: ImageUrlsCell(urls: urls, textStyle: kCellStyle),
                                                      ),
                                                    ),
                                                  );
                                                },
                                                filterText: (_) => '',
                                              ),
                                              WebDataColumn(
                                                name: 'componentName',
                                                label: _headerCell(text: 'COMPONENT NAME'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 260,
                                                      child: Text(
                                                        (value ?? '').toString(),
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'sensorUnit',
                                                label: _headerCell(text: 'SENSOR UNIT'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                                      decoration: BoxDecoration(
                                                        color: const Color(0xFFF1F5F9),
                                                        borderRadius: BorderRadius.circular(999),
                                                        border: Border.all(color: const Color(0xFFE2E8F0)),
                                                      ),
                                                      child: Text(
                                                        (value == null || (value is String && value.isEmpty)) ? '—' : value.toString(),
                                                        style: const TextStyle(fontWeight: FontWeight.w800),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'convertUnit',
                                                label: _headerCell(text: 'CONVERT UNIT'),
                                                sortable: false,
                                                dataCell: (value) {
                                                  final list = value is List ? value : (value == null ? const [] : [value]);
                                                  return DataCell(
                                                    Align(
                                                      alignment: Alignment.centerLeft,
                                                      child: SizedBox(
                                                        width: 300,
                                                        child: ConvertUnitCell(
                                                          items: list,
                                                          textStyle: const TextStyle(
                                                            fontSize: 10.5,
                                                            fontWeight: FontWeight.w800,
                                                            color: Color(0xFF0F172A),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  );
                                                },
                                                filterText: (v) {
                                                  try {
                                                    return jsonEncode(v);
                                                  } catch (_) {
                                                    return v.toString();
                                                  }
                                                },
                                              ),
                                              WebDataColumn(
                                                name: 'action',
                                                label: _headerCell(text: 'ACTION'),
                                                sortable: false,
                                                dataCell: (value) {
                                                  final component = value as Component;
                                                  return DataCell(
                                                    Align(
                                                      alignment: Alignment.centerLeft,
                                                      child: Row(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          _iconButton(
                                                            icon: LucideIcons.pencil,
                                                            tooltip: "Update",
                                                            color: const Color(0xFFF59E0B),
                                                            onPressed: () async {
                                                              final confirm = await showDialog<bool>(
                                                                context: context,
                                                                barrierDismissible: false,
                                                                builder: (_) => AddComponentDialog(
                                                                  onSaved: () {},
                                                                  initial: component,
                                                                ),
                                                              );
                                                              if (confirm == true && mounted) {
                                                                ref.invalidate(getEdgeComponents);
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
                                                                builder: (_) => DeleteComponnetDialog(
                                                                  vendorId: component.componentId,
                                                                ),
                                                              );
                                                              if (confirm == true && mounted) {
                                                                ref.invalidate(getEdgeComponents);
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

  void _openAddDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddComponentDialog(
        onSaved: () {
          ref.invalidate(getEdgeComponents);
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

  // ✅ icon button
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

class _EmptyIntegrators extends StatelessWidget {
  const _EmptyIntegrators({required this.isSearch, this.onRetry});
  final bool isSearch;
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
              Icon(Icons.settings_input_component, size: 120, color: theme.colorScheme.onSurface.withOpacity(0.25)),
              const SizedBox(height: 16),
              Text(
                isSearch ? 'No matches found' : 'No integrators found',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isSearch ? 'Try a different keyword or clear the search.' : 'You haven’t added any System Integrators yet.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withOpacity(0.7)),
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

class DeleteComponnetDialog extends ConsumerStatefulWidget {
  const DeleteComponnetDialog({super.key, required this.vendorId});
  final int vendorId;

  @override
  ConsumerState<DeleteComponnetDialog> createState() => _DeleteComponnetDialogState();
}

class _DeleteComponnetDialogState extends ConsumerState<DeleteComponnetDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      backgroundColor: Colors.white,
      title: const Text('Delete Component?'),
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

    final notifier = ref.read(EngineerNotifier.notifier);

    try {
      final ok = await notifier.DeleteComponent(widget.vendorId);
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

class ConvertUnitCell extends StatelessWidget {
  final List<dynamic> items;
  final TextStyle textStyle;
  const ConvertUnitCell({super.key, required this.items, required this.textStyle});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return Text('—', style: textStyle);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: items.map((it) {
          final str = _safeToText(it);
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Tooltip(
              message: str,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFCFDFED),
                  border: Border.all(color: const Color(0xFF0EA5E9)),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(str, style: textStyle),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class ImageUrlsCell extends StatelessWidget {
  final List<String> urls;
  final TextStyle textStyle;
  const ImageUrlsCell({super.key, required this.urls, required this.textStyle});

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return Text('—', style: textStyle);

    final url = urls.first.trim();
    if (url.isEmpty) return Text('—', style: textStyle);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 44,
        width: 44,
        child: FutureBuilder<Uint8List?>(
          future: _getImageBytes(url),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.5)),
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              return Image.memory(
                snapshot.data!,
                height: 45,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              );
            }

            return const Icon(Icons.devices_other, size: 30);
          },
        ),
      ),
    );
  }
}

Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
  if (imgValue == null) return null;

  final imgStr = imgValue.toString().trim();
  if (kDebugMode) {
    print("imgStr ===> $imgStr");
  }

  // If it's already a URL, let Image.network handle elsewhere or return null.
  if (imgStr.startsWith('http://') || imgStr.startsWith('https://')) {
    return null;
  }

  // your helper: fetch by id/base64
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
