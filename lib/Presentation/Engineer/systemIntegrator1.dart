import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../Helper/Route_Helper.dart';
import '../../Helper/animated_Loading.dart';
import '../../Helper/helper.dart';
import '../../Models/systemIntegrator/integrator_Model.dart';
import '../../Models/systemIntegrator/system_Integrator_Model.dart';
import '../../Riverpod/systemIntegrator/system_Integtrator.dart';
import '../../Riverpod/systemIntegrator/system_Integrator_Assign_Notifier.dart';
import '../Engineer/system_Integrator_Registration.dart';
import '../System_Integrator/showdialog.dart';
import '../password_Screen.dart';

/// -------------------- Breadcrumb --------------------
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
        final isLast = i == items.length - 1;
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

        if (!isLast) {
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

/// -------------------- Screen --------------------
class SystemIntegratorTableWeb extends ConsumerStatefulWidget {
  const SystemIntegratorTableWeb({super.key});

  @override
  ConsumerState<SystemIntegratorTableWeb> createState() =>
      _SystemIntegratorTableWebState();
}

class _SystemIntegratorTableWebState
    extends ConsumerState<SystemIntegratorTableWeb> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  // WebDataTable state
  String _sortColumnName = 'integratorId';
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
    const kCellStyle =
    TextStyle(fontSize: kFontSize, color: Color(0xFF0F172A));

    final asyncList = ref.watch(
      getSystemIntegratorByEngineerNotifier(int.parse(Helper.Engineerid)),
    );

    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFC),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Text(
                    'System Integrator',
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
                        label: "System Integrator",
                        icon: Icons.people_alt_rounded,
                        onTap: null,
                      ),
                      BreadcrumbItem(
                        label: "Dashboard",
                        icon: Icons.home_rounded,
                        onTap: () => Navigator.pushNamed(
                          context,
                          Routes.engineer,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  InkWell(
                    onTap: () => _openAddDialog(context),
                    child: Container(
                      height: 40,
                      width: 180,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0EA5E9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add, color: Colors.white),
                          SizedBox(width: 5),
                          Text(
                            "Add Integrator",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Expanded(
                child: asyncList.when(
                  loading: () => Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Center(
                        child: LoadingHelperload.loaderWidget(),
                      ),
                    ],
                  ),
                  error: (e, _) => Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text('Failed to load: $e', style: kCellStyle),
                  ),
                  data: (data) {
                    final list = data is List<SystemIntegratorModel>
                        ? data
                        : (data as List)
                        .map((x) => x is SystemIntegratorModel
                        ? x
                        : SystemIntegratorModel.fromJson(
                      Map<String, dynamic>.from(x),
                    ))
                        .toList();

                    if (list.isEmpty) {
                      return _EmptyIntegrators(
                        isSearch: _searchCtrl.text.trim().isNotEmpty,
                        onRetry: () =>
                            ref.invalidate(getSystemIntegratorAllNotifier),
                      );
                    }

                    // ✅ FIX: store clients as LIST, and use a string primary key
                    final rows =
                    List<Map<String, dynamic>>.generate(list.length, (i) {
                      final d = list[i];

                      final clients = (d.clients is List)
                          ? (d.clients as List)
                          : <dynamic>[];

                      return {
                        'pk': d.integratorId.toString(), // ✅ string key
                        'sno': i + 1,
                        'integratorId': d.integratorId,
                        'integratorName': d.integratorName,
                        'clients': clients, // ✅ list (not int)
                        'clientsCount': clients.length,
                        'mobileNo': d.mobileNo,
                        'emailId': d.emailId,
                        'details' : d,
                        'action': d, // keep whole model
                      };
                    });

                    return Column(
                      children: [
                        Expanded(
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final double tableWidth =
                              math.max(constraints.maxWidth, 1100);

                              return SingleChildScrollView(
                                child: SizedBox(
                                  width: constraints.maxWidth,
                                  height: constraints.maxHeight,
                                  child: Scrollbar(
                                    controller: _horizontalController,
                                    thumbVisibility: true,
                                    notificationPredicate: (n) =>
                                    n.metrics.axis == Axis.horizontal,
                                    child: SingleChildScrollView(
                                      controller: _horizontalController,
                                      scrollDirection: Axis.horizontal,
                                      child: SizedBox(
                                        width: tableWidth,
                                        height: constraints.maxHeight,
                                        child: Scrollbar(
                                          controller: _verticalController,
                                          thumbVisibility: true,
                                          notificationPredicate: (n) =>
                                          n.metrics.axis == Axis.vertical,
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
                                                      style: const TextStyle(
                                                        fontSize: 13,
                                                        color: Colors.black,
                                                      ),
                                                      decoration:
                                                      InputDecoration(
                                                        prefixIcon: const Icon(
                                                          Icons.search,
                                                          color:
                                                          Colors.black54,
                                                        ),
                                                        hintText:
                                                        "Search name / email / mobile...",
                                                        filled: true,
                                                        fillColor: Colors.white,
                                                        contentPadding:
                                                        const EdgeInsets
                                                            .symmetric(
                                                          horizontal: 12,
                                                          vertical: 10,
                                                        ),
                                                        border:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius
                                                              .circular(12),
                                                          borderSide:
                                                          const BorderSide(
                                                            color: Color(
                                                                0xFFE2E8F0),
                                                          ),
                                                        ),
                                                        enabledBorder:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius
                                                              .circular(12),
                                                          borderSide:
                                                          const BorderSide(
                                                            color: Color(
                                                                0xFFE2E8F0),
                                                          ),
                                                        ),
                                                        focusedBorder:
                                                        OutlineInputBorder(
                                                          borderRadius:
                                                          BorderRadius
                                                              .circular(12),
                                                          borderSide:
                                                          const BorderSide(
                                                            color: Color(
                                                                0xFF0EA5E9),
                                                          ),
                                                        ),
                                                      ),
                                                      onChanged: (v) {
                                                        setState(() {
                                                          _filterTexts = v
                                                              .trim()
                                                              .isEmpty
                                                              ? null
                                                              : v
                                                              .trim()
                                                              .split(RegExp(
                                                              r"\s+"));
                                                        });
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              actions: const [],
                                              headingRowHeight: 40,
                                              dataRowHeight: 62,
                                              rowsPerPage: _rowsPerPage,
                                              source: WebDataTableSource(
                                                sortColumnName: _sortColumnName,
                                                sortAscending: _sortAscending,
                                                filterTexts: _filterTexts,
                                                primaryKeyName:
                                                'pk', // ✅ FIX
                                                selectedRowKeys: _selectedRowKeys,
                                                columns: [
                                                  WebDataColumn(
                                                    name: 'sno',
                                                    label: _headerCell(text: 'S.NO'),
                                                    dataCell: (v) => DataCell(
                                                      Align(
                                                        alignment: Alignment.centerLeft,
                                                        child: Text(
                                                          v.toString(),
                                                          style: const TextStyle(
                                                              fontWeight:
                                                              FontWeight
                                                                  .w800),
                                                        ),
                                                      ),
                                                    ),
                                                    filterText: (_) => '',
                                                  ),
                                                  WebDataColumn(
                                                    name: 'integratorName',
                                                    label: _headerCell(
                                                        text: 'NAME'),
                                                    sortable: true,
                                                    dataCell: (v) => DataCell(
                                                      Align(
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: SizedBox(
                                                          width: 220,
                                                          child: Text(
                                                            (v ?? '-')
                                                                .toString(),
                                                            overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                            style: const TextStyle(
                                                                fontWeight:
                                                                FontWeight
                                                                    .w700),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    filterText: (v) =>
                                                        (v ?? '').toString(),
                                                  ),
                                                  WebDataColumn(
                                                    name: 'mobileNo',
                                                    label: _headerCell(
                                                        text: 'MOBILE'),
                                                    sortable: true,
                                                    dataCell: (v) => DataCell(
                                                      Align(
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: SizedBox(
                                                          width: 140,
                                                          child: Text(
                                                            (v ?? '-')
                                                                .toString(),
                                                            overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                            style: const TextStyle(
                                                                fontWeight:
                                                                FontWeight
                                                                    .w700),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    filterText: (v) =>
                                                        (v ?? '').toString(),
                                                  ),
                                                  WebDataColumn(
                                                    name: 'emailId',
                                                    label: _headerCell(
                                                        text: 'EMAIL'),
                                                    sortable: true,
                                                    dataCell: (v) => DataCell(
                                                      Align(
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: SizedBox(
                                                          width: 240,
                                                          child: Text(
                                                            (v ?? '-')
                                                                .toString(),
                                                            overflow:
                                                            TextOverflow
                                                                .ellipsis,
                                                            style: const TextStyle(
                                                                fontWeight:
                                                                FontWeight
                                                                    .w700),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    filterText: (v) =>
                                                        (v ?? '').toString(),
                                                  ),
                                                  WebDataColumn(
                                                    name: 'details',
                                                    label: _headerCell(text: 'DETAILS'),
                                                    sortable: false,
                                                    dataCell: (v) {
                                                      final row = v as SystemIntegratorModel; // ✅ store model in rows map
                                                      return DataCell(
                                                        Align(
                                                          alignment: Alignment.centerLeft,
                                                          child: Row(
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: [
                                                              Tooltip(
                                                                message: 'View details',
                                                                child: InkWell(
                                                                  onTap: () => showIntegratorDetailsDialog(context, row),
                                                                  borderRadius: BorderRadius.circular(999),
                                                                  child: Container(
                                                                    padding: const EdgeInsets.all(7),
                                                                    decoration: const BoxDecoration(
                                                                      color: Color(0xFFE0F2FE),
                                                                      shape: BoxShape.circle,
                                                                    ),
                                                                    child: const Icon(
                                                                      Icons.report,
                                                                      size: 18,
                                                                      color: Color(0xFF1D4ED8),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    filterText: (_) => '',
                                                  ),
                                                  WebDataColumn(
                                                    name: 'clients',
                                                    label: _headerCell(
                                                        text: 'CLIENTS'),
                                                    sortable: false,
                                                    dataCell: (v) {
                                                      final clients =
                                                          (v as List?) ??
                                                              const [];
                                                      final count =
                                                          clients.length;

                                                      return DataCell(
                                                        Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Row(
                                                            mainAxisSize:
                                                            MainAxisSize
                                                                .min,
                                                            children: [
                                                              Container(
                                                                padding: const EdgeInsets
                                                                    .symmetric(
                                                                  horizontal:
                                                                  12,
                                                                  vertical: 8,
                                                                ),
                                                                decoration:
                                                                BoxDecoration(
                                                                  color: const Color(
                                                                      0xFFF1F5F9),
                                                                  borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                      999),
                                                                  border: Border.all(
                                                                      color: const Color(
                                                                          0xFFE2E8F0)),
                                                                ),
                                                                child: Text(
                                                                  '$count',
                                                                  style: const TextStyle(
                                                                      fontWeight:
                                                                      FontWeight
                                                                          .w800),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                  width: 8),
                                                              Tooltip(
                                                                message:
                                                                'View clients',
                                                                waitDuration:
                                                                const Duration(
                                                                    milliseconds:
                                                                    400),
                                                                child: InkWell(
                                                                  borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                      999),
                                                                  onTap: () =>
                                                                      _showClientsDialog(
                                                                          context,
                                                                          clients),
                                                                  child:
                                                                  Container(
                                                                    padding:
                                                                    const EdgeInsets
                                                                        .all(
                                                                        6),
                                                                    decoration:
                                                                    const BoxDecoration(
                                                                      color: Color(
                                                                          0xFFE0F2FE),
                                                                      shape: BoxShape
                                                                          .circle,
                                                                    ),
                                                                    child: const Icon(
                                                                      Icons.remove_red_eye_outlined,
                                                                      size: 18,
                                                                      color: Color(
                                                                          0xFF1D4ED8),
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    filterText: (_) => '',
                                                  ),
                                                  WebDataColumn(
                                                    name: 'action',
                                                    label: _headerCell(
                                                        text: 'ACTION'),
                                                    sortable: false,
                                                    dataCell: (v) {
                                                      final row =
                                                      v as SystemIntegratorModel;

                                                      return DataCell(
                                                        Align(
                                                          alignment: Alignment
                                                              .centerLeft,
                                                          child: Row(
                                                            mainAxisSize:
                                                            MainAxisSize
                                                                .min,
                                                            children: [
                                                              _iconButton(
                                                                icon: LucideIcons
                                                                    .pencil,
                                                                tooltip: "Edit",
                                                                color: const Color(
                                                                    0xFFF59E0B),
                                                                onPressed:
                                                                    () async {
                                                                  final result =
                                                                  await showSystemIntegratorRegisterDialog(
                                                                    context,
                                                                    barrierDismissible:
                                                                    false,
                                                                    initialData:
                                                                    {
                                                                      'IntegratorId':
                                                                      row.integratorId,
                                                                      'IntegratorName':
                                                                      row.integratorName,
                                                                      'MobileNo':
                                                                      row.mobileNo,
                                                                      'EmailId':
                                                                      row.emailId,
                                                                      'ImageUrl':
                                                                      row.imageUrl ??
                                                                          '',
                                                                      'CompanyName':
                                                                      row.companyName ??
                                                                          '',
                                                                      'BrandName':
                                                                      row.brandName ??
                                                                          '',
                                                                      'ContactPerson':
                                                                      row.contactPerson ??
                                                                          '',
                                                                      'AlternativeMobile':
                                                                      row.alternativeMobile ??
                                                                          '',
                                                                      'GSTIN':
                                                                      row.gstin ??
                                                                          '',
                                                                      'AadharNo':
                                                                      row.aadharNo ??
                                                                          '',
                                                                      'PAN':
                                                                      row.pan ??
                                                                          '',
                                                                      'WebSite':
                                                                      row.webSite ??
                                                                          '',
                                                                      'LogoUrl':
                                                                      row.logoUrl ??
                                                                          '',
                                                                      'AddressDetails':
                                                                      {
                                                                        'Address':
                                                                        row.addressDetails.address ??
                                                                            '',
                                                                        'City':
                                                                        row.addressDetails.city ??
                                                                            '',
                                                                        'State':
                                                                        row.addressDetails.state ??
                                                                            '',
                                                                        'Country':
                                                                        row.addressDetails.country ??
                                                                            '',
                                                                        'PinCode':
                                                                        row.addressDetails.pinCode ??
                                                                            '',
                                                                      },
                                                                      'BankDetails':
                                                                      {
                                                                        'BankName':
                                                                        row.bankDetails.bankName,
                                                                        'Branch':
                                                                        row.bankDetails.branch ??
                                                                            '',
                                                                        'IFSC_Code':
                                                                        row.bankDetails.ifscCode ??
                                                                            '',
                                                                        'AccountNo':
                                                                        row.bankDetails.accountNo ??
                                                                            '',
                                                                        'UPI_ID':
                                                                        row.bankDetails.upiId ??
                                                                            '',
                                                                      },
                                                                      'License': {
                                                                        'LicenseDate':
                                                                        row.license.licenseDate,
                                                                        'RenewDate':
                                                                        row.license.renewDate,
                                                                        'ExpiryDate':
                                                                        row.license.expiryDate,
                                                                      },
                                                                      'MobileKey':
                                                                      row.mobileKey,
                                                                      'CreatedBy':
                                                                      row.createdBy,
                                                                      'CreatedDate':
                                                                      row.createdDate
                                                                          .toString(),
                                                                      'IsActive':
                                                                      row.isActive,
                                                                      'RoleName':
                                                                      row.roleName,
                                                                      'Password':
                                                                      row.password,
                                                                    },
                                                                  );

                                                                  if (result ==
                                                                      true &&
                                                                      mounted) {
                                                                    ref.invalidate(
                                                                        getSystemIntegratorAllNotifier);
                                                                  }
                                                                },
                                                              ),
                                                              const SizedBox(
                                                                  width: 10),
                                                              _iconButton(
                                                                icon: LucideIcons
                                                                    .trash2,
                                                                tooltip:
                                                                "Delete",
                                                                color: const Color(
                                                                    0xFFEF4444),
                                                                onPressed:
                                                                    () async {
                                                                  final confirm =
                                                                  await showDialog<bool>(
                                                                    context:
                                                                    context,
                                                                    builder:
                                                                        (_) =>
                                                                        DeleteIntegratorDialog(
                                                                          integratorId:
                                                                          row.integratorId ??
                                                                              0,
                                                                        ),
                                                                  );

                                                                  if (confirm ==
                                                                      true &&
                                                                      mounted) {
                                                                    ref.invalidate(
                                                                        getSystemIntegratorAllNotifier);
                                                                  }
                                                                },
                                                              ),
                                                            ],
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
        ),
      ),
    );
  }

  void showIntegratorDetailsDialog(BuildContext context, SystemIntegratorModel si) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Integrator Details',
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => IntegratorDetailsDialog(si: si),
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


  void _openAddDialog(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ProviderScope(
        child: const SystemIntegratorRegisterDialog(),
      ),
    );
    if (result == true && mounted) {
      ref.invalidate(getSystemIntegratorAllNotifier);
    }
  }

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

/// -------------------- Clients dialog --------------------
Future<void> _showClientsDialog(BuildContext context, List<dynamic> clients) {
  return showDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) {
      final theme = Theme.of(ctx);
      final count = clients.length;

      return Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2FE),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.people_alt_rounded,
                            color: Color(0xFF1D4ED8)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Assigned Clients',
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '$count client${count == 1 ? '' : 's'} assigned to this integrator',
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () => Navigator.of(ctx).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  if (clients.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Text('No clients assigned'),
                    )
                  else
                    Flexible(
                      child: SizedBox(
                        height: math.min(400.0, 84.0 * clients.length),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: clients.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, index) {
                            final client = clients[index];
                            final name = _clientField(client, ['UserName']);
                            final mobile = _clientField(client, ['MobileNo']);
                            final email = _clientField(client, ['EmailId']);
                            final initial =
                            (name.isNotEmpty && name != '-') ? name[0].toUpperCase() : '?';

                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF9FAFB),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                Border.all(color: const Color(0xFFE5E7EB)),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: const Color(0xFFE0F2FE),
                                    child: Text(
                                      initial,
                                      style: const TextStyle(
                                        color: Color(0xFF1D4ED8),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: Color(0xFF0F172A),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          mobile,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF475569)),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          email,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF475569)),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

String _clientField(dynamic client, List<String> keys) {
  if (client is Map<String, dynamic>) {
    for (final k in keys) {
      final v = client[k];
      if (v != null && v.toString().trim().isNotEmpty) return v.toString();
    }
    return '-';
  }

  try {
    final map = client?.toJson?.call();
    if (map is Map<String, dynamic>) {
      for (final k in keys) {
        final v = map[k];
        if (v != null && v.toString().trim().isNotEmpty) return v.toString();
      }
    }
  } catch (_) {}
  return '-';
}

void openAssignUsersDialog(BuildContext context, int id) {
  showDialog(
    context: context,
    builder: (_) => ProviderScope(
      child: AssignUsersDialog(integratorId: id),
    ),
  );
}

/// Empty UI
class _EmptyIntegrators extends StatelessWidget {
  const _EmptyIntegrators({required this.isSearch, this.onRetry});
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
              const SizedBox(height: 80),
              Icon(Icons.group_off_outlined,
                  size: 120,
                  color: theme.colorScheme.onSurface.withOpacity(0.25)),
              const SizedBox(height: 16),
              Text(
                isSearch ? 'No matches found' : 'No integrators found',
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isSearch
                    ? 'Try a different keyword or clear the search.'
                    : 'You haven’t added any System Integrators yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withOpacity(0.7)),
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

class DeleteIntegratorDialog extends ConsumerStatefulWidget {
  const DeleteIntegratorDialog({super.key, required this.integratorId});
  final int integratorId;

  @override
  ConsumerState<DeleteIntegratorDialog> createState() =>
      _DeleteIntegratorDialogState();
}

class _DeleteIntegratorDialogState extends ConsumerState<DeleteIntegratorDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete integrator?'),
      content: const Text('This action cannot be undone.'),
      actionsPadding: const EdgeInsets.only(right: 16, bottom: 12),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        const SizedBox(width: 8),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
          onPressed: _isSubmitting ? null : _delete,
          child: _isSubmitting
              ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('Delete'),
        ),
      ],
    );
  }

  Future<void> _delete() async {
    setState(() => _isSubmitting = true);

    final notifier = ref.read(SystemIntegConfigNotifier.notifier);

    try {
      final ok = await notifier.DeleteIntegrator(widget.integratorId);
      if (!mounted) return;

      final m = ok.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("success")) {
        showLoginSuccessDialog(context);
        refresh();
        Future.delayed(const Duration(seconds: 1), () {
          if (mounted) Navigator.pop(context);
        });
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else if (m.contains("not registered")) {
        Helper.showOverlayErrorMessage(context, "User not registered");
      } else {
        Helper.showOverlayErrorMessage(context, "Something went wrong");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  void refresh() async {
    await ref.refresh(getSystemIntegratorAllNotifier);
  }

  Future<void> showLoginSuccessDialog(BuildContext context) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.success,
      title: 'Delete Successful',
      message: '',
      primaryText: 'Continue',
      onPrimary: () {},
    );
  }

  Future<void> _showLoginDialog({
    required BuildContext context,
    required LoginDialogType type,
    required String title,
    required String message,
    required String primaryText,
    required VoidCallback onPrimary,
    String? secondaryText,
    VoidCallback? onSecondary,
    bool barrierDismissible = false,
    String? smallDetail,
  }) {
    Color bg, fg;
    IconData icon;
    switch (type) {
      case LoginDialogType.success:
        bg = const Color(0xFFEFFAF1);
        fg = const Color(0xFF16A34A);
        icon = Icons.check_rounded;
        break;
      case LoginDialogType.failed:
        bg = const Color(0xFFFEF2F2);
        fg = const Color(0xFFDC2626);
        icon = Icons.close_rounded;
        break;
      case LoginDialogType.error:
        bg = const Color(0xFFFFF7ED);
        fg = const Color(0xFFF1B04C);
        icon = Icons.warning_rounded;
        break;
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: fg),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            if (smallDetail != null) ...[
              const SizedBox(height: 8),
              Text(
                smallDetail,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black38, fontSize: 12),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              children: [
                if (secondaryText != null && onSecondary != null) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onSecondary();
                      },
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFFE5E7EB)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                      ),
                      child: Text(secondaryText),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onPrimary();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: type == LoginDialogType.success
                          ? Colors.black
                          : (type == LoginDialogType.failed
                          ? const Color(0xFFDC2626)
                          : Colors.black),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    child: Text(primaryText),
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

class IntegratorDetailsDialog extends StatelessWidget {
  const IntegratorDetailsDialog({super.key, required this.si});
  final SystemIntegratorModel si;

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
            maxWidth: 900,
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
              children: [
                _DialogHeader(
                  title: (si.integratorName ?? 'System Integrator').toString(),
                  subtitle: (si.companyName ?? '').trim().isEmpty
                      ? null
                      : 'Company: ${si.companyName}',
                ),
                Expanded(
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: const [Color(0xFFF8FAFC), Color(0xFFFFFFFF)],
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
                            _IntegratorBadges(si: si),
                            const SizedBox(height: 14),

                            if (isMobile) ...[
                              _SectionCard(
                                title: 'Company Details',
                                icon: Icons.apartment_rounded,
                                child: _InfoGrid(
                                  columns: 1,
                                  children: [
                                    _InfoItem('Brand Name', si.brandName),
                                    _InfoItem('Contact Person', si.contactPerson),
                                    _InfoItem('Mobile', si.mobileNo),
                                    _InfoItem('Alt Mobile', si.alternativeMobile),
                                    _InfoItem('Email', si.emailId),
                                    _InfoItem('GSTIN', si.gstin),
                                    _InfoItem('Aadhar', si.aadharNo),
                                    _InfoItem('PAN', si.pan),
                                    _InfoItem('Website', si.webSite),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                              _SectionCard(
                                title: 'Address Details',
                                icon: Icons.location_on_outlined,
                                child: _InfoGrid(
                                  columns: 1,
                                  children: [
                                    _InfoItem('Address', si.addressDetails.address, span: 1),
                                    _InfoItem('City', si.addressDetails.city),
                                    _InfoItem('State', si.addressDetails.state),
                                    _InfoItem('Country', si.addressDetails.country),
                                    _InfoItem('PinCode', si.addressDetails.pinCode),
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
                                    _InfoItem('Bank Name', si.bankDetails.bankName),
                                    _InfoItem('Branch', si.bankDetails.branch),
                                    _InfoItem('IFSC', si.bankDetails.ifscCode),
                                    _InfoItem('Account No', si.bankDetails.accountNo),
                                    _InfoItem('UPI ID', si.bankDetails.upiId),
                                  ],
                                ),
                              ),
                            ] else ...[
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: _SectionCard(
                                      title: 'Company Details',
                                      icon: Icons.apartment_rounded,
                                      child: _InfoGrid(
                                        columns: 2,
                                        children: [
                                          _InfoItem('Brand Name', si.brandName),
                                          _InfoItem('Contact Person', si.contactPerson),
                                          _InfoItem('Mobile', si.mobileNo),
                                          _InfoItem('Alt Mobile', si.alternativeMobile),
                                          _InfoItem('Email', si.emailId, span: 2),
                                          _InfoItem('GSTIN', si.gstin),
                                          _InfoItem('PAN', si.pan),
                                          _InfoItem('Aadhar', si.aadharNo),
                                          _InfoItem('Website', si.webSite, span: 2),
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
                                          _InfoItem('Bank Name', si.bankDetails.bankName),
                                          _InfoItem('Branch', si.bankDetails.branch),
                                          _InfoItem('IFSC', si.bankDetails.ifscCode),
                                          _InfoItem('Account No', si.bankDetails.accountNo, span: 2),
                                          _InfoItem('UPI ID', si.bankDetails.upiId, span: 2),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _SectionCard(
                                title: 'Address Details',
                                icon: Icons.location_on_outlined,
                                child: _InfoGrid(
                                  columns: 2,
                                  children: [
                                    _InfoItem('Address', si.addressDetails.address, span: 2),
                                    _InfoItem('City', si.addressDetails.city),
                                    _InfoItem('State', si.addressDetails.state),
                                    _InfoItem('Country', si.addressDetails.country),
                                    _InfoItem('PinCode', si.addressDetails.pinCode),
                                  ],
                                ),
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

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0B1220), Color(0xFF0B1220)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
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
                      color: Color(0xFFFDE68A),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          InkWell(
            onTap: () => Navigator.of(context).pop(),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.22),
                border: Border.all(color: Colors.white.withOpacity(0.25)),
              ),
              child: const Icon(Icons.close_rounded, size: 18, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.icon, required this.child});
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
          BoxShadow(blurRadius: 10, offset: Offset(0, 6), color: Color(0x14000000)),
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
    const gap = 12.0;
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
            return SizedBox(width: width, child: _DetailRow(label: it.label, value: it.value));
          }).toList(),
        );
      },
    );
  }
}

class _InfoItem {
  final String label;
  final String? value;
  final int span;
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
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

class _IntegratorBadges extends StatelessWidget {
  const _IntegratorBadges({required this.si});
  final SystemIntegratorModel si;

  @override
  Widget build(BuildContext context) {
    Widget chip(IconData icon, String text) {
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
              text,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: Color(0xFF0F172A),
              ),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        chip(Icons.phone_iphone_rounded, (si.mobileNo ?? '-')),
        chip(Icons.mail_outline_rounded, (si.emailId ?? '-')),
      ],
    );
  }
}
