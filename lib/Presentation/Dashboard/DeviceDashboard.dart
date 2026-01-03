import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:fiotplatform_web/Riverpod/dashboard_notifier.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:regexed_validator/regexed_validator.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuple/tuple.dart';
import '../../Helper/Route_Helper.dart';
import '../../Helper/animated_Loading.dart';
import '../../Helper/helper.dart';
import '../../Models/Admin/admin_Dashboard_Model.dart';
import '../../Models/Device/DeviceAlert_Model.dart';
import '../../Models/Device/DeviceEvent_Model.dart';
import '../../Models/Device/device_Model.dart';
import '../../Models/Room/room_Model.dart';
import '../../Models/Site/site_Model.dart';
import '../../Models/User/update_Registration.dart';
import '../../Models/rolebyuser.dart';
import '../../Riverpod/Admin/admin_Dashboard_Notifier.dart';
import '../../Riverpod/Images/image_upload.dart';
import '../../Riverpod/room_Notifier/room_Details.dart';
import '../../Riverpod/site_Notifier/site_Details.dart';
import '../../Riverpod/user_Notifier/Profile_View.dart';
import '../../Riverpod/user_Notifier/update_user.dart';
import '../Vendor/vendor_dashboard_screen.dart';
import '../Vendor/vendor_profile_page.dart';
import '../management_Screens/cart_data.dart';
import '../management_Screens/customer_product_buy_screen.dart';
import '../management_Screens/device_Alerts.dart';
import '../management_Screens/device_Events.dart';
import '../management_Screens/device_List.dart';
import '../management_Screens/room_List.dart';
import '../management_Screens/site_List.dart';
import 'CustomerDashboardView.dart';
import 'TrendChartView.dart';
import 'customerProfileView.dart';

mixin _Staggered on TickerProvider {
  (AnimationController, List<Animation<double>>, List<Animation<Offset>>) buildStagger({
    required int items,
    double dy = .08,
    Duration duration = const Duration(milliseconds: 650),
    Curve curve = Curves.easeOutCubic,
    Duration initialDelay = const Duration(milliseconds: 60),
    Duration step = const Duration(milliseconds: 90),
  }) {
    final ctrl = AnimationController(vsync: this, duration: duration);
    final fades = <Animation<double>>[];
    final slides = <Animation<Offset>>[];

    for (var i = 0; i < items; i++) {
      final begin = initialDelay + step * i;
      final end = begin + duration;
      final total = (end - initialDelay).inMilliseconds.toDouble();

      final fade = CurvedAnimation(
        parent: ctrl,
        curve: Interval(begin.inMilliseconds / total, 1.0, curve: curve),
      );
      fades.add(fade);

      final slide = Tween<Offset>(begin: Offset(0, dy), end: Offset.zero)
          .animate(fade);
      slides.add(slide);
    }

    Future.microtask(() {
      if (!ctrl.isAnimating) ctrl.forward();
    });

    return (ctrl, fades, slides);
  }
}

class _HoverScale extends StatefulWidget {
  const _HoverScale({required this.child, this.scale = 1.02, super.key});
  final Widget child;
  final double scale;
  @override
  State<_HoverScale> createState() => _HoverScaleState();
}

class _HoverScaleState extends State<_HoverScale> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 160));
  @override void dispose(){_c.dispose();super.dispose();}
  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _c.forward(),
      onExit: (_) => _c.reverse(),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final t = Curves.easeOut.transform(_c.value);
          return Transform.scale(scale: 1 + (widget.scale - 1) * t, child: child);
        },
        child: widget.child,
      ),
    );
  }
}




class Device {
  final String name;
  final String group;
  final bool online;
  Device({required this.name, required this.group, this.online = true});
}

class RoomUIModel {
  final String name;
  final List<Device> devices;
  RoomUIModel({required this.name, required this.devices});
}



class Place {
  final String location; // shown under the title row
  final List<RoomUIModel> rooms;
  Place({required this.location, required this.rooms});
}

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});
  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> with SingleTickerProviderStateMixin {

  late final TabController _tab;
  bool _showSidebarOnMobile = false;
  int _selectedMenu = 0;

  @override
  void initState(){
    super.initState();
    _tab = TabController(length: 6, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1100;
    final theme = _buildTheme();
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final width = MediaQuery.sizeOf(context).width;
          final isLg = width >= 1024; // desktop-ish
          final isMd = width >= 768 && width < 1024; // tablet
          final showDrawer = !isLg;
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            drawer: isDesktop
                ? null
                : Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero),
              child: SafeArea(
                child: Sidebar(
                  selectedRoute: _selectedMenu,
                  onSelect: (i) {
                    setState(() => _selectedMenu = i);
                    Navigator.of(context).pop(); // close drawer
                  },
                ),
              ),
            ),
            body: SafeArea(
              child: ref.watch(getAdminDashboardData(Tuple2(int.parse(Helper.userId), Helper.role))).when(
                data: (dashboard) {
                  return Column(
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 250),
                          child: Row(
                            key: ValueKey(Helper.roomId),
                            children: [
                              if (isDesktop) ...[
                                SizedBox(
                                  width: 250,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Sidebar(
                                      selectedRoute: _selectedMenu,
                                      onSelect: (route) =>
                                          setState(() => _selectedMenu = route),
                                    ),
                                  ),
                                ),
                                const VerticalDivider(
                                  width: 1,
                                  color: Color(0xFFE5E7EB),
                                ),
                              ],
                              Expanded(
                                child: Column(
                                  children: [
                                   /* Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: _TopBar(),
                                    ),
                                    if (!isLg)
                                      Builder(
                                        builder: (innerCtx) => _MobileHeader(
                                          onMenuTap: () => Scaffold.maybeOf(innerCtx)?.openDrawer(),
                                          onAsideTap: () => setState(() => _showSidebarOnMobile = !_showSidebarOnMobile),
                                        ),
                                      ),*/
                                    Padding(
                                      padding:
                                      EdgeInsets.fromLTRB(16, 12, 16, 8),
                                      child: Row(
                                        children: [
                                          if (!isDesktop) ...[
                                            Builder(
                                              builder: (ctx) => IconButton(
                                                icon: const Icon(Icons.menu),
                                                onPressed: () =>
                                                    Scaffold.of(ctx).openDrawer(),
                                              ),
                                            ),
                                            SizedBox(width: 4),
                                          ],
                                          const Expanded(child: _TopBar()),
                                        ],
                                      ),
                                    ),
                                        (){
                                          if (_selectedMenu == 0) {
                                            late final RoleBasedDashboardResponse dashData;
                                            try {
                                              dashData = _asDashboardData(dashboard);
                                            } catch (e, st) {
                                              debugPrint('CustomerDashboardView parse error: $e\n$st');
                                              return Expanded(
                                                child: _buildErrorState(
                                                  context: context,
                                                  message: 'We’re having trouble loading your dashboard data.',
                                                  onRetry: () => ref.refresh(getUserDashboardNotifier("${Helper.userId}-${Helper.SiteId}")),
                                                ),
                                              );
                                            }
                                            return Expanded(
                                              child: SingleChildScrollView(
                                                child: Padding(
                                                  padding: const EdgeInsets.all(10.0),
                                                  child: CustomerDashboardShellView(data: dashData),
                                                ),
                                              ),
                                            );
                                          }

                                          else if(_selectedMenu == 1){
                                        return Expanded(child: SitesListWebUI());
                                      }else if(_selectedMenu == 2){
                                        return Expanded(child: RoomsListScreen());
                                      }else if(_selectedMenu == 3){
                                        return Expanded(child: DeviceListScreen());
                                      }else if(_selectedMenu == 4){
                                        return Expanded(child: DeviceAlertsCards());
                                      }else if(_selectedMenu == 5){
                                        return Expanded(child: EventDataScreen());
                                      }else if(_selectedMenu == 6){
                                        return Expanded(child: CustomerProductCatalogView());
                                      }else if(_selectedMenu == 7){
                                        return Expanded(child: CartListScreen());
                                      }else if (_selectedMenu == 8) {
                                        return const Expanded(child: CustomerProfileView());
                                          }else if (_selectedMenu == 9) {
                                            return const Expanded(child: VendorDashboardScreen());

                                          }else if (_selectedMenu == 10) {
                                            return const Expanded(child: VendorProfilePage());

                                      }else  {
                                        return SizedBox();
                                      }
                                    }(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
                error: (err, st) {
                  debugPrint('Dashboard error: $err\n$st');
                  return const SizedBox();
                },
                loading: () => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children:  [
                  Center(
                    child: LoadingHelperload.loaderWidget(),
                  ),
                ],
              ),
              ),
            ),
          );
        },
      ),
    );
  }

  RoleBasedDashboardResponse _asDashboardData(dynamic payload) {
    // Already parsed model?
    if (payload is RoleBasedDashboardResponse) return payload;

    // Map<String, dynamic>
    if (payload is Map<String, dynamic>) {
      return RoleBasedDashboardResponse.fromJson(payload);
    }

    // JSON string
    if (payload is String) {
      final map = jsonDecode(payload) as Map<String, dynamic>;
      return RoleBasedDashboardResponse.fromJson(map);
    }

    // Object with toJson()
    try {
      final map = (payload as dynamic).toJson?.call();
      if (map is Map<String, dynamic>) {
        return RoleBasedDashboardResponse.fromJson(map);
      }
    } catch (_) {}

    throw StateError('Unsupported dashboard payload for CustomerDashboardView');
  }

  ThemeData _buildTheme() {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF2563EB),
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: Colors.white,
    );

    // Inter/Poppins for “nice font style”
    final body = GoogleFonts.inter(
      fontSize: 14,
      height: 1.35,
      color: const Color(0xFF0F172A),
    );

    final heading = GoogleFonts.poppins(
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      color: const Color(0xFF0B1220),
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: heading.copyWith(fontSize: 42),
        displayMedium: heading.copyWith(fontSize: 34),
        displaySmall: heading.copyWith(fontSize: 28),
        headlineLarge: heading.copyWith(fontSize: 24),
        headlineMedium: heading.copyWith(fontSize: 20),
        headlineSmall: heading.copyWith(fontSize: 18),
        titleLarge: heading.copyWith(fontSize: 18),
        titleMedium: heading.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
        titleSmall: heading.copyWith(fontSize: 14, fontWeight: FontWeight.w700),
        bodyLarge: body.copyWith(fontSize: 16),
        bodyMedium: body.copyWith(fontSize: 14),
        bodySmall: body.copyWith(fontSize: 12, color: const Color(0xFF475569)),
        labelLarge: body.copyWith(fontWeight: FontWeight.w700),
        labelMedium: body.copyWith(fontWeight: FontWeight.w700, fontSize: 12),
      ),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF0B1220),
        centerTitle: false,
      ),
      dividerColor: const Color(0xFFE5E7EB),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: const Color(0xFFF9FAFB),
      ),
      iconTheme: const IconThemeData(size: 20),
    );
  }

  void _onSelect(int i) {
    print("_selectedMenu=====>${_selectedMenu}");
    setState(() => _selectedMenu = i);
  }

  void _refreshDashboard() async {
    return await ref.refresh(getUserDashboardNotifier("${Helper.userId}-${Helper.SiteId}"));
  }

  Widget _buildErrorState({
    required BuildContext context,
    required String message,
    required VoidCallback onRetry,
  }) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 24.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, color: const Color(0xFFEF4444), size: 40.sp),
            SizedBox(height: 12.h),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: const Color(0xFF374151), fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 16.h),
            SizedBox(
              height: 44.h,
              child: ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.r)),
                  padding: EdgeInsets.symmetric(horizontal: 18.w),
                ),
                child: Text('Retry', style: TextStyle(fontSize: 14.sp, color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget implements PreferredSizeWidget {
  const _TopBar();

  @override
  Size get preferredSize => Size.fromHeight(64.h);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 64.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,

      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 7,
                  width: 7,
                  decoration: const BoxDecoration(
                    color: Color(0xFF22C55E),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${Helper.userName} · Customer',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                )
              ],
            ),
          ),
          const Spacer(),
          _RoundIconButton(
            icon: Icons.person,
            tooltip: 'Switch Role',
            iconColor: const Color(0xFF2563EB), // blue
            onTap: () => openRoleDialog(context, ref),
          ),
          SizedBox(width: 10.w),
          _RoundIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            iconColor: const Color(0xFFF59E0B), // amber
            onTap: () {},
          ),
          SizedBox(width: 10.w),
          _RoundIconButton(
            icon: Icons.exit_to_app_rounded,
            tooltip: 'Sign out',
            iconColor: const Color(0xFFDC2626), // red
            onTap: () => showLogoutDialog(context),
          ),
        ],
      ),
    );
  }

  Future<void> openRoleDialog(BuildContext context, WidgetRef ref) async {

    final mobileNo = Helper.currentMobileNo ?? "";
    final asyncRoles = ref.read(getUserRole(mobileNo));

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Consumer(
            builder: (_, ref, __) {
              final rolesAv = ref.watch(getUserRole(mobileNo));
              return rolesAv.when(
                loading: () => const SizedBox(
                  height: 220,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, st) => Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 36),
                      const SizedBox(height: 12),
                      Text('Failed to load roles', style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(e.toString(), style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 16),
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))
                    ],
                  ),
                ),
                data: (data) {
                  final data1 = data!;
                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: _RoleDialogBodyAnimated(roles: data1), // <— pass filtered roles
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Future<void> showLogoutDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Confirm Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("Cancel",style: TextStyle(color: Colors.black),)),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Color(0xFF111827)),
            onPressed: () => _onLogout(context),
            child: const Text("Logout"),
          ),
        ],
      ),
    );

    if (result == true) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  Future<void> _onLogout(BuildContext context) async {
    final pref = await SharedPreferences.getInstance();
    await pref.clear();

    Helper.userId = "";
    Helper.Imagecustomerid = "";
    Helper.profileImage = "";
    Helper.userName = "";
    Helper.userType = "";

    Navigator.of(context).pushNamedAndRemoveUntil(Routes.signUp, (route) => false);
  }

}

