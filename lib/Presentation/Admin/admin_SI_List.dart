import 'dart:async'; // for Timer
import 'package:fiotplatform_web/Models/systemIntegrator/system_Integrator_Model.dart';
import 'package:fiotplatform_web/Presentation/Admin/subscription_View.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuple/tuple.dart';
import '../../Helper/Route_Helper.dart';
import '../../Helper/animated_Loading.dart';
import '../../Helper/helper.dart';
import '../../Models/Admin/admin_Dashboard_Model.dart';
import '../../Models/rolebyuser.dart';
import '../../Riverpod/Admin/admin_Dashboard_Notifier.dart';
import '../Engineer/footer.dart';
import '../Engineer/header.dart';
import 'Admin_Vendor_List.dart';
import 'admin_Dashboard.dart';
import 'admin_Reports.dart';
import 'admin_System_Integrator.dart';
import 'all_Device_List.dart';
import 'customer_Lists.dart';
import 'engineer_List.dart';

class _Blue {
  static const Color primary = Color(0xFF0EA5E9); // Sky-500
  static const Color light = Color(0xFF38BDF8); // Sky-400
}

const Color _sidebarBg = Color(0xFF18182c);
const Color _lineSoft = Color(0xFFE5E7EB);

const int kAdminRouteDashboard = 0;
const int kAdminRouteEngineer = 1;
const int kAdminRouteSystemIntegrator = 2;
const int kAdminRouteVendors = 3;
const int kAdminRouteCustomers = 4;
const int kAdminRouteDevices = 5;
const int kAdminRouteSubscription = 6;
const int kAdminRouteReports = 7;

class AdminSystemIntegratorList extends ConsumerStatefulWidget {
  const AdminSystemIntegratorList({super.key});

  @override
  ConsumerState<AdminSystemIntegratorList> createState() =>
      _AdminSystemIntegratorListState();
}

class _AdminSystemIntegratorListState extends ConsumerState<AdminSystemIntegratorList> {

  final List<IntegratorData> _all = const [];
  int _rowsPerPage = 5;
  final _search = TextEditingController();
  late _UserDataSource _source;

  RoleBasedDashboardResponse? adminData;

  bool _collapsed = true;
  int _selectedMenu = kAdminRouteDashboard;

