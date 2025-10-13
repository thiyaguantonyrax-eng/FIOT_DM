import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Models/Engineer/edge_Device_Model.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';
import 'add_Edge_Device.dart';

class EdgeDevicesTable extends ConsumerStatefulWidget {
  const EdgeDevicesTable({super.key});

  static const double kFontSize = 12.0;
  static const kHeaderBg = Color(0xAA555555);
  static const kHeaderText =
  TextStyle(fontSize: kFontSize, fontWeight: FontWeight.w700, color: Color(0xFF0F172A));
  static const kCellText = TextStyle(fontSize: kFontSize, color: Color(0xFF0F172A),fontWeight: FontWeight.w900);
  static const kDivider = Color(0xFFE5E7EB);

  @override
  ConsumerState<EdgeDevicesTable> createState() => _EdgeDevicesTableState();
}

class _EdgeDevicesTableState extends ConsumerState<EdgeDevicesTable> {
  // Controllers to keep Scrollbars happy
  final _verticalController = ScrollController();
  final _horizontalController = ScrollController();

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncPayload = ref.watch(getEdgeDevice);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            children: [
              const Icon(Icons.hub_outlined,size: 20),
              const SizedBox(width: 8),
              const Text('Edge Devices', style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold)),
              const Spacer(),
              InkWell(
                onTap: () => _openAddEdgeDialog(context, ref),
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
          child: asyncPayload.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(12),
              child: Text('Failed to load: $e', style: EdgeDevicesTable.kCellText),
            ),
            data: (payload) {
              final items = payload.data1; // List<DeviceModel>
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
                        notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                        child: SingleChildScrollView(
                          controller: _horizontalController,
                          scrollDirection: Axis.horizontal,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minWidth: constraints.maxWidth),
                            child: Theme(
                              data: Theme.of(context).copyWith(
                                dividerColor: EdgeDevicesTable.kDivider,
                                dataTableTheme: const DataTableThemeData(
                                  headingRowColor: WidgetStatePropertyAll(EdgeDevicesTable.kHeaderBg),
                                  headingRowHeight: 44,
                                  dataRowMinHeight: 98,
                                  dataRowMaxHeight: 98,
                                ),
                              ),
                              child: DataTable(
                                headingTextStyle: EdgeDevicesTable.kHeaderText,
                                dataTextStyle: EdgeDevicesTable.kCellText,
                                columns: const [
                                  DataColumn(label: Text('S.No')),
                                  DataColumn(label: Text('Image')),
                                  DataColumn(label: Text('Product Name')),
                                  DataColumn(label: Text('Product Code')),
                                  DataColumn(label: Text('Config Type')),
                                  DataColumn(label: Text('Components')),
                                ],
                                rows: List<DataRow>.generate(items.length, (index) {
                                  final d = items[index];
                                  return DataRow.byIndex(
                                    color: WidgetStatePropertyAll(
                                      index.isEven ? const Color(0xFFFAFAFA) : Colors.white,
                                    ),
                                    index: index,
                                    cells: [
                                      // S.No
                                      DataCell(SizedBox(
                                        width: 30,
                                        child: Text('${index + 1}',
                                            style: EdgeDevicesTable.kCellText,
                                            overflow: TextOverflow.ellipsis),
                                      )),
                                      // Image
                                      DataCell(SizedBox(width: 76, child: _DeviceThumb(url: d.img))),
                                      // Name
                                      DataCell(SizedBox(
                                        width: 260,
                                        child: Text(d.productName, overflow: TextOverflow.ellipsis),
                                      )),
                                      // Code
                                      DataCell(SizedBox(
                                        width: 140,
                                        child: Text(d.productCode, overflow: TextOverflow.ellipsis),
                                      )),
                                      // Config Type (badge)
                                      DataCell(SizedBox(
                                        width: 130,
                                        child: Align(
                                          alignment: Alignment.centerLeft,
                                          child: _Badge(d.configType),
                                        ),
                                      )),
                                      // Components (mini chips). Removed inner Scrollbar to avoid controller spam.
                                      DataCell(
                                        SizedBox(
                                          width: 950,
                                          // keep height big enough for wraps
                                          child: _ComponentMiniChips(components: d.components),
                                        ),
                                      ),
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

  void _openAddEdgeDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AddEdgeDeviceDialog(
        onSaved: () => ref.invalidate(getEdgeDevice),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        border: Border.all(color: const Color(0xFFBFDBFE)),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text.isEmpty ? '—' : text, style: const TextStyle(fontSize: 12)),
    );
  }
}

class _DeviceThumb extends StatelessWidget {
  const _DeviceThumb({required this.url});
  final String url;

  static const double kW = 56;
  static const double kH = 40;

  @override
  Widget build(BuildContext context) {
    final u = url.trim();
    if (u.isEmpty) {
      return _noImg();
    }
    return InkWell(
      onTap: () => _preview(context, u),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: kW,
          height: kH,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E7EB)),
            color: Colors.white,
          ),
          child: Image.network(
            u,
            fit: BoxFit.contain,
            errorBuilder: (c, e, s) => _noImg(),
          ),
        ),
      ),
    );
  }

  Widget _noImg() => Container(
    width: kW,
    height: kH,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      border: Border.all(color: const Color(0xFFE5E7EB)),
      borderRadius: BorderRadius.circular(8),
      color: Colors.white,
    ),
    child: const Text('N/A', style: TextStyle(fontSize: 12)),
  );

  void _preview(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(16),
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 4,
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.network(url, fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => const Center(child: Text('Failed to load'))),
              ),
              Positioned(
                right: 4,
                top: 4,
                child: IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComponentMiniChips extends StatelessWidget {
  const _ComponentMiniChips({required this.components});
  final List<Component1> components;

  static const double kThumbW = 18;
  static const double kThumbH = 18;

  @override
  Widget build(BuildContext context) {
    if (components.isEmpty) return const Text('—', style: TextStyle(fontSize: 13));

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: components.map((c) {
        final url = (c.imageUrl.isNotEmpty ? c.imageUrl.first.imgUrl : '').trim();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFE5E7EB)),
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
            boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 4, offset: Offset(0, 1))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipOval(
                child: Container(
                  width: kThumbW,
                  height: kThumbH,
                  color: const Color(0xFFF8FAFC),
                  child: url.isEmpty
                      ? const Icon(Icons.image_not_supported_outlined, size: 14, color: Color(0xFF94A3B8))
                      : Image.network(url, fit: BoxFit.contain,
                      errorBuilder: (c, e, s) => const Icon(Icons.broken_image_outlined, size: 16)),
                ),
              ),
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(c.componentName, overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 12,color: Colors.black,fontWeight: FontWeight.normal),),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
