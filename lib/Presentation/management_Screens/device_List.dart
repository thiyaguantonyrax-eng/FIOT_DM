import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import '../../Helper/helper.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Device/device_Model.dart';
import '../../Riverpod/room_Notifier/room_Details.dart' show getAllDevicesByUser, getDeviceByDeviceIdNotifier;
import '../Dashboard/TrendChartView.dart';

class DeviceListScreen extends ConsumerStatefulWidget {

  const DeviceListScreen({super.key});

  @override
  ConsumerState<DeviceListScreen> createState() => _DeviceListScreenState();

}

class _DeviceListScreenState extends ConsumerState<DeviceListScreen> {
  final _search = TextEditingController();
  List<DeviceData> _all = const [];
  List<DeviceData> _view = const [];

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
    setState(() {
      _view = q.isEmpty
          ? _all
          : _all.where((d) {
        final inName = (d.deviceName ?? '').toLowerCase().contains(q);
        final inProduct =
        (d.productName ?? '').toLowerCase().contains(q);
        final inMac = (d.macId ?? '').toLowerCase().contains(q);
        final inEdge = (d.edgeId ?? '').toLowerCase().contains(q);
        return inName || inProduct || inMac || inEdge;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final devicesAsync = ref.watch(getAllDevicesByUser(Helper.userId));

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: devicesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Failed to load devices: $e')),
        data: (resp) {
          _all = (resp.data ?? const <DeviceData>[]);
          _all = [..._all]
            ..sort((a, b) {
              final ea = (a.edgeId ?? '');
              final eb = (b.edgeId ?? '');
              final c = ea.compareTo(eb);
              if (c != 0) return c;
              return (a.deviceName ?? '').compareTo(b.deviceName ?? '');
            });
          _applyFilter();

          final w = MediaQuery.of(context).size.width;
          final cols = _colsForWidth(w);
          final scale = _typeScale(w);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeaderBar(
                total: _view.length,
                controller: _search,
                scale: scale,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _view.isEmpty
                    ? _EmptyState(scale: scale)
                    : LayoutBuilder(
                  builder: (context, constraints) {

                    final isVeryNarrow = constraints.maxWidth < 420;

                    if (isVeryNarrow) {
                      return ListView.separated(
                        itemCount: _view.length,
                        separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                        itemBuilder: (_, i) => _DeviceCard(
                          data: _view[i],
                          scale: scale,
                        ),
                      );
                    }

                    return SingleChildScrollView(
                      child: StaggeredGrid.count(
                        crossAxisCount: cols,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 14,
                        children: [
                          for (final d in _view)
                            StaggeredGridTile.fit(
                              crossAxisCellCount: 1,
                              child: _DeviceCard(
                                data: d,
                                scale: scale,
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  int _colsForWidth(double w) {
    if (w >= 1400) return 2;
    if (w >= 1100) return 2;
    if (w >= 800) return 2;
    return 2;
  }

  _Scale _typeScale(double w) {
    if (w >= 1600) {
      return const _Scale(
        h1: 22,
        h2: 16,
        body: 13.5,
        small: 12,
        sensorTitle: 13,
        sensorValue: 14,
      );
    } else if (w >= 1200) {
      return const _Scale(
        h1: 20,
        h2: 15,
        body: 13,
        small: 11.5,
        sensorTitle: 12.5,
        sensorValue: 13.5,
      );
    } else if (w >= 900) {
      return const _Scale(
        h1: 18,
        h2: 14.5,
        body: 12.5,
        small: 11.5,
        sensorTitle: 12,
        sensorValue: 13,
      );
    } else {
      return const _Scale(
        h1: 17,
        h2: 14,
        body: 12.5,
        small: 11.5,
        sensorTitle: 11.5,
        sensorValue: 12.5,
      );
    }
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.total,
    required this.controller,
    required this.scale,
  });

  final int total;
  final TextEditingController controller;
  final _Scale scale;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 16,
      runSpacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Devices',
              style: GoogleFonts.inter(
                fontSize: scale.h1,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0F172A),
                height: 1.1,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '($total)',
              style: GoogleFonts.inter(
                fontSize: scale.h2,
                color: const Color(0xFF64748B),
                height: 1.1,
              ),
            ),
          ],
        ),
        const SizedBox(width: 24),
        ConstrainedBox(
          constraints:
          const BoxConstraints(maxWidth: 360, minWidth: 220),
          child: TextField(
            controller: controller,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              prefixIcon:
              const Icon(Icons.search, color: Color(0xFF94A3B8)),
              suffixIcon: (controller.text.isEmpty)
                  ? null
                  : IconButton(
                onPressed: () => controller.clear(),
                icon: const Icon(Icons.close_rounded,
                    color: Color(0xFF94A3B8)),
                tooltip: 'Clear',
              ),
              hintText: 'Search name / product / MAC / Edge…',
              hintStyle: GoogleFonts.inter(
                color: const Color(0xFF94A3B8),
                fontSize: scale.body,
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                  vertical: 10, horizontal: 12),
              border: _roundedBorder(const Color(0xFFE5E7EB)),
              enabledBorder: _roundedBorder(const Color(0xFFE5E7EB)),
              focusedBorder: _roundedBorder(const Color(0xFF2563EB)),
              fillColor: const Color(0xFFF8FAFC),
              filled: true,
            ),
            style: GoogleFonts.inter(fontSize: scale.body),
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _roundedBorder(Color c) => OutlineInputBorder(
    borderSide: BorderSide(color: c, width: 1),
    borderRadius: const BorderRadius.all(Radius.circular(10)),
  );
}

class _DeviceCard extends StatefulWidget {
  const _DeviceCard({required this.data, required this.scale});

  final DeviceData data;
  final _Scale scale;

  @override
  State<_DeviceCard> createState() => _DeviceCardState();
}

class _DeviceCardState extends State<_DeviceCard> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final name = (data.deviceName ?? '—').trim();
    final mac = (data.macId ?? '—').trim();
    final product = (data.productName ?? '—').trim();
    final online = data.isLive == true;
    final scale = widget.scale;
    final raw = widget.data.createdDate;     // "2025-11-12T15:09:09.747030"
    final dt = DateTime.parse(raw!);
    final time = DateFormat('dd-MMM-yyyy-hh:mm a').format(dt);
    final devKey = '${data.deviceId}-${Helper.userId}';

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: InkWell(
        onTap: (){
          if (data.deviceId != null) Helper.currentDevId = data.deviceId!;
          Helper.currentMacId = data.macId ?? '';
          Helper.deviceimage = data.img ?? '';
          Helper.Edgeid = data.edgeId ?? '';

          showDeviceDetailsDialog(context);

        },
        child: Card(
          elevation: 0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            transform:
            Matrix4.identity()..translate(0.0, _hover ? -2.0 : 0.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: _hover
                    ? const Color(0xFFD1E4FF)
                    : const Color(0xFFE5E7EB),
              ),
              boxShadow: _hover
                  ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  offset: const Offset(0, 10),
                  blurRadius: 24,
                  spreadRadius: -4,
                ),
              ]
                  : const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // HEADER AREA
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFFF4F2E8),
                              Color(0xFFF8F1E9),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Center(
                          child: FutureBuilder<Uint8List?>(
                            future: _getImageBytes(data.img),
                            builder: (context, snapshot) {
                              if (snapshot.hasData &&
                                  snapshot.data != null) {
                                return Image(
                                  image: MemoryImage(snapshot.data!),
                                  height: 35,
                                  fit: BoxFit.contain,
                                );
                              }
                              return const Icon(
                                Icons.warning_amber_rounded,
                                size: 30,
                                color: Color(0xFFF97316),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      fontSize: scale.h2,
                                      fontWeight: FontWeight.w800,
                                      color: const Color(0xFF111827),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                _StatusDot(online: online),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              product,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                color: const Color(0xFF6B7280),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              children: [
                                Text(
                                  'MAC: $mac',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: const Color(0xFF9CA3AF),
                                  ),
                                ),
                                Spacer(),
                                Text(
                                  'Last Comms: $time',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: const Color(0xFF9CA3AF),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Divider(
                    height: 18,
                    color: Color(0xFFE5E7EB),
                    thickness: 1,
                  ),
                  const SizedBox(height: 6),

                  // SENSORS – all visible, no static height
                  Consumer(
                    builder: (context, ref, _) {

                      final asyncDetail = ref.watch(getDeviceByDeviceIdNotifier(devKey));

                      return asyncDetail.when(
                        loading: () => Row(
                          children: const [
                            _MiniSensorSkeleton(),
                            SizedBox(width: 8),
                            _MiniSensorSkeleton(),
                            SizedBox(width: 8),
                            _MiniSensorSkeleton(),
                          ],
                        ),
                        error: (e, s) => const SizedBox.shrink(),
                        data: (detail) {
                          Map<String, dynamic> root = {};
                          if (detail is Map<String, dynamic>) {
                            root = detail as Map<String, dynamic>;
                          } else if (detail is String &&
                              detail.trim().isNotEmpty) {
                            final d = jsonDecode(detail);
                            if (d is Map<String, dynamic>) {
                              root = d.cast<String, dynamic>();
                            }
                          }

                          final dataMap = root['Data'] is Map<String, dynamic>
                              ? root['Data'] as Map<String, dynamic>
                              : const <String, dynamic>{};

                          final sensorsRaw = dataMap['Sensors'];

                          final List sensorsList = (sensorsRaw is List) ? sensorsRaw : const [];

                          if (sensorsList.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          final int count = sensorsList.length;

                          if (count == 1) {

                            final s = sensorsList.first;

                            final m = (s is Map<String, dynamic>) ? s : const <String, dynamic>{};

                            final compName = (m['ComponentName'] ?? 'Sensor').toString();
                            final image = (m['Imgs'] ?? 'Sensor').toString();
                            final value = (m['LiveData'] ?? '-').toString().trim();
                            final unit = (m['Unit'] ?? m['UnitName'] ?? '').toString();

                            print("images${image}");

                            return LayoutBuilder(
                              builder: (context, constraints) {
                                final maxWidth = constraints.maxWidth;
                                final tileWidth = maxWidth.clamp(160.0, 240.0);

                                return _MiniSensorTile(
                                  title: compName,
                                  value: value,
                                  unit: unit,
                                  image: image,
                                );
                              },
                            );
                          }

                          // >1 sensor → grid that grows with content
                          final tiles = sensorsList.map((s) {

                            final m = (s is Map<String, dynamic>) ? s : const <String, dynamic>{};
                            final compName = (m['ComponentName'] ?? 'Sensor').toString();
                            final image = (m['Imgs'] ?? 'Sensor').toString();
                            final value = (m['LiveData'] ?? '-').toString().trim();
                            final unit = (m['Unit'] ?? m['UnitName'] ?? '').toString();

                            return _MiniSensorTile(
                              title: compName,
                              value: value,
                              unit: unit,
                              image: image,
                            );
                          }).toList();

                          return LayoutBuilder(
                            builder: (context, constraints) {
                              final width = constraints.maxWidth;

                              int baseCount;
                              if (width >= 300) {
                                baseCount = 4;
                              } else if (width >= 240) {
                                baseCount = 2;
                              } else {
                                baseCount = 1;
                              }

                              final crossAxisCount =
                              count < baseCount ? count : baseCount;

                              return GridView.count(
                                crossAxisCount: crossAxisCount,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                mainAxisSpacing: 8,
                                crossAxisSpacing: 8,
                                //childAspectRatio: 1.8,
                                children: tiles,
                              );

                            },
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
      ),
    );
  }
}

Future<void> showDeviceDetailsDialog(BuildContext context) async {
  await showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return ScreenUtilInit(
        designSize: const Size(1240, 900),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (_, __) => _AnimatedDialogShell(
          child: const _DeviceDetailsDialogBody(),
        ),
      );
    },
  );
}

class _AnimatedDialogShell extends StatefulWidget {
  const _AnimatedDialogShell({required this.child});
  final Widget child;

  @override
  State<_AnimatedDialogShell> createState() => _AnimatedDialogShellState();
}

class _AnimatedDialogShellState extends State<_AnimatedDialogShell> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 220))
    ..forward();
  late final Animation<double> _fade =
  CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
  late final Animation<double> _scale =
  Tween<double>(begin: .96, end: 1).animate(_fade);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: _scale,
        child: FadeTransition(
          opacity: _fade,
          child: Dialog(
            backgroundColor: Colors.white,
            insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 800,
                maxHeight: 600,
                minWidth: 400,
                minHeight: 380,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

class _DeviceDetailsDialogBody extends ConsumerStatefulWidget {
  const _DeviceDetailsDialogBody();

  @override
  ConsumerState<_DeviceDetailsDialogBody> createState() =>
      _DeviceDetailsDialogBodyState();
}

class _DeviceDetailsDialogBodyState extends ConsumerState<_DeviceDetailsDialogBody> with TickerProviderStateMixin {

  final ScrollController _vScrollCtrl = ScrollController();

  // stagger animations for the 3 sections
  late final AnimationController _staggerCtrl =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..forward();
  late final List<Animation<double>> _fades = List.generate(
    3,(i) => CurvedAnimation(
    parent: _staggerCtrl,
    curve: Interval(i * .15, i * .15 + .5, curve: Curves.easeOut),
  ),
  );
  late final List<Animation<Offset>> _slides = List.generate(
    3,(i) => Tween(begin: const Offset(0, .12), end: Offset.zero).animate(
    CurvedAnimation(
      parent: _staggerCtrl,
      curve: Interval(i * .15, i * .15 + .5, curve: Curves.easeOut),
    ),
  ),
  );

  @override
  void dispose() {
    _vScrollCtrl.dispose();
    _staggerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 1100;

    final idKey = "${Helper.currentDevId}-${Helper.userId}";
    final devicesAsync = ref.watch(getDeviceByDeviceIdNotifier(idKey));

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFF7F9FC),
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Row(
              children: [
                Helper.deviceimage.isNotEmpty
                    ? FutureBuilder<Uint8List?>(
                  future: _getImageBytes( Helper.deviceimage),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    }
                    if (snapshot.hasData && snapshot.data != null) {
                      return Image(
                        image: MemoryImage(snapshot.data!),
                        height: 40,
                        fit: BoxFit.contain,
                      );
                    }
                    return Icon(Icons.devices_other,size: 30);
                  },
                ) : const Icon(Icons.devices_other_outlined, size: 20, color: Color(0xFF1F2937)),
                const SizedBox(width: 10),
                const Text(
                  'Device Trend',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111827)),
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          // Body
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: devicesAsync.when(
                  data: (deviceData) {
                    final chartCard = _TrendChartCard();
                    return Scrollbar(
                      controller: _vScrollCtrl,
                      thumbVisibility: true,
                      radius: const Radius.circular(8),
                      child: SingleChildScrollView(
                        controller: _vScrollCtrl,
                        padding: EdgeInsets.all(6),
                        child: wide
                            ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _Stag(fade: _fades[0], slide: _slides[0], child: chartCard),
                                ],
                              ),
                            ),
                          ],
                        ) : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Stag(fade: _fades[0], slide: _slides[0], child: chartCard),
                          ],
                        ),
                      ),
                    );
                  },
                  error: (error, s) => _ErrorBox(onRetry: () => Navigator.of(context).pop()),
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24.0),
                      child: CircularProgressIndicator(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendChartCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return _CardShell(
      title: 'Trend',
      child: SizedBox(
        height: (h * 0.55).clamp(380.0, 520.0),
        child: const TrendChartView(),
      ),
    );
  }
}

class _CardShell extends StatelessWidget {
  const _CardShell({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
              const Spacer(),
              if (trailing != null) trailing!,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 40, color: Colors.redAccent),
            SizedBox(height: 24),
            Text(
              "Something went wrong",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12),
            Text(
              "Please try again later or check your internet connection.",
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 22),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                padding: EdgeInsets.symmetric(horizontal: 36, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text("Close"),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stag extends StatelessWidget {
  const _Stag({required this.child, required this.fade, required this.slide});
  final Widget child;
  final Animation<double> fade;
  final Animation<Offset> slide;


  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(position: slide, child: child),
    );
  }
}

class _MiniSensorTile extends StatelessWidget {
  const _MiniSensorTile({
    required this.title,
    required this.value,
    required this.unit,
    this.image,
  });

  final String title;
  final String value;
  final String unit;
  final String? image;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(10),
        border: Border.all(
            color: const Color(
                0xFFE2E8F0),
            width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets
            .symmetric(
            horizontal: 8,
            vertical: 8),
        child: SizedBox(
          height: 100,
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              image!.isEmpty
                  ? const Icon(
                Icons.image_not_supported_outlined,
                size: 18,
                color: Color(
                    0xFF94A3B8),
              )
                  : FutureBuilder<Uint8List?>(
                future: _getImageBytes(image!),
                builder: (context, snapshot) {
                  if (snapshot.hasData && snapshot.data != null) {
                    return Image(
                      image: MemoryImage(snapshot.data!),
                      height: 45,
                      fit: BoxFit.contain,
                    );
                  }
                  return Icon(Icons.devices_other,size: 30);
                },
              ),
              const SizedBox(
                  height: 6),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,   // Sharper bold
                  letterSpacing: 0.3,            // Slight spacing for neat look
                  color: Color(0xFF0F172A),      // Deep premium black-blue
                  height: 1.1,
                ),
              ),

              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    textAlign:
                    TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow
                        .ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight:
                      FontWeight.bold,
                      color:Colors.red,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(
                  width: 6),
              Text(
                unit,
                textAlign:
                TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow
                    .ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight:
                  FontWeight.bold,
                  color:
                  Color(0xFF0F172A),
                ),
              ),
                ],
              ),

            ],
          ),
        ),
      ),
    );
  }
}

