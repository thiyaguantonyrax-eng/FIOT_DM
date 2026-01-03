import 'dart:convert';
import 'package:fiotplatform_web/Riverpod/user_Notifier/Profile_View.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import '../../Helper/helper.dart';

class CustomerProfileView extends ConsumerStatefulWidget {
  const CustomerProfileView({super.key});

  @override
  ConsumerState<CustomerProfileView> createState() => _CustomerProfileViewState();
}

class _CustomerProfileViewState extends ConsumerState<CustomerProfileView> {
  final _nameCtrl  = TextEditingController(text: 'Azunyan U. Wu');
  final _emailCtrl = TextEditingController(text: 'elementary221b@gmail.com');
  final _ccCtrl    = TextEditingController(text: '+44');
  final _phoneCtrl = TextEditingController(text: '123 456 9878');

  static const double _fieldHeight = 48; // consistent height for all fields

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _ccCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  // ---------- Text styles ----------
  TextStyle get tH1 => GoogleFonts.inter(
    fontSize: 24.sp,
    fontWeight: FontWeight.w800,
    color: const Color(0xFF0F172A),
  );

  TextStyle get tSub => GoogleFonts.inter(
    fontSize: 13.sp,
    fontWeight: FontWeight.w500,
    color: const Color(0xFF6B7280),
  );

  TextStyle get tTitle => GoogleFonts.inter(
    fontSize: 16.sp,
    fontWeight: FontWeight.w800,
    color: const Color(0xFF0F172A),
  );

  TextStyle get tFieldHead => GoogleFonts.inter(
    fontSize: 13.sp,
    fontWeight: FontWeight.w700,
    color: const Color(0xFF111827),
  );

