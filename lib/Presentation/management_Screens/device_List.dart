import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../Helper/helper.dart';
import '../../Models/Device/device_Model.dart';
import '../../Riverpod/room_Notifier/room_Details.dart' show getAllDevicesByUser;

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
        final inName    = (d.deviceName ?? '').toLowerCase().contains(q);
        final inProduct = (d.productName ?? '').toLowerCase().contains(q);
        final inMac     = (d.macId ?? '').toLowerCase().contains(q);
        final inEdge    = (d.edgeId ?? '').toLowerCase().contains(q);
        return inName || inProduct || inMac || inEdge;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final devicesAsync = ref.watch(getAllDevicesByUser(Helper.userId));
    return devicesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Failed to load devices: $e')),
      data: (resp) {
        _all = (resp.data ?? const <DeviceData>[]);
        _applyFilter();

        // group by edgeId
        final byEdge = <String, List<DeviceData>>{};
        for (final d in _view) {
          final key = (d.edgeId ?? 'Unknown Edge');
          byEdge.putIfAbsent(key, () => []).add(d);
        }

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _headerBar()),
            for (final entry in byEdge.entries) ...[
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                        (_, i) => _DeviceCard(data: entry.value[i]),
                    childCount: entry.value.length,
                  ),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    childAspectRatio: 1.4,
                  ),
                ),
              ),
            ]
          ],
        );

      },
    );
  }

  Widget _headerBar() {
    return Row(
      children: [
        Text('Devices',
            style: GoogleFonts.inter(
                fontSize: 18, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A))),
        const SizedBox(width: 32),
        Expanded(
          child: TextField(
            controller: _search,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Search by name, product, MAC, or Edge',
              hintStyle: GoogleFonts.inter(color: const Color(0xFF94A3B8), fontSize: 13),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              isDense: true,
            ),
            style: GoogleFonts.inter(),
          ),
        ),
      ],
    );
  }

  Widget _edgeHeader(String edgeId, int count) {
    return Row(
      children: [
        Text('Edge: $edgeId',
            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800, color: const Color(0xFF0F172A))),
        const SizedBox(width: 8),
        Text('($count device${count == 1 ? '' : 's'})',
            style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF64748B))),
      ],
    );
  }

  // max 3 columns on wide screens; fewer on smaller widths
  int _colsForWidth(double w) {
    if (w >= 1600) return 3;  // wide desktop
    if (w >= 1200) return 2;  // laptop / medium screen
    return 1;                 // small screens / tablet / mobile
  }
}

class _DeviceCard extends StatelessWidget {
  const _DeviceCard({required this.data});
  final DeviceData data;