class _RoundIconButton extends StatelessWidget {
  const _RoundIconButton({
    required this.icon,
    this.onTap,
    this.tooltip,
    this.bgColor = const Color(0xFFF3F4F6),
    this.iconColor,
    this.size,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final Color bgColor;
  final Color? iconColor;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final double s = size ?? 36.w; // keep ScreenUtil-friendly

    return Tooltip(
      message: tooltip ?? '',
      waitDuration: const Duration(milliseconds: 400),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          splashColor: Theme.of(context).colorScheme.primary.withOpacity(0.16),
          child: Ink(
            width: s,
            height: s,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Center(
              child: Icon(
                icon,
                size: (s * 0.58).clamp(16, 22), // nice visual balance
                color: iconColor ?? Theme.of(context).iconTheme.color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RunningTextBanner extends StatefulWidget {
  final String text;
  final double speed; // pixels per second
  const _RunningTextBanner({
    super.key,
    required this.text,
    this.speed = 40,
  });

  @override
  State<_RunningTextBanner> createState() => _RunningTextBannerState();
}

class _RunningTextBannerState extends State<_RunningTextBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _textWidth = 0;
  double _screenWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat(); // keep ticking, we’ll manually offset via tick callback
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {
        _screenWidth = MediaQuery.of(context).size.width;
      });
    });

    return LayoutBuilder(
      builder: (context, constraints) {
        return ClipRect(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (_, __) {
              // compute scroll offset
              final elapsed = DateTime.now().millisecondsSinceEpoch / 1000.0;
              final offset = -(elapsed * widget.speed) % (_textWidth + 80);

              return Transform.translate(
                offset: Offset(offset, 0),
                child: Row(
                  children: [
                    _buildText(t),
                    const SizedBox(width: 80),
                    _buildText(t),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildText(TextTheme t) {
    return Builder(builder: (context) {
      final painter = TextPainter(
        text: TextSpan(
          text: widget.text,
          style: t.titleMedium!.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white,
            fontSize: 18
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      _textWidth = painter.width;

      return Text(
        widget.text,
        style: t.titleMedium!.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color:Colors.white,
            fontSize: 18
        ),
      );
    });
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text('Hello'.toUpperCase(),
                  style: TextStyle(color: Colors.white, fontSize: 14,fontWeight: FontWeight.bold)),
            ],
          ),
          SizedBox(height: 5),
          // Uses your Helper.userName, ellipsized
          _UserNameLine(),
        ],
      ),
    );
  }
}

class WelcomeMarquee extends StatefulWidget {
  const WelcomeMarquee({super.key, this.text, this.speed});
  final String? text;
  /// Desired speed in pixels/second
  final double? speed;

  @override
  State<WelcomeMarquee> createState() => _WelcomeMarqueeState();
}

class _WelcomeMarqueeState extends State<WelcomeMarquee> with SingleTickerProviderStateMixin {
  static const _gap = 48.0;

  late final AnimationController _ctrl;
  double _textWidth = 0;
  double _offset = 0;
  double _lastTotal = 0;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10), // temporary; updated once we know width
    )..addListener(_tick)
      ..repeat(); // bounded 0..1 loop
  }

  void _tick() {
    // offset is driven by controller.value mapped onto [0, total)
    final total = (_textWidth > 0) ? _textWidth + _gap : 1.0;
    setState(() {
      _offset = (_ctrl.value * total) % total;
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    //final text = widget.text ?? 'Welcome to FIOT Digital Master';
    final text = widget.text ?? 'WELCOME TO FIOT DIGITAL MASTER';
    final style = theme.textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w800,
      letterSpacing: 0.4,
      color: Colors.white,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Measure marquee text
        _textWidth = _measureTextWidth(text, style, constraints.maxWidth);

        // Update controller duration to maintain constant px/sec
        final speed = (widget.speed ?? 90.0).clamp(10.0, 5000.0);
        final total = (_textWidth > 0) ? _textWidth + _gap : 1.0;
        if (total.isFinite && total > 1 && (_lastTotal - total).abs() > 0.5) {
          final seconds = (total / speed).clamp(1.0, 120.0);
          _ctrl.duration = Duration(milliseconds: (seconds * 1000).round());
          if (!_ctrl.isAnimating) _ctrl.repeat();
          _lastTotal = total;
        }

        return Container(
          height: 36,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF4B5563), Color(0x334B5563)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.14)),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Subtle moving shine
              AnimatedBuilder(
                animation: _ctrl,
                builder: (_, __) {
                  final shineX = (_ctrl.value * 2 - 1) * constraints.maxWidth;
                  return Transform.translate(
                    offset: Offset(shineX, 0),
                    child: Container(
                      width: constraints.maxWidth * 0.35,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            Colors.white.withOpacity(0.03),
                            Colors.white.withOpacity(0.10),
                            Colors.white.withOpacity(0.03),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Text('👋', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRect(
                        child: Stack(
                          children: [
                            Transform.translate(
                              offset: Offset(-_offset, 0),
                              child: _buildRun(text, style),
                            ),
                            Transform.translate(
                              offset: Offset(-_offset + _textWidth + _gap, 0),
                              child: _buildRun(text, style),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const _EllipsisDots(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRun(String text, TextStyle? style) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(text, style: style),
      const SizedBox(width: _gap),
    ]);
  }

  double _measureTextWidth(String text, TextStyle? style, double maxW) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      maxLines: 1,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 0, maxWidth: double.infinity);
    // Cap to avoid extremes on huge screens
    final w = painter.width;
    return w.isFinite ? w.clamp(0, maxW * 3) : maxW;
  }
}

class _EllipsisDots extends StatefulWidget {
  const _EllipsisDots();
  @override
  State<_EllipsisDots> createState() => _EllipsisDotsState();
}

class _EllipsisDotsState extends State<_EllipsisDots> with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<int> _steps;
  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
    _steps = StepTween(begin: 0, end: 3).animate(_c);
  }
  @override
  void dispose() { _c.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _steps,
      builder: (_, __) {
        final n = _steps.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (i) {
            final on = i < n;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1.2),
              child: Container(
                width: 5, height: 5,
                decoration: BoxDecoration(
                  color: on ? Colors.white : Colors.white.withOpacity(0.35),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

class Sidebar extends StatelessWidget {
  const Sidebar({
    super.key,
    required this.selectedRoute,
    required this.onSelect,
  });

  final int selectedRoute;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final double sidebarWidth = width >= 1800
        ? 330
        : width >= 1400
        ? 300
        : width >= 1000
        ? 260
        : 240;

    final items = <_SideItem>[
      _SideItem.section('Main'),
      _SideItem('Dashboard', Icons.dashboard_outlined, route: 0, badge: 7),
      _SideItem('Vendor Dashboard', Icons.store_outlined, route: 9),
      _SideItem('Profile', Icons.store_outlined, route: 10),
      _SideItem.section('Components'),
      _SideItem('Sites', Icons.place_outlined, route: 1),
      _SideItem('Rooms', Icons.meeting_room_outlined, route: 2),
      _SideItem('Devices', Icons.devices_other_outlined, route: 3),
      _SideItem('Alerts', Icons.warning_amber_outlined, route: 4),
      _SideItem('Events', Icons.event_note_outlined, route: 5, badge: 8),
      _SideItem('Products', Icons.production_quantity_limits, route: 6, badge: 8),
      _SideItem('My Cart', Icons.shopping_cart_outlined, route: 7, badge: 8),
    ];

    return Container(
      width: sidebarWidth,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE6E9F5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const _SidebarHeader(),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(
                  vertical: 12, horizontal: 12),
              itemCount: items.length,
              separatorBuilder: (_, __) =>
              const SizedBox(height: 4),
              itemBuilder: (_, index) {
                final it = items[index];

                if (it.isSection) {
                  // section label with its own color
                  final labelColor = kSidebarIconColors1[it.label] ?? Colors.grey;

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(6, 16, 6, 8),
                    child: Text(
                      it.label,
                      style: TextStyle(
                        //color: labelColor,
                        color: Colors.black,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  );
                }

                final bool selected = selectedRoute == it.route;

                return _SidebarTile(
                  item: it,
                  selected: selected,
                  onTap: () {
                    if (it.route != null) onSelect(it.route!);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

}

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selectedRoute, required this.onSelect});
  final int selectedRoute;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {

    final items = <_SideItem>[
      _SideItem.section('Main'),
      _SideItem('Dashboard', Icons.dashboard_outlined, route: 0, badge: 7),
      _SideItem('Vendor Dashboard', Icons.store_outlined, route: 9),
      _SideItem('Profile', Icons.store_outlined, route: 10),
      _SideItem.section('Components'),
      _SideItem('Sites', Icons.place_outlined, route: 1),
      _SideItem('Rooms', Icons.meeting_room_outlined, route: 2),
      _SideItem('Devices', Icons.devices_other_outlined, route: 3),
      _SideItem('Alerts', Icons.warning_amber_outlined, route: 4),
      _SideItem('Events', Icons.event_note_outlined, route: 5, badge: 8),
      _SideItem('Products', Icons.production_quantity_limits, route: 6, badge: 8),
      _SideItem('My Cart', Icons.shopping_cart_outlined, route: 7, badge: 8),
    ];

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: 260.w,
        maxWidth: 300.w,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: const Color(0xFFDDE3FF)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _SidebarHeader(),
            Expanded(
              child: ListView.separated(
                padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
                itemBuilder: (_, i) {
                  final it = items[i];

                  if (it.isSection) {
                    return Padding(
                      padding: EdgeInsets.fromLTRB(8.w, 12.h, 8.w, 4.h),
                      child: Text(
                        it.label,
                        style: GoogleFonts.inter(
                          color: Colors.black,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w700,
                          letterSpacing: .1,
                        ),
                      ),
                    );
                  }

                  final bool selected = it.route == selectedRoute;

                  return _SidebarTile(
                    item: it,
                    selected: selected,
                    onTap: () {
                      if (it.route != null) onSelect(it.route!);
                    },
                  );
                },
                separatorBuilder: (_, __) => SizedBox(height: 6.h),
                itemCount: items.length,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarHeader extends StatelessWidget {
  const _SidebarHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(10, 12, 10, 6),
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4),
          side: const BorderSide(color: Color(0xFFD5DDFF)),
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(14, 14, 14, 10),
          child: Row(
            children: [
              // Logo box with soft gradient
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: const RadialGradient(
                    center: Alignment(-0.3, -0.4),
                    radius: 1.2,
                    colors: [
                      Color(0xFFEEF2FF),
                      Color(0xFFC7D2FE),
                    ],
                  ),
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  'assets/images/FIOTALTEREDLOGO.png',
                  fit: BoxFit.contain,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'FIOT DIGITAL MASTER',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    color: const Color(0xFF111827),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    //letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    super.key,
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _SideItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {

    final Color baseColor = kSidebarIconColors[item.label] ?? Colors.grey.shade200; // fallback

    final Color selectedBg = baseColor.withOpacity(0.65);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 170),
      curve: Curves.easeOut,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? selectedBg : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: selected
                ? Border.all(color: const Color(0xFF374273), width: 1)
                : Border.all(color: Colors.transparent),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF1F2750).withOpacity(0.18)
                      : baseColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  item.icon,
                  size: 20,
                  color: selected
                      ? const Color(0xFF1F2750)
                      : Colors.grey.shade900,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: selected ? FontWeight.bold : FontWeight.bold,
                    color: selected ? Colors.blueGrey :  Colors.blueGrey,
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Icon(Icons.arrow_forward_ios,size: 12,color: Colors.black,)
            ],
          ),
        ),
      ),
    );
  }
}

/*class _SidebarTile extends StatelessWidget {
  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _SideItem item;
  final bool selected;
  final VoidCallback onTap;

  Color _circleColorForRoute(int? route) {
    switch (route) {
      case 1: // Sites
        return const Color(0xFFA7F3D0); // mint
      case 2: // Rooms
        return const Color(0xFFBFDBFE); // light blue
      case 3: // Devices
        return const Color(0xFFBBF7D0); // green
      case 4: // Alerts
        return const Color(0xFFFEF3C7); // soft amber
      case 5: // Events
        return const Color(0xFFFDE68A); // yellow
      case 6: // Products
        return const Color(0xFFDBEAFE); // blue
      case 7: // My Cart
        return const Color(0xFFC4F1F9); // cyan
      default: // Dashboard / others
        return const Color(0xFFC7D2FE); // indigo
    }
  }

  @override
  Widget build(BuildContext context) {
    const purple = Color(0xFFECECF4);

    final Color baseColor2 = kSidebarIconColors1[item.label] ?? Colors.grey.shade200; // fallback

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6.r),
        child: Container(
          height: 58.h,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          decoration: BoxDecoration(
            color: selected ? purple : Colors.white,
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Row(
            children: [
              // circular icon bubble
              Container(
                width: 44.w,
                height: 44.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: selected
                      ? const RadialGradient(
                    center: Alignment(-0.3, -0.3),
                    radius: 1.2,
                    colors: [
                      Color(0xFFE0E7FF),
                      Color(0xFF8B5CF6),
                    ],
                  )
                      : null,
                  color: selected ? null : _circleColorForRoute(item.route),
                ),
                child: Icon(
                  item.icon,
                  size: 20.sp,
                  color: Colors.black87,
                ),
              ),
              SizedBox(width: 12.w),
              // label
              Expanded(
                child: Text(
                  item.label,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 13.5.sp,
                    fontWeight: FontWeight.w600,
                    color: baseColor2, // always black text
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}*/

const Map<String, Color> kSidebarIconColors = {
  'Dashboard': Color(0xFFDAEFFB),
  'Vendor Dashboard': Color(0xFFE8DAFE),// Light Blue
  'Sites': Color(0xFFDFF1E1),         // Light Green
  'Rooms': Color(0xFFF0E0F3),// Light Purple
  'Devices': Color(0xFFF6EEE1),          // Light Orange
  'Alerts': Color(0xFFDBF0F3),        // Light Aqua
  'Events': Color(0xFFF3D9DB),          // Light Pink
  'Products': Color(0xFFE3D6EF),     // Lavender Mild
  'My Cart': Color(0xFFD1DEF1),     // Lavender Mild
};

Map<String, Color> kSidebarIconColors1 = {
  'Dashboard': Color(0xFF68A7E8),
  'Vendor Dashboard': Color(0xFF9D6BDB),// Light Blue
  'Sites': Color(0xFF71E378),         // Light Green
  'Rooms': Color(0xFFDD72E4),// Light Purple
  'Devices': Color(0xFFDDB06D),          // Light Orange
  'Alerts': Color(0xFF6ACFD8),        // Light Aqua
  'Events': Color(0xFFD8637A),          // Light Pink
  'Products': Color(0xFF9B67E3),     // Lavender Mild
  'My Cart': Color(0xFF6CB1E3),     // Lavender Mild
};

class _SideItem {
  final String label;
  final IconData? icon;
  final bool isSection;
  final int? badge;
  final int? route; // unique route id

  _SideItem(this.label, this.icon, {this.badge, this.route}) : isSection = false;

  _SideItem.section(this.label)
      : icon = null,
        badge = null,
        route = null,
        isSection = true;
}

class _UserNameLine extends StatelessWidget {
  const _UserNameLine();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Text(
          Helper.userName.toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _AnimatedSimpleItem extends StatefulWidget {
  const _AnimatedSimpleItem({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_AnimatedSimpleItem> createState() => _AnimatedSimpleItemState();
}

class _AnimatedSimpleItemState extends State<_AnimatedSimpleItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    // Colors for states
    const normalBg = Color(0xFF374151); // slate-700
    const hoverBg = Color(0xFF4B5563);  // slate-600
    const selectedBg = Color(0xFF3B82F6); // blue-500

    const normalIcon = Color(0xFFD1D5DB); // gray-300
    const hoverIcon = Colors.white;
    const selectedIcon = Colors.white;

    const normalText = Colors.white; // gray-200
    const hoverText = Colors.white;
    const selectedText = Colors.white;

    final iconBgColor = widget.selected
        ? selectedBg
        : (_hover ? hoverBg : normalBg);

    final iconColor = widget.selected
        ? selectedIcon
        : (_hover ? hoverIcon : normalIcon);

    final textColor = widget.selected
        ? selectedText
        : (_hover ? hoverText : normalText);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: widget.selected
              ? selectedBg.withOpacity(.15)
              : (_hover ? Colors.white.withOpacity(.06) : Colors.transparent),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(12),
            splashColor: Colors.white.withOpacity(.08),
            highlightColor: Colors.white.withOpacity(.04),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  // 🔹 Circular Avatar
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    height: 34,
                    width: 34,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      shape: BoxShape.circle,
                      boxShadow: widget.selected
                          ? [
                        BoxShadow(
                          color: selectedBg.withOpacity(.4),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ]
                          : [],
                    ),
                    child: Icon(widget.icon, color: iconColor, size: 18),
                  ),

                  const SizedBox(width: 10),

                  // 🔹 Title
                  Expanded(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 160),
                      style: TextStyle(
                        color: textColor,
                        fontWeight:
                        widget.selected ? FontWeight.w700 : FontWeight.w500,
                        letterSpacing: .2,
                        fontSize: 13.5,
                      ),
                      child: Text(widget.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                  ),

                  // 🔹 Active indicator
                  AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: widget.selected ? 1 : 0,
                    child: Container(
                      height: 20,
                      width: 4,
                      decoration: BoxDecoration(
                        color: selectedBg,
                        borderRadius: BorderRadius.circular(999),
                      ),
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

class _HoverScale1 extends StatefulWidget {
  const _HoverScale1({required this.child, this.scale = 1.06, this.durationMs = 120});
  final Widget child;
  final double scale;
  final int durationMs;

  @override
  State<_HoverScale1> createState() => _HoverScale1State();
}

class _HoverScale1State extends State<_HoverScale1> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedScale(
        scale: _hover ? widget.scale : 1.0,
        duration: Duration(milliseconds: 200),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

class AppRole {
  final String code; // 'systemintegrator' | 'admin' | 'engineer' | 'customer'
  final String label;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> quickAccess; // small chips to hint capabilities

  const AppRole({
    required this.code,
    required this.label,
    required this.description,
    required this.icon,
    required this.color,
    this.quickAccess = const [],
  });
}

const Map<String, AppRole> kRoleCatalog = {
  'systemintegrator': AppRole(
    code: 'systemintegrator',
    label: 'System Integrator',
    description: 'Provision gateways, onboard sites, manage deployments.',
    icon: Icons.hub,
    color: Color(0xFF0EA5E9),
    quickAccess: ['Provision', 'Onboard', 'Deploy'],
  ),
  'admin': AppRole(
    code: 'admin',
    label: 'Admin',
    description: 'Users, billing, subscriptions, platform settings.',
    icon: Icons.admin_panel_settings,
    color: Color(0xFFF59E0B),
    quickAccess: ['Users', 'Billing', 'Plans'],
  ),
  'engineer': AppRole(
    code: 'engineer',
    label: 'Engineer',
    description: 'Device configs, telemetry, alerts & diagnostics.',
    icon: Icons.engineering,
    color: Color(0xFF10B981),
    quickAccess: ['Configs', 'Logs', 'Alerts'],
  ),
  'customer': AppRole(
    code: 'customer',
    label: 'Customer',
    description: 'Dashboards, reports, site status and insights.',
    icon: Icons.person_outline,
    color: Color(0xFF6366F1),
    quickAccess: ['Dashboard', 'Reports', 'Sites'],
  ),
};

const Map<String, String> kRoleAliases = {
  'si': 'systemintegrator',
  'systemint': 'systemintegrator',
  'systemintegratorrole': 'systemintegrator',
  'administrator': 'admin',
  'fieldengineer': 'engineer',
  'user': 'customer',
  'customerrole': 'customer',
};

String _norm(Object? s) => (s?.toString() ?? '').trim().toLowerCase().replaceAll(' ', '').replaceAll('_', '');

List<String> _extractCodes(dynamic apiData) {
  dynamic src = apiData;

  // If it’s a JSON string, try decode.
  if (src is String) {
    try {
      src = jsonDecode(src);
    } catch (_) {
      // not JSON; treat as a single code string
      return [_norm(src)];
    }
  }

  if (src is List) {
    return src.map((e) {
      if (e is String) return _norm(e);
      if (e is Map) {
        if (e['code'] is String) return _norm(e['code']);
        if (e['role'] is String) return _norm(e['role']);
      }
      return _norm(e);
    }).toList();
  }

  // Some backends wrap in { data: [...] } or { Data: [...] }
  if (src is Map) {
    final listCandidate = src['data'] ?? src['Data'] ?? src['roles'] ?? src['Roles'];
    if (listCandidate is List) return _extractCodes(listCandidate);
    // Or a single value map
    if (src['code'] is String) return [_norm(src['code'])];
    if (src['role'] is String) return [_norm(src['role'])];
  }

  // Fallback: treat as one code-like thing
  return [_norm(src)];
}

String? _resolveToCatalogKey(String normalizedCode) {
  if (kRoleCatalog.containsKey(normalizedCode)) return normalizedCode;
  final alias = kRoleAliases[normalizedCode];
  if (alias != null && kRoleCatalog.containsKey(alias)) return alias;
  return null;
}

List<AppRole> mapApiRolesToAppRoles(dynamic apiData) {
  final codes = _extractCodes(apiData);
  final seen = <String>{};
  final roles = <AppRole>[];

  for (final c in codes) {
    final key = _resolveToCatalogKey(c);
    if (key == null) continue;
    if (seen.add(key)) {
      roles.add(kRoleCatalog[key]!);
    }
  }
  return roles;
}

Future<void> openRoleDialog(BuildContext context, WidgetRef ref) async {

  final mobileNo = Helper.currentMobileNo ?? "";
  final asyncRoles = ref.read(getUserRole(mobileNo));

  await showDialog(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      return Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Consumer(
          builder: (_, ref, __) {
            final rolesAv = ref.watch(getUserRole(mobileNo));
            return rolesAv.when(
              loading: () => const SizedBox(
                height: 220,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, st) => Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 36),
                    const SizedBox(height: 12),
                    Text('Failed to load roles', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text(e.toString(), style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 16),
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))
                  ],
                ),
              ),
              data: (data) {
                final data1 = data!;
                return ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: _RoleDialogBodyAnimated(roles: data1), // <— pass filtered roles
                );
              },
            );
          },
        ),
      );
    },
  );
}

class _RoleDialogBodyAnimated extends StatefulWidget {
  final RoleResponse roles;
  const _RoleDialogBodyAnimated({required this.roles});

  @override
  State<_RoleDialogBodyAnimated> createState() => _RoleDialogBodyAnimatedState();
}

class _RoleDialogBodyAnimatedState extends State<_RoleDialogBodyAnimated> with SingleTickerProviderStateMixin {

  late final AnimationController _ctrl =
  AnimationController(vsync: this, duration: const Duration(milliseconds: 650))..forward();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final headerOpacity =
    CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.35, curve: Curves.easeOut));
    final headerSlide = Tween<Offset>(begin: const Offset(0, -0.05), end: Offset.zero).animate(
      CurvedAnimation(parent: _ctrl, curve: const Interval(0.0, 0.35, curve: Curves.easeOut)),
    );

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FadeTransition(
              opacity: headerOpacity,
              child: SlideTransition(
                position: headerSlide,
                child: Row(
                  children: [
                    Icon(Icons.account_circle, color: scheme.primary),
                    const SizedBox(width: 8),
                    Text(
                      'Switch Profile View',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Close',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: FadeTransition(
                opacity: CurvedAnimation(parent: _ctrl, curve: const Interval(0.15, 0.45)),
                child: Text(
                  'Choose how you want to view/manage the platform.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
            const SizedBox(height: 16),

            LayoutBuilder(
              builder: (context, c) {
                final w = c.maxWidth;
                final crossAxisCount = w < 520 ? 1 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  itemCount: widget.roles.data.length,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 3.0,
                  ),
                  itemBuilder: (_, i) {
                    final start = 0.20 + (i * 0.12);
                    final end = (start + 0.50).clamp(0.0, 1.0);
                    final appear = CurvedAnimation(
                      parent: _ctrl,
                      curve: Interval(start, end, curve: Curves.easeOutCubic),
                    );
                    return FadeTransition(
                      opacity: appear,
                      child: SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(appear),
                        child: _RoleTile(role: widget.roles.data[i], appear: appear),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.info_outline, size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'You can change this any time from the profile menu.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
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

class _RoleTile extends StatefulWidget {
  final RoleItem role;
  //final AppRole role;
  final Animation<double>? appear; // optional entrance animation value
  const _RoleTile({required this.role, this.appear});

  @override
  State<_RoleTile> createState() => _RoleTileState();
}

class _RoleTileState extends State<_RoleTile> {
  bool _hovered = false;
  bool _focused = false;
  Offset _pointer = Offset.zero;

  @override
  Widget build(BuildContext context) {
    final role = widget.role;
    final scheme = Theme.of(context).colorScheme;

    final borderColor = _focused
        ? scheme.primary
        : (_hovered ? scheme.outlineVariant : scheme.outlineVariant.withOpacity(0.6));

    final size = (context.findRenderObject() as RenderBox?)?.size ?? const Size(360, 96);
    final nx = (size.width == 0) ? 0.0 : (_pointer.dx / size.width) * 2 - 1;  // -1..1
    final ny = (size.height == 0) ? 0.0 : (_pointer.dy / size.height) * 2 - 1; // -1..1
    final tiltX = -ny * 0.05; // radians
    final tiltY = nx * 0.05;

    final appearValue = widget.appear?.value ?? 1.0;
    final scale = _hovered ? 1.01 : 1.0;

    return Focus(
      onFocusChange: (f) => setState(() => _focused = f),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() {
          _hovered = false;
          _pointer = Offset.zero;
        }),
        onHover: (e) => setState(() => _pointer = e.localPosition),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(tiltX * appearValue)
            ..rotateY(tiltY * appearValue),
          child: AnimatedScale(
            scale: scale,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOut,
            child: Stack(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: borderColor, width: _focused ? 2 : 1),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: _getRoleGradient(widget.role.role, _hovered),
                    ),
                    boxShadow: _hovered
                        ? [
                      BoxShadow(
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                        color: Colors.black.withOpacity(0.12),
                      ),
                    ] : null,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      if (widget.role.role == "System Integrator") {
                        Helper.Engineerid = widget.role.id.toString();
                        Helper.role = "System Integrator";
                        Navigator.pushNamed(context, Routes.systemIntegrator);
                      } else if (widget.role.role == "Admin") {
                        Helper.Engineerid = widget.role.id.toString();
                        Helper.role = "Admin";
                        Navigator.pushNamed(context, Routes.admin);
                      } else if (widget.role.role == "Field Engineer") {
                        Helper.Engineerid = widget.role.id.toString();
                        Helper.role = "Field Engineer";
                        Navigator.pushNamed(context, Routes.engineer);
                      } else if (widget.role.role == "Customer") {
                        Helper.Engineerid = widget.role.id.toString();
                        Helper.role = "Customer";
                        Navigator.pushNamed(context, Routes.dashboard);
                      }else if (widget.role.role == "Vendor") {
                        Helper.Engineerid = widget.role.id.toString();
                        Helper.role = "Vendor";
                        Navigator.pushNamed(context, Routes.vendor);
                      }
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withOpacity(0.3)),
                            ),
                            child: const Icon(Icons.person, color: Colors.white),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              widget.role.role,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          AnimatedSlide(
                            duration: const Duration(milliseconds: 140),
                            curve: Curves.easeOut,
                            offset: _hovered ? const Offset(0.06, 0) : Offset.zero,
                            child: const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: AnimatedContainer(
                    height: _hovered ? 3 : 0,
                    duration: const Duration(milliseconds: 160),
                    curve: Curves.easeOut,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.black.withOpacity(0.85),
                          Colors.black.withOpacity(0.45),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Color> _getRoleGradient(String role, bool hovered) {
    switch (role) {
      case 'System Integrator':
        return hovered
            ? [const Color(0xFF4F46E5), const Color(0xFF6366F1)]
            : [const Color(0xFF6366F1), const Color(0xFF4338CA)];

      case 'Admin':
        return hovered
            ? [const Color(0xFF38BDF8), const Color(0xFF0EA5E9)]
            : [const Color(0xFF0EA5E9), const Color(0xFF0284C7)];

      case 'Field Engineer':
        return hovered
            ? [const Color(0xFFFBBF24), const Color(0xFFF59E0B)]
            : [const Color(0xFFF59E0B), const Color(0xFFD97706)];

      case 'Customer':
        return hovered
            ? [const Color(0xFF333B57), const Color(0xFF111827)]
            : [const Color(0xFF333B57), const Color(0xFF111827)];

      default:
        return hovered
            ? [const Color(0xFFD1D5DB), const Color(0xFF9CA3AF)]
            : [const Color(0xFF9CA3AF), const Color(0xFF6B7280)];
    }
  }


}

class _AnimatedAccordionMenu extends StatefulWidget {
  const _AnimatedAccordionMenu({required this.title, required this.icon, required this.children, this.expanded = false});
  final String title;
  final IconData icon;
  final List<Widget> children;
  final bool expanded;
  @override
  State<_AnimatedAccordionMenu> createState() => _AnimatedAccordionMenuState();
}

class _AnimatedAccordionMenuState extends State<_AnimatedAccordionMenu> with SingleTickerProviderStateMixin {
  late bool open = widget.expanded;
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
  @override void dispose(){_c.dispose();super.dispose();}
  @override
  Widget build(BuildContext context) {
    if (open) _c.forward(); else _c.reverse();

    return Column(
      children: [
        ListTile(
          dense: true,
          leading: Icon(widget.icon),
          title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.w600)),
          trailing: RotationTransition(
            turns: Tween(begin: 0.0, end: .5).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut)),
            child: const Icon(Icons.expand_more),
          ),
          onTap: () => setState(() => open = !open),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: Column(children: widget.children),
          crossFadeState: open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
        ),
      ],
    );
  }
}

class _MobileHeader extends StatelessWidget {
  const _MobileHeader({required this.onMenuTap, required this.onAsideTap});
  final VoidCallback onMenuTap;
  final VoidCallback onAsideTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE6E6E9))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          IconButton(onPressed: onMenuTap, icon: const Icon(Icons.menu)),
          const _Logo(),
          const Spacer(),
          IconButton(onPressed: onAsideTap, icon: const Icon(Icons.more_vert)),
        ],
      ),
    );
  }
}

class _HeroProfile extends StatefulWidget {
  @override
  State<_HeroProfile> createState() => _AnimatedHeroProfileState();
}

class _AnimatedHeroProfileState extends State<_HeroProfile> with TickerProviderStateMixin<_HeroProfile>, _Staggered {
  late final (AnimationController, List<Animation<double>>, List<Animation<Offset>>) _st;
  late final AnimationController _ken;
  @override
  void initState() {
    super.initState();
    _st = buildStagger(items: 4, dy: .12);
    _ken = AnimationController(vsync: this, duration: const Duration(seconds: 16))..repeat(reverse: true);
  }
  @override
  void dispose() {_st.$1.dispose(); _ken.dispose(); super.dispose();}

  @override
  Widget build(BuildContext context) {
    const bg = 'assets/images/indoor-plants-studio.jpg';
    final fades = _st.$2;
    final slides = _st.$3;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        children: [
          // Ken Burns bg
          AnimatedBuilder(
            animation: _ken,
            builder: (_, __) {
              final t = Curves.easeInOut.transform(_ken.value);
              final scale = 1.0 + .06 * math.sin(t * math.pi);
              final dx = 20.0 * math.sin(t * 2 * math.pi);
              final dy = 10.0 * math.cos(t * 2 * math.pi);
              return Transform.scale(
                scale: scale,
                child: Transform.translate(
                  offset: Offset(dx, dy),
                  child: Image.network(bg, height: 220, width: double.infinity, fit: BoxFit.cover),
                ),
              );
            },
          ),
          // Dark overlay gradient
          Container(
            height: 220,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0xFF4B5563), Color(0x334B5563)],
              ),
            ),
          ),

          // Content
          Container(
            constraints: const BoxConstraints(minHeight: 180),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar + online pulse
                    FadeTransition(
                      opacity: fades[0],
                      child: SlideTransition(
                        position: slides[0],
                        child: Stack(
                          children: [
                            //CircleAvatar(radius: 48,backgroundColor: Colors.white70, child: Image.network(Helper.profileImage)),
                            CircleAvatar(radius: 48, backgroundImage: NetworkImage(Helper.profileImage)),
                            Positioned(right: 4, bottom: 6, child: _OnlinePulseDot(color: Colors.green)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Texts + stats + sub bar
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeTransition(
                            opacity: fades[1],
                            child: SlideTransition(
                              position: slides[1],
                              child: Row(
                                children: [
                                  Text(
                                    Helper.userName,
                                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.verified, color: Colors.blue, size: 20),
                                  const Spacer(),
                                  _HoverScale(
                                    child: IconButton(
                                      onPressed: () {},
                                      color: Colors.white70,
                                      icon: const Icon(Icons.more_horiz),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),

                          FadeTransition(
                            opacity: fades[1],
                            child: SlideTransition(
                              position: slides[1],
                              child: Wrap(
                                spacing: 18, runSpacing: 8,
                                children: [
                                  const _HeroIconText(icon: Icons.person_outline, text: 'Customer'),
                                  _HeroIconText(icon: Icons.phone, text: Helper.currentMobileNo),
                                  _HeroIconText(icon: Icons.email_outlined, text: Helper.email),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Stats + subscription
                          FadeTransition(
                            opacity: fades[2],
                            child: SlideTransition(
                              position: slides[2],
                              child: Wrap(
                                spacing: 12, runSpacing: 12, crossAxisAlignment: WrapCrossAlignment.end,
                                children: [
                                  Wrap(
                                    spacing: 8, runSpacing: 12,
                                    children: const [
                                      _CountUpStat(value: 4, label: 'Devices'),
                                      _CountUpStat(value: 2, label: 'Sites'),
                                      _CountUpStat(value: 3, label: 'Rooms'),
                                      _CountUpStat(value: 400, label: 'Alerts'),
                                    ],
                                  ),
                                  SizedBox(width: 25),
                                  ConstrainedBox(
                                    constraints: const BoxConstraints(minWidth: 260, maxWidth: 360),
                                    child: const _AnimatedSubscription(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OnlinePulseDot extends StatefulWidget {
  const _OnlinePulseDot({required this.color});
  final Color color;
  @override State<_OnlinePulseDot> createState() => _OnlinePulseDotState();
}

class _OnlinePulseDotState extends State<_OnlinePulseDot> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))..repeat();
  @override void dispose(){_c.dispose();super.dispose();}
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 16, height: 16,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) {
          final t = Curves.easeOut.transform(_c.value);
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 16, height: 16,
                decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color, border: Border.all(color: Colors.white, width: 3)),
              ),
              Container(
                width: 16 + 10 * t, height: 16 + 10 * t,
                decoration: BoxDecoration(shape: BoxShape.circle, color: widget.color.withOpacity(.15)),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _CountUpStat extends StatelessWidget {
  const _CountUpStat({required this.value, required this.label});
  final int value; final String label;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white70,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(color: Colors.black,fontSize: 14)),
          SizedBox(width: 5),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => Text(
              v.toInt().toString(),
              style: const TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedSubscription extends StatefulWidget {
  const _AnimatedSubscription();
  @override State<_AnimatedSubscription> createState() => _AnimatedSubscriptionState();
}

class _AnimatedSubscriptionState extends State<_AnimatedSubscription> {
  @override
  Widget build(BuildContext context) {
    const percent = 0.5;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        _SubscriptionHeader(),
        SizedBox(height: 6),
        _SubscriptionBarAnimated(value: percent),
        SizedBox(height: 8),
        Text('Expiry Date : 15-06-2026', style: TextStyle(color: Colors.white, fontSize: 12)),
      ],
    );
  }
}

class _SubscriptionHeader extends StatelessWidget {
  const _SubscriptionHeader();
  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Text('Subscription', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        Spacer(),
        Text('50%', style: TextStyle(color: Colors.white)),
      ],
    );
  }
}

class _SubscriptionBarAnimated extends StatelessWidget {
  const _SubscriptionBarAnimated({required this.value});
  final double value;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value),
        duration: const Duration(milliseconds: 1000),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => Stack(
          children: [
            const SizedBox(height: 6, width: double.infinity),
            Container(height: 6, color: Colors.white24),
            FractionallySizedBox(
              widthFactor: v,
              child: Container(
                height: 6,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFF60A5FA), Color(0xFF2563EB)]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroIconText extends StatelessWidget {
  const _HeroIconText({required this.icon, required this.text});
  final IconData icon;
  final String text;
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: Colors.white),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white)),
      ],
    );
  }
}

class ProfileWebSimple extends ConsumerStatefulWidget {
  const ProfileWebSimple({super.key});

  @override
  ConsumerState<ProfileWebSimple> createState() => _ProfileWebSimpleState();
}

class _ProfileWebSimpleState extends ConsumerState<ProfileWebSimple> {

  bool imagePicked = false;
  File? _pickedImage;
  bool registrationInit = false;

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFFF8FAFC);
    return Container(
      color: bg,
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: ref.watch(profileNotifier(Helper.userId)).when(
          loading: () => const Padding(
            padding: EdgeInsets.all(48),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => _errorCard("Failed to load profile: ${e.toString()}"),
          data: (userdata) {
            dynamic root;
            try {
              root = json.decode(userdata);
            } catch (_) {
              return _errorCard("Invalid profile response");
            }

            final data = (root is Map<String, dynamic>) ? (root['Data'] as Map<String, dynamic>?) : null;
            final userName   = (data?['UserName'] ?? '').toString();
            final email      = (data?['EmailId']  ?? '').toString();
            Helper.email = email;
            final phone      = (data?['MobileNo'] ?? '').toString();
            final password   = (data?['Password'] ?? '').toString();
            Helper.profileImage = (data?['ImageUrl'] ?? '').toString();

            final sub       = (data?['Subscription'] as Map<String, dynamic>?) ?? const {};
            final planName  = (sub['PlanName'] ?? sub['Plan'] ?? 'Free').toString();
            final status    = (sub['Status'] ?? 'Active').toString();
            final expiryStr = (sub['Expiry'] ?? sub['ExpiryDate'] ?? sub['ValidTill'])?.toString();
            final expiry    = expiryStr != null ? DateTime.tryParse(expiryStr) : null;

            final avatar = (Helper.profileImage.isNotEmpty)
                ? NetworkImage(Helper.profileImage)
                : const AssetImage("assets/miniIcons/profileImage.png") as ImageProvider;

            // --------- Responsiveness tokens ----------
            final width = MediaQuery.of(context).size.width;
            final isLg = width >= 1024;
            final isMd = width >= 768 && width < 1024;
            final isSm = width < 768;

            final double cardPad   = isLg ? 20 : (isMd ? 18 : 16);
            final double gap       = isLg ? 16 : (isMd ? 14 : 12);
            final double avatarR   = isLg ? 44 : (isMd ? 40 : 36);
            final double titleFs   = isLg ? 22 : (isMd ? 20 : 18);
            final double labelFs   = isLg ? 16 : 15;
            final double bodyFs    = isLg ? 14 : 13;
            final EdgeInsets pagePad = EdgeInsets.fromLTRB(
              isLg ? 20 : 16, isLg ? 20 : 16, isLg ? 20 : 16, isLg ? 48 : 40,
            );

            TextStyle titleStyle = TextStyle(
              fontSize: titleFs,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111827),
              letterSpacing: -0.1,
            );
            TextStyle labelStyle = TextStyle(
              fontSize: labelFs,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF111827),
            );
            TextStyle bodyStyle  = TextStyle(
              fontSize: bodyFs,
              height: 1.35,
              color: const Color(0xFF111827),
            );
            TextStyle hintStyle  = TextStyle(
              fontSize: bodyFs - 1,
              color: const Color(0xFF6B7280),
            );

            BoxDecoration cardDeco = BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            );

            return SingleChildScrollView(
              padding: pagePad,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ===== Header (Profile Info) =====
                  Container(
                    padding: EdgeInsets.all(8.0),
                    decoration: cardDeco,
                    child: LayoutBuilder(
                      builder: (ctx, c) {
                        // On narrow width, stack content vertically; on wide, use row
                        final useColumn = c.maxWidth < 640;
                        final profile = Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(radius: avatarR, backgroundImage: avatar),
                            SizedBox(width: gap),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(userName.isNotEmpty ? userName : "—", style: titleStyle),
                                  const SizedBox(height: 6),
                                  DefaultTextStyle(style: bodyStyle, child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _infoRow(Icons.mail_outline, email, textStyle: bodyStyle),
                                      if (phone.isNotEmpty) ...[
                                        const SizedBox(height: 4),
                                        _infoRow(Icons.phone_outlined, phone, textStyle: bodyStyle),
                                      ],
                                    ],
                                  )),
                                ],
                              ),
                            ),
                            if (!useColumn) SizedBox(width: gap),
                            if (!useColumn)
                              _EditBtn(
                                onPressed: () {
                                  showAccountEditDialog(
                                    context,
                                    avatar: avatar,
                                    name: userName,
                                    email: email,
                                    mobile: phone,
                                    password: password,
                                    onSave: (n, e, m, p) {},
                                  );
                                },
                              ),
                          ],
                        );

                        if (!useColumn) return profile;

                        // Column layout for small screens: put Edit button beneath.
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            profile,
                            SizedBox(height: gap),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: _EditBtn(
                                onPressed: () {
                                  showAccountEditDialog(
                                    context,
                                    avatar: avatar,
                                    name: userName,
                                    email: email,
                                    mobile: phone,
                                    password: password,
                                    onSave: (n, e, m, p) {},
                                  );
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  SizedBox(height: gap),

                  // ===== Settings Section =====
                  Container(
                    padding: EdgeInsets.all(cardPad),
                    decoration: cardDeco,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Settings", style: labelStyle),
                        SizedBox(height: isSm ? 10 : 12),
                        _linkRow(Icons.history, "Payment History", onTap: () {}),
                        const Divider(height: 1),
                        _linkRow(Icons.notifications_outlined, "Notifications", onTap: () {}),
                      ],
                    ),
                  ),

                  SizedBox(height: gap),

                  // ===== Documents & Help Section =====
                  Container(
                    padding: EdgeInsets.all(cardPad),
                    decoration: cardDeco,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Documents & Help", style: labelStyle),
                        SizedBox(height: isSm ? 10 : 12),
                        _linkRow(Icons.support_agent_outlined, "Contact Us", onTap: () {}),
                        const Divider(height: 1),
                        _linkRow(Icons.description_outlined, "Terms & Conditions", onTap: () {}),
                        const Divider(height: 1),
                        _linkRow(Icons.privacy_tip_outlined, "Privacy Policy", onTap: () {}),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },

        ),
      ),
    );
  }



  Future<void> showAccountEditDialog(
      BuildContext context, {
        required ImageProvider avatar,
        required String name,
        required String email,
        required String mobile,
        required String password,
        void Function(String name, String email, String mobile, String location)? onSave,
      }) async {

    final nameCtrl    = TextEditingController(text: name);
    final emailCtrl   = TextEditingController(text: email);
    final mobileCtrl  = TextEditingController(text: mobile);
    final passCtrl     = TextEditingController(text: password);
    final formKey     = GlobalKey<FormState>();

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (_) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: LayoutBuilder(
            builder: (context, c) {
              final maxW = MediaQuery.of(context).size.width;
              final width = maxW >= 640 ? 560.0 : maxW - 32.0; // look like your mock
              return ConstrainedBox(
                constraints: BoxConstraints.tightFor(width: width),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            CircleAvatar(radius: 22, backgroundImage: avatar),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    nameCtrl.text.isNotEmpty ? nameCtrl.text : "Your name",
                                    style: const TextStyle(
                                        fontSize: 16, fontWeight: FontWeight.w600),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    emailCtrl.text.isNotEmpty ? emailCtrl.text : "yourname@gmail.com",
                                    style: const TextStyle(color: Color(0xFF6B7280), fontSize: 13),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.pop(context),
                            ),
                          ],
                        ),

                        const SizedBox(height: 14),
                        const Divider(height: 1),

                        // Rows
                        _editRow(
                          label: "Name",
                          controller: nameCtrl,
                          textInputAction: TextInputAction.next,
                          validator: (v) => (v==null || v.trim().isEmpty) ? "Required" : null,
                        ),
                        _editRow(
                          label: "Email account",
                          controller: emailCtrl,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: (v) {
                            final t = v?.trim() ?? "";
                            final ok = RegExp(r"^[^@]+@[^@]+\.[^@]+$").hasMatch(t);
                            return ok ? null : "Enter a valid email";
                          },
                        ),
                        _editRow(
                          label: "Mobile number",
                          controller: mobileCtrl,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                        ),

                        const SizedBox(height: 16),

                        // Save
                        Align(
                          alignment: Alignment.centerLeft,
                          child: FilledButton(
                            onPressed: () async {
                              if (validateField(context,nameCtrl,emailCtrl,mobileCtrl,passCtrl)){
                                await updateUser(nameCtrl,emailCtrl,mobileCtrl,passCtrl); // your same logic
                                if (mounted) Navigator.of(context).pop();
                                setState(() {}); // reflect new values on main view
                              }
                            },
                            child: const Text("Save Change"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  bool validateField(BuildContext context,TextEditingController fullNameController,TextEditingController emailController ,TextEditingController mobileController,TextEditingController passwordController) { /* unchanged */
    if (fullNameController.text.isEmpty) {
      Helper.showOverlayErrorMessage(context, 'Please enter the valid Username'); return false;
    } else if (mobileController.text.isEmpty) {
      Helper.showOverlayErrorMessage(context, 'Mobile Number should not be empty'); return false;
    } else if (mobileController.text.length != 10) {
      Helper.showOverlayErrorMessage(context, 'Enter your 10 digit valid Mobile Number'); return false;
    } else if (emailController.text.isEmpty) {
      Helper.showOverlayErrorMessage(context, 'Email address should not be empty'); return false;
    } else if (!validator.email(emailController.text)) {
      Helper.showOverlayErrorMessage(context, 'Enter your valid Email'); return false;
    } else if (passwordController.text.isEmpty) {
      Helper.showOverlayErrorMessage(context, 'Password should not be empty'); return false;
    }
    return true;
  }

  Future<void> updateUser(TextEditingController fullNameController,TextEditingController emailController ,TextEditingController mobileController,TextEditingController passwordController) async { /* unchanged logic */
    //setState(() => registrationInit = true);
    try {
      String? token = await FirebaseMessaging.instance.getToken();
      final data = await ref.read(updateUserNotifier.notifier).updateUser(
        UserModel(
          userId: int.parse(Helper.userId),
          userName: fullNameController.text,
          password: passwordController.text,
          mobileNo: mobileController.text,
          emailId: emailController.text,
          isActive: true,
          isOtpSent: true,
          groups: [],
          imageUrl: '',
        ),
      );

      setState(() => registrationInit = false);

      if (data == null) {
        //_showErrorSnack('Update Failed');
        return;
      }
      final response = json.decode(data);
      if (response['Data'] == null) {
        //_showErrorSnack('Update Failed');
        return;
      }
      if (response['Data']['Msg'].toString().contains("Successfully")) {
        if (imagePicked == true) {
          imageUpload(_pickedImage!, Helper.userId,fullNameController,mobileController,passwordController);
        } else {
          //urlToFile(Helper.profileImage);
        }
        Helper.userId = response['UserId'].toString();
        print("USERID ===> ${Helper.userId}");
      }
    } catch (e, s) {
      setState(() => registrationInit = false);
      print("Exception in updateUser: $e\n$s");
      //_showErrorSnack('Something went wrong');
    }
  }

/*  void _showErrorSnack(String message) {
    Helper.showOverlayErrorMessage(context, message);
  }*/

  /*Future<File> urlToFile(String imageUrl) async { *//* unchanged *//*
    String fileName = path.basename(imageUrl);
    Directory? tempDir = await getDownloadsDirectory();
    String filePath = '${tempDir!.path}/$fileName';
    final response = await Dio().get<List<int>>(
      imageUrl,
      options: Options(responseType: ResponseType.bytes),
    );
    File file = File(filePath);
    await file.writeAsBytes(response.data!);
    imageUpload(file, Helper.userId);
    return file;
  }*/

  Future<void> imageUpload(File imageFile, String userId,TextEditingController fullNameController,TextEditingController mobileController,TextEditingController passwordController) async { /* unchanged */
    print("IMAGE UPLOAD USERID ---> $userId");
    try {
      setState(() { registrationInit = true; });
      final data = await ref.read(imageUploadNotifier.notifier).imageUpload(imageFile, userId);
      setState(() { registrationInit = false; });

      print("IMAGE UPLOAD Data ---> $data");
      final response = json.decode(data);

      if (response['Data'] == null) {
        //FocusScope.of(context).unfocus();
        //Helper.showOverlayErrorMessage(context, "Something Went Wrong...");
      } else if (response['Data'].toString().contains("http")) {
        //Helper.showOverlaySuccessMessage(context, 'Your Changes Saved Successfully');
        saveUserDetails(
            fullNameController.text, mobileController.text, passwordController.text,
            Helper.userId, Helper.Imagecustomerid, response['Data'], Helper.userType);
        Helper.userId = response['UserId'].toString();
        print("USERID ===> ${Helper.userId}");
        Helper.profileImage = response['Data'];
      }
    } catch (e, s) {
      setState(() { registrationInit = false; });
      print("Image upload exception --> $e");
      print(s);
      //Helper.showOverlayErrorMessage(context, "Upload Failed");
    }
  }

  saveUserDetails(
      String username,
      String mobileNo,
      String password,
      String userId,
      String Imagecustomerid,
      String imageUrl,
      String type,
      ) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString("username", username);
    prefs.setString("mobileNo", mobileNo);
    prefs.setString("password", password);
    prefs.setString("userId", userId);
    prefs.setString("imagecustomerid", Imagecustomerid);
    prefs.setString("imageUrl", imageUrl);
    prefs.setString("userType", type);
  }

  Widget _editRow({
    required String label,
    required TextEditingController controller,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    TextInputAction? textInputAction,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              // Left label
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
                ),
              ),
              // Right value – right-aligned, borderless
              SizedBox(
                width: 280,
                child: TextFormField(
                  controller: controller,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  textAlign: TextAlign.right,
                  decoration: const InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    hintText: "—",
                  ),
                  validator: validator,
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }


  static Widget _card(Widget child) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 4))],
      ),
      child: child,
    );
  }

  static Text _h1(String s) => Text(s, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF111827)));
  static TextStyle _muted() => const TextStyle(color: Color(0xFF6B7280));

  static Widget _infoRow(IconData icon, String text, {required TextStyle textStyle}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFF6B7280)),
        const SizedBox(width: 6),
        Flexible(child: Text(text.isNotEmpty ? text : "—", overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFF374151)))),
      ],
    );
  }

