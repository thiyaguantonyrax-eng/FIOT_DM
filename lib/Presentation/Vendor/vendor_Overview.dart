import 'dart:async'; // Timer
import 'package:fiotplatform_web/Models/Admin/admin_Dashboard_Model.dart';
import 'package:fiotplatform_web/Models/rolebyuser.dart';
import 'package:fiotplatform_web/Presentation/Vendor/vendor_All_Product/orderList.dart';
import 'package:fiotplatform_web/Presentation/Vendor/vendor_All_Product/stockList.dart';
import 'package:fiotplatform_web/Presentation/Vendor/vendor_All_Product/vendor_Device_Registration_List.dart';
import 'package:fiotplatform_web/Presentation/Vendor/vendor_Dashboard.dart';
import 'package:fiotplatform_web/Presentation/Vendor/vendor_Device_List.dart';
import 'package:fiotplatform_web/Presentation/Vendor/device_Registration.dart';
import 'package:fiotplatform_web/Presentation/Vendor/vendor_Subscription.dart';
import 'package:fiotplatform_web/Presentation/Vendor/vendor_dashboard_screen.dart';
import 'package:fiotplatform_web/Presentation/Vendor/vendor_profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tuple/tuple.dart';

import '../../Helper/Route_Helper.dart';
import '../../Helper/helper.dart';
import '../../Riverpod/Admin/admin_Dashboard_Notifier.dart';
import '../../Riverpod/dashboard_notifier.dart';
import '../Engineer/footer.dart';
import '../Engineer/header.dart';

import '../reports_package/ReportModel/ReportModels.dart';
import '../reports_package/Reports/reports_main_page.dart';
import '../reports_package/Reports/submenu.dart';

class _Blue {
  static const Color primary = Color(0xFF0EA5E9); // Sky-500
  static const Color light = Color(0xFF38BDF8); // Sky-400
}

const Color _sidebarBg = Color(0xFF18182c);
const Color _lineSoft = Color(0xFFE5E7EB);
const int kVendorRouteReports = 6;
const int kVendorRouteDashboard = 8;
const int kVendorRouteDevices = 1;
const int kVendorRouteDeviceRegistration = 2;
const int kVendorRouteStocks = 3;
const int kVendorRouteOrders = 4;
const int kVendorRouteSubscription = 5;
const int kVendorDashboardScreen    = 0;
const int kVendorProfilePage    = 7;


// Add these:
const int kVendorRouteDeviceRegistrationReport = 61;
const int kVendorRouteOrderStatusReport = 62;
const int kVendorRouteSubscriptionReport = 63;
const int kVendorRouteStockReport = 64;
const int kVendorRouteDeviceMonitoringReport = 65;
class VendorOverviewNew extends ConsumerStatefulWidget {
  const VendorOverviewNew({super.key});

  @override
  ConsumerState<VendorOverviewNew> createState() => _VendorOverviewNewState();
}

class _VendorOverviewNewState extends ConsumerState<VendorOverviewNew> {
  int _selectedMenu = kVendorDashboardScreen;

  RoleBasedDashboardResponse? adminData;