class _MiniSensorSkeleton extends StatelessWidget {
  const _MiniSensorSkeleton({this.width = 110});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(16),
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

  if (!imgStr.startsWith('http://') && !imgStr.startsWith('https://')) {
    return await Base64ImageHelper.fetchImageBytesById(imgStr);
  }
  return null;
}

class _StatusDot extends StatelessWidget {
  const _StatusDot({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final c =
    online ? const Color(0xFF22C55E) : const Color(0xFFCBD5E1);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          online ? 'Online' : 'Offline',
          style: GoogleFonts.inter(
            fontSize: 11,
            color: const Color(0xFF64748B),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _Scale {
  final double h1;
  final double h2;
  final double body;
  final double small;
  final double sensorTitle;
  final double sensorValue;

  const _Scale({
    required this.h1,
    required this.h2,
    required this.body,
    required this.small,
    required this.sensorTitle,
    required this.sensorValue,
  });
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.scale});

  final _Scale scale;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.devices_other_rounded,
            size: 48,
            color: Color(0xFFCBD5E1),
          ),
          const SizedBox(height: 10),
          Text(
            'No devices found',
            style: GoogleFonts.inter(
              fontSize: scale.h2,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF475569),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Try adjusting your search.',
            style: GoogleFonts.inter(
              fontSize: scale.body,
              color: const Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}