  static Widget _title(String s) => Text(s, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700));

  static Widget _linkRow(IconData icon,String sub, {required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: const Color(0xFF111827)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sub, style: _muted()),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Color(0xFF6B7280)),
          ],
        ),
      ),
    );
  }

  Widget _errorCard(String msg) => _card(
    Padding(
      padding: const EdgeInsets.all(18),
      child: Row(children: [
        const Icon(Icons.error_outline, color: Color(0xFFDC2626)),
        const SizedBox(width: 10),
        Expanded(child: Text(msg)),
      ]),
    ),
  );

}

class _EditBtn extends StatelessWidget {
  const _EditBtn({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFF8FAFC),
        foregroundColor: const Color(0xFF0F172A),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: const Icon(Icons.edit_outlined, size: 18),
      label: const Text('Edit'),
      onPressed: onPressed,
    );
  }
}

class _SitesDataSource extends DataTableSource {
  _SitesDataSource(this._data);
  List<SiteModel> _data;

  void setData(List<SiteModel> data) {
    _data = data;
    notifyListeners();
  }

  @override
  DataRow? getRow(int index) {
    if (index < 0 || index >= _data.length) return null;
    final s = _data[index];

    return DataRow(cells: [
      DataCell(Row(
        children: [
          const CircleAvatar(backgroundColor: Colors.white, radius: 18, child: Image(image: AssetImage("assets/images/route.png"))),
          const SizedBox(width: 20),
          Text(s.siteName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black)),
        ],
      )),
      DataCell(Text("${s.siteAddress.blockNo},${s.siteAddress.appartment},${s.siteAddress.district},${s.siteAddress.state}",
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black))),
      DataCell(Center(
        child: Wrap(spacing: 8, children: [_badge("Room's : ${s.roomCount}"), _badge1("Device's : ${s.deviceCount}")]),
      )),
      DataCell(Center(
        child: Chip(
          labelPadding: const EdgeInsets.symmetric(horizontal: 6),
          label: Text(s.isActive ? 'Active' : 'Inactive', style: const TextStyle(fontSize: 12)),
          side: BorderSide.none,
          backgroundColor: s.isActive ? Colors.green.shade50 : Colors.red.shade50,
          labelStyle: TextStyle(color: s.isActive ? Colors.green : Colors.red),
        ),
      )),
      DataCell(Center(
        child: _HoverScale(
          child: IconButton(onPressed: () {}, icon: const Icon(Icons.chevron_right), tooltip: 'Open'),
        ),
      )),
    ]);
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => _data.length;
  @override
  int get selectedRowCount => 0;

  static Widget _badge(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: const Color(0xFFEAF2FF), borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: const TextStyle(color: Color(0xFF2C62F6), fontSize: 10, fontWeight: FontWeight.bold)),
  );

  static Widget _badge1(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: const Color(0xFFFFEAEF), borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: const TextStyle(color: Color(0xFFF62C3D), fontSize: 10, fontWeight: FontWeight.bold)),
  );
}

