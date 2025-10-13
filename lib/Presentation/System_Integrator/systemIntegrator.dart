import 'package:fiotplatform_web/Models/systemIntegrator/system_Integrator_Model.dart';
import 'package:fiotplatform_web/Presentation/System_Integrator/subscription_View.dart';
import 'package:fiotplatform_web/Presentation/System_Integrator/syatem_Integrator_Dashboard.dart';
import 'package:fiotplatform_web/Presentation/System_Integrator/system_IntegratotById.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Helper/Route_Helper.dart';
import '../../Helper/helper.dart';
import 'package:flutter/gestures.dart';
import '../../Riverpod/user_Notifier/Profile_View.dart';

class SystemIntegratorShell extends ConsumerStatefulWidget {
  const SystemIntegratorShell({super.key});
  @override
  ConsumerState<SystemIntegratorShell> createState() => _SystemIntegratorShellState();
}

class _SystemIntegratorShellState extends ConsumerState<SystemIntegratorShell> {

  //late final _source = _UserDataSource(const <UserData>[], context);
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

    final isLg = MediaQuery.sizeOf(context).width >= 992;

    final getProfile = ref.watch(systemIntegratorProfileNotifier(Helper.currentMobileNo));

    return Scaffold(
      backgroundColor: Colors.white,
      drawer: isLg ? null : Drawer(child: _Sidebar(selected: _selectedMenu, onSelect: _onSelect),
      ),
      body: SafeArea(
        child: getProfile.when(
          data: (userdata) {

            final u = userdata.first;

            Helper.systemIntegID = userdata[0].integratorId;

            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: Row(
                key: ValueKey(Helper.roomId),
                children: [

                  if (isLg)
                    SizedBox(
                      width: 225,
                      child: _Sidebar(selected: _selectedMenu, onSelect: _onSelect),
                    ),

                  Expanded(
                    child: Column(
                      children: [

                        if (!isLg)
                          Builder(
                            builder: (innerCtx) => _MobileHeader(
                              onMenuTap: () =>
                                  Scaffold.maybeOf(innerCtx)?.openDrawer(),
                              onAsideTap: () => setState(
                                      () => _showSidebarOnMobile = !_showSidebarOnMobile),
                            ),
                          ),
                            (){
                          if(_selectedMenu == 0){
                            return Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 680),
                                child: Container(
                                  margin: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: const [
                                      BoxShadow(
                                        blurRadius: 24,
                                        spreadRadius: 0,
                                        offset: Offset(0, 8),
                                        color: Color(0x1A000000), // very soft shadow
                                      ),
                                    ],
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    u.integratorName.isEmpty ? 'Your name' : u.integratorName,
                                                    style: const TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w700,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    u.emailId.isEmpty ? 'yourname@gmail.com' : u.emailId,
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Color(0xFF7A869A),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            // Close (pill outline)
                                            TextButton.icon(
                                              onPressed: () => Navigator.maybePop(context),
                                              icon: const Icon(Icons.close, size: 16),
                                              label: const Text('Close'),
                                              style: TextButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                                shape: StadiumBorder(
                                                  side: BorderSide(color: const Color(0xFFDEE4EE)),
                                                ),
                                                foregroundColor: const Color(0xFF0E5DF6),
                                              ),
                                            ),
                                          ],
                                        ),

                                        const SizedBox(height: 16),
                                        const Divider(height: 24),

                                        // Rows like the screenshot: label left, value right (muted)
                                        _profileRow('Name', u.integratorName.isEmpty ? 'your name' : u.integratorName),
                                        _hairline(),
                                        _profileRow('Email account', u.emailId.isEmpty ? 'yourname@gmail.com' : u.emailId),
                                        _hairline(),
                                        _profileRow('Mobile number', (u.mobileNo.isEmpty ? 'Add number' : u.mobileNo),
                                            placeholderStyle: u.mobileNo.isEmpty),
                                        _hairline(),
                                        _profileRow('Location', 'USA'), // adjust if you have this in your data

                                        const SizedBox(height: 18),

                                        // Save button (bottom-left in screenshot)
                                        Row(
                                          children: [
                                            ElevatedButton(
                                              onPressed: () {
                                                // TODO: handle save
                                              },
                                              style: ElevatedButton.styleFrom(
                                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                              ),
                                              child: const Text('Save Change'),
                                            ),
                                            const Spacer(),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }else if(_selectedMenu == 1){
                            return Expanded(child: SystemIntegratorDashboard());
                          }else if(_selectedMenu == 2){
                            return Expanded(child: SystemIntegratorWebUI1());
                          }else if(_selectedMenu == 3){
                            return Expanded(child: SubcriptionView());
                          }else{
                            return SizedBox();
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

  }

  Widget _hairline() => const Divider(height: 1, thickness: 0.6, color: Color(0xFFECEFF4));

  Widget _profileRow(String label, String value, {bool placeholderStyle = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF4B5563),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 14,
              color: placeholderStyle ? const Color(0xFF9AA5B1) : const Color(0xFF111827),
              fontWeight: placeholderStyle ? FontWeight.w400 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(width: 110, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value?.isNotEmpty == true ? value! : '-', style: const TextStyle(color: Colors.black87))),
        ],
      ),
    );
  }

  Widget item(String label, Widget value, {Widget? trailing}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE7EAF3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  )),
              const SizedBox(height: 6),
              value,
            ]),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
    );
  }

