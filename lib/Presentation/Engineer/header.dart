import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../Helper/Route_Helper.dart';
import '../../Helper/helper.dart';
import '../../Models/rolebyuser.dart';
import '../../Riverpod/dashboard_notifier.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

class WebHeader extends ConsumerWidget implements PreferredSizeWidget {
  const WebHeader({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(70);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    final isDark = themeMode == ThemeMode.dark;

    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      backgroundColor: isDark ? const Color(0xFF0B1020) : Colors.white,
      toolbarHeight: 70,
      titleSpacing: 18,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [

          _iconButton(
            context,
            icon: Icons.notifications_none_rounded,
            badgeCount: 3,
            isDark: isDark,
            onTap: () {
              _showNotificationMenu(context, isDark);
            },
          ),

          const SizedBox(width: 10),

          // ---------------- THEME TOGGLE ----------------
          _iconButton(
            context,
            icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
            isDark: isDark,
            onTap: () {
              ref.read(themeModeProvider.notifier).state =
              isDark ? ThemeMode.light : ThemeMode.dark;
            },
          ),

          const SizedBox(width: 14),

          // ---------------- USER PROFILE ----------------
          _userProfileMenu(context, isDark,ref),
        ],
      ),
    );
  }

  // ---------------- ICON BUTTON ----------------
  Widget _iconButton(
      BuildContext context, {
        required IconData icon,
        required bool isDark,
        required VoidCallback onTap,
        int badgeCount = 0,
      }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF111827) : const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Icon(
              icon,
              size: 20,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          if (badgeCount > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  badgeCount.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ---------------- USER MENU ----------------
  Widget _userProfileMenu(BuildContext context, bool isDark,WidgetRef ref) {
    return PopupMenuButton<int>(
      offset: const Offset(0, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: isDark ? const Color(0xFF0F172A) : Colors.white,
      itemBuilder: (context) => [
        _popupItem(
          0,
          Icons.person_outline,
          "Profile",
          isDark,
        ),
        _popupItem(
          1,
          Icons.settings_outlined,
          "Settings",
          isDark,
        ),
        const PopupMenuDivider(),
        _popupItem(
          2,
          Icons.logout_rounded,
          "Logout",
          isDark,
          danger: true,
        ),
      ],
      onSelected: (value) {
        switch (value) {
          case 0:
            openRoleDialog(context, ref);
            break;
          case 1:
          // Navigator.pushNamed(context, Routes.settings);
            break;
          case 2:
          // Logout logic
            break;
        }
      },
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundImage: const NetworkImage(
              "https://i.pravatar.cc/150?img=3",
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                Helper.userName,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              SizedBox(height: 5),
              Text(
                Helper.role,
                style: TextStyle(
                  fontSize: 11.5,
                  color: isDark ? Colors.white54 : Colors.black54,
                ),
              ),
            ],
          ),
          const SizedBox(width: 6),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            color: isDark ? Colors.white70 : Colors.black54,
          ),
        ],
      ),
    );
  }

  PopupMenuItem<int> _popupItem(
      int value,
      IconData icon,
      String text,
      bool isDark, {
        bool danger = false,
      }) {
    return PopupMenuItem<int>(
      value: value,
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: danger
                ? Colors.red
                : (isDark ? Colors.white70 : Colors.black87),
          ),
          const SizedBox(width: 12),
          Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: danger
                  ? Colors.red
                  : (isDark ? Colors.white : Colors.black),
            ),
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

  // ---------------- NOTIFICATION MENU ----------------
  void _showNotificationMenu(BuildContext context, bool isDark) {
    showMenu<int>(
      context: context,
      position: const RelativeRect.fromLTRB(1000, 80, 20, 0),
      color: isDark ? const Color(0xFF0F172A) : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      items: <PopupMenuEntry<int>>[
        // ---- HEADER (disabled) ----
        const PopupMenuItem<int>(
          value: -1,
          enabled: false,
          child: Text(
            "Notifications",
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
        ),

        const PopupMenuDivider(),

        // ---- NOTIFICATION 1 ----
        PopupMenuItem<int>(
          value: 1,
          child: ListTile(
            dense: true,
            leading: const Icon(Icons.device_hub, size: 20),
            title: const Text(
              "New device added",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text("2 minutes ago"),
          ),
        ),

        // ---- NOTIFICATION 2 ----
        PopupMenuItem<int>(
          value: 2,
          child: ListTile(
            dense: true,
            leading: const Icon(
              Icons.warning_amber_rounded,
              color: Colors.orange,
              size: 20,
            ),
            title: const Text(
              "Sensor threshold alert",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text("10 minutes ago"),
          ),
        ),
      ],
    );
  }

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
