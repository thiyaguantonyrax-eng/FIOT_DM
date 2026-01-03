// SystemIntegratorShell - sys (with cus-style theme & drawer, purple brand)
// Ported from cus theme/drawer patterns while preserving sys flows.

import 'package:fiotplatform_web/Models/systemIntegrator/system_Integrator_Model.dart';
import 'package:fiotplatform_web/Presentation/Dashboard/customerProfileView.dart';
import 'package:fiotplatform_web/Presentation/System_Integrator/product_buy_screen.dart';
import 'package:fiotplatform_web/Presentation/System_Integrator/subscription_View.dart';
import 'package:fiotplatform_web/Presentation/System_Integrator/syatem_Integrator_Dashboard.dart';
import 'package:fiotplatform_web/Presentation/System_Integrator/systemIntegrator_Cart_List.dart';
import 'package:fiotplatform_web/Presentation/System_Integrator/systemIntegrator_Report.dart';
import 'package:fiotplatform_web/Presentation/System_Integrator/system_IntegratotById.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuple/tuple.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter/gestures.dart';

import 'dart:math' as math;

import '../../Helper/Route_Helper.dart';
import '../../Helper/helper.dart';
import '../../Models/rolebyuser.dart';
import '../../Riverpod/Admin/admin_Dashboard_Notifier.dart';
import '../../Riverpod/dashboard_notifier.dart'; // for table min width

class SystemIntegratorShell extends ConsumerStatefulWidget {
  const SystemIntegratorShell({super.key});
  @override
  ConsumerState<SystemIntegratorShell> createState() => _SystemIntegratorShellState();
}

class _SystemIntegratorShellState extends ConsumerState<SystemIntegratorShell> {
  final List<IntegratorData> _all = const [];
  int _rowsPerPage = 5;
  final List<int> _availableRows = const [5, 10, 20];

  int _selectedMenu = 0;
  bool _showSidebarOnMobile = false;

  final _search = TextEditingController();
  late _UserDataSource _source;