  @override
  Widget build(BuildContext context) {
    final name    = (data.deviceName ?? '—').trim();
    final edgeid    = (data.edgeId ?? '—').trim();
    final mac     = (data.macId ?? '—').trim();
    final product = (data.productName ?? '—').trim();
    final online  = data.isLive == true;

    final sensors = _extractSensors(data); // uses liveData + unit from model

    return Card(
      semanticContainer: true,
      child: InkWell(
        onTap: () {
          if (data.deviceId != null) Helper.currentDevId = data.deviceId!;
          Helper.currentMacId = data.macId ?? '';
          Helper.deviceimage  = data.img ?? '';
          Helper.Edgeid       = data.edgeId ?? '';
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // header row
              Row(
                children: [
                  _DeviceAvatar(img: data.img, fallbackText: name.isNotEmpty ? name[0].toUpperCase() : 'D'),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w800)),
                        Text(product,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF64748B))),
                      ],
                    ),
                  ),
                  _StatusPill(online: online),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.memory_outlined, size: 16, color: Color(0xFF64748B)),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text('MAC · $mac',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF475569))),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              if (sensors.isNotEmpty)
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.zero,
                    child: Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        ..._sensorWidgetsForEdge(edgeid, sensors),
                      ],
                    ),
                  ),
                ),
              if (sensors.isEmpty)
                Column(
                  children: [
                    SizedBox(height: 40),
                    Center(
                      child: Text('No sensors',
                          style: GoogleFonts.inter(fontSize: 12.5, color: const Color(0xFF94A3B8))),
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

class _DeviceAvatar extends StatelessWidget {
  const _DeviceAvatar({required this.img, required this.fallbackText});
  final String? img;
  final String fallbackText;

  @override
  Widget build(BuildContext context) {
    if ((img ?? '').isEmpty) {
      return CircleAvatar(
        radius: 18,
        backgroundColor: const Color(0xFFEFF6FF),
        child: Text(fallbackText, style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: const Color(0xFF1E3A8A))),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(
        img!,
        width: 36,
        height: 36,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => CircleAvatar(
          radius: 18,
          backgroundColor: const Color(0xFFEFF6FF),
          child: Text(fallbackText, style: GoogleFonts.inter(fontWeight: FontWeight.w800, color: const Color(0xFF1E3A8A))),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.online});
  final bool online;

  @override
  Widget build(BuildContext context) {
    final c = online ? const Color(0xFF10B981) : const Color(0xFF94A3B8);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(999)),
      child: Text(online ? 'online' : 'offline',
          style: GoogleFonts.inter(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)),
    );
  }
}

List<Widget> _sensorWidgetsForEdge(String edgeId, List<SensorData> sensors) {
  final key = edgeId.trim();  // be safe about spaces/nulls

  if (key == "7") {
    return sensors.map((s) => _SensorTile(sensor: s)).toList();
  } else if (key == "6") {
    return sensors.map((s) => _SensorTile1(sensor: s)).toList();
  } else {
    return sensors.map((s) => _SensorTile(sensor: s)).toList();
  }
}

class _SensorTile extends StatelessWidget {
  const _SensorTile({required this.sensor});
  final SensorData sensor;

  @override
  Widget build(BuildContext context) {
    final title = sensor.componentName.isNotEmpty ? sensor.componentName : 'Sensor';
    final value = _join(sensor.liveData, sensor.unit);

    print("VALUESSS12345====$title");
    print("VALUESSS====$value");

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          // Image/Icon left
          _SensorImg(imgUrl: sensor.imgs, active: sensor.sensorFlag, size: 42),

          const SizedBox(width: 16),

          // Texts right side
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
                if (value.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF475569),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _join(String live, String unit) {
    final l = live.trim();
    final u = unit.trim();
    if (l.isEmpty && u.isEmpty) return '';
    if (l.isEmpty) return u;
    if (u.isEmpty) return l;
    return '$l $u';
  }
}

class _SensorTile1 extends StatelessWidget {
  const _SensorTile1({required this.sensor});
  final SensorData sensor;

  @override
  Widget build(BuildContext context) {
    final title = sensor.componentName.isNotEmpty ? sensor.componentName : 'Sensor';
    final value = _join(sensor.liveData, sensor.unit);


    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _SensorImg(imgUrl: sensor.imgs, active: sensor.sensorFlag, size: 40),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              if (value.isNotEmpty)
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    color: const Color(0xFF475569),
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
      ],
    );

  }

  String _join(String live, String unit) {
    final l = live.trim();
    final u = unit.trim();
    if (l.isEmpty && u.isEmpty) return '';
    if (l.isEmpty) return u;
    if (u.isEmpty) return l;
    return '$l $u';
  }
}

class _SensorImg extends StatelessWidget {
  const _SensorImg({required this.imgUrl, required this.active, required this.size});
  final String imgUrl;
  final bool active;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (imgUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          imgUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) =>
              Icon(active ? Icons.sensors : Icons.sensors_off, size: size, color: const Color(0xFF64748B)),
        ),
      );
    }
    return Icon(active ? Icons.sensors : Icons.sensors_off, size: size, color: const Color(0xFF64748B));
  }
}

List<SensorData> _extractSensors(dynamic device) {
  try {
    final s = (device as dynamic).sensors;
    if (s is List) {
      return s.map<SensorData>((e) {
        if (e is SensorData) return e;
        if (e is Map) return SensorData.fromJson(Map<String, dynamic>.from(e));
        return SensorData( // last-resort fallback from loose shapes
          sensorId: 0,
          componentId: 0,
          componentName: e.toString(),
          sequenceNo: 0,
          liveData: '',
          unit: '',
          date: '',
          time: '',
          sensorFlag: true,
          imgs: '',
        );
      }).toList();
    }
    if (s is Map) {
      return s.values.map<SensorData>((e) {
        if (e is SensorData) return e;
        return SensorData.fromJson(Map<String, dynamic>.from(e as Map));
      }).toList();
    }
    for (final key in const ['sensorList', 'sensorData', 'Sensors']) {
      final v = (device as dynamic)?[key];
      if (v is List) {
        return v.map<SensorData>((e) {
          if (e is SensorData) return e;
          return SensorData.fromJson(Map<String, dynamic>.from(e as Map));
        }).toList();
      }
    }
  } catch (_) {}
  return const <SensorData>[];
}