  @override
  void initState() {
    super.initState();
    _source = _UserDataSource([], context);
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

    // Auto-collapse for mid widths (same behavior like your 2nd code)
    final autoCollapse = width >= 1024 && width < 1400;
    final showMini = _collapsed || autoCollapse;

    final getAdminData = ref.watch(
      getAdminDashboardData(
        Tuple2(int.parse(Helper.Engineerid), Helper.role),
      ),
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: getAdminData.when(
          data: (data) {
            adminData = data;

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Row(
                key: ValueKey('${Helper.roomId}-$showMini'),
                children: [
                  // ✅ NEW SIDEBAR UI (LIKE YOUR 2nd CODE)
                  AdminSidebarV2(
                    selectedRoute: _selectedMenu,
                    collapsed: showMini,
                    onToggleCollapse: () =>
                        setState(() => _collapsed = !_collapsed),
                    onSelect: (route) => setState(() => _selectedMenu = route),
                  ),
                  const VerticalDivider(width: 1, color: _lineSoft),

                  Expanded(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                          child: Row(
                            children: [
                              Expanded(child: WebHeader()),
                            ],
                          ),
                        ),
                        Expanded(child: _contentFor(_selectedMenu)),
                        if (isDesktop) ...[
                          const WebFooter(),
                        ]
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
          error: (err, st) {
            debugPrint('Dashboard error: $err\n$st');
            return const Center(child: Text('Failed to load data'));
          },
          loading: () => Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Center(child: LoadingHelperload.loaderWidget()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _contentFor(int route) {
    switch (route) {
      case kAdminRouteDashboard:
        return AdminDashboardShell(dashboard: adminData!);
      case kAdminRouteEngineer:
        return const AdminEngineerTableWeb();
      case kAdminRouteSystemIntegrator:
        return const AdminSystemIntegrator();
      case kAdminRouteVendors:
        return const AdminVendorTableWeb();
      case kAdminRouteCustomers:
        return const AdminUserTableWeb();
      case kAdminRouteDevices:
        return const AdminEdgeDevicesTableWeb();
      case kAdminRouteSubscription:
        return const SubcriptionViewAll();
      case kAdminRouteReports:
        return const AdminReports();
      default:
        return const SizedBox.shrink();
    }
  }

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
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text(
            "Cancel",
            style: TextStyle(color: Colors.black),
          ),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF38BDF8)),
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

class AdminSidebarV2 extends StatefulWidget {
  final int selectedRoute;
  final ValueChanged<int> onSelect;
  final bool collapsed;
  final VoidCallback? onToggleCollapse;

  const AdminSidebarV2({
    super.key,
    required this.selectedRoute,
    required this.onSelect,
    required this.collapsed,
    this.onToggleCollapse,
  });

  @override
  State<AdminSidebarV2> createState() => _AdminSidebarV2State();
}

class _AdminSidebarV2State extends State<AdminSidebarV2> {
  OverlayEntry? _flyoutEntry;

  // Hover grace
  bool _anchorHovered = false;
  bool _flyoutHovered = false;
  Timer? _closeTimer;

  bool _openUsers = true;

  void _cancelClose() {
    _closeTimer?.cancel();
    _closeTimer = null;
  }

  void _hideFlyout() {
    _cancelClose();
    _flyoutEntry?.remove();
    _flyoutEntry = null;
  }

  void _maybeCloseFlyout() {
    _cancelClose();
    _closeTimer = Timer(const Duration(milliseconds: 150), () {
      if (!_anchorHovered && !_flyoutHovered) _hideFlyout();
    });
  }

  void _showFlyout(BuildContext context, LayerLink link, Widget content,
      {Offset? offset}) {
    _hideFlyout();

    final dx = widget.collapsed ? 72.0 : 240.0;

    final flyout = OverlayEntry(
      builder: (ctx) => Positioned.fill(
        child: Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () {
                  _anchorHovered = false;
                  _flyoutHovered = false;
                  _hideFlyout();
                },
              ),
            ),
            CompositedTransformFollower(
              link: link,
              showWhenUnlinked: false,
              offset: offset ?? Offset(dx + 2, 0),
              child: MouseRegion(
                onEnter: (_) {
                  _flyoutHovered = true;
                  _cancelClose();
                },
                onExit: (_) {
                  _flyoutHovered = false;
                  _maybeCloseFlyout();
                },
                child: _FlyoutCard(child: content),
              ),
            ),
          ],
        ),
      ),
    );

    Overlay.of(context).insert(flyout);
    _flyoutEntry = flyout;
  }

  @override
  Widget build(BuildContext context) {
    final miniWidth = 72.0;
    final fullWidth = 240.0;
    final w = widget.collapsed ? miniWidth : fullWidth;

    final userSelected = {
      kAdminRouteEngineer, kAdminRouteSystemIntegrator,kAdminRouteVendors,kAdminRouteCustomers,
    }.contains(widget.selectedRoute);

    return Container(
      width: w,
      decoration: const BoxDecoration(color: _sidebarBg),
      child: Column(
        children: [
          _HeaderCompact(
            collapsed: widget.collapsed,
            onToggleCollapse: widget.onToggleCollapse,
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                vertical: widget.collapsed ? 8 : 12,
                horizontal: widget.collapsed ? 8 : 10,
              ),
              children: [

                _AdminLeafItem(
                  title: 'Dashboard',
                  icon: Icons.dashboard_outlined,
                  selected: widget.selectedRoute == kAdminRouteDashboard,
                  collapsed: widget.collapsed,
                  onTap: () {
                    widget.onSelect(kAdminRouteDashboard);
                    _hideFlyout();
                  },
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    _showFlyout(ctx, link, const _MenuLabel(title: 'Dashboard'));
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                ),

                const SizedBox(height: 10),
                if (!widget.collapsed) const _SectionLabel('MANAGEMENT'),

                _GroupItem(
                  title: 'Users',
                  icon: Icons.person,
                  open: _openUsers,
                  collapsed: widget.collapsed,
                  defaultRoute: kAdminRouteEngineer,
                  selected: userSelected, // <-- pass selected state for Devices group
                  onToggle: () => setState(() => _openUsers = !_openUsers),
                  children: [
                    _AdminLeafItem(
                      title: 'Engineer',
                      icon: Icons.engineering_outlined,
                      selected: widget.selectedRoute == kAdminRouteEngineer,
                      collapsed: widget.collapsed,
                      onTap: () {
                        widget.onSelect(kAdminRouteEngineer);
                        _hideFlyout();
                      },
                      onHoverShow: (ctx, link) {
                        _anchorHovered = true;
                        _cancelClose();
                        _showFlyout(ctx, link, const _MenuLabel(title: 'Engineer'));
                      },
                      onHoverHide: () {
                        _anchorHovered = false;
                        _maybeCloseFlyout();
                      },
                    ),
                    _AdminLeafItem(
                      title: 'System Integrator',
                      icon: Icons.hub_outlined,
                      selected: widget.selectedRoute == kAdminRouteSystemIntegrator,
                      collapsed: widget.collapsed,
                      onTap: () {
                        widget.onSelect(kAdminRouteSystemIntegrator);
                        _hideFlyout();
                      },
                      onHoverShow: (ctx, link) {
                        _anchorHovered = true;
                        _cancelClose();
                        _showFlyout(ctx, link,
                            const _MenuLabel(title: 'System Integrator'));
                      },
                      onHoverHide: () {
                        _anchorHovered = false;
                        _maybeCloseFlyout();
                      },
                    ),
                    _AdminLeafItem(
                      title: 'Vendors',
                      icon: Icons.storefront_outlined,
                      selected: widget.selectedRoute == kAdminRouteVendors,
                      collapsed: widget.collapsed,
                      onTap: () {
                        widget.onSelect(kAdminRouteVendors);
                        _hideFlyout();
                      },
                      onHoverShow: (ctx, link) {
                        _anchorHovered = true;
                        _cancelClose();
                        _showFlyout(ctx, link, const _MenuLabel(title: 'Vendors'));
                      },
                      onHoverHide: () {
                        _anchorHovered = false;
                        _maybeCloseFlyout();
                      },
                    ),
                    _AdminLeafItem(
                      title: 'Customers',
                      icon: Icons.people_outline,
                      selected: widget.selectedRoute == kAdminRouteCustomers,
                      collapsed: widget.collapsed,
                      onTap: () {
                        widget.onSelect(kAdminRouteCustomers);
                        _hideFlyout();
                      },
                      onHoverShow: (ctx, link) {
                        _anchorHovered = true;
                        _cancelClose();
                        _showFlyout(ctx, link, const _MenuLabel(title: 'Customers'));
                      },
                      onHoverHide: () {
                        _anchorHovered = false;
                        _maybeCloseFlyout();
                      },
                    ),
                  ],
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    _showFlyout(
                      ctx,
                      link,
                      _SubmenuColumn(
                        title: 'Users',
                        items: [
                          _SubmenuItem(
                            icon: Icons.person_add_alt,
                            label: 'Engineer',
                            selected: widget.selectedRoute == kAdminRouteEngineer,
                            onTap: () { _hideFlyout(); widget.onSelect(kAdminRouteEngineer); },
                          ),
                          _SubmenuItem(
                            icon: Icons.hub_outlined,
                            label: 'System Integrator',
                            selected: widget.selectedRoute == kAdminRouteSystemIntegrator,
                            onTap: () { _hideFlyout(); widget.onSelect(kAdminRouteSystemIntegrator); },
                          ),
                          _SubmenuItem(
                            icon: Icons.storefront_outlined,
                            label: 'Vendors',
                            selected: widget.selectedRoute == kAdminRouteVendors,
                            onTap: () { _hideFlyout(); widget.onSelect(kAdminRouteVendors); },
                          ),
                          _SubmenuItem(
                            icon: Icons.person,
                            label: 'Customers',
                            selected: widget.selectedRoute == kAdminRouteCustomers,
                            onTap: () { _hideFlyout(); widget.onSelect(kAdminRouteCustomers); },
                          ),
                        ],
                      ),
                    );
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                  onTapNavigate: () { widget.onSelect(kAdminRouteEngineer); _hideFlyout(); },
                ),

                const SizedBox(height: 10),
                if (!widget.collapsed) const _SectionLabel('PLATFORM'),
                _AdminLeafItem(
                  title: 'Devices',
                  icon: Icons.devices_other_outlined,
                  selected: widget.selectedRoute == kAdminRouteDevices,
                  collapsed: widget.collapsed,
                  onTap: () {
                    widget.onSelect(kAdminRouteDevices);
                    _hideFlyout();
                  },
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    _showFlyout(ctx, link, const _MenuLabel(title: 'Devices'));
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                ),
                _AdminLeafItem(
                  title: 'Subscription',
                  icon: Icons.description_outlined,
                  selected: widget.selectedRoute == kAdminRouteSubscription,
                  collapsed: widget.collapsed,
                  onTap: () {
                    widget.onSelect(kAdminRouteSubscription);
                    _hideFlyout();
                  },
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    _showFlyout(
                        ctx, link, const _MenuLabel(title: 'Subscription'));
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                ),
                _AdminLeafItem(
                  title: 'Reports',
                  icon: Icons.report_outlined,
                  selected: widget.selectedRoute == kAdminRouteReports,
                  collapsed: widget.collapsed,
                  onTap: () {
                    widget.onSelect(kAdminRouteReports);
                    _hideFlyout();
                  },
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    _showFlyout(ctx, link, const _MenuLabel(title: 'Reports'));
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
          _FooterCompact(collapsed: widget.collapsed),
        ],
      ),
    );
  }
}

class _GroupItem extends StatefulWidget {
  const _GroupItem({
    required this.title,
    required this.icon,
    required this.open,
    required this.onToggle,
    required this.children,
    required this.collapsed,
    required this.onHoverShow,
    required this.onHoverHide,
    required this.onTapNavigate, // navigate on click
    required this.defaultRoute,
    required this.selected,      // <-- NEW: selected state for group header
  });

  final String title;
  final IconData icon;
  final bool open;
  final VoidCallback onToggle;
  final List<Widget> children;
  final bool collapsed;

  final void Function(BuildContext context, LayerLink link) onHoverShow;
  final VoidCallback onHoverHide;

  final VoidCallback onTapNavigate;
  final int defaultRoute;

  final bool selected;

  @override
  State<_GroupItem> createState() => _GroupItemState();
}

class _GroupItemState extends State<_GroupItem> {
  bool _hover = false;
  final LayerLink _link = LayerLink();

  @override
  Widget build(BuildContext context) {
    // Colors depending on hover/selected
    final bool isSel = widget.selected;
    final bg = isSel
        ? _Blue.light.withOpacity(0.18)
        : (_hover ? _Blue.primary.withOpacity(0.08) : Colors.transparent);

    final border = isSel
        ? Border.all(color: _Blue.primary.withOpacity(0.45), width: 1.4)
        : (_hover ? Border.all(color: _Blue.light.withOpacity(0.30)) : null);

    final iconBg = isSel
        ? _Blue.primary
        : (_hover ? _Blue.light.withOpacity(0.25) : Colors.grey.shade200);

    final iconColor = isSel
        ? Colors.white
        : (_hover ? _Blue.primary : Colors.grey.shade700);

    final textColor = Colors.white.withOpacity(isSel ? 0.95 : (_hover ? 0.92 : 0.85));

    // In full mode, we can still expand inline; in collapsed, hover uses flyout only.
    final showChildrenInline = widget.open && !widget.collapsed;

    return Column(
      children: [
        CompositedTransformTarget(
          link: _link,
          child: MouseRegion(
            onEnter: (_) {
              setState(() => _hover = true);
              widget.onHoverShow(context, _link); // shows submenu flyout
            },
            onExit: (_) {
              setState(() => _hover = false);
              widget.onHoverHide(); // triggers grace period close
            },
            child: InkWell(
              onTap: () => widget.onTapNavigate(), // click: navigate to defaultRoute
              onLongPress: widget.onToggle,        // long press: expand/collapse inline (full mode)
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.collapsed ? 8 : 12,
                  vertical: widget.collapsed ? 8 : 10,
                ),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10), border: border),
                child: Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(8)),
                      child: Icon(widget.icon, size: 20, color: iconColor),
                    ),
                    if (!widget.collapsed) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          widget.title,
                          style: GoogleFonts.inter(
                            fontSize: 13.5, fontWeight: FontWeight.w700, color: textColor,
                          ),
                        ),
                      ),
                      Icon(widget.open ? Icons.expand_less : Icons.expand_more,
                          color: Colors.white70, size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          crossFadeState: showChildrenInline ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          duration: const Duration(milliseconds: 160),
          firstChild: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Column(
              children: widget.children
                  .map((w) => Padding(padding: const EdgeInsets.only(left: 10), child: w))
                  .toList(),
            ),
          ),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _SubmenuColumn extends StatelessWidget {
  const _SubmenuColumn({required this.title, required this.items});
  final String title;
  final List<_SubmenuItem> items;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          ...items,
        ],
      ),
    );
  }
}

