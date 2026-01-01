import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../Helper/image_Helper.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';
import 'package:flutter/foundation.dart';
import '../Engineer/Vendor/device_Vendor_Register.dart';

double _fontFor(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  if (w >= 1600) return 14;
  if (w >= 1280) return 13;
  if (w >= 1024) return 12.5;
  if (w >= 768) return 12;
  return 11.5;
}

double _scaleFor(BuildContext context) {
  final w = MediaQuery.sizeOf(context).width;
  if (w >= 1600) return 1.15;
  if (w >= 1280) return 1.0;
  if (w >= 1024) return 0.95;
  if (w >= 768) return 0.9;
  return 0.85;
}

const Color kHeaderBgColor = Color(0xFFF1B04C);

TextStyle _headerTextStyle(BuildContext ctx) => TextStyle(fontSize: _fontFor(ctx), fontWeight: FontWeight.w700, color: const Color(0xFF0F172A));

TextStyle _cellTextStyle(BuildContext ctx) => TextStyle(fontSize: _fontFor(ctx), color: const Color(0xFF0F172A));

class VendorDevicesRegistration extends ConsumerStatefulWidget {
  const VendorDevicesRegistration({super.key});

  @override
  ConsumerState<VendorDevicesRegistration> createState() => _VendorDevicesRegistrationState();
}