  @override
  void initState() {
    super.initState();
    _source = _UserDataSource([], context); // start empty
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
        final name = (d.integratorName ?? '').toLowerCase();
        final mobile = (d.mobileNo ?? '').toLowerCase();
        final email = (d.emailId ?? '').toLowerCase();
        return name.contains(q) || mobile.contains(q) || email.contains(q);
      }).toList();
      _source.setData(filtered);
    }
    setState(() {
      _rowsPerPage = _source.rowCount <= 10 ? _source.rowCount : 10;
    });
  }

  @override
  Widget build(BuildContext context) {

    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1100;

    final theme = _buildTheme(); // cus-style Theme with purple brand
    return Theme(
      data: theme,
      child: Builder(
        builder: (context) {
          final width = MediaQuery.sizeOf(context).width;
          final isLg = width >= 1024; // desktop-ish
          final showDrawer = !isLg;

          print("Engineer ==> ${Helper.Engineerid}");

          final getAdminData = ref.watch(
            getAdminDashboardData(Tuple2(int.parse(Helper.Engineerid), Helper.role)),
          );

          return Scaffold(
            backgroundColor: Colors.white,
            drawer: isDesktop
                ? null
                : Drawer(
              elevation: 0,
              shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero),
              child: SafeArea(
                child: _Sidebar(
                  selectedRoute: _selectedMenu,
                  onSelect: (i) {
                    setState(() => _selectedMenu = i);
                    Navigator.of(context).pop(); // close drawer
                  },
                ),
              ),
            ),
            body: SafeArea(
              child: getAdminData.when(
                data: (data) {
                  return AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Row(
                      key: ValueKey(Helper.roomId),
                      children: [
                        if (isDesktop) ...[
                          SizedBox(
                            width: 250,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: _Sidebar(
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

                                  () {
                                if (_selectedMenu == 0) {
                                  return Expanded(child: SystemIntegratorDashboard(dashboard: data));
                                } else if (_selectedMenu == 1) {
                                  return const Expanded(child: SystemIntegratorWebUI1());
                                } else if (_selectedMenu == 2) {
                                  return const Expanded(child: SubcriptionView());
                                } else if (_selectedMenu == 3) {
                                  return Expanded(child: ProductCatalogView());
                                } else if(_selectedMenu == 4) {
                                  return Expanded(child: SyatemIntegCartListScreen());
                                }else if (_selectedMenu == 5) {
                                  return Expanded(child: SystemIntegratorShareReport());
                                } else {
                                  return const SizedBox();
                                }
                              }(),

                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
                error: (err, st) {
                  debugPrint('Dashboard error: $err\n$st');
                  return const Center(child: Text('Failed to load users'));
                },
                loading: () => const Center(child: CircularProgressIndicator()),
              ),
            ),
          );
        },
      ),
    );
  }

  ThemeData _buildTheme() {
    const seed = Color(0xFF6366F1); // purple
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.light),
      scaffoldBackgroundColor: Colors.white,
    );

    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        displayLarge: base.textTheme.displayLarge?.copyWith(fontWeight: FontWeight.w700),
        titleMedium: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(height: 1.35),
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
      dataTableTheme: const DataTableThemeData(
        headingRowColor: WidgetStatePropertyAll(Color(0xFF52596C)),
        dividerThickness: 0.6,
      ),
    );
  }

  void _onSelect(int i) => setState(() => _selectedMenu = i);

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
                  '${Helper.userName} · System Integrator',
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
            style: FilledButton.styleFrom(backgroundColor: Color(0xFF6366F1)),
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
  const _RunningTextBanner({super.key, required this.text, this.speed = 40});
  @override
  State<_RunningTextBanner> createState() => _RunningTextBannerState();
}

class _RunningTextBannerState extends State<_RunningTextBanner> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  double _textWidth = 0;

  @override
  void initState() {
    super.initState();
    _controller =
    AnimationController(vsync: this, duration: const Duration(seconds: 1))
      ..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (_, __) {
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
  }

  Widget _buildText(TextTheme t) {
    final painter = TextPainter(
      text: TextSpan(
        text: widget.text,
        style: t.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: Colors.white,
          fontSize: 18,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    _textWidth = painter.width;
    return Text(
      widget.text,
      style: t.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        letterSpacing: 1.2,
        color: Colors.white,
        fontSize: 18,
      ),
    );
  }
}

class _SideItem {
  final String label;
  final IconData icon;
  final int? route;
  final int? badge;
  final bool isSection;

  const _SideItem(
      this.label,
      this.icon, {
        this.route,
        this.badge,
      }) : isSection = false;

  const _SideItem.section(this.label)
      : icon = Icons.circle,
        route = null,
        badge = null,
        isSection = true;
}

/*class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selectedRoute,
    required this.onSelect,
  });

  final int selectedRoute;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final items = <_SideItem>[
      const _SideItem.section('Main'),
      const _SideItem('Dashboard', Icons.dashboard_outlined, route: 0, badge: 0),
      const _SideItem.section('Management'),
      const _SideItem('Clients', Icons.hub_outlined, route: 1),
      const _SideItem('Subscriptions', Icons.workspace_premium_outlined, route: 2),
      const _SideItem('Products', Icons.production_quantity_limits, route: 3),
      const _SideItem('My Carts', Icons.add_shopping_cart, route: 4),
      const _SideItem('Reports', Icons.report_outlined, route: 5),
    ];

    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: 260.w,
        maxWidth: 300.w,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFDDE3FF)),
          borderRadius: BorderRadius.circular(8.r),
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
            SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}*/

class _Sidebar extends StatelessWidget {
  const _Sidebar({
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
      const _SideItem.section('Main'),
      const _SideItem('Dashboard', Icons.dashboard_outlined, route: 0, badge: 0),
      const _SideItem.section('Management'),
      const _SideItem('Clients', Icons.hub_outlined, route: 1),
      const _SideItem('Subscriptions', Icons.workspace_premium_outlined, route: 2),
      const _SideItem('Products', Icons.production_quantity_limits, route: 3),
      const _SideItem('My Carts', Icons.add_shopping_cart, route: 4),
      const _SideItem('Reports', Icons.report_outlined, route: 5),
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

const Map<String, Color> kSidebarIconColors = {
  'Dashboard': Color(0xFFD0E8FA),        // Light Blue
  'Clients': Color(0xFFD2F1D4),         // Light Green
  'Subscriptions': Color(0xFFF2D5F6),// Light Purple
  'Products': Color(0xFFF4E7CE),          // Light Orange
  'My Carts': Color(0xFFCAF0F4),        // Light Aqua
  'Reports': Color(0xFFF3C7CA),          // Light Pink
};

Map<String, Color> kSidebarIconColors1 = {
  'Dashboard': Color(0xFF68A7E8),        // Light Blue
  'Clients': Color(0xFF71E378),         // Light Green
  'Subscriptions': Color(0xFFDD72E4),// Light Purple
  'Products': Color(0xFFDDB06D),          // Light Orange
  'My Carts': Color(0xFF6ACFD8),        // Light Aqua
  'Reports': Color(0xFFD8637A),          // Light Pink
};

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
                ? Border.all(color: const Color(0xFFE0E7FF), width: 1)
                : Border.all(color: Colors.transparent),
          ),
          child: Row(
            children: [
              // Icon bubble
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: selected
                      ? const Color(0xFF8B5CF6).withOpacity(0.18)
                      : baseColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  item.icon,
                  size: 20,
                  color: selected
                      ? const Color(0xFF8B5CF6)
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

class ClientRowData {
  final String integratorName;
  final ClientData client;
  ClientRowData({required this.integratorName, required this.client});
}

class _UserDataSource extends DataTableSource {
  _UserDataSource(List<IntegratorData> data, this.context) {
    _flattenData(data);
  }

  final BuildContext context;
  List<ClientRowData> _flatData = [];

  void _flattenData(List<IntegratorData> data) {
    _flatData.clear();
    for (var integrator in data) {
      if (integrator.clients.isNotEmpty) {
        for (var client in integrator.clients) {
          _flatData.add(ClientRowData(
            integratorName: integrator.integratorName ?? 'N/A',
            client: client,
          ));
        }
      } else {
        _flatData.add(ClientRowData(
          integratorName: integrator.integratorName ?? 'N/A',
          client: ClientData(
            userId: 0,
            userName: 'N/A',
            password: '-',
            mobileNo: '-',
            emailId: '-',
            isActive: true,
            isOtpSent: true,
            imageUrl: '',
            groups: [],
            mobileKey: '',
            mobileModel: '',
          ),
        ));
      }
    }
  }

  void setData(List<IntegratorData> data) {
    _flattenData(data);
    notifyListeners();
  }

  @override
  DataRow? getRow(int index) {
    if (index < 0 || index >= _flatData.length) return null;
    final row = _flatData[index];
    return DataRow(cells: [
      DataCell(Text(
        '${index + 1}',
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      )),
      DataCell(Text(
        row.integratorName,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      )),
      DataCell(Text(
        row.client.userName,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      )),
      DataCell(Text(row.client.password, style: const TextStyle(fontSize: 12))),
      DataCell(Text(row.client.mobileNo, style: const TextStyle(fontSize: 12))),
      DataCell(Text(row.client.emailId, style: const TextStyle(fontSize: 12))),
      DataCell(IconButton(
        onPressed: row.client.userId != 0
            ? () {
          Helper.userId = row.client.userId.toString();
          Navigator.pushNamed(context, Routes.dashboard);
        }
            : null,
        icon: const Icon(Icons.chevron_right),
      )),
    ]);
  }

  @override
  bool get isRowCountApproximate => false;
  @override
  int get rowCount => _flatData.length;
  @override
  int get selectedRowCount => 0;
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