  void _onSelect(int i) {
    setState(() => _selectedMenu = i);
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
        // Add a row with no client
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
              mobileModel: ''
          )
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
        onPressed: row.client.userId != 0 ? () {
          Helper.userId = row.client.userId.toString();
          Navigator.pushNamed(context, Routes.dashboard);
        } : null,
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
        /*_SubscriptionHeader(),
        SizedBox(height: 6),
        _SubscriptionBarAnimated(value: percent),
        SizedBox(height: 8),
        Text('Expiry Date : 15-06-2026', style: TextStyle(color: Colors.white, fontSize: 12)),*/
      ],
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Image.asset("assets/images/FIOTALTEREDLOGO.png",height: 35,width: 35,),
      SizedBox(width: 5),
      Text('Welcome To\nFIOT Digital Master', style: TextStyle(color:Colors.white,fontWeight: FontWeight.bold, fontSize: 12)),
    ]);
  }
}

class _AnimatedSimpleItem extends StatelessWidget {
  const _AnimatedSimpleItem({required this.title, required this.icon, required this.selected, required this.onTap});
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5.0),
      child: _HoverScale(
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFFDDE9FF) : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(icon, color: selected ? const Color(0xFF2C62F6) :  Colors.white,size: 20),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.bold,
                    color: selected ? const Color(0xFF0D2A59) : Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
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
          leading: Icon(widget.icon,color: Colors.white,),
          title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold,color: Colors.white)),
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

