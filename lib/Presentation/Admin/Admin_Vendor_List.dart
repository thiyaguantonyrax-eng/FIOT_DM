import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../Helper/Route_Helper.dart';
import '../../../Helper/helper.dart';
import '../../../Models/Engineer/vendors/vendor_Post.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';

class BreadcrumbItem {
  final String label;
  final VoidCallback? onTap; // null = current page
  final IconData? icon;

  const BreadcrumbItem({
    required this.label,
    this.onTap,
    this.icon,
  });
}

class BreadcrumbNav extends StatelessWidget {
  final List<BreadcrumbItem> items;
  final Color bgColor;
  final Color borderColor;
  final Color activeColor;
  final Color inactiveColor;

  const BreadcrumbNav({
    super.key,
    required this.items,
    this.bgColor = Colors.white,
    this.borderColor = const Color(0xFFE2E8F0),
    this.activeColor = const Color(0xFF0EA5E9),
    this.inactiveColor = const Color(0xFF64748B),
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 6,
      children: List.generate(items.length, (i) {
        final item = items[i];
        final isLast = i == 0;
        final textColor = isLast ? activeColor : inactiveColor;

        final crumb = InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: isLast ? null : item.onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.label,
                  style: TextStyle(
                    color: textColor,
                    fontWeight: isLast ? FontWeight.w900 : FontWeight.w700,
                    fontSize: 12.8,
                  ),
                ),
              ],
            ),
          ),
        );

        if (isLast) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              crumb,
              Icon(Icons.chevron_left_rounded, size: 18, color: inactiveColor),
            ],
          );
        }

        return crumb;
      }),
    );
  }
}

class AdminVendorTableWeb extends ConsumerStatefulWidget {
  const AdminVendorTableWeb({super.key, this.vendors});
  final List<VendorPostModel>? vendors; // optional direct list

  @override
  ConsumerState<AdminVendorTableWeb> createState() => _AdminVendorTableWebState();
}

class _AdminVendorTableWebState extends ConsumerState<AdminVendorTableWeb> {

  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  String _sortColumnName = 'vendorId';
  bool _sortAscending = true;
  List<String>? _filterTexts;
  List<String> _selectedRowKeys = [];
  int _rowsPerPage = 5;

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    const kFontSize = 13.0;
    const kCellStyle = TextStyle(fontSize: kFontSize, color: Color(0xFF0F172A));

