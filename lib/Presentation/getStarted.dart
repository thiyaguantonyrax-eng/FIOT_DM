/*
import 'dart:math' as math;
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../Helper/helper.dart';

class WelcomeWaveScreen extends StatefulWidget {
  const WelcomeWaveScreen({super.key});
  @override
  State<WelcomeWaveScreen> createState() => _WelcomeWaveScreenState();
}

class _WelcomeWaveScreenState extends State<WelcomeWaveScreen>
    with TickerProviderStateMixin {
  late final AnimationController wavesCtrl;
  late final AnimationController orbitCtrl;

  // 🔹 Firebase user + subscription
  //User? _user;
  //StreamSubscription<User?>? _userSub;

  static const Color navy = Color(0xFF232B3A);
  static const Color ring = Color(0xFFEFF3F8);
  static const Color textDark = Color(0xFF2A3142);
  static const Color textLite = Color(0xFF8B95A5);

  @override
  void initState() {
    super.initState();
    wavesCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
    orbitCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

    // 🔹 Grab current user and listen for changes
    final auth = FirebaseAuth.instance;
    _user = auth.currentUser;
    _userSub = auth.userChanges().listen((u) {
      if (mounted) setState(() => _user = u);
    });
  }

  @override
  void dispose() {
    wavesCtrl.dispose();
    orbitCtrl.dispose();
    _userSub?.cancel();
    super.dispose();
  }

  String _greetingText() {
    final h = DateTime.now().hour;
    if (h >= 5 && h < 12) return 'Good morning';
    if (h >= 12 && h < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _displayName() {
    final u = _user;
    if (u == null) return 'User';
    final dn = u.displayName?.trim();
    if (dn != null && dn.isNotEmpty) return dn;
    final email = u.email;
    if (email != null && email.contains('@')) {
      final head = email.split('@').first;
      if (head.isNotEmpty) return head[0].toUpperCase() + head.substring(1);
    }
    return 'User';
  }

  ImageProvider _avatarImageFor(String name) {
    final url = _user?.photoURL;
    if (url != null && url.trim().isNotEmpty) {
      return NetworkImage(url);
    }
    // Fallback: generated initials avatar (no extra assets needed)
    final safe = Uri.encodeComponent(name);
    return NetworkImage(
      'https://ui-avatars.com/api/?name=$safe&background=E5ECF6&color=2A3142&size=256',
    );
  }

  @override
  Widget build(BuildContext context) {
    final ringsMax = 0.84.sw;      // outer ring diameter scales with width
    final avatarDiameter = 0.44.sw; // avatar scales with width
    final name = _displayName();
    final greet = _greetingText();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            // 1) Waves painter at the very back
            Positioned.fill(
              top: 0.06.sh,
              child: AnimatedBuilder(
                animation: Listenable.merge([wavesCtrl, orbitCtrl]),
                builder: (_, __) => CustomPaint(
                  painter: _WavesPainter(
                    t: wavesCtrl.value,
                    maxDiameter: ringsMax,
                    stroke: 1.4.w,
                    color: ring,
                    centerDy: 0.30.sh,
                  ),
                ),
              ),
            ),

            // 2) Bubbles UNDER the avatar
            Positioned.fill(
              top: 0.06.sh,
              child: _OrbitLayer(
                controller: orbitCtrl,
                centerShiftFromTop: 0,
                outerRadius: ringsMax / 2,
                bubbles: [
                  _BubbleSpec(
                    startAngle: -math.pi * 0.62,
                    radius: ringsMax * 0.36,
                    size: 56.w,
                    child: const _DeviceBubble(icon: Icons.light_rounded),
                  ),
                  _BubbleSpec(
                    startAngle: math.pi * 0.12,
                    radius: ringsMax * 0.39,
                    size: 58.w,
                    child: const _DeviceBubble(icon: Icons.sensors_rounded),
                  ),
                  _BubbleSpec(
                    startAngle: math.pi * 0.7,
                    radius: ringsMax * 0.47,
                    size: 60.w,
                    child: const _DeviceBubble(icon: Icons.videocam_rounded),
                  ),
                ],
              ),
            ),

            // 3) Avatar OVER the bubbles
            Align(
              alignment: const Alignment(0, -0.30),
              child: _AvatarCircle(
                diameter: avatarDiameter,
                image: _avatarImageFor(name),
              ),
            ),

            // 4) Greetings and CTA
            Align(
              alignment: const Alignment(0, 0.45),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  8.h.verticalSpace,
                  Helper.userId == "" ?  Text(
                    'Hello, $name!',
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                      color: textDark,
                    ),
                  ):Text(
                    'Hello,!',
                    style: TextStyle(
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.1,
                      color: textDark,
                    ),
                  ),
                  8.h.verticalSpace,
                  Text(
                    '$greet, welcome back.',
                    style: TextStyle(
                      fontSize: 14.5.sp,
                      fontWeight: FontWeight.w400,
                      color: textLite,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: EdgeInsets.only(left: 20.w, right: 20.w, bottom: 22.h),
                child: SizedBox(
                  width: double.infinity,
                  height: 64.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Navigator.pushNamed(context, '/choosePrView');
                    },
                    child: Text(
                      'Get Started',
                      style: TextStyle(
                        fontSize: 17.sp,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

*/
/* =======================
 *  Avatar
 * ======================= *//*

class _AvatarCircle extends StatelessWidget {
  final double diameter;
  final ImageProvider image;

  const _AvatarCircle({required this.diameter, required this.image});

  @override
  Widget build(BuildContext context) {
    final border = 8.0.w;
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            blurRadius: 20.r,
            spreadRadius: -6.r,
            offset: Offset(0, 8.h),
            color: const Color(0x1A000000),
          ),
        ],
      ),
      child: Container(
        padding: EdgeInsets.all(border),
        decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
        child: ClipOval(
          child: Image(image: image, fit: BoxFit.cover),
        ),
      ),
    );
  }
}

*/
/* =======================
 *  Waves (Concentric rings)
 * ======================= *//*

class _WavesPainter extends CustomPainter {
  final double t; // 0..1 (loops)
  final double maxDiameter;
  final double stroke;
  final Color color;
  final double centerDy; // adaptive Y center passed from build

  _WavesPainter({
    required this.t,
    required this.maxDiameter,
    required this.stroke,
    required this.color,
    required this.centerDy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, centerDy);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..color = color;

    const rings = 5;
    final baseR = maxDiameter / 2 * 0.35;
    final gap = (maxDiameter / 2 - baseR) / rings;

    for (int i = 0; i < rings; i++) {
      final phase = (t + i * 0.13) % 1.0;
      final growth = gap * (0.65 * math.sin(phase * math.pi) + 0.35);
      final radius = baseR + i * gap + growth;
      final alpha =
          (140 - i * 16) * (0.6 + 0.4 * math.cos(phase * 2 * math.pi));
      paint.color = color.withAlpha(alpha.clamp(28, 180).toInt());
      canvas.drawCircle(center, radius, paint);
    }

    final dotPaint = Paint()..color = color.withOpacity(.9);
    final orbitRadii = [
      baseR + gap * 0.9,
      baseR + gap * 2.0,
      baseR + gap * 3.2,
      baseR + gap * 4.4,
    ];
    for (int i = 0; i < orbitRadii.length; i++) {
      final ang = (i.isEven ? -1 : 1) * (0.5 + i * 0.4) +
          t * 2 * math.pi * (i.isEven ? 0.3 : -0.25);
      final p = center +
          Offset(orbitRadii[i] * math.cos(ang), orbitRadii[i] * math.sin(ang));
      canvas.drawCircle(p, 3.w, dotPaint..color = color.withOpacity(0.6));
    }
  }

  @override
  bool shouldRepaint(covariant _WavesPainter old) =>
      old.t != t ||
          old.maxDiameter != maxDiameter ||
          old.color != color ||
          old.stroke != stroke ||
          old.centerDy != centerDy;
}

*/
/* =======================
 *  Orbiting bubbles
 * ======================= *//*


class _BubbleSpec {
  final double startAngle; // radians
  final double radius; // distance from center
  final double size; // bubble diameter
  final Widget child;

  _BubbleSpec({
    required this.startAngle,
    required this.radius,
    required this.size,
    required this.child,
  });
}

class _OrbitLayer extends StatelessWidget {
  final AnimationController controller;
  final double outerRadius;
  final double centerShiftFromTop;
  final List<_BubbleSpec> bubbles;

  const _OrbitLayer({
    super.key,
    required this.controller,
    required this.outerRadius,
    required this.centerShiftFromTop,
    required this.bubbles,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (_, __) {
        return CustomMultiChildLayout(
          delegate: _OrbitDelegate(
            t: controller.value,
            center: Offset(0.5.sw, 0.30.sh), // adaptive
            bubbles: bubbles,
          ),
          children: [
            for (int i = 0; i < bubbles.length; i++)
              LayoutId(
                id: i,
                child: _OrbitingBubble(
                  size: bubbles[i].size,
                  bobT: (controller.value + i * 0.33) % 1.0,
                  child: bubbles[i].child,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _OrbitDelegate extends MultiChildLayoutDelegate {
  final double t;
  final Offset center;
  final List<_BubbleSpec> bubbles;

  _OrbitDelegate({required this.t, required this.center, required this.bubbles});

  @override
  void performLayout(Size size) {
    for (int i = 0; i < bubbles.length; i++) {
      final spec = bubbles[i];
      final childSize = layoutChild(i, const BoxConstraints.tightFor());
      final angle = spec.startAngle + t * 2 * math.pi * (i.isEven ? 1 : -1);
      final pos =
          center + Offset(spec.radius * math.cos(angle), spec.radius * math.sin(angle));
      positionChild(i, Offset(pos.dx - childSize.width / 2, pos.dy - childSize.height / 2));
    }
  }

  @override
  bool shouldRelayout(covariant _OrbitDelegate old) =>
      old.t != t || old.center != center || old.bubbles != bubbles;
}

class _OrbitingBubble extends StatelessWidget {
  final double size;
  final Widget child;
  final double bobT;

  const _OrbitingBubble({required this.size, required this.child, required this.bobT});

  @override
  Widget build(BuildContext context) {
    final dy = math.sin(bobT * 2 * math.pi) * 3.h;
    return Transform.translate(
      offset: Offset(0, dy),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE9EEF5), width: 2.w),
          boxShadow: [
            BoxShadow(
              color: const Color(0x19000000),
              blurRadius: 12.r,
              offset: Offset(0, 6.h),
            )
          ],
        ),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}

class _DeviceBubble extends StatelessWidget {
  final IconData icon;
  const _DeviceBubble({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Icon(icon, size: 24.sp, color: const Color(0xFF9AA6B2));
  }
}
*/