class _SubmenuItem extends StatelessWidget {
  const _SubmenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? _Blue.light.withOpacity(0.12) : Colors.transparent;
    final iconColor = selected ? _Blue.primary : const Color(0xFF64748B);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          children: [
            Container(
              width: 32, height: 32,
              decoration: BoxDecoration(
                color: selected ? _Blue.primary.withOpacity(0.15) : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _lineSoft),
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label,
                  style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderCompact extends StatelessWidget {
  const _HeaderCompact({required this.collapsed, required this.onToggleCollapse});
  final bool collapsed;
  final VoidCallback? onToggleCollapse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: collapsed ? 8 : 12,
        vertical: collapsed ? 8 : 12,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.08))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              color: Colors.white,
            ),
            alignment: Alignment.center,
            child: Image.asset(
              'assets/images/FIOTALTEREDLOGO.png',
              width: 33,
              height: 33,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterCompact extends StatelessWidget {
  const _FooterCompact({required this.collapsed});
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14, top: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding:
            EdgeInsets.symmetric(horizontal: collapsed ? 8 : 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _Blue.light.withOpacity(0.12),
                  _Blue.primary.withOpacity(0.08)
                ],
              ),
            ),
            child: Text(
              'v2.1.0',
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          color: Color(0xFF64748B),
        ),
      ),
    );
  }
}

