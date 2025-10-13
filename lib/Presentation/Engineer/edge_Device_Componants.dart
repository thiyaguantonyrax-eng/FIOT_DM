import 'dart:convert';
import 'dart:ui';
import 'package:fiotplatform_web/Presentation/Engineer/show_Dialog_Add.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Models/Engineer/component_Model.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';

class ComponentTable extends ConsumerStatefulWidget {
  const ComponentTable({super.key, this.components});

  final List<Component>? components;

  @override
  ConsumerState<ComponentTable> createState() => _ComponentTableState();
}

class _ComponentTableState extends ConsumerState<ComponentTable> {
  // Controllers to satisfy Scrollbar requirements
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const kFontSize = 13.0;
    const kHeaderStyle = TextStyle(
      fontSize: kFontSize,
      fontWeight: FontWeight.w600,
      color: Color(0xFF0F172A),
    );
    const kCellStyle = TextStyle(fontSize: kFontSize, color: Color(0xFF0F172A));

    const kHeaderBgColor = Color(0xAA555555);

    const kHeaderTextStyle = TextStyle(
      fontSize: kFontSize,
      fontWeight: FontWeight.w700,
      color: Color(0xFF0F172A),
    );

    // Always resolve to AsyncValue<List<Component>>
    final AsyncValue<List<Component>> asyncList = widget.components != null
        ? AsyncValue.data(widget.components!)
        : ref.watch(getEdgeComponents).whenData((resp) => resp.data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              const Icon(Icons.developer_board,size: 30),
              const SizedBox(width: 8),
              const Text('Components', style: TextStyle(fontWeight: FontWeight.bold,color: Colors.black,fontSize: 20)),
              const Spacer(),
              InkWell(
                onTap: () => _openAddDialog(context),
                child: const CircleAvatar(
                  backgroundColor: Colors.black,
                  child: Icon(Icons.add),
                ),
              )
            ],
          ),
        ),

        const SizedBox(height: 12),

        Expanded(
          child: asyncList.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Failed to load: $e', style: kCellStyle),
            ),
            data: (items) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  return Scrollbar(
                    controller: _verticalController,
                    thumbVisibility: true,
                    child: SingleChildScrollView(
                      controller: _verticalController,
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Scrollbar(
                        controller: _horizontalController,
                        thumbVisibility: true,
                        notificationPredicate: (notif) =>
                        notif.metrics.axis == Axis.horizontal,
                        child: SingleChildScrollView(
                          controller: _horizontalController,
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: constraints.maxWidth,
                            ),
                            child: Theme(
                              data: Theme.of(context).copyWith(
                                dataTableTheme: const DataTableThemeData(
                                  headingRowColor:
                                  WidgetStatePropertyAll(kHeaderBgColor),
                                  headingRowHeight: 44,
                                ),
                              ),
                              child: DataTable(
                                headingTextStyle: kHeaderTextStyle,
                                dataTextStyle: kCellStyle,
                                columns: const [
                                  DataColumn(label: Text('S.No')),
                                  DataColumn(label: Text('Image Url')),
                                  DataColumn(label: Text('Component Name')),
                                  DataColumn(label: Text('Sensor Unit')),
                                  DataColumn(label: Text('Convert Unit')),
                                ],
                                rows: List<DataRow>.generate(items.length,
                                        (index) {
                                      final component = items[index];
                                      return DataRow.byIndex(
                                        index: index,
                                        cells: [
                                          DataCell(SizedBox(
                                            width: 60,
                                            child: Text(
                                              '${index + 1}',
                                              style: kCellStyle,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          )),
                                          DataCell(SizedBox(
                                            width: 150,
                                            child: ImageUrlsCell(
                                              urls: component.imageUrl
                                                  .map((e) => e.imgUrl)
                                                  .toList(),
                                              textStyle: kCellStyle,
                                            ),
                                          )),
                                          DataCell(SizedBox(
                                            width: 260,
                                            child: Text(
                                              component.componentName,
                                              style: kCellStyle,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          )),
                                          DataCell(SizedBox(
                                            width: 120,
                                            child: Text(
                                              component.sensorUnit.isEmpty
                                                  ? '—'
                                                  : component.sensorUnit,
                                              style: kCellStyle,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          )),
                                          DataCell(SizedBox(
                                            width: 320,
                                            child: ConvertUnitCell(
                                              items: component.convertUnit,
                                              textStyle: kCellStyle,
                                            ),
                                          )),
                                        ],
                                      );
                                    }),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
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
}

class ConvertUnitCell extends StatelessWidget {
  final List<dynamic> items;
  final TextStyle textStyle;
  const ConvertUnitCell({super.key, required this.items, required this.textStyle});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return Text('—', style: textStyle);

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: items.map((it) {
        final str = _safeToText(it);
        return Tooltip(
          message: str,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFE2E8F0)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(str, style: textStyle),
          ),
        );
      }).toList(),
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

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: urls.map((u) {
        final url = (u).trim();
        if (url.isEmpty) return Text('—', style: textStyle);
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.network(
            url,
            width: 40,
            height: 40,
            fit: BoxFit.cover,
            errorBuilder: (c, e, s) => Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFE2E8F0)),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('N/A', style: textStyle),
            ),
          ),
        );
      }).toList(),
    );
  }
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