class _SitesTab extends ConsumerStatefulWidget {
  const _SitesTab();
  @override
  ConsumerState<_SitesTab> createState() => _SitesTabState();
}

class _SitesTabState extends ConsumerState<_SitesTab> {
  final _search = TextEditingController();
  final _source = _SitesDataSource(const <SiteModel>[]);
  List<SiteModel> _all = const [];

  int _rowsPerPage = 5;
  final List<int> _availableRows = const [5, 10, 20];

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
    if (q.isEmpty) {
      _source.setData(_all);
    } else {
      final filtered = _all.where((s) {
        final inName = s.siteName.toLowerCase().contains(q);
        final inAddr = s.siteAddress.blockNo.toLowerCase().contains(q);
        return inName || inAddr;
      }).toList();
      _source.setData(filtered);
    }
  }

  @override
  Widget build(BuildContext context) {
    final siteAsync = ref.watch(getSiteListNotifier(Helper.userId));

    final themeText = GoogleFonts.inter;

    return siteAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Failed to load sites: $e')),
      data: (sitedata) {
        final List<SiteModel> loaded = sitedata is List<SiteModel>
            ? sitedata
            : (sitedata as List).map((x) => x is SiteModel ? x : SiteModel.fromJson(Map<String, dynamic>.from(x))).toList();

        _all = loaded;
        _applyFilter();

        return Card(
          clipBehavior: Clip.antiAlias,
          elevation: 0.6,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 280,
                      child: TextField(
                        controller: _search,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search management_Screens',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    // requires: import 'dart:math' as math;
                    const minWidth = 1000.0; // table min width before H-scroll kicks in
                    final tableWidth = math.max(minWidth, constraints.maxWidth);

                    return Scrollbar(
                      thumbVisibility: true,
                      notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: tableWidth,                  // finite width
                          height: constraints.maxHeight,      // bounded height
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              dataTableTheme: DataTableThemeData(
                                headingRowColor: WidgetStateProperty.all(const Color(0xFF52596C)), // ✅ MaterialStateProperty
                                headingTextStyle: themeText(
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                  fontSize: 12.5,
                                ),
                                dataTextStyle: themeText(fontSize: 13, color: const Color(0xFF0F172A)),
                              ),
                            ),
                            child: SingleChildScrollView(
                              child: PaginatedDataTable(
                                headingRowHeight: 40,
                                dataRowMinHeight: 48,
                                dataRowMaxHeight: 56,
                                columnSpacing: 80,
                                horizontalMargin: 16,
                                showCheckboxColumn: false,
                                columns: const [
                                  DataColumn(label: Text('Site Name',  style: TextStyle(color: Colors.white))),
                                  DataColumn(label: Text('Address',    style: TextStyle(color: Colors.white))),
                                  DataColumn(label: Text("Rooms & Devices Count", style: TextStyle(color: Colors.white))),
                                  DataColumn(label: Text('Status',     style: TextStyle(color: Colors.white))),
                                  DataColumn(label: Text('Actions',    style: TextStyle(color: Colors.white))),
                                ],
                                source: _source,
                                rowsPerPage: _rowsPerPage,                    // ✅ always 5/10/20
                                availableRowsPerPage: _availableRows,         // ✅ provide options
                                onRowsPerPageChanged: (v) {
                                  if (v != null) setState(() => _rowsPerPage = v);
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              )

            ],
          ),
        );
      },
    );
  }
}