class _FlyoutCard extends StatelessWidget {
  const _FlyoutCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      elevation: 10,
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 200, maxWidth: 280),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _lineSoft),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _MenuLabel extends StatelessWidget {
  const _MenuLabel({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Text(
        title,
        style: GoogleFonts.inter(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: const Color(0xFF0F172A),
        ),
      ),
    );
  }
}

class _AdminLeafItem extends StatefulWidget {
  const _AdminLeafItem({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
    required this.collapsed,
    required this.onHoverShow,
    required this.onHoverHide,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  final void Function(BuildContext context, LayerLink link) onHoverShow;
  final VoidCallback onHoverHide;

  @override
  State<_AdminLeafItem> createState() => _AdminLeafItemState();
}

class _AdminLeafItemState extends State<_AdminLeafItem> {
  bool _hover = false;
  final LayerLink _link = LayerLink();

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.selected
        ? _Blue.light.withOpacity(0.14)
        : _hover
        ? _Blue.primary.withOpacity(0.08)
        : Colors.transparent;

    final border = widget.selected
        ? Border.all(color: _Blue.primary.withOpacity(0.40), width: 1.2)
        : _hover
        ? Border.all(color: _Blue.light.withOpacity(0.30))
        : null;

    final iconBg = widget.selected
        ? _Blue.primary
        : _hover
        ? _Blue.light.withOpacity(0.25)
        : Colors.grey.shade200;

    final iconColor = widget.selected
        ? Colors.white
        : _hover
        ? _Blue.primary
        : Colors.grey.shade700;

    return CompositedTransformTarget(
      link: _link,
      child: MouseRegion(
        onEnter: (_) {
          setState(() => _hover = true);
          widget.onHoverShow(context, _link);
        },
        onExit: (_) {
          setState(() => _hover = false);
          widget.onHoverHide();
        },
        child: GestureDetector(
          onTap: () {
            widget.onTap();
            widget.onHoverHide();
          },
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 3),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(10),
              border: border,
            ),
            padding: EdgeInsets.symmetric(
              horizontal: widget.collapsed ? 8 : 12,
              vertical: widget.collapsed ? 8 : 10,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(widget.icon, size: 20, color: iconColor),
                ),
                if (!widget.collapsed) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: GoogleFonts.inter(
                        fontSize: 13.5,
                        fontWeight:
                        widget.selected ? FontWeight.w700 : FontWeight.w500,
                        color: Colors.white.withOpacity(
                          widget.selected ? 0.95 : (_hover ? 0.90 : 0.85),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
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
    final double s = size ?? 36;

    return Tooltip(
      message: tooltip ?? '',
      waitDuration: const Duration(milliseconds: 400),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          splashColor:
          Theme.of(context).colorScheme.primary.withOpacity(0.16),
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
                size: (s * 0.58).clamp(16, 22),
                color: iconColor ?? Theme.of(context).iconTheme.color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoleDialogBodyAnimated extends StatefulWidget {

  final RoleResponse roles;
  const _RoleDialogBodyAnimated({required this.roles});

  @override
  State<_RoleDialogBodyAnimated> createState() =>
      _RoleDialogBodyAnimatedState();
}

class _RoleDialogBodyAnimatedState extends State<_RoleDialogBodyAnimated> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl =
  AnimationController(vsync: this, duration: 650.ms)..forward();

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    final headerOpacity = CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
    );
    final headerSlide = Tween<Offset>(
      begin: const Offset(0, -0.05),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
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
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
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
                opacity: CurvedAnimation(
                  parent: _ctrl,
                  curve: const Interval(0.15, 0.45),
                ),
                child: Text(
                  'Choose how you want to view/manage the platform.',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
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
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.08),
                          end: Offset.zero,
                        ).animate(appear),
                        child: _RoleTile(
                          role: widget.roles.data[i],
                          appear: appear,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.info_outline,
                    size: 18, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'You can change this any time from the profile menu.',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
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
  final Animation<double>? appear;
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
    final scheme = Theme.of(context).colorScheme;

    final borderColor = _focused
        ? scheme.primary
        : (_hovered
        ? scheme.outlineVariant
        : scheme.outlineVariant.withOpacity(0.6));

    final size = (context.findRenderObject() as RenderBox?)?.size ??
        const Size(360, 96);
    final nx = (size.width == 0) ? 0.0 : (_pointer.dx / size.width) * 2 - 1;
    final ny = (size.height == 0) ? 0.0 : (_pointer.dy / size.height) * 2 - 1;
    final tiltX = -ny * 0.05;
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
                    border: Border.all(
                        color: borderColor, width: _focused ? 2 : 1),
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
                    ]
                        : null,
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
                      } else if (widget.role.role == "Vendor") {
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
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.3)),
                            ),
                            child: const Icon(Icons.person, color: Colors.white),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              widget.role.role,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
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
                            offset: _hovered
                                ? const Offset(0.06, 0)
                                : Offset.zero,
                            child: const Icon(Icons.arrow_forward,
                                size: 18, color: Colors.white),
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
                      borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16)),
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
  final List<ClientRowData> _flatData = [];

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
            groups: const [],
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
    return DataRow(
      cells: [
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
        DataCell(Text(row.client.password,
            style: const TextStyle(fontSize: 12))),
        DataCell(Text(row.client.mobileNo,
            style: const TextStyle(fontSize: 12))),
        DataCell(Text(row.client.emailId,
            style: const TextStyle(fontSize: 12))),
        DataCell(
          IconButton(
            onPressed: row.client.userId != 0
                ? () {
              Helper.userId = row.client.userId.toString();
              Navigator.pushNamed(context, Routes.dashboard);
            }
                : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ),
      ],
    );
  }

  @override
  bool get isRowCountApproximate => false;

  @override
  int get rowCount => _flatData.length;

  @override
  int get selectedRowCount => 0;
}

class OldTopBar extends ConsumerWidget implements PreferredSizeWidget {
  const OldTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 55,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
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
                  '${Helper.userName} · ${Helper.role.isEmpty ? "Admin" : Helper.role}',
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
            icon: Icons.person_outline,
            tooltip: 'Switch Role',
            iconColor: const Color(0xFF2563EB),
            onTap: () async {
              // kept blank in old widget (you can connect if needed)
            },
          ),
          SizedBox(width: 10.w),
          _RoundIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Notifications',
            iconColor: const Color(0xFFF59E0B),
            onTap: () {},
          ),
          SizedBox(width: 10.w),
          _RoundIconButton(
            icon: Icons.exit_to_app_rounded,
            tooltip: 'Sign out',
            iconColor: const Color(0xFFDC2626),
            onTap: () => showLogoutDialog(context),
          ),
        ],
      ),
    );
  }
}