    final AsyncValue<List<VendorPostModel>> asyncList = widget.vendors != null
        ? AsyncValue.data(widget.vendors!)
        : ref.watch(getAllVendors).whenData((resp) => resp.data!);

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Title + Breadcrumb
          Row(
            children: [
              const Text(
                'Vendors List',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 30,
                ),
              ),
              const Spacer(),
              BreadcrumbNav(
                items: [
                  const BreadcrumbItem(
                    label: "Vendors List",
                    icon: Icons.inventory_2_rounded,
                    onTap: null,
                  ),
                  BreadcrumbItem(
                    label: "Dashboard",
                    icon: Icons.home_rounded,
                    onTap: () => Navigator.pushNamed(context, Routes.engineer),
                  ),
                ],
              ),
            ],
          ),

          Expanded(
            child: asyncList.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Failed to load: $e', style: kCellStyle),
              ),
              data: (items) {
                if (items.isEmpty) {
                  return _EmptyState(
                    isSearch: _searchCtrl.text.trim().isNotEmpty,
                    onRetry: () => ref.invalidate(getAllVendors),
                  );
                }

                final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                  final v = items[i];
                  return {
                    'sno': i + 1,
                    'vendorId': v.vendorId ?? 0,
                    'vendorName': v.vendorName ?? '',
                    'mobileNo': v.mobileNo ?? '',
                    'emailId': v.emailId ?? '',
                    'details': v, // pass full object
                  };
                });

                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final double tableWidth = math.max(constraints.maxWidth, 1100);

                          return SingleChildScrollView(
                            child: SizedBox(
                              width: constraints.maxWidth,
                              height: constraints.maxHeight,
                              child: Scrollbar(
                                controller: _horizontalController,
                                thumbVisibility: true,
                                notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                                child: SingleChildScrollView(
                                  controller: _horizontalController,
                                  scrollDirection: Axis.horizontal,
                                  child: SizedBox(
                                    width: tableWidth,
                                    height: constraints.maxHeight,
                                    child: Scrollbar(
                                      controller: _verticalController,
                                      thumbVisibility: true,
                                      notificationPredicate: (n) => n.metrics.axis == Axis.vertical,
                                      child: SingleChildScrollView(
                                        controller: _verticalController,
                                        scrollDirection: Axis.vertical,
                                        child: WebDataTable(
                                          header: Row(
                                            children: [
                                              SizedBox(
                                                width: isMobile ? 150 : 340,
                                                height: 42,
                                                child: TextField(
                                                  controller: _searchCtrl,
                                                  style: const TextStyle(fontSize: 13, color: Colors.black),
                                                  decoration: InputDecoration(
                                                    prefixIcon: const Icon(Icons.search, color: Colors.black54),
                                                    hintText: "Search vendor name...",
                                                    filled: true,
                                                    fillColor: Colors.white,
                                                    contentPadding: const EdgeInsets.symmetric(
                                                      horizontal: 12,
                                                      vertical: 10,
                                                    ),
                                                    border: OutlineInputBorder(
                                                      borderRadius: BorderRadius.circular(12),
                                                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                                    ),
                                                    enabledBorder: OutlineInputBorder(
                                                      borderRadius: BorderRadius.circular(12),
                                                      borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                                                    ),
                                                    focusedBorder: OutlineInputBorder(
                                                      borderRadius: BorderRadius.circular(12),
                                                      borderSide: const BorderSide(color: Color(0xFF0EA5E9)),
                                                    ),
                                                    suffixIcon: _searchCtrl.text.isEmpty
                                                        ? null
                                                        : IconButton(
                                                      icon: const Icon(Icons.clear),
                                                      onPressed: () {
                                                        _searchCtrl.clear();
                                                        setState(() => _filterTexts = null);
                                                      },
                                                    ),
                                                  ),
                                                  onChanged: (v) {
                                                    setState(() {
                                                      _filterTexts = v.trim().isEmpty
                                                          ? null
                                                          : v.trim().split(RegExp(r"\s+"));
                                                    });
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                          actions: const [],
                                          headingRowHeight: 40,
                                          dataRowHeight: 50,
                                          rowsPerPage: _rowsPerPage,
                                          source: WebDataTableSource(
                                            filterTexts: _filterTexts,
                                            primaryKeyName: 'vendorId',
                                            selectedRowKeys: _selectedRowKeys,
                                            columns: [
                                              WebDataColumn(
                                                name: 'sno',
                                                label: _headerCell(text: 'S.NO'),
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: Text(
                                                      value.toString(),
                                                      style: const TextStyle(fontWeight: FontWeight.w800),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (_) => '',
                                              ),
                                              WebDataColumn(
                                                name: 'vendorName',
                                                label: _headerCell(text: 'VENDOR NAME'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 260,
                                                      child: Text(
                                                        (value ?? '—').toString(),
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'mobileNo',
                                                label: _headerCell(text: 'MOBILE NO'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 160,
                                                      child: Text(
                                                        _fmtMobile((value ?? '—').toString()),
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'emailId',
                                                label: _headerCell(text: 'EMAIL ID'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 280,
                                                      child: Text(
                                                        (value == null || (value is String && value.trim().isEmpty))
                                                            ? '—'
                                                            : value.toString(),
                                                        overflow: TextOverflow.ellipsis,
                                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'details',
                                                label: _headerCell(text: 'DETAILS'),
                                                sortable: false,
                                                dataCell: (value) {
                                                  final v = value as VendorPostModel;
                                                  return DataCell(
                                                    Align(
                                                      alignment: Alignment.centerLeft,
                                                      child: _iconButton(
                                                        icon: LucideIcons.receipt,
                                                        tooltip: "Vendor Details",
                                                        color: Colors.blue.shade600,
                                                        onPressed: () => showVendorDetailsDialog(context, v),
                                                      ),
                                                    ),
                                                  );
                                                },
                                                filterText: (_) => '',
                                              ),
                                            ],
                                            rows: rows,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void showVendorDetailsDialog(BuildContext context, VendorPostModel vendor) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Vendor Details',
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => VendorDetailsDialog(vendor: vendor),
      transitionBuilder: (context, anim, sec, child) {
        final curved = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.96, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  // ✅ header cell
  Widget _headerCell({required String text}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  // ✅ icon button
  Widget _iconButton({
    required IconData icon,
    required String tooltip,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 500),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onPressed,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }
}

String _fmtMobile(String raw) {
  final s = raw.replaceAll(RegExp(r'\D'), '');
  if (s.length == 10) return '${s.substring(0, 5)} ${s.substring(5)}';
  return raw;
}

/// ======================= EMPTY STATE =======================
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.isSearch, this.onRetry});
  final bool isSearch;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 50),
              Icon(
                Icons.group_off_outlined,
                size: 120,
                color: theme.colorScheme.onSurface.withOpacity(0.25),
              ),
              const SizedBox(height: 16),
              Text(
                isSearch ? 'No matches found' : 'No Vendors found',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isSearch ? 'Try a different keyword or clear the search.' : 'You haven’t added any Vendors yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withOpacity(0.7),
                ),
                textAlign: TextAlign.center,
              ),
              if (!isSearch && onRetry != null) ...[
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// ======================= DETAILS DIALOG (YOUR UI) =======================
class VendorDetailsDialog extends StatelessWidget {
  const VendorDetailsDialog({super.key, required this.vendor});

  final VendorPostModel vendor;

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final isMobile = w < 720;

    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          constraints: BoxConstraints(
            maxWidth: 860,
            maxHeight: MediaQuery.sizeOf(context).height * 0.86,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                blurRadius: 26,
                spreadRadius: 1,
                offset: Offset(0, 18),
                color: Color(0x33000000),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _DialogHeader(
                  title: vendor.vendorName ?? 'Vendor Details',
                  subtitle: (vendor.vendorCode ?? '').trim().isEmpty
                      ? null
                      : 'Code: ${vendor.vendorCode}',
                ),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFFF8FAFC),
                                const Color(0xFFFFFFFF),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ),
                      SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _QuickBadgesRow(vendor: vendor),
                            const SizedBox(height: 14),

                            if (isMobile) ...[
                              _SectionCard(
                                title: 'Basic Info',
                                icon: Icons.info_outline_rounded,
                                child: _InfoGrid(
                                  columns: 1,
                                  children: [
                                    _InfoItem('Address', vendor.address),
                                    _InfoItem('GST No', vendor.gstNo),
                                    _InfoItem('Pincode', vendor.pinCode),
                                    _InfoItem('Country', vendor.country),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              _SectionCard(
                                title: 'Manufacturer',
                                icon: Icons.factory_outlined,
                                child: _InfoGrid(
                                  columns: 1,
                                  children: [
                                    _InfoItem('Name', vendor.manufacturer?.name),
                                    _InfoItem('Address', vendor.manufacturer?.address),
                                    _InfoItem('Phone', vendor.manufacturer?.phoneNo),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              _SectionCard(
                                title: 'Shipping',
                                icon: Icons.local_shipping_outlined,
                                child: _InfoGrid(
                                  columns: 1,
                                  children: [
                                    _InfoItem('Name', vendor.shipping?.name),
                                    _InfoItem('Address', vendor.shipping?.address),
                                    _InfoItem('Phone', vendor.shipping?.phoneNo),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              _SectionCard(
                                title: 'Bank Details',
                                icon: Icons.account_balance_outlined,
                                child: _InfoGrid(
                                  columns: 1,
                                  children: [
                                    _InfoItem('Bank Name', vendor.bankDetails?.bankName),
                                    _InfoItem('Branch', vendor.bankDetails?.branch),
                                    _InfoItem('IFSC', vendor.bankDetails?.ifscCode),
                                    _InfoItem('Account No', vendor.bankDetails?.accountNo),
                                    _InfoItem('Account Type', vendor.bankDetails?.accountType),
                                    _InfoItem('UPI ID', vendor.bankDetails?.upiId),
                                  ],
                                ),
                              ),
                            ] else ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _SectionCard(
                                      title: 'Basic Info',
                                      icon: Icons.info_outline_rounded,
                                      child: _InfoGrid(
                                        columns: 2,
                                        children: [
                                          _InfoItem('Address', vendor.address, span: 2),
                                          _InfoItem('GST No', vendor.gstNo),
                                          _InfoItem('Pincode', vendor.pinCode),
                                          _InfoItem('Country', vendor.country),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _SectionCard(
                                      title: 'Bank Details',
                                      icon: Icons.account_balance_outlined,
                                      child: _InfoGrid(
                                        columns: 2,
                                        children: [
                                          _InfoItem('Bank Name', vendor.bankDetails?.bankName),
                                          _InfoItem('Branch', vendor.bankDetails?.branch),
                                          _InfoItem('IFSC', vendor.bankDetails?.ifscCode),
                                          _InfoItem('Account No', vendor.bankDetails?.accountNo),
                                          _InfoItem('Account Type', vendor.bankDetails?.accountType),
                                          _InfoItem('UPI ID', vendor.bankDetails?.upiId),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _SectionCard(
                                      title: 'Manufacturer',
                                      icon: Icons.factory_outlined,
                                      child: _InfoGrid(
                                        columns: 2,
                                        children: [
                                          _InfoItem('Name', vendor.manufacturer?.name),
                                          _InfoItem('Phone', vendor.manufacturer?.phoneNo),
                                          _InfoItem('Address', vendor.manufacturer?.address, span: 2),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _SectionCard(
                                      title: 'Shipping',
                                      icon: Icons.local_shipping_outlined,
                                      child: _InfoGrid(
                                        columns: 2,
                                        children: [
                                          _InfoItem('Name', vendor.shipping?.name),
                                          _InfoItem('Phone', vendor.shipping?.phoneNo),
                                          _InfoItem('Address', vendor.shipping?.address, span: 2),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],

                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: 0,
                        left: 0,
                        right: 0,
                        child: IgnorePointer(
                          child: Container(
                            height: 14,
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                              ),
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
        ),
      ),
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({required this.title, this.subtitle});

  final String title;
  final String? subtitle;

  static const Color _navy = Color(0xFF0B1020);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: const BoxDecoration(color: _navy),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 3),
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
        Positioned(
          right: 10,
          top: 10,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: InkWell(
                onTap: () => Navigator.of(context).pop(),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.22),
                    border: Border.all(color: Colors.white.withOpacity(0.25)),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _QuickBadgesRow extends StatelessWidget {
  const _QuickBadgesRow({required this.vendor});
  final VendorPostModel vendor;

  @override
  Widget build(BuildContext context) {
    final chips = <Widget>[
      _MiniChip(
        icon: Icons.badge_outlined,
        label: (vendor.vendorCode ?? '').trim().isEmpty ? 'No Code' : vendor.vendorCode!,
      ),
      _MiniChip(
        icon: Icons.location_on_outlined,
        label: (vendor.country ?? '').trim().isEmpty ? 'Country -' : vendor.country!,
      ),
      _MiniChip(
        icon: Icons.receipt_long_outlined,
        label: (vendor.gstNo ?? '').trim().isEmpty ? 'GST -' : 'GST: ${vendor.gstNo}',
      ),
    ];

    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }
}

class _MiniChip extends StatelessWidget {
  const _MiniChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: const Color(0xFF334155)),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            offset: Offset(0, 6),
            color: Color(0x14000000),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7ED),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFDE68A)),
                ),
                child: Icon(icon, size: 18, color: const Color(0xFFB45309)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.children, required this.columns});

  final List<_InfoItem> children;
  final int columns;

  @override
  Widget build(BuildContext context) {
    const double gap = 12;
    return LayoutBuilder(
      builder: (context, c) {
        final col = math.max(1, columns);
        final itemW = (c.maxWidth - (gap * (col - 1))) / col;

        return Wrap(
          spacing: gap,
          runSpacing: 10,
          children: children.map((it) {
            final span = math.max(1, math.min(col, it.span));
            final width = span == col ? c.maxWidth : (itemW * span) + gap * (span - 1);
            return SizedBox(
              width: width,
              child: _DetailRow(label: it.label, value: it.value),
            );
          }).toList(),
        );
      },
    );
  }
}

class _InfoItem {
  final String label;
  final String? value;
  final int span; // 1..columns
  const _InfoItem(this.label, this.value, {this.span = 1});
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final display = (value == null || value!.trim().isEmpty) ? '-' : value!.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11.2,
            fontWeight: FontWeight.w700,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          display,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13.2,
            fontWeight: FontWeight.w700,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}