  // ---------- Input decoration ----------
  InputDecoration _pillField({
    String? hint,
    IconData? icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.inter(
        fontSize: 13.sp,
        color: const Color(0xFF9CA3AF),
      ),
      prefixIcon: icon == null
          ? null
          : Icon(icon, size: 18.sp, color: const Color(0xFF64748B)),
      prefixIconConstraints: BoxConstraints(
        minWidth: 44.w,
        minHeight: _fieldHeight.h,
        maxHeight: _fieldHeight.h,
      ),
      suffixIcon: suffix,
      filled: true,
      isDense: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10.r),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(28.r),
        borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.4),
      ),
    );
  }

  // Heading + field (no floating label)
  Widget _fieldWithTitle(String title, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: tFieldHead),
        SizedBox(height: 6.h),
        SizedBox(height: _fieldHeight.h, child: field),
      ],
    );
  }

  // ---------- Main ----------
  @override
  Widget build(BuildContext context) {
    final async = ref.watch(profileNotifier(Helper.userId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: async.when(
        data: (userData) {
          // Decode if the API returned a JSON string
          dynamic decoded;
          try {
            decoded = (userData is String) ? jsonDecode(userData) : userData;
          } catch (_) {
            decoded = {};
          }

          // Extract "Data" bag: supports {Data:{...}}, {data:{...}} or direct
          Map<String, dynamic> bag = {};
          if (decoded is Map<String, dynamic>) {
            final d = decoded['Data'] ?? decoded['data'] ?? decoded;
            if (d is Map<String, dynamic>) bag = d;
          }

          // Map fields (sample keys from your JSON)
          final name   = (bag['UserName'] ?? '').toString();
          final email  = (bag['EmailId'] ?? '').toString();
          final mobile = (bag['MobileNo'] ?? '').toString();
          final imgUrl = (bag['ImageUrl'] ?? '').toString();

          // Update controllers if changed
          if (_nameCtrl.text != name && name.isNotEmpty) _nameCtrl.text = name;
          if (_emailCtrl.text != email && email.isNotEmpty) _emailCtrl.text = email;
          if (_phoneCtrl.text != mobile && mobile.isNotEmpty) _phoneCtrl.text = mobile;

          return _ProfileScaffold(
            nameCtrl: _nameCtrl,
            emailCtrl: _emailCtrl,
            ccCtrl: _ccCtrl,
            phoneCtrl: _phoneCtrl,
            tH1: tH1,
            tSub: tSub,
            tTitle: tTitle,
            tFieldHead: tFieldHead,
            pillField: _pillField,
            fieldWithTitle: _fieldWithTitle,
            avatarImageUrl: imgUrl.isEmpty ? null : imgUrl,
          );
        },
        loading: () => _ProfileShimmer(tH1: tH1, tSub: tSub, tTitle: tTitle),
        error: (err, st) => Padding(
          padding: EdgeInsets.all(20.w),
          child: Center(
            child: Container(
              constraints: BoxConstraints(maxWidth: 560.w),
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(color: const Color(0xFFE5E7EB)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 32.sp, color: const Color(0xFFEF4444)),
                  SizedBox(height: 12.h),
                  Text(
                    'We couldn’t load your profile right now.',
                    style: GoogleFonts.inter(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF111827),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Please check your connection and try again.',
                    style: GoogleFonts.inter(
                      fontSize: 12.5.sp,
                      color: const Color(0xFF6B7280),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 14.h),
                  OutlinedButton.icon(
                    onPressed: () => ref.refresh(profileNotifier(Helper.userId)),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
                    ),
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

class _ProfileScaffold extends StatelessWidget {
  const _ProfileScaffold({
    required this.nameCtrl,
    required this.emailCtrl,
    required this.ccCtrl,
    required this.phoneCtrl,
    required this.tH1,
    required this.tSub,
    required this.tTitle,
    required this.tFieldHead,
    required this.pillField,
    required this.fieldWithTitle,
    this.avatarImageUrl,
  });

  final TextEditingController nameCtrl;
  final TextEditingController emailCtrl;
  final TextEditingController ccCtrl;
  final TextEditingController phoneCtrl;

  final TextStyle tH1;
  final TextStyle tSub;
  final TextStyle tTitle;
  final TextStyle tFieldHead;

  final InputDecoration Function({String? hint, IconData? icon, Widget? suffix}) pillField;
  final Widget Function(String title, Widget field) fieldWithTitle;

  final String? avatarImageUrl;

  static const double _fieldHeight = _CustomerProfileViewState._fieldHeight;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final totalHeight = constraints.maxHeight;
      final headerHeight = 170.h + 42.h + 24.h + 60.h; // banner + gaps + name/email
      final cardHeight = totalHeight - headerHeight;

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ======= Banner =======
            SizedBox(
              height: 170.h,
              width: double.infinity,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  _CoverBanner(),

                  Positioned(
                    left: 24.w,
                    bottom: -34.r,
                    child: CircleAvatar(
                      radius: 55.r,
                      backgroundColor: const Color(0xFFEFF6FF),
                      backgroundImage: (avatarImageUrl == null || avatarImageUrl!.isEmpty)
                          ? null
                          : NetworkImage(avatarImageUrl!),
                      child: (avatarImageUrl == null || avatarImageUrl!.isEmpty)
                          ? Icon(Icons.person, size: 30.sp, color: const Color(0xFF2563EB))
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 42.h),

            // ======= Name + Email =======
            Text(nameCtrl.text, style: tH1),
            SizedBox(height: 4.h),
            Text(emailCtrl.text, style: tSub),
            SizedBox(height: 24.h),

            // ======= Personal Info (fills remaining height) =======
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left text
                  SizedBox(
                    width: 280.w,
                    child: Padding(
                      padding: EdgeInsets.only(right: 24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Personal Info', style: tTitle),
                          SizedBox(height: 6.h),
                          Text(
                            'You can change your personal information settings here.',
                            style: tSub,
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Right card (fills remaining height)
                  Expanded(
                    child: SizedBox(
                      height: cardHeight,
                      child: _GlassCard(
                        child: LayoutBuilder(
                          builder: (context, rc) {
                            final grid2 = rc.maxWidth >= 720; // two columns on wide
                            final col = grid2 ? 2 : 1;
                            final gap = 12.w;

                            double cellW(int span) {
                              final columns = col;
                              final gaps = gap * (columns - 1);
                              final full = rc.maxWidth - gaps;
                              return full * (span / columns);
                            }

                            return Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Wrap(
                                  spacing: gap,
                                  runSpacing: gap,
                                  children: [
                                    // Full Name
                                    SizedBox(
                                      width: cellW(1),
                                      child: fieldWithTitle(
                                        'Full Name',
                                        TextField(
                                          controller: nameCtrl,
                                          decoration: pillField(
                                            hint: 'Your full name',
                                            icon: Icons.person_outline,
                                          ),
                                        ),
                                      ),
                                    ),
                                    // Email
                                    SizedBox(
                                      width: cellW(1),
                                      child: fieldWithTitle(
                                        'Email Address',
                                        TextField(
                                          controller: emailCtrl,
                                          decoration: pillField(
                                            hint: 'you@example.com',
                                            icon: Icons.email_outlined,
                                            suffix: Padding(
                                              padding: EdgeInsets.only(right: 8.w),
                                              child: Icon(
                                                Icons.verified,
                                                size: 18.sp,
                                                color: const Color(0xFF6366F1),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),

                                    // Phone number row (CC + number)
                                    SizedBox(
                                      width: cellW(1),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Phone Number', style: tFieldHead),
                                          SizedBox(height: 6.h),
                                          Row(
                                            children: [
                                              SizedBox(
                                                width: 120.w,
                                                height: _fieldHeight.h,
                                                child: TextField(
                                                  controller: ccCtrl,
                                                  keyboardType: TextInputType.phone,
                                                  textAlign: TextAlign.center,
                                                  decoration: pillField(
                                                    hint: '+91',
                                                  ).copyWith(
                                                    contentPadding: EdgeInsets.symmetric(
                                                        horizontal: 12.w, vertical: 12.h),
                                                  ),
                                                ),
                                              ),
                                              SizedBox(width: 10.w),
                                              Expanded(
                                                child: SizedBox(
                                                  height: _fieldHeight.h,
                                                  child: TextField(
                                                    controller: phoneCtrl,
                                                    keyboardType: TextInputType.phone,
                                                    decoration: pillField(
                                                      hint: '(___) ___-____',
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                // Change avatar
                                const _ChangeAvatarRowExact(),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _ProfileShimmer extends StatelessWidget {
  const _ProfileShimmer({
    required this.tH1,
    required this.tSub,
    required this.tTitle,
  });

  final TextStyle tH1;
  final TextStyle tSub;
  final TextStyle tTitle;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final totalHeight = constraints.maxHeight;
      final headerHeight = 170.h + 42.h + 24.h + 60.h;
      final cardHeight = totalHeight - headerHeight;

      Widget bar(double w, double h, {double radius = 8}) => Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: const Color(0xFFE5E7EB),
          borderRadius: BorderRadius.circular(radius.r),
        ),
      );

      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Shimmer.fromColors(
          baseColor: const Color(0xFFE5E7EB),
          highlightColor: const Color(0xFFF1F5F9),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Banner
              ClipRRect(
                borderRadius: BorderRadius.circular(16.r),
                child: Container(height: 170.h, color: const Color(0xFFE5E7EB)),
              ),
              SizedBox(height: 10.h),
              Align(alignment: Alignment.centerRight, child: bar(36.w, 36.w, radius: 18)),
              SizedBox(height: 8.h),
              Row(children: [bar(110.w, 110.w, radius: 55)]),
              SizedBox(height: 14.h),

              // Name + email
              bar(220.w, 16.h),
              SizedBox(height: 8.h),
              bar(280.w, 12.h),
              SizedBox(height: 24.h),

              // Personal section
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left text
                    SizedBox(
                      width: 280.w,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(120.w, 16.h),
                          SizedBox(height: 8.h),
                          bar(220.w, 12.h),
                        ],
                      ),
                    ),
                    SizedBox(width: 24.w),
                    // Right card
                    Expanded(
                      child: SizedBox(
                        height: cardHeight,
                        child: Container(
                          padding: EdgeInsets.all(18.w),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18.r),
                            border: Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // fields
                              Column(
                                children: [
                                  bar(double.infinity, 48.h, radius: 10),
                                  SizedBox(height: 12.h),
                                  bar(double.infinity, 48.h, radius: 10),
                                  SizedBox(height: 12.h),
                                  bar(double.infinity, 48.h, radius: 10),
                                ],
                              ),
                              // change avatar block
                              bar(double.infinity, 120.h, radius: 18),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}

class _CoverBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        height: 170.h,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFDAE7F8), // much lighter sky blue
              Color(0xFFC8D8FA), // pale bluish lavender
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.035),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _ChangeAvatarRowExact extends StatelessWidget {
  const _ChangeAvatarRowExact();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final isNarrow = c.maxWidth < 620;
      final dropH = isNarrow ? 110.h : 120.h;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Change Avatar',
              style: GoogleFonts.inter(
                fontSize: 13.5.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF111827),
              )),
          SizedBox(height: 8.h),
          Flex(
            direction: isNarrow ? Axis.vertical : Axis.horizontal,
            crossAxisAlignment:
            isNarrow ? CrossAxisAlignment.start : CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 24.r,
                backgroundColor: const Color(0xFFEFF6FF),
                child: Icon(Icons.person,
                    size: 22.sp, color: const Color(0xFF2563EB)),
              ),
              SizedBox(width: isNarrow ? 0 : 14.w, height: isNarrow ? 8.h : 0),
              Expanded(
                child: SizedBox(
                  height: dropH,
                  child: CustomPaint(
                    painter: _DashedRRectPainter(
                      color: const Color(0xFFE2E8F0),
                      radius: 18.r,
                      dashLength: 8,
                      gapLength: 6,
                      strokeWidth: 1.4,
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.file_upload_outlined,
                              size: 22.sp, color: const Color(0xFF5B5FEF)),
                          SizedBox(height: 6.h),
                          RichText(
                            text: TextSpan(
                              style: GoogleFonts.inter(
                                fontSize: 12.5.sp,
                                color: const Color(0xFF334155),
                              ),
                              children: const [
                                TextSpan(
                                  text: 'Click here',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF5B5FEF),
                                  ),
                                ),
                                TextSpan(text: ' to upload your file or drag.'),
                              ],
                            ),
                          ),
                          SizedBox(height: 4.h),
                          Text(
                            'Supported Format: SVG, JPG, PNG (10mb each)',
                            style: GoogleFonts.inter(
                              fontSize: 11.sp,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    });
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter({
    required this.color,
    required this.radius,
    this.dashLength = 6,
    this.gapLength = 4,
    this.strokeWidth = 1,
  });

  final Color color;
  final double radius;
  final double dashLength;
  final double gapLength;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final path = Path()..addRRect(rrect); // fixed casing here
    final dashPath = _dashPath(path, dashLength, gapLength);
    canvas.drawPath(dashPath, paint);
  }

  Path _dashPath(Path source, double dash, double gap) {
    final metrics = source.computeMetrics();
    final dest = Path();
    for (final m in metrics) {
      var distance = 0.0;
      while (distance < m.length) {
        final len = (distance + dash).clamp(0.0, m.length);
        dest.addPath(m.extractPath(distance, len), Offset.zero);
        distance = len + gap;
      }
    }
    return dest;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
