/* ==================== FULL SCREEN LOADER ==================== */

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class SubscriptionLoadingScreen extends StatelessWidget {
  const SubscriptionLoadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: const [
        _AnimatedBackdrop(),
        _GlassCenterCard(),
        _SkeletonScaffold(),
      ],
    );
  }
}

/* ---------- Animated gradient backdrop ---------- */
class _AnimatedBackdrop extends StatefulWidget {
  const _AnimatedBackdrop();

  @override
  State<_AnimatedBackdrop> createState() => _AnimatedBackdropState();
}

class _AnimatedBackdropState extends State<_AnimatedBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(seconds: 6))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) {
        final t = Curves.easeInOut.transform(_c.value);
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment(-1 + 2 * t, -1),
              end: Alignment(1 - 2 * t, 1),
              colors: const [
                Color(0xFF0EA5E9),
                Color(0xFF2563EB),
                Color(0xFF10B981),
              ],
              stops: const [0.0, 0.55, 1.0],
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              // if you have a pattern asset, uncomment the lines below
              // image: DecorationImage(
              //   image: AssetImage('assets/bg/pattern-dots.png'),
              //   repeat: ImageRepeat.repeat,
              //   opacity: 0.05,
              // ),
            ),
          ),
        );
      },
    );
  }
}

/* ---------- Center glass card with animated progress ---------- */
class _GlassCenterCard extends StatefulWidget {
  const _GlassCenterCard();

  @override
  State<_GlassCenterCard> createState() => _GlassCenterCardState();
}

class _GlassCenterCardState extends State<_GlassCenterCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final maxW = MediaQuery.of(context).size.width;
    final w = maxW.clamp(360.0, 520.0);
    return Center(
      child: Container(
        width: w,
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.14),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.25)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.20),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
          backgroundBlendMode: BlendMode.overlay,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.20),
                border: Border.all(color: Colors.white.withOpacity(0.35)),
              ),
              child: const Icon(Icons.cloud_download_rounded, color: Colors.white, size: 36),
            ),
            const SizedBox(height: 12),
            const Text(
              'Loading subscriptions…',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 6),
            Opacity(
              opacity: 0.95,
              child: Text(
                'Fetching latest plans and orders',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // indeterminate sweep progress
            SizedBox(
              height: 10,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AnimatedBuilder(
                  animation: _c,
                  builder: (_, __) {
                    final t = Curves.easeInOutCubic.transform(_c.value);
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: Colors.white.withOpacity(0.20)),
                        FractionallySizedBox(
                          alignment: Alignment(-1 + t * 2, 0),
                          widthFactor: 0.35,
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [
                                  Color(0xFFFFFFFF),
                                  Color(0xFFE0F2FE),
                                  Color(0xFFFFFFFF),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 6),
            Opacity(
              opacity: 0.9,
              child: Text(
                'This may take a few seconds',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ---------- Page skeleton (summary + table) ---------- */
class _SkeletonScaffold extends StatelessWidget {
  const _SkeletonScaffold();

  @override
  Widget build(BuildContext context) {
    // top spacing so the center card doesn’t overlap every time
    return IgnorePointer(
      ignoring: true,
      child: Column(
        children: const [
          SizedBox(height: 18),
          _SummarySkeletonRow(),
          SizedBox(height: 16),
          _TableSkeleton(),
        ],
      ),
    );
  }
}

class _SummarySkeletonRow extends StatelessWidget {
  const _SummarySkeletonRow();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final narrow = w < 900;
    final cross = narrow ? 1 : 3;
    final gap = 12.0;
    final cardW = narrow ? w - 24 : (w - (gap * (cross + 1))) / cross;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Wrap(
        spacing: gap,
        runSpacing: gap,
        children: List.generate(cross, (i) {
          return _ShimmerBox(width: cardW, height: 88, borderRadius: 14);
        }),
      ),
    );
  }
}

class _TableSkeleton extends StatelessWidget {
  const _TableSkeleton();

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final rows = (h / 64).clamp(6, 12).toInt();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          _ShimmerBox(width: double.infinity, height: 40, borderRadius: 8),
          const SizedBox(height: 10),
          ...List.generate(rows, (i) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: _ShimmerRow(zebra: i.isEven),
          )),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerRight,
            child: _ShimmerBox(width: 260, height: 36, borderRadius: 8),
          ),
        ],
      ),
    );
  }
}

class _ShimmerRow extends StatelessWidget {
  const _ShimmerRow({required this.zebra});
  final bool zebra;

  @override
  Widget build(BuildContext context) {
    final base = zebra ? const Color(0xFFFBFCFE) : Colors.white;
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: base,
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: const [
          _ShimmerBox(width: 72, height: 16),
          SizedBox(width: 18),
          _ShimmerBox(width: 220, height: 16),
          SizedBox(width: 18),
          _ShimmerBox(width: 340, height: 16),
          Spacer(),
          _ShimmerBox(width: 120, height: 22, borderRadius: 6),
          SizedBox(width: 28),
          _ShimmerBox(width: 160, height: 16),
        ],
      ),
    );
  }
}

/* ---------- Lightweight shimmer box with animated sweep ---------- */
class _ShimmerBox extends StatefulWidget {
  const _ShimmerBox({
    required this.width,
    required this.height,
    this.borderRadius = 6,
    super.key,
  });

  final double width;
  final double height;
  final double borderRadius;

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.borderRadius),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final t = Curves.easeInOut.transform(_c.value);
          return Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF3F8),
              gradient: LinearGradient(
                begin: Alignment(-1 + 2 * t, 0),
                end: Alignment(1 + 2 * t, 0),
                colors: const [
                  Color(0xFFEFF3F8),
                  Color(0xFFF7FAFF),
                  Color(0xFFEFF3F8),
                ],
                stops: const [0.25, 0.5, 0.75],
              ),
            ),
          );
        },
      ),
    );
  }
}