class _VendorDevicesRegistrationState extends ConsumerState<VendorDevicesRegistration> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  final TextEditingController _searchCtrl = TextEditingController();
  static const int _pageSize = 10;
  int _page = 0;

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncList = ref.watch(getAllVendorsDevices);
    final cellStyle = _cellTextStyle(context);
    final headerStyle = _headerTextStyle(context);
    final scale = _scaleFor(context);

    // Responsive column widths
    final wSN = 60.0 * scale;
    final wImg = 180.0 * scale;
    final wName = 280.0 * scale;
    final wProduct = 280.0 * scale;
    final wComp = 300.0 * scale;
    final wUnit = 140.0 * scale;

    return Container(
      color: const Color(0xFFF8FAFC),
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: Row(
                children: [
                  const Icon(Icons.precision_manufacturing_outlined, size: 20),
                  const SizedBox(width: 8),
                  Text('Vendddndor Devices', style: TextStyle(fontSize: _fontFor(context) + 2, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            Expanded(
              child: asyncList.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Failed to load: $e', style: cellStyle),
                ),
                data: (response) {
                  final items = response.data;
                  if (items.isEmpty) {
                    return const Center(
                      child: Text('No devices found', style: TextStyle(color: Colors.grey)),
                    );
                  }
                  final q = _searchCtrl.text.trim().toLowerCase();
                  final filtered = q.isEmpty
                      ? items
                      : items.where((a) {
                    final alert = (a.productName).toLowerCase();
                    return alert.contains(q);
                  }).toList();
                  final total = filtered.length;
                  final totalPages = (total / _pageSize).ceil();
                  final currentPage = totalPages == 0 ? 0 : _page.clamp(0, totalPages - 1);
                  if (currentPage != _page) {
                    _page = currentPage;
                  }
                  final start = currentPage * _pageSize;
                  final end = (start + _pageSize).clamp(0, total);
                  final pageItems = filtered.sublist(start, end);
                  final rows = _buildGroupedRows(
                    pageItems,
                    wSN: wSN,
                    wImg: wImg,
                    wName: wName,
                    wProduct: wProduct,
                    wComp: wComp,
                    wUnit: wUnit,
                    cellStyle: cellStyle,
                  );
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      return SingleChildScrollView(
                        child: Column(
                          children: [
                            Scrollbar(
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
                                      constraints: BoxConstraints(minWidth: constraints.maxWidth),
                                      child: Theme(
                                        data: Theme.of(context).copyWith(
                                          dataTableTheme: const DataTableThemeData(
                                            headingRowColor: WidgetStatePropertyAll(kHeaderBgColor),
                                            headingRowHeight: 40,
                                          ),
                                        ),
                                        child: DataTable(
                                          headingTextStyle: headerStyle,
                                          dataTextStyle: cellStyle,
                                          columnSpacing: 24 * scale,
                                          horizontalMargin: 16 * scale,
                                          dividerThickness: 0.6,
                                          columns: const [
                                            DataColumn(label: Text('S.No',style: TextStyle(color: Colors.white),)),
                                            DataColumn(label: Text('Image Url',style: TextStyle(color: Colors.white),)),
                                            DataColumn(label: Text('Vendor Device Name',style: TextStyle(color: Colors.white),)),
                                            DataColumn(label: Text('Product Name',style: TextStyle(color: Colors.white),)),
                                          ],
                                          rows: rows,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              decoration: const BoxDecoration(
                                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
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
                                        ? () => setState(() => _page -= 1)
                                        : null,
                                    icon: const Icon(Icons.chevron_left),
                                    label: const Text('Prev',style: TextStyle(fontSize: 12)),
                                  ),
                                  const SizedBox(width: 6),
                                  TextButton.icon(
                                    onPressed: currentPage < totalPages - 1
                                        ? () => setState(() => _page += 1)
                                        : null,
                                    icon: const Icon(Icons.chevron_right),
                                    label: const Text('Next',style: TextStyle(fontSize: 12)),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _getImg(dynamic device) {
  if (device == null) return '';
  if (device is Map) return (device['img'] ?? '').toString();
  try {
    final v = (device as dynamic).img;
    return (v ?? '').toString();
  } catch (_) {
    return '';
  }
}

String _getVendorDeviceName(dynamic device) {
  if (device == null) return '';
  if (device is Map) return (device['vendorDeviceName'] ?? '').toString();
  try {
    final v = (device as dynamic).vendorDeviceName;
    return (v ?? '').toString();
  } catch (_) {
    return '';
  }
}

String _getProductName(dynamic device) {
  if (device == null) return '';
  if (device is Map) return (device['productName'] ?? '').toString();
  try {
    final v = (device as dynamic).productName;
    return (v ?? '').toString();
  } catch (_) {
    return '';
  }
}

List _getSensors(dynamic device) {
  if (device == null) return const [];
  if (device is Map) {
    final s = device['sensors'];
    return (s is List) ? s : const [];
  }
  try {
    final s = (device as dynamic).sensors;
    return (s is List) ? s : const [];
  } catch (_) {
    return const [];
  }
}

String _sensorComponentName(dynamic sensor) {
  if (sensor == null) return '';
  if (sensor is Map) return (sensor['componentName'] ?? '').toString();
  try {
    final v = (sensor as dynamic).componentName;
    return (v ?? '').toString();
  } catch (_) {
    return '';
  }
}

String _sensorUnit(dynamic sensor) {
  if (sensor == null) return '';
  if (sensor is Map) return (sensor['unit'] ?? '').toString();
  try {
    final v = (sensor as dynamic).unit;
    return (v ?? '').toString();
  } catch (_) {
    return '';
  }
}

List<DataRow> _buildGroupedRows(
    List<dynamic> items, {
      required double wSN,
      required double wImg,
      required double wName,
      required double wProduct,
      required double wComp,
      required double wUnit,
      required TextStyle cellStyle,
    }) {
  final rows = <DataRow>[];

  for (var i = 0; i < items.length; i++) {

    final device = items[i];

    final img = _getImg(device);
    final vendorDeviceName = _getVendorDeviceName(device);
    final productName = _getProductName(device);
    final sensors = _getSensors(device);

    if (sensors.isEmpty) {
      rows.add(
        _zebraRow(
          rows.length,
          [
            _snCell(i + 1, wSN, cellStyle),
            _imgCell(img, wImg, cellStyle),
            _textCell(vendorDeviceName, wName, cellStyle),
            _textCell(productName, wProduct, cellStyle),
          ],
        ),
      );
      continue;
    }

    rows.add(
      _zebraRow(
        rows.length,
        [
          _snCell(i + 1, wSN, cellStyle),
          _imgCell(img, wImg, cellStyle),
          _textCell(vendorDeviceName, wName, cellStyle),
          _textCell(productName, wProduct, cellStyle)
        ],
      ),
    );
  }

  return rows;

}

DataRow _zebraRow(int logicalIndex, List<DataCell> cells) {
  return DataRow.byIndex(
    index: logicalIndex,
    color: WidgetStateProperty.resolveWith<Color?>((states) {
      if (states.contains(WidgetState.hovered)) {
        return const Color(0xFFEFF6FF); // hover
      }
      return logicalIndex.isEven ? const Color(0xFFFFFFFF) : const Color(0xFFF9FAFB);
    }),
    cells: cells,
  );
}

DataCell _emptyCell(double width) => DataCell(SizedBox(width: width));

DataCell _snCell(int n, double width, TextStyle style) => DataCell(
  SizedBox(
    width: width,
    child: Align(
      alignment: Alignment.center,
      child: Text('$n', style: style, overflow: TextOverflow.ellipsis),
    ),
  ),
);

DataCell _imgCell(String? url, double width, TextStyle style) {
  final safe = (url ?? '').trim();
  if (safe.isEmpty) {
    return DataCell(SizedBox(width: width, child: const _BrokenThumb()));
  }
  return DataCell(
    SizedBox(
      width: width,
      child: Row(
        children: [

          FutureBuilder<Uint8List?>(
            future: _getImageBytes(safe),
            builder: (context, snapshot) {
              if (snapshot.hasData && snapshot.data != null) {
                return Image(
                  image: MemoryImage(snapshot.data!),
                  height: 40,
                  fit: BoxFit.contain,
                );
              }
              return Icon(Icons.devices_other,size: 30);
            },
          ),

        ],
      ),
    ),
  );
}

Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
  if (imgValue == null) return null;

  final imgStr = imgValue.toString().trim();

  print("imgStr ===> $imgStr");

  // Case 2: It’s an ID -> fetch from server
  if (!imgStr.startsWith('http://') && !imgStr.startsWith('https://')) {
    return await Base64ImageHelper.fetchImageBytesById(imgStr);
  }


}

DataCell _textCell(String text, double width, TextStyle style, {bool alignCenter = false}) => DataCell(
  SizedBox(
    width: width,
    child: Align(
      alignment: alignCenter ? Alignment.center : Alignment.centerLeft,
      child: Text(
        text,
        style: style,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    ),
  ),
);

class _BrokenThumb extends StatelessWidget {
  const _BrokenThumb();

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: Color(0xFFE5E7EB),
      child: Center(child: Icon(Icons.broken_image_outlined, size: 16)),
    );
  }
}

/*class _ComponentMiniChips extends StatelessWidget {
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
}*/
