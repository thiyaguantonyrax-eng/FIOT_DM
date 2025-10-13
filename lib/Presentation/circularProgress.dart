import 'dart:math' as math;
import 'package:flutter/material.dart';

class Shimmer extends StatefulWidget {
  const Shimmer({
    super.key,
    required this.child,
    this.baseColor = const Color(0xFFEFF1F5),
    this.highlightColor = const Color(0xFFF7F8FC),
    this.speed = const Duration(milliseconds: 1400),
  });

  final Widget child;
  final Color baseColor;
  final Color highlightColor;
  final Duration speed;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: widget.speed)..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) {
        final t = _ctrl.value;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (rect) {
            final dx = rect.width * (t * 2 - 1); // -w .. +w
            return LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [widget.baseColor, widget.highlightColor, widget.baseColor],
              stops: const [0.25, 0.5, 0.75],
              //transform: GradientTranslation(Offset(dx, 0)),
            ).createShader(rect);
          },
          child: child,
        );
      },
      child: widget.child,
    );
  }
}

class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    required this.height,
    required this.width,
    this.radius = 10,
    this.color = const Color(0xFFEFF1F5),
  });

  final double height;
  final double width;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(height: height, width: width, color: color),
    );
  }
}

class SkeletonCircle extends StatelessWidget {
  const SkeletonCircle({super.key, required this.size, this.color = const Color(0xFFEFF1F5)});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ClipOval(child: Container(height: size, width: size, color: color));
  }
}

class WaitingHero extends StatelessWidget {
  const WaitingHero({super.key, this.height = 220});

  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          // Subtle animated gradient bg
          _KenBurns(height: height),
          Container(height: height, color: Colors.black.withOpacity(.12)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Shimmer(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SkeletonCircle(size: 96),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SkeletonBox(height: 20, width: 220),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 12, runSpacing: 10,
                          children: const [
                            SkeletonBox(height: 14, width: 140),
                            SkeletonBox(height: 14, width: 120),
                            SkeletonBox(height: 14, width: 180),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 10, runSpacing: 10,
                          children: const [
                            SkeletonBox(height: 32, width: 80, radius: 8),
                            SkeletonBox(height: 32, width: 80, radius: 8),
                            SkeletonBox(height: 32, width: 80, radius: 8),
                            SkeletonBox(height: 32, width: 80, radius: 8),
                          ],
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _KenBurns extends StatefulWidget {
  const _KenBurns({required this.height});
  final double height;
  @override
  State<_KenBurns> createState() => _KenBurnsState();
}

class _KenBurnsState extends State<_KenBurns> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, __) {
        final t = Curves.easeInOut.transform(_ctrl.value);
        final scale = 1.0 + .06 * math.sin(t * math.pi);
        final dx = 20.0 * math.sin(t * 2 * math.pi);
        final dy = 10.0 * math.cos(t * 2 * math.pi);
        return Transform.scale(
          scale: scale,
          child: Transform.translate(
            offset: Offset(dx, dy),
            child: Container(
              height: widget.height,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFEDF2FF), Color(0xFFEAF7FF), Color(0xFFF9ECFF)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class WaitingInline extends StatelessWidget {
  const WaitingInline({super.key, this.lines = 2, this.width = double.infinity});

  final int lines;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: List.generate(lines, (i) {
          final w = i == lines - 1 ? width * .6 : width;
          return Padding(
            padding: EdgeInsets.only(bottom: i == lines - 1 ? 0 : 8),
            child: SkeletonBox(height: 14, width: w, radius: 6),
          );
        }),
      ),
    );
  }
}

class WaitingTable extends StatelessWidget {
  const WaitingTable({
    super.key,
    this.rows = 8,
    this.columns = 6,
    this.rowHeight = 52,
    this.headerHeight = 48,
    this.minWidth = 1000,
    this.height = 360,
  });

  final int rows;
  final int columns;
  final double rowHeight;
  final double headerHeight;
  final double minWidth;
  final double height;

  @override
  Widget build(BuildContext context) {
    final colWidth = 160.0; // visual cell width
    final tableWidth = math.max(minWidth, columns * colWidth + 80);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        children: [
          // Header skeleton
          Container(
            height: headerHeight,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: const BoxDecoration(color: Color(0xFF0D2A59)),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Shimmer(
                child: Wrap(
                  spacing: 16,
                  children: List.generate(columns, (_) => const SkeletonBox(height: 14, width: 120, radius: 6, color: Color(0xFFBAC7F0))),
                ),
              ),
            ),
          ),
          // Body
          SizedBox(
            height: height,
            child: Scrollbar(
              thumbVisibility: true,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: tableWidth,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    itemBuilder: (_, __) => _RowSkeleton(columns: columns, height: rowHeight),
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemCount: rows,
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

class _RowSkeleton extends StatelessWidget {
  const _RowSkeleton({required this.columns, required this.height});
  final int columns;
  final double height;

  @override
  Widget build(BuildContext context) {
    final cells = List<Widget>.generate(columns, (i) {
      final w = i == 0 ? 46.0 : (i == columns - 1 ? 80.0 : 120.0);
      return Expanded(
        flex: 1,
        child: Align(
          alignment: i == 1 ? Alignment.centerLeft : Alignment.center,
          child: Shimmer(child: SkeletonBox(height: 14, width: w, radius: 6)),
        ),
      );
    });

    return SizedBox(
      height: height,
      child: Row(children: [
        const SizedBox(width: 8),
        ...cells.expand((c) => [c, const SizedBox(width: 16)]),
      ]),
    );
  }
}

class WaitingOverlay extends StatelessWidget {
  const WaitingOverlay({super.key, this.message = 'Loading…'});
  final String message;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black.withOpacity(.08),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 220, maxWidth: 280),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5E7EB)),
              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 14, offset: Offset(0, 6))],
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NeonSpinner(size: 64, color: const Color(0xFF2563EB)),
                  const SizedBox(height: 12),
                  Text(message, style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NeonSpinner extends StatefulWidget {
  const _NeonSpinner({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  State<_NeonSpinner> createState() => _NeonSpinnerState();
}

class _NeonSpinnerState extends State<_NeonSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _a;
  @override
  void initState() {
    super.initState();
    _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat();
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s, height: s,
      child: AnimatedBuilder(
        animation: _a,
        builder: (_, __) {
          return CustomPaint(
            painter: _SpinnerPainter(color: widget.color, t: _a.value),
          );
        },
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  _SpinnerPainter({required this.color, required this.t});
  final Color color;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 3;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..color = const Color(0x11000000);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 6
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10)
      ..color = color;

    canvas.drawCircle(c, r, base);
    final start = -math.pi / 2 + t * 2 * math.pi;
    final sweep = math.pi * 1.2;
    canvas.drawArc(Rect.fromCircle(center: c, radius: r), start, sweep, false, arc);
  }

  @override
  bool shouldRepaint(covariant _SpinnerPainter old) => old.t != t || old.color != color;
}