///Room

class _RoomsDataSource extends DataTableSource {
  _RoomsDataSource(this._data);
  List<RoomModel> _data;

  void setData(List<RoomModel> data) {
    _data = data;
    notifyListeners();
  }

  TextStyle get _cellStyle => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.black87,
  );

  @override
  DataRow? getRow(int index) {
    if (index < 0 || index >= _data.length) return null;
    final r = _data[index];

    return DataRow.byIndex(
      index: index,
      color: MaterialStateProperty.resolveWith<Color?>((states) => index.isEven ? const Color(0xFFFFFFFF) : const Color(0xFFFAFAFA),),
      cells: [
        // S.No
        DataCell(Row(
          children: [
            Center(child: Text('${index + 1}', style: _cellStyle)),
          ],
        )),

        // Device + Name
        // Room Name (with avatar)
        DataCell(Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundImage: r.imageUrl.isNotEmpty ? NetworkImage(r.imageUrl) : null,
              child: r.imageUrl.isEmpty ? Text(r.imageUrl, style: const TextStyle(fontSize: 12)) : null,
            ),
            const SizedBox(width: 30),
            Text(r.roomName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12,color: Colors.black87)),
          ],
        )),

        DataCell(Row(
          children: [
            Center(
              child: Text(r.siteName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12,color: Colors.black87)),
            ),
          ],
        )),

        // Counts
        DataCell(Row(
          children: [
            Center(
              child: Wrap(
                spacing: 8,
                children: [
                  _badgeBlue("Device's : ${r.deviceCount}"),
                ],
              ),
            ),
          ],
        )),

        DataCell(Row(
          children: [
            Center(
              child: Text(r.createdDate.toString(),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
            ),
          ],
        )),

        // Status
        DataCell(Row(
          children: [
            Center(
              child: Chip(
                labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                label: Text(r.isActive ? 'Active' : 'Inactive', style: const TextStyle(fontSize: 12)),
                side: BorderSide.none,
                backgroundColor: r.isActive ? Colors.green.shade50 : Colors.red.shade50,
                labelStyle: TextStyle(color: r.isActive ? Colors.green : Colors.red),
              ),
            ),
          ],
        )),

        // Actions
        DataCell(Center(
          child: _HoverScale(
            child: IconButton(
              onPressed: () {
                // TODO: navigate to room detail using r.roomId / r.siteId
              },
              icon: const Icon(Icons.chevron_right),
              tooltip: 'Open',
            ),
          ),
        )),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => _data.length;
  @override
  int get selectedRowCount => 0;

  static Widget _badgeBlue(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: const Color(0xFFEAF2FF), borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: const TextStyle(color: Color(0xFF2C62F6), fontSize: 10)),
  );

  static Widget _badgePink(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: const Color(0xFFFFEAEF), borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: const TextStyle(color: Color(0xFFF62C3D), fontSize: 10)),
  );
}