  // Sidebar collapsible
  bool _collapsed = true;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1100;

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
          data: (userdata) {
            adminData = userdata;

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Row(
                key: ValueKey("${Helper.roomId}-vendor"),
                children: [

                  VendorSidebar(
                    selectedRoute: _selectedMenu,
                    onSelect: (route) => setState(() => _selectedMenu = route),
                    collapsed: showMini,
                    onToggleCollapse: () =>
                        setState(() => _collapsed = !_collapsed),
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
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
          error: (err, st) {
            debugPrint('Vendor dashboard error: $err\n$st');
            return const Center(child: Text('Failed to load data'));
          },
          loading: () => const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }

  Widget _contentFor(int route) {
    switch (route) {
      case kVendorRouteDashboard:
        return Vendor_Dashboard(dashboard: adminData!);

      case kVendorRouteDevices:
        return const VendorDevicesTableWebDataTable();

      case kVendorRouteDeviceRegistration:
        return const DeviceApprovalTableScreen();

      case kVendorRouteStocks:
        return const Vendor_Stock_List_Table();

      case kVendorRouteOrders:
        return const VendorOrdersTable();

      case kVendorRouteSubscription:
        return const VendorSubscriptionViewTable();
      case kVendorDashboardScreen:          return const VendorDashboardScreen();
      case kVendorProfilePage:          return const VendorProfilePage();

    // ✅ REPORTS - Show default (first report)
      case kVendorRouteReports:
        return const ReportsMainPage(reportType: 'device_registration');

    // ✅ SPECIFIC REPORTS
      case kVendorRouteDeviceRegistrationReport:
        return const ReportsMainPage(reportType: 'device_registration');

      case kVendorRouteOrderStatusReport:
        return const ReportsMainPage(reportType: 'order_status');

      case kVendorRouteSubscriptionReport:
        return const ReportsMainPage(reportType: 'subscription');

      case kVendorRouteStockReport:
        return const ReportsMainPage(reportType: 'stock');

      case kVendorRouteDeviceMonitoringReport:
        return const ReportsMainPage(reportType: 'device_monitoring');

      default:
        return const SizedBox.shrink();
    }
  }



}

class _TopBarVendor extends ConsumerWidget implements PreferredSizeWidget {
  const _TopBarVendor();

  @override
  Size get preferredSize => Size.fromHeight(56.h);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 56.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
                const SizedBox(width: 8),
                Text(
                  '${Helper.userName} · ${Helper.role.isEmpty ? "Vendor" : Helper.role}',
                  style: GoogleFonts.inter(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF0F172A),
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          _RoundIconButton(
            icon: Icons.person_outline,
            tooltip: 'Switch Role',
            iconColor: const Color(0xFF2563EB),
            onTap: () => _openRoleDialog(context, ref),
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
            onTap: () => _showLogoutDialog(context),
          ),
        ],
      ),
    );
  }

  Future<void> _openRoleDialog(BuildContext context, WidgetRef ref) async {
    final mobileNo = Helper.currentMobileNo ?? "";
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
                      Text('Failed to load roles',
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Text(e.toString(),
                          style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                ),
                data: (data) {
                  return ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: _RoleDialogBody(roles: data!),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }

  Future<void> _showLogoutDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Confirm Logout"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text("Cancel")),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: _Blue.primary),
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

    Navigator.of(context).pushNamedAndRemoveUntil(Routes.signUp, (r) => false);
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
    final double s = size ?? 36.w;
    return Tooltip(
      message: tooltip ?? '',
      waitDuration: const Duration(milliseconds: 350),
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

class _RoleDialogBody extends StatelessWidget {
  const _RoleDialogBody({required this.roles});
  final RoleResponse roles;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.account_circle, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Switch Profile View',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              IconButton(
                tooltip: 'Close',
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 10),
          LayoutBuilder(
            builder: (context, c) {
              final cross = c.maxWidth < 520 ? 1 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: roles.data.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cross,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 3.0,
                ),
                itemBuilder: (_, i) {
                  final role = roles.data[i];
                  return _RoleTile(role: role);
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({required this.role});
  final RoleItem role;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Helper.Engineerid = role.id.toString();
        Helper.role = role.role;

        if (role.role == "System Integrator") {
          Navigator.pushNamed(context, Routes.systemIntegrator);
        } else if (role.role == "Admin") {
          Navigator.pushNamed(context, Routes.admin);
        } else if (role.role == "Field Engineer") {
          Navigator.pushNamed(context, Routes.engineer);
        } else if (role.role == "Customer") {
          Navigator.pushNamed(context, Routes.dashboard);
        } else if (role.role == "Vendor") {
          Navigator.pushNamed(context, Routes.vendor);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0EA5E9), Color(0xFF38BDF8)],
          ),
          boxShadow: [
            BoxShadow(
              blurRadius: 16,
              offset: const Offset(0, 10),
              color: Colors.black.withOpacity(0.10),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.18),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.25)),
              ),
              child: const Icon(Icons.person, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                role.role,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward, size: 18, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class VendorSidebar extends StatefulWidget {
  final int selectedRoute;
  final ValueChanged<int> onSelect;
  final bool collapsed;
  final VoidCallback? onToggleCollapse;

  const VendorSidebar({
    super.key,
    required this.selectedRoute,
    required this.onSelect,
    required this.collapsed,
    this.onToggleCollapse,
  });

  @override
  State<VendorSidebar> createState() => _VendorSidebarState();
}

class _VendorSidebarState extends State<VendorSidebar> {
  bool _openVendor = true;

  OverlayEntry? _flyoutEntry;

  bool _anchorHovered = false;
  bool _flyoutHovered = false;
  Timer? _closeTimer;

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

    final vendorSelected = {
      kVendorRouteDevices,
      kVendorRouteDeviceRegistration,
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
                // _LeafItem(
                //   title: 'Dashboard',
                //   icon: Icons.dashboard_outlined,
                //   selected: widget.selectedRoute == kVendorRouteDashboard,
                //   collapsed: widget.collapsed,
                //   onTap: () {
                //     widget.onSelect(kVendorRouteDashboard);
                //     _hideFlyout();
                //   },
                //   onHoverShow: (ctx, link) {
                //     _anchorHovered = true;
                //     _cancelClose();
                //     _showFlyout(ctx, link, const _MenuLabel(title: 'Dashboard'));
                //   },
                //   onHoverHide: () {
                //     _anchorHovered = false;
                //     _maybeCloseFlyout();
                //   },
                // ),

                _LeafItem(
                  title: 'Dashboard',
                  icon: Icons.dashboard_outlined,
                  selected: widget.selectedRoute == kVendorDashboardScreen,
                  collapsed: widget.collapsed,
                  onTap: () { widget.onSelect(kVendorDashboardScreen); _hideFlyout(); },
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
                const SizedBox(height: 4),

                if (!widget.collapsed) const _SectionLabel('VENDOR'),
                _GroupItem(
                  title: 'Vendor',
                  icon: Icons.storefront_outlined,
                  open: _openVendor,
                  collapsed: widget.collapsed,
                  defaultRoute: kVendorRouteDevices,
                  selected: vendorSelected,
                  onToggle: () => setState(() => _openVendor = !_openVendor),
                  children: [
                    _LeafItem(
                      title: 'Devices',
                      icon: Icons.devices,
                      selected: widget.selectedRoute == kVendorRouteDevices,
                      collapsed: widget.collapsed,
                      onTap: () {
                        widget.onSelect(kVendorRouteDevices);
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
                    _LeafItem(
                      title: 'Device Registration',
                      icon: Icons.app_registration,
                      selected: widget.selectedRoute == kVendorRouteDeviceRegistration,
                      collapsed: widget.collapsed,
                      onTap: () {
                        widget.onSelect(kVendorRouteDeviceRegistration);
                        _hideFlyout();
                      },
                      onHoverShow: (ctx, link) {
                        _anchorHovered = true;
                        _cancelClose();
                        _showFlyout(ctx, link, const _MenuLabel(title: 'Device Registration'));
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
                        title: 'Vendor',
                        items: [
                          _SubmenuItem(
                            icon: Icons.devices,
                            label: 'Devices',
                            selected: widget.selectedRoute == kVendorRouteDevices,
                            onTap: () {
                              _hideFlyout();
                              widget.onSelect(kVendorRouteDevices);
                            },
                          ),
                          _SubmenuItem(
                            icon: Icons.app_registration,
                            label: 'Device Registration',
                            selected: widget.selectedRoute == kVendorRouteDeviceRegistration,
                            onTap: () {
                              _hideFlyout();
                              widget.onSelect(kVendorRouteDeviceRegistration);
                            },
                          ),
                        ],
                      ),
                    );
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                  onTapNavigate: () {
                    widget.onSelect(kVendorRouteDevices);
                    _hideFlyout();
                  },
                ),
                if (!widget.collapsed) const _SectionLabel('STOCKS'),
                _LeafItem(
                  title: 'Stocks',
                  icon: Icons.star_border,
                  selected: widget.selectedRoute == kVendorRouteStocks,
                  collapsed: widget.collapsed,
                  onTap: () {
                    widget.onSelect(kVendorRouteStocks);
                    _hideFlyout();
                  },
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    _showFlyout(ctx, link, const _MenuLabel(title: 'Stocks'));
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                ),
                if (!widget.collapsed) const _SectionLabel('ORDERS'),
                _LeafItem(
                  title: 'Orders',
                  icon: Icons.favorite_border_sharp,
                  selected: widget.selectedRoute == kVendorRouteOrders,
                  collapsed: widget.collapsed,
                  onTap: () {
                    widget.onSelect(kVendorRouteOrders);
                    _hideFlyout();
                  },
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    _showFlyout(ctx, link, const _MenuLabel(title: 'Orders'));
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                ),
                if (!widget.collapsed) const _SectionLabel('SUBSCRIPTION'),
                _LeafItem(
                  title: 'Subscription',
                  icon: Icons.subscriptions,
                  selected: widget.selectedRoute == kVendorRouteSubscription,
                  collapsed: widget.collapsed,
                  onTap: () {
                    widget.onSelect(kVendorRouteSubscription);
                    _hideFlyout();
                  },
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    _showFlyout(ctx, link, const _MenuLabel(title: 'Subscription'));
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                ),
                if (!widget.collapsed) const _SectionLabel('REPORTS'),
                _LeafItem(
                  title: 'Reports',
                  icon: Icons.report,
                  selected: widget.selectedRoute == kVendorRouteReports ||
                      (widget.selectedRoute >= 61 && widget.selectedRoute <= 65),  // ✅ Check range // ✅ Highlight when any report is active
                  collapsed: widget.collapsed,
                  onTap: () {
                    // Navigate to main reports page
                    widget.onSelect(kVendorRouteReports);
                    _hideFlyout();
                  },
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    // ⭐ Show submenu with 5 report options
                    _showFlyout(
                      ctx,
                      link,
                      ReportsSubmenu(
                        onSelect: (route) {
                          widget.onSelect(route);  // Navigate to specific report
                          _hideFlyout();
                        },
                      ),
                    );
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                ),

                if (!widget.collapsed) const _SectionLabel('PROFILE'),
                _LeafItem(
                  title: 'Profile',
                  icon: Icons.person_2,
                  selected: widget.selectedRoute == kVendorProfilePage,
                  collapsed: widget.collapsed,
                  onTap: () {
                    widget.onSelect(kVendorProfilePage);
                    _hideFlyout();
                  },
                  onHoverShow: (ctx, link) {
                    _anchorHovered = true;
                    _cancelClose();
                    _showFlyout(ctx, link, const _MenuLabel(title: 'Profile'));
                  },
                  onHoverHide: () {
                    _anchorHovered = false;
                    _maybeCloseFlyout();
                  },
                ),
              ],
            ),
          ),
          _FooterCompact(collapsed: widget.collapsed),
        ],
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
        vertical: collapsed ? 10 : 12,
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
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: collapsed ? 8 : 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _Blue.light.withOpacity(0.12),
                  _Blue.primary.withOpacity(0.08),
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
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1,
          color: Color(0xFF94A3B8),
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
          fontWeight: FontWeight.w800,
          color: const Color(0xFF0F172A),
        ),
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
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: selected
                    ? _Blue.primary.withOpacity(0.15)
                    : const Color(0xFFF1F5F9),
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
                  style: GoogleFonts.inter(fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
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
          Text(title, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          ...items,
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
    required this.onTapNavigate,
    required this.defaultRoute,
    required this.selected,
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

    final textColor =
    Colors.white.withOpacity(isSel ? 0.95 : (_hover ? 0.92 : 0.85));

    final showChildrenInline = widget.open && !widget.collapsed;

    return Column(
      children: [
        CompositedTransformTarget(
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
            child: InkWell(
              onTap: widget.onTapNavigate,
              onLongPress: widget.onToggle,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.collapsed ? 8 : 12,
                  vertical: widget.collapsed ? 8 : 10,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(10),
                  border: border,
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
                            fontWeight: FontWeight.w800,
                            color: textColor,
                          ),
                        ),
                      ),
                      Icon(
                        widget.open ? Icons.expand_less : Icons.expand_more,
                        color: Colors.white70,
                        size: 20,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          crossFadeState: showChildrenInline
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          duration: const Duration(milliseconds: 160),
          firstChild: Padding(
            padding: const EdgeInsets.only(left: 10),
            child: Column(
              children: widget.children
                  .map((w) =>
                  Padding(padding: const EdgeInsets.only(left: 10), child: w))
                  .toList(),
            ),
          ),
          secondChild: const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _LeafItem extends StatefulWidget {
  const _LeafItem({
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
  State<_LeafItem> createState() => _LeafItemState();
}

class _LeafItemState extends State<_LeafItem> {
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
                        fontWeight: widget.selected ? FontWeight.w800 : FontWeight.w600,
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