class _Sidebar extends StatelessWidget {
  const _Sidebar({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xAA555555), Color(0x638F8E8E)],
          begin: Alignment.topCenter, end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 24, 24, 12),
            child: Row(
              children: [
                const _Logo(),
                const Spacer(),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(

              children: [
                _AnimatedAccordionMenu(
                  title: 'Dashboards',
                  icon: Icons.apps,
                  expanded: false,
                  children: [
                    _AnimatedSimpleItem(
                      title: 'System Integrator',
                      icon: Icons.person,
                      selected: selected == 1,
                      onTap:(){
                        print("click 1");
                        onSelect(1);
                      },
                    ),
                  ],
                ),
                const Divider(),
                _AnimatedSimpleItem(
                  title: 'Client List',
                  icon: Icons.person,
                  selected: selected == 2,
                  onTap:(){
                    print("click 1");
                    onSelect(2);
                  },
                ),
                _AnimatedSimpleItem(
                  title: 'Subscription',
                  icon: Icons.subscriptions,
                  selected: selected == 3,
                  onTap: () => onSelect(3),
                ),
                _AnimatedSimpleItem(
                  title: 'Reports',
                  icon: Icons.report,
                  selected: selected == 4,
                  onTap: () => onSelect(4),
                ),
                const Divider(),
              ],
            ),
          ),

          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(colors: [Color(0xAA555555), Color(0x638F8E8E)]),
            ),
            child: Row(
              children: [
                const CircleAvatar(radius: 20, child: Icon(Icons.person)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Hello', style: TextStyle(color: Colors.white, fontSize: 11)),
                      Text(Helper.userName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                InkWell(
                    onTap: () async {
                      /* final role = await showRoleSwitcherDialog(context); // ← call dialog
                      if (role != null) {
                        // handle the selected role
                        debugPrint("Selected role: ${role.label}");
                        // Example: Navigate or update state
                        // Navigator.pushNamed(context, '/${role.code}');
                      }*/
                    },
                    child: Icon(Icons.person)
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hover extends StatefulWidget {
  const _Hover({required this.builder});
  final Widget Function(bool hover) builder;
  @override
  State<_Hover> createState() => _HoverState();
}

class _HoverState extends State<_Hover> {
  bool _hover = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => setState(() => _hover = true),
    onExit: (_) => setState(() => _hover = false),
    child: widget.builder(_hover),
  );
}

enum SiPage { overview, users, help }

Widget buildSidebar({
  required BuildContext context,
  required int width,
  required ColorScheme scheme,
  required bool collapsed,
  required bool isWide,
  required SiPage page,
  required void Function(SiPage) onSelect,
  required VoidCallback onToggle,
}) {
  final bgA = const Color(0xAA555555);
  final bgB = const Color(0x638F8E8E);

  return TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: collapsed ? 1 : 0),
    duration: 420.ms,
    curve: Curves.easeOutCubic,
    builder: (context, t, _) {
      final beginAlign = Alignment.topLeft;
      final endAlign   = Alignment.bottomRight;
      final animAlign1 = Alignment.lerp(beginAlign, endAlign, t * 0.25)!;
      final animAlign2 = Alignment.lerp(endAlign, beginAlign, t * 0.25)!;

      return AnimatedContainer(
        duration: 220.ms,
        curve: Curves.easeOutCubic,
        width: width.toDouble(),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: animAlign1,
            end: animAlign2,
            colors: [bgA, bgB],
          ),
          border: Border(
            right: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.25)),
          ),
          boxShadow: const [
            BoxShadow(
              blurRadius: 20,
              spreadRadius: 0,
              offset: Offset(0, 0),
              color: Color(0x22000000),
            )
          ],
        ),
        child: Column(
          children: [
            // Brand / role
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  AnimatedScale(
                    duration: 260.ms,
                    curve: Curves.easeOutBack,
                    scale: collapsed ? 0.95 : 1.0,
                    child: Container(
                      height: 34,
                      width: 34,
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(blurRadius: 10, color: Color(0x33000000))
                        ],
                      ),
                      child: Icon(Icons.hub, color: scheme.onPrimaryContainer),
                    ),
                  ),
                  if (!collapsed && isWide) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedOpacity(
                            duration: 200.ms,
                            opacity: collapsed ? 0 : 1,
                            child: Text(
                              'System Integrator',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
                            ),
                          ),
                          const SizedBox(height: 2),
                          AnimatedOpacity(
                            duration: 200.ms,
                            opacity: collapsed ? 0 : 1,
                            child: Text(
                              'FIOT Platform',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: Colors.white70),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 4),

            // Nav
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 16),
                children: [
                  _navItem(
                    context,
                    label: 'Overview',
                    icon: Icons.dashboard_rounded,
                    selected: page == SiPage.overview,
                    collapsed: collapsed || !isWide,
                    onTap: () => onSelect(SiPage.overview),
                  ),
                  _navItem(
                    context,
                    label: 'Users',
                    icon: Icons.group,
                    selected: page == SiPage.users,
                    collapsed: collapsed || !isWide,
                    onTap: () => onSelect(SiPage.users),
                  ),
                  _navItem(
                    context,
                    label: 'Help',
                    icon: Icons.help_outline,
                    selected: page == SiPage.help,
                    collapsed: collapsed || !isWide,
                    onTap: () => onSelect(SiPage.help),
                  ),
                ],
              ),
            ),

            // Collapse control
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: isWide
                  ? (collapsed
                  ? Tooltip(
                message: 'Expand',
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onToggle,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: AnimatedRotation(
                      duration: 200.ms,
                      turns: 0.0, // right
                      child: const Icon(Icons.chevron_right, color: Colors.white),
                    ),
                  ),
                ),
              )
                  : OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.white.withOpacity(0.3)),
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.white.withOpacity(0.06),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: onToggle,
                icon: AnimatedRotation(
                  duration: 200.ms,
                  turns: 0.5, // left
                  child: const Icon(Icons.chevron_left),
                ),
                label: const Text('Collapse'),
              ))
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      );
    },
  );
}

Widget _navItem(
    BuildContext context, {
      required String label,
      required IconData icon,
      required bool selected,
      required bool collapsed,
      required VoidCallback onTap,
    }) {
  final selColor = Colors.white;
  final idleIcon = Colors.white.withOpacity(0.85);
  final pill = selected ? Colors.white.withOpacity(0.15) : Colors.white.withOpacity(0.06);

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: selected ? 1 : 0),
      duration: 240.ms,
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: Colors.white.withOpacity(0.12),
          hoverColor: Colors.white.withOpacity(0.08),
          child: AnimatedContainer(
            duration: 200.ms,
            curve: Curves.easeOut,
            decoration: BoxDecoration(
              color: pill,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? Colors.white.withOpacity(0.25) : Colors.white.withOpacity(0.12),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              children: [
                // icon with slight “pop” when selected
                AnimatedScale(
                  duration: 180.ms,
                  scale: selected ? 1.05 : 1.0,
                  child: Icon(icon, size: 20, color: selected ? selColor : idleIcon),
                ),
                if (!collapsed) ...[
                  const SizedBox(width: 10),
                  // label fade + slide
                  AnimatedSlide(
                    duration: 200.ms,
                    curve: Curves.easeOut,
                    offset: selected ? const Offset(0, 0) : const Offset(0.02, 0),
                    child: AnimatedOpacity(
                      duration: 200.ms,
                      opacity: 1,
                      child: Text(
                        label,
                        style: TextStyle(
                          color: selected ? selColor : Colors.white,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                  // subtle right-side “active” glow bar
                  const Spacer(),
                  AnimatedContainer(
                    duration: 220.ms,
                    curve: Curves.easeOut,
                    height: 18,
                    width: selected ? 4 + (6 * value) : 0,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    ),
  );

}

class _CountUpText extends StatefulWidget {
  const _CountUpText({required this.value});
  final String value; // keep commas
  @override
  State<_CountUpText> createState() => _CountUpTextState();
}

class _CountUpTextState extends State<_CountUpText> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: 650.ms)..forward();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final numeric = int.tryParse(widget.value.replaceAll(',', '')) ?? 0;
    final tween = IntTween(begin: 0, end: numeric).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
    return AnimatedBuilder(
      animation: tween,
      builder: (_, __) {
        final text = _format(tween.value);
        return Text(text, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900));
      },
    );
  }

  String _format(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final idx = s.length - i;
      b.write(s[i]);
      if (idx > 1 && idx % 3 == 1) b.write(',');
    }
    return b.toString();
  }
}