class _RoomsTab extends ConsumerStatefulWidget {
  const _RoomsTab({super.key});
  @override
  ConsumerState<_RoomsTab> createState() => _RoomsTabState();
}

class _RoomsTabState extends ConsumerState<_RoomsTab> {
  final _search = TextEditingController();
  final _source = _RoomsDataSource(const <RoomModel>[]);
  List<RoomModel> _all = const [];

  final ScrollController _vCtrl = ScrollController();
  final ScrollController _hCtrl = ScrollController();
  int _rowsPerPage = 5;

  final List<int> _availableRows = const [5, 10, 20];

  @override
  void initState() {
    super.initState();
    _search.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _search.removeListener(_applyFilter);
    _search.dispose();
    _vCtrl.dispose();
    _hCtrl.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) {
      _source.setData(_all);
    } else {
      final filtered = _all.where((r) {
        final inName = r.roomName.toLowerCase().contains(q);
        return inName;
      }).toList();
      _source.setData(filtered);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomsAsync = ref.watch(getAllRoomNotifier(Helper.userId));
    return roomsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Failed to load rooms: $e')),
      data: (roomData) {
        final List<RoomModel> loaded = roomData is List<RoomModel>
            ? roomData
            : (roomData as List).map((x) => x is RoomModel ? x : RoomModel.fromJson(Map<String, dynamic>.from(x))).toList();

        _all = loaded;
        _applyFilter();

        return Card(
          clipBehavior: Clip.antiAlias,
          elevation: 0.6,
          child: Column(
            children: [
              // Header: search
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 280,
                      child: TextField(
                        controller: _search,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search Room',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),


              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 1200;
                    final mid  = constraints.maxWidth >= 900 && constraints.maxWidth < 1200;
                    final columnSpacing    = wide ? 56.0 : (mid ? 48.0 : 36.0);
                    final horizontalMargin = wide ? 18.0 : 14.0;

                    const minWidth = 1000.0;
                    final tableWidth = math.max(minWidth, constraints.maxWidth);

                    return Scrollbar(
                      controller: _hCtrl,
                      thumbVisibility: true,
                      notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                      child: SingleChildScrollView(
                        controller: _hCtrl,
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: tableWidth,
                          height: constraints.maxHeight, // bounded height
                          child: DataTableTheme(
                            data: DataTableThemeData(
                              headingRowColor: WidgetStateProperty.all(const Color(0xFF52596C)),
                              headingTextStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                              dataTextStyle: const TextStyle(fontSize: 12, color: Colors.black87),
                              dividerThickness: 0.5,
                            ),
                            child: SingleChildScrollView(
                              child: PaginatedDataTable(
                                //key: ValueKey('rooms_pdt_${_source.rowCount}_$_rowsPerPage'),
                                //header: const SizedBox.shrink(),
                                headingRowHeight: 40,
                                dataRowMinHeight: 48,
                                dataRowMaxHeight: 56,
                                columnSpacing: columnSpacing,
                                horizontalMargin: horizontalMargin,
                                showCheckboxColumn: false,
                                // ✅ 6 columns to match your 6 cells
                                columns: const [
                                  DataColumn(label: Center(child: Text('S.No'))),
                                  DataColumn(label: Align(alignment: Alignment.centerLeft, child: Text('Room'))),
                                  DataColumn(label: Align(alignment: Alignment.centerLeft, child: Text('Site'))),
                                  DataColumn(label: Center(child: Text('Device Count'))),
                                  DataColumn(label: Center(child: Text('Created'))),
                                  DataColumn(label: Center(child: Text('Status'))),
                                  DataColumn(label: Center(child: Text('Actions'))),
                                ],
                                source: _source,
                                // ✅ Always use one of the allowed values
                                rowsPerPage: _rowsPerPage,
                                availableRowsPerPage: _availableRows,
                                onRowsPerPageChanged: (v) {
                                  if (v != null) setState(() => _rowsPerPage = v);
                                },
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),


        // Table
              /*Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: PaginatedDataTable(
                      headingRowColor: WidgetStateProperty.all(const Color(0xFF0D2A59)),
                      headingRowHeight: 46,
                      dataRowMinHeight: 48,
                      dataRowMaxHeight: 56,
                      header: const SizedBox.shrink(),
                      columnSpacing: 160,
                      horizontalMargin: 16,
                      columns: const [
                        DataColumn(
                          label: Text('Room Name',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        DataColumn(
                          label: Text("Devices Count",
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        DataColumn(
                          label: Text('Created',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        DataColumn(
                          label: Text('Status',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                        DataColumn(
                          label: Text('Actions',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                        ),
                      ],
                      source: _source,
                      rowsPerPage: _source.rowCount == 0 ? 5 : math.max(1, math.min(5, _source.rowCount)),
                    ),
                  ),
                ),
              ),*/
            ],
          ),
        );
      },
    );
  }
}

///Device

class _DeviceDataSource extends DataTableSource {
  _DeviceDataSource(this._data, this.context);

  final BuildContext context;
  List<DeviceData> _data;

  void setData(List<DeviceData> data) {
    _data = data;
    notifyListeners();
  }

  TextStyle get _cellStyle => const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    color: Colors.black87,
  );

  @override
  DataRow? getRow(int index) {

    if (index < 0 || index >= _data.length) return null;

    final d = _data[index];

    Helper.deviceimage = d.img!;

    return DataRow.byIndex(
      index: index,
      color: MaterialStateProperty.resolveWith<Color?>((states) => index.isEven ? const Color(0xFFFFFFFF) : const Color(0xFFFAFAFA),),
      cells: [
        DataCell(Row(
          children: [
            Center(child: Text('${index + 1}', style: _cellStyle)),
          ],
        )),
        DataCell(
          SizedBox(
            width: 150,
            child: Row(
              children: [
                if ((d.img ?? '').isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      d.img!,
                      width: 30,
                      height: 30,
                      fit: BoxFit.cover,
                    ),
                  )
                else const Icon(Icons.devices, size: 28, color: Colors.black54),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    d.deviceName ?? '-',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        DataCell(Row(
          children: [
            Center(
              child: Wrap(spacing: 8, children: [
                 Text("${d.siteName!} - ${d.roomName!}",style: const TextStyle(
                   fontSize: 12,
                   fontWeight: FontWeight.w700,
                   color: Colors.black87,
                 )),
              ]
            )),
          ],
        )),
        DataCell(Row(
          children: [
            Center(child: Text(d.macId ?? '-', style: _cellStyle)),
          ],
        )),
        DataCell(Row(
          children: [
            Center(child: Text(d.productName ?? '-', style: _cellStyle)),
          ],
        )),
        DataCell(
          Center(
            child: _badge(
              d.isLive == true ? 'Online' : 'Offline',
              d.isLive == true ? Colors.green : Colors.redAccent,
            ),
          ),
        ),
        DataCell(
          Center(
            child: IconButton(
              onPressed: () {
                if (d.deviceId != null) {
                  Helper.currentDevId = d.deviceId!;
                }
                Helper.currentMacId = d.macId!;
                Helper.deviceimage = d.img ?? '';
                Helper.Edgeid = d.edgeId ?? '';

                showDeviceDetailsDialog(context);
              },
              icon: const Icon(Icons.chevron_right),
              tooltip: 'Open',
            ),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => _data.length;
  @override
  int get selectedRowCount => 0;

  static Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(6)),
    child: Text(
      text,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
    ),
  );
}

class DeviceTab extends ConsumerStatefulWidget {
  const DeviceTab({super.key});
  @override
  ConsumerState<DeviceTab> createState() => _DeviceTabState();
}

class _DeviceTabState extends ConsumerState<DeviceTab> {
  final _search = TextEditingController();
  late final _source = _DeviceDataSource(const <DeviceData>[], context);

  // Dual scroll controllers for stable Scrollbars
  final ScrollController _vCtrl = ScrollController();
  final ScrollController _hCtrl = ScrollController();

  List<DeviceData> _all = const [];

  // Keep rowsPerPage in state for PaginatedDataTable
  int _rowsPerPage = 5;
  final List<int> _availableRows = const [5, 10, 20];

  @override
  void initState() {
    super.initState();
    _search.addListener(_applyFilter);
  }

  @override
  void dispose() {
    _search.removeListener(_applyFilter);
    _search.dispose();
    _vCtrl.dispose();
    _hCtrl.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final q = _search.text.trim().toLowerCase();
    if (q.isEmpty) {
      _source.setData(_all);
    } else {
      final filtered = _all.where((d) {
        final inName = (d.deviceName ?? '').toLowerCase().contains(q);
        final inProduct = (d.productName ?? '').toLowerCase().contains(q);
        final inMac = (d.macId ?? '').toLowerCase().contains(q);
        return inName || inProduct || inMac;
      }).toList();
      _source.setData(filtered);
    }
  }

  @override
  Widget build(BuildContext context) {
    final devicesAsync = ref.watch(getAllDevicesByUser(Helper.userId));
    return devicesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Failed to load devices: $e')),
      data: (resp) {
        final loaded = (resp.data ?? const <DeviceData>[]);
        _all = loaded;
        _applyFilter();

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          // ✅ Do NOT stack previous children; only render the current one.
          layoutBuilder: (currentChild, previousChildren) => currentChild ?? const SizedBox.shrink(),
          // simple fade
          transitionBuilder: (child, anim) => FadeTransition(opacity: anim, child: child),
          child: Container(
            key: ValueKey(_source.rowCount),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5E7EB)),
            ),
            child: Column(
              children: [
                // Header + Search
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                  child: Row(
                    children: [
                      const Text(
                        'Devices',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 320,
                        child: TextField(
                          controller: _search,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: 'Search by name, product, or MAC',
                            hintStyle: const TextStyle(color: Colors.black54, fontSize: 13),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 1200;
                      final mid  = constraints.maxWidth >= 900 && constraints.maxWidth < 1200;

                      final columnSpacing     = wide ? 56.0 : (mid ? 48.0 : 36.0);
                      final horizontalMargin  = wide ? 18.0 : 14.0;

                      const minWidth = 1000.0;
                      final tableWidth = math.max(minWidth, constraints.maxWidth);

                      return Scrollbar(
                        controller: _hCtrl,
                        thumbVisibility: false,
                        notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                        child: SingleChildScrollView(
                          dragStartBehavior: DragStartBehavior.start,
                          padding: EdgeInsets.zero,
                          controller: _hCtrl,
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: tableWidth,
                            height: constraints.maxHeight,
                            child: DataTableTheme(
                              data: DataTableThemeData(
                                headingRowColor: WidgetStateProperty.all(const Color(0xFF52596C)),                                headingTextStyle: const TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                                dataTextStyle: const TextStyle(fontSize: 12, color: Colors.black87),
                                dividerThickness: 0.5,
                              ),
                              child: SingleChildScrollView(
                                child: PaginatedDataTable(
                                  //key: ValueKey('pdt_${_source.rowCount}_${_rowsPerPage}'),
                                  //header: const SizedBox.shrink(),
                                  headingRowHeight: 40,
                                  dataRowMinHeight: 44,
                                  dataRowMaxHeight: 44,
                                  columnSpacing: columnSpacing,
                                  horizontalMargin: horizontalMargin,
                                  showCheckboxColumn: false,
                                  columns: const [
                                    DataColumn(label: Center(child: Text('S.No'))),
                                    DataColumn(label: Align(alignment: Alignment.centerLeft, child: Text('Device & Name'))),
                                    DataColumn(label: Align(alignment: Alignment.centerLeft, child: Text('Site & Room'))),
                                    DataColumn(label: Center(child: Text('MAC'))),
                                    DataColumn(label: Center(child: Text('Product'))),
                                    DataColumn(label: Center(child: Text('Status'))),
                                    DataColumn(label: Center(child: Text('Actions'))),
                                  ],
                                  source: _source,
                                  rowsPerPage: _source.rowCount == 0
                                      ? _rowsPerPage
                                      : math.min(_rowsPerPage, math.max(1, _source.rowCount)),
                                  availableRowsPerPage: _availableRows,
                                  onRowsPerPageChanged: (v) {
                                    if (v != null) setState(() => _rowsPerPage = v);
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                )

              ],
            ),
          ),
        );
      },

    );
  }

}

///Device Alert

class _DeviceAlertsSource extends DataTableSource {
  _DeviceAlertsSource(this._data, this.context);
  final BuildContext context;
  List<AlertData> _data;

  void setData(List<AlertData> data) {
    _data = data;
    notifyListeners();
  }

  @override
  DataRow? getRow(int index) {
    if (index < 0 || index >= _data.length) return null;
    final d = _data[index];
    return DataRow.byIndex(
      index: index,
      color: MaterialStateProperty.resolveWith<Color?>((states) => index.isEven ? const Color(0xFFFFFFFF) : const Color(0xFFFAFAFA)),
      cells: [
        DataCell(Center(child: Text("${index + 1}",
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)))),
        DataCell(SizedBox(
          width: 200,
          child: Row(
            children: [
              Expanded(
                child: Text(d.alertName ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)),
              ),
            ],
          ),
        )),

        DataCell(
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: (){
                if(d.priority == "High"){
                  return Colors.green;
                }else if(d.priority == "Low"){
                  return Colors.red.shade200;
                }else if(d.priority == "Normal"){
                  return Colors.orangeAccent.shade200;
                }
              }(), borderRadius: BorderRadius.circular(6)),
              child: Text(
                d.priority,
                style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700),
              ),
            ),
        )
        ),

        //DataCell(Center(child: Text(d.priority ?? '-', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)))),
        DataCell(Center(child: Text(d.type ?? '-', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)))),
        DataCell(Center(child: Text(d.historic ?? '-', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)))),
        DataCell(Center(child: Text(_dateTimeText(d.date, d.time),
            style: const TextStyle(fontSize: 12, color: Colors.black, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis))),
      ],
    );
  }

  static String _dateTimeText(String? d, String? t) {
    final sd = (d ?? '').trim();
    final st = (t ?? '').trim();
    if (sd.isEmpty && st.isEmpty) return '-';
    if (sd.isEmpty) return st;
    if (st.isEmpty) return sd;
    return '$sd-$st';
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => _data.length;
  @override
  int get selectedRowCount => 0;

  static Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(6)),
    child: Text(
      text,
      style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w700),
    ),
  );

}

class DeviceAlerts extends ConsumerStatefulWidget {
  const DeviceAlerts({super.key});
  @override
  ConsumerState<DeviceAlerts> createState() => _DeviceAlertsState();
}

class _DeviceAlertsState extends ConsumerState<DeviceAlerts> {

  final _search = TextEditingController();
  late final _source = _DeviceAlertsSource(const <AlertData>[], context);
  List<AlertData> _all = const [];
  int _rowsPerPage = 10;

  final List<int> _availableRows = const [5, 10, 20];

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
    if (q.isEmpty) {
      _source.setData(_all);
    } else {
      final filtered = _all.where((d) {
        final name = (d.alertName ?? '').toLowerCase();
        final prio = (d.priority ?? '').toLowerCase();
        final type = (d.type ?? '').toLowerCase();
        return name.contains(q) || prio.contains(q) || type.contains(q);
      }).toList();
      _source.setData(filtered);
    }
    setState(() {
      _rowsPerPage = _source.rowCount <= 10 ? _source.rowCount : 10;
    });
  }

  @override
  Widget build(BuildContext context) {

    final devicesAlerts = ref.watch(getDevicesAlertsByUser(Helper.currentMobileNo));

    return devicesAlerts.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Failed to load devices: $e')),
      data: (resp) {
        _all = (resp.data ?? const <AlertData>[]);
        _applyFilter();

        final usePagination = _source.rowCount > 10;
        _rowsPerPage = usePagination ? 10 : _source.rowCount;

        final columns = const [
          DataColumn(label: Center(child: Text('S.No', style: TextStyle(color: Colors.white)))),
          DataColumn(label: Align(alignment: Alignment.centerLeft, child: Text('Alert Name', style: TextStyle(color: Colors.white)))),
          DataColumn(label: Center(child: Text('Priority', style: TextStyle(color: Colors.white)))),
          DataColumn(label: Center(child: Text('Type', style: TextStyle(color: Colors.white)))),
          DataColumn(label: Center(child: Text('Historic', style: TextStyle(color: Colors.white)))),
          DataColumn(label: Center(child: Text('Date & Time', style: TextStyle(color: Colors.white)))),
        ];

        return Card(
          clipBehavior: Clip.antiAlias,
          elevation: 0.6,
          child: Column(
            children: [
              // Header: search
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 250,
                      child: TextField(
                        controller: _search,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search Device',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const minWidth = 1000.0;
                    final tableWidth = math.max(minWidth, constraints.maxWidth);

                    final table = usePagination ? _buildPaginatedTable(columns) : _buildPlainTable(columns);

                    return Scrollbar(
                      thumbVisibility: true,
                      notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: tableWidth,
                          height: constraints.maxHeight,
                          child: DataTableTheme(
                            data: DataTableThemeData(
                              headingRowColor: WidgetStateProperty.all(const Color(0xFF52596C)),
                              headingRowHeight: 40,
                              dataRowMinHeight: 44,
                              dataRowMaxHeight: 44,
                              headingTextStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                              dataTextStyle: const TextStyle(fontSize: 12),
                              dividerThickness: 0.5,
                            ),
                            child: table,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              )

             /* // Table
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1200),
                    child: DataTableTheme(
                      data: DataTableThemeData(
                        headingRowColor: WidgetStateProperty.all(const Color(0xFFF7F9FC)),
                        headingTextStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                        dataTextStyle: const TextStyle(fontSize: 12),
                        dividerThickness: 0.5,
                      ),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 300),
                        child: usePagination ? _buildPaginatedTable(columns) : _buildPlainTable(columns),
                      ),
                    ),
                  ),
                ),
              ),*/
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlainTable(List<DataColumn> columns) {
    return DataTable(
      headingRowColor: WidgetStateProperty.all(const Color(0xAA555555)),
      headingRowHeight: 40,
      dataRowMinHeight: 44,
      dataRowMaxHeight: 44,
      columnSpacing: 100,
      horizontalMargin: 16,
      columns: columns,
      rows: List<DataRow>.generate(_source.rowCount, (i) => _source.getRow(i)!),
    );
  }

  Widget _buildPaginatedTable(List<DataColumn> columns) {
    // ensure rowsPerPage is one of the available options
    if (!_availableRows.contains(_rowsPerPage)) {
      _rowsPerPage = _availableRows.first;
    }

    return SingleChildScrollView(
      child: PaginatedDataTable(
        //key: ValueKey('alerts_pdt_${_source.rowCount}_$_rowsPerPage'),
        //header: const SizedBox.shrink(),
        headingRowColor: WidgetStateProperty.all(const Color(0xFF52596C)),
        headingRowHeight: 40,
        dataRowMinHeight: 44,
        dataRowMaxHeight: 44,
        columnSpacing: 100,
        horizontalMargin: 16,
        showCheckboxColumn: false,
        columns: columns,
        source: _source,
        rowsPerPage: _rowsPerPage,               // ✅ always one of _availableRows
        availableRowsPerPage: _availableRows,
        onRowsPerPageChanged: (v) {
          if (v != null) setState(() => _rowsPerPage = v);
        },
      ),
    );
  }

}

///Device Event

class _DeviceEventsSource extends DataTableSource {
  _DeviceEventsSource(this._data, this.context);
  final BuildContext context;
  List<EventData> _data;

  void setData(List<EventData> data) {
    _data = data;
    notifyListeners();
  }

  @override
  DataRow? getRow(int index) {
    if (index < 0 || index >= _data.length) return null;
    final d = _data[index];
    return DataRow.byIndex(
      index: index,
      color: MaterialStateProperty.resolveWith<Color?>((states) => index.isEven ? const Color(0xFFFFFFFF) : const Color(0xFFFAFAFA)),
      cells: [
        DataCell(Row(children: [Center(child: Text("${index + 1}",
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)))])),
        DataCell(SizedBox(
          width: 200,
          child: Row(
            children: [
              Expanded(
                child: Text(d.eventName ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)),
              ),
            ],
          ),
        )),
        DataCell(Row(children: [Center(child: Text(d.remarks ?? '-', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black)))])),
        DataCell(Row(children: [Center(child: Text(_dateTimeText(d.eventDate),
            style: const TextStyle(fontSize: 12, color: Colors.black, fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis))])),
      ],
    );
  }

  static String _dateTimeText(String? d) {
    final sd = (d ?? '').trim();
    if (sd.isEmpty) return '-';
    return sd;
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => _data.length;
  @override
  int get selectedRowCount => 0;

  static Widget _badgeBlue(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
        color: text == "Online" ? Colors.green.shade100 : Colors.redAccent.shade100,
        borderRadius: BorderRadius.circular(6)),
    child: Text(text, style: TextStyle(color: text == "Online" ? Colors.green : Colors.redAccent, fontSize: 10)),
  );
}

class DeviceEvents extends ConsumerStatefulWidget {
  const DeviceEvents({super.key});
  @override
  ConsumerState<DeviceEvents> createState() => _DeviceEventsState();
}

class _DeviceEventsState extends ConsumerState<DeviceEvents> {
  final _search = TextEditingController();
  late final _source = _DeviceEventsSource(const <EventData>[], context);
  List<EventData> _all = const [];
  int _rowsPerPage = 10;

  final List<int> _availableRows = const [5, 10, 20];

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
    if (q.isEmpty) {
      _source.setData(_all);
    } else {
      final filtered = _all.where((d) {
        final name = (d.eventName ?? '').toLowerCase();
        return name.contains(q);
      }).toList();
      _source.setData(filtered);
    }
    setState(() {
      _rowsPerPage = _source.rowCount <= 10 ? _source.rowCount : 10;
    });
  }

  @override
  Widget build(BuildContext context) {
    final devicesAlerts = ref.watch(getDevicesEventsByUser(Helper.currentMobileNo));

    return devicesAlerts.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Failed to load devices: $e')),
      data: (resp) {
        _all = (resp.data ?? const <EventData>[]);
        _applyFilter();

        final usePagination = _source.rowCount > 10;
        _rowsPerPage = usePagination ? 10 : _source.rowCount;

        final columns = const [
          DataColumn(label: Center(child: Text('S.No', style: TextStyle(color: Colors.white)))),
          DataColumn(label: Align(alignment: Alignment.centerLeft, child: Text('Event Name', style: TextStyle(color: Colors.white)))),
          DataColumn(label: Center(child: Text('Remarks', style: TextStyle(color: Colors.white)))),
          DataColumn(label: Center(child: Text('Date & Time', style: TextStyle(color: Colors.white)))),
        ];

        return Card(
          clipBehavior: Clip.antiAlias,
          elevation: 0.6,
          child: Column(
            children: [
              // Header: search
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 250,
                      child: TextField(
                        controller: _search,
                        decoration: const InputDecoration(
                          prefixIcon: Icon(Icons.search),
                          hintText: 'Search Device',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Table
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    const minWidth = 1000.0; // table can be wider than viewport
                    final tableWidth = math.max(minWidth, constraints.maxWidth);

                    final table = usePagination
                        ? _buildPaginatedTable(columns)
                        : _buildPlainTable(columns);

                    return Scrollbar(
                      thumbVisibility: true,
                      notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: SizedBox(
                          width: tableWidth,
                          height: constraints.maxHeight,
                          child: DataTableTheme(
                            data: DataTableThemeData(
                              headingRowColor: WidgetStateProperty.all(const Color(0xFF52596C)),
                              headingTextStyle: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF111827)),
                              dataTextStyle: const TextStyle(fontSize: 12),
                              dividerThickness: 0.5,
                            ),
                            child: table,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPlainTable(List<DataColumn> columns) {
    return DataTable(
      headingRowColor: WidgetStateProperty.all(const Color(0xAA555555)),
      headingRowHeight: 40,
      dataRowMinHeight: 44,
      dataRowMaxHeight: 44,
      columnSpacing: 100,
      horizontalMargin: 16,
      columns: columns, // you have 5 → keep 5 cells in each row
      rows: List<DataRow>.generate(_source.rowCount, (i) => _source.getRow(i)!),
    );
  }

  Widget _buildPaginatedTable(List<DataColumn> columns) {
    // ✅ ensure rowsPerPage is valid
    if (!_availableRows.contains(_rowsPerPage)) {
      _rowsPerPage = _availableRows.first; // 10
    }

    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: PaginatedDataTable(
        //key: ValueKey('events_pdt_${_source.rowCount}_$_rowsPerPage'),
        //header: const SizedBox.shrink(),
        headingRowColor: WidgetStateProperty.all(const Color(0xFF52596C)),
        headingRowHeight: 40,
        dataRowMinHeight: 44,
        dataRowMaxHeight: 44,
        columnSpacing: 70,
        horizontalMargin: 16,
        showCheckboxColumn: false,
        columns: columns,
        source: _source,
        rowsPerPage: _rowsPerPage,                // ✅ always 10/20/50
        availableRowsPerPage: _availableRows,
        onRowsPerPageChanged: (v) {
          if (v != null) setState(() => _rowsPerPage = v);
        },
      ),
    );
  }

}

///Device Detail Popup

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
            insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1280,
                maxHeight: 860,
                minWidth: 600,
                minHeight: 480,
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

  Map<String, dynamic> _safeDecodeMap(dynamic v) {
    if (v is Map<String, dynamic>) return v;
    if (v is String && v.trim().isNotEmpty) {
      final d = jsonDecode(v);
      if (d is Map<String, dynamic>) return d.cast<String, dynamic>();
    }
    return {};
  }

  Map<String, dynamic> _asMap(dynamic v) => (v is Map<String, dynamic>) ? v : {};
  List _asList(dynamic v) => (v is List) ? v : const [];
  String _asString(dynamic v, {String fallback = ''}) =>
      (v?.toString().trim().isEmpty ?? true) ? fallback : v.toString().trim();
  bool _asBool(dynamic v) {
    if (v is bool) return v;
    final s = v?.toString().toLowerCase();
    return s == 'true' || s == '1' || s == 'yes';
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
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: const BoxDecoration(
              color: Color(0xFFF7F9FC),
              border: Border(bottom: BorderSide(color: Color(0xFFE5E7EB))),
            ),
            child: Row(
              children: [
                Helper.deviceimage.isNotEmpty
                    ? Image.network(Helper.deviceimage, width: 20, height: 20, fit: BoxFit.cover)
                    : const Icon(Icons.devices_other_outlined, size: 20, color: Color(0xFF1F2937)),
                const SizedBox(width: 10),
                const Text(
                  'Device Details',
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
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: devicesAsync.when(
                  data: (deviceData) {
                    final root = _safeDecodeMap(deviceData);
                    final dData = _asMap(root['Data']);

                    final isLive = _asBool(dData['IsLive']);
                    final deviceName = _asString(dData['DeviceName']);
                    final macId = _asString(dData['MacId']);
                    final serialNo = _asString(dData['SerialNo']);
                    final sensorsList = _asList(dData['Sensors']);

                    final infoCard = _DeviceInfoCard(
                      isLive: isLive,
                      deviceName: deviceName,
                      macId: macId,
                      serialNo: serialNo,
                    );
                    final sensorsCard = _SensorsGridCard(sensorsList: sensorsList);
                    final chartCard = _TrendChartCard();

                    // ✅ FIX: provide controller to Scrollbar AND to SingleChildScrollView
                    return Scrollbar(
                      controller: _vScrollCtrl,
                      thumbVisibility: true,
                      radius: const Radius.circular(8),
                      child: SingleChildScrollView(
                        controller: _vScrollCtrl,
                        padding: EdgeInsets.all(6.w),
                        child: wide
                            ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 4,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _Stag(fade: _fades[0], slide: _slides[0], child: infoCard),
                                  SizedBox(height: 12.h),
                                  _Stag(fade: _fades[1], slide: _slides[1], child: sensorsCard),
                                ],
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              flex: 5,
                              child: _Stag(fade: _fades[2], slide: _slides[2], child: chartCard),
                            ),
                          ],
                        )
                            : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Stag(fade: _fades[0], slide: _slides[0], child: infoCard),
                            SizedBox(height: 12.h),
                            _Stag(fade: _fades[1], slide: _slides[1], child: sensorsCard),
                            SizedBox(height: 12.h),
                            _Stag(fade: _fades[2], slide: _slides[2], child: chartCard),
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

class _DeviceInfoCard extends StatelessWidget {
  const _DeviceInfoCard({
    required this.isLive,
    required this.deviceName,
    required this.macId,
    required this.serialNo,
  });

  final bool isLive;
  final String deviceName;
  final String macId;
  final String serialNo;

  @override
  Widget build(BuildContext context) {
    Widget row(String label, String value) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 140,
              child: Text(label, style: const TextStyle(color: Colors.black54, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: Text(
                value.isEmpty ? '-' : value,
                style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w700),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    final liveChip = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isLive ? Colors.greenAccent : Colors.redAccent,
            boxShadow: [
              BoxShadow(
                color: (isLive ? Colors.greenAccent : Colors.redAccent).withOpacity(0.6),
                blurRadius: 8,
                spreadRadius: 1,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          isLive ? 'Online' : 'Offline',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isLive ? Colors.green : Colors.red),
        ),
      ],
    );

    return _CardShell(
      title: 'Device Information',
      trailing: liveChip,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row('PRODUCT CODE', deviceName),
          row('MAC ID', macId),
          row('SERIAL NO', serialNo),
          row('ACCOUNT NO', serialNo), // replace when you have account no
        ],
      ),
    );
  }
}

class _SensorsGridCard extends StatelessWidget {
  const _SensorsGridCard({required this.sensorsList});
  final List sensorsList;

  @override
  Widget build(BuildContext context) {
    return _CardShell(
      title: 'Sensors',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: sensorsList.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 16,
          mainAxisSpacing: 12,
          childAspectRatio: 1.05,
        ),
        itemBuilder: (context, i) {
          final sMap = (sensorsList[i] is Map<String, dynamic>) ? sensorsList[i] as Map<String, dynamic> : {};
          final compName = (sMap['ComponentName'] ?? 'Sensor').toString();
          final imgUrl = (sMap['Imgs'] ?? '').toString();
          final sensorvalue = (sMap['Imgs'] ?? '').toString();

          return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF0F2F5)),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 3, offset: Offset(0, 1))],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 48,
                  backgroundColor: const Color(0xFFF3F4F6),
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: const Color(0xFFEFF1F5),
                    child: Padding(
                      padding: const EdgeInsets.all(6.0),
                      child: imgUrl.isEmpty
                          ? const Icon(Icons.sensors, size: 28, color: Color(0xFF6B7280))
                          : Image.network(
                        imgUrl,
                        fit: BoxFit.contain,
                        errorBuilder: (_, __, ___) =>
                        const Icon(Icons.broken_image_outlined, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  compName,
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF2A3240)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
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
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error, size: 40.sp, color: Colors.redAccent),
            SizedBox(height: 24.h),
            Text(
              "Something went wrong",
              style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.black87),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 12.h),
            Text(
              "Please try again later or check your internet connection.",
              style: TextStyle(fontSize: 12.sp, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 22.h),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey,
                padding: EdgeInsets.symmetric(horizontal: 36.w, vertical: 12.h),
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

Future<void> showLogoutDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text("Confirm Logout"),
      content: const Text("Are you sure you want to log out?"),
      actions: [
        TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text("Cancel")),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => _onLogout(context),
          child: const Text("Logout"),
        ),
      ],
    ),
  );

  if (result == true) {
    Navigator.of(context).pushReplacementNamed('/login');
  }
}

Future<void> _onLogout(BuildContext context) async {
  final pref = await SharedPreferences.getInstance();
  await pref.clear();

  Helper.userId = "";
  Helper.Imagecustomerid = "";
  Helper.profileImage = "";
  Helper.userName = "";
  Helper.userType = "";

  Navigator.of(context).pushNamedAndRemoveUntil(Routes.signUp, (route) => false);
}

class _InsetDrawer extends StatelessWidget {
  const _InsetDrawer({
    required this.child,
    this.width = 300,
    this.topBottomInset = 16,
    this.sideInset = 12,
  });

  final Widget child;
  final double width;
  final double topBottomInset;
  final double sideInset;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      // keep the Drawer chrome/scrim but make its background transparent
      backgroundColor: Colors.transparent,
      elevation: 0,
      width: width,
      child: SafeArea(
        child: Padding(
          // this padding makes the drawer shorter & inset from edges
          padding: EdgeInsets.symmetric(
            vertical: topBottomInset,
            horizontal: sideInset,
          ),
          child: Material(
            color: Colors.white,
            elevation: 14, // strong elevation so it "floats" over F8FAFC
            borderRadius: BorderRadius.circular(16),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        ),
      ),
    );
  }
}