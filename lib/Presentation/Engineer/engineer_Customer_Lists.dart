import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_data_table/web_data_table.dart';
import '../../Helper/animated_Loading.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/User/getAllUser.dart';
import '../../Riverpod/dashboard_notifier.dart';
import '../../Helper/Route_Helper.dart';
import 'package:flutter/foundation.dart';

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
  final Color activeColor;
  final Color inactiveColor;

  const BreadcrumbNav({
    super.key,
    required this.items,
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
              Icon(Icons.chevron_left_rounded,
                  size: 18, color: inactiveColor),
            ],
          );
        }
        return crumb;
      }),
    );
  }
}

class EngineerUserTableWeb extends ConsumerStatefulWidget {
  const EngineerUserTableWeb({super.key});

  @override
  ConsumerState<EngineerUserTableWeb> createState() => _EngineerUserTableWebState();
}

class _EngineerUserTableWebState extends ConsumerState<EngineerUserTableWeb> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  // WebDataTable required state
  String _sortColumnName = 'userName';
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

    final asyncUsers = ref.watch(getAllUserNotifier('all'));
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ✅ TOP BAR (same format as ComponentTable)
          Row(
            children: [
              const Text(
                'Users',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                  fontSize: 30,
                ),
              ),
              const Spacer(),
              BreadcrumbNav(
                items: [
                  const BreadcrumbItem(label: "Users", onTap: null),
                  BreadcrumbItem(
                    label: "Dashboard",
                    onTap: () => Navigator.pushNamed(context, Routes.engineer),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: asyncUsers.when(
              loading: () => Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children:  [
                  Center(
                    child: LoadingHelperload.loaderWidget(),
                  ),
                ],
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Failed to load: $e', style: kCellStyle),
              ),
              data: (UserResponse resp) {
                final items = resp.data;

                // ✅ WebDataTable rows
                final rows = List<Map<String, dynamic>>.generate(items.length, (i) {
                  final u = items[i];

                  final userName = (u.userName).trim();
                  final mobile = (u.mobileNo).trim();
                  final email = (u.emailId).trim();
                  final IMG = (u.imageUrl).trim();


                  return {
                    'sno': i + 1,
                    'profile': IMG.isEmpty ? '—' : IMG,
                    'userName': userName.isEmpty ? '—' : userName,
                    'mobileNo': mobile.isEmpty ? '—' : _fmtMobile(mobile),
                    'emailId': email.isEmpty ? '—' : email,
                    'raw': u,
                  };
                });

                return Column(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          // ✅ Fixed table width to avoid unbounded crash
                          final double tableWidth =
                          math.max(constraints.maxWidth, 980);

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
                                              // ✅ Search (same as ComponentTable)
                                              SizedBox(
                                                width: isMobile ? 150 : 340,
                                                height: 42,
                                                child: TextField(
                                                  controller: _searchCtrl,
                                                  style: const TextStyle(
                                                      fontSize: 13,
                                                      color: Colors.black),
                                                  decoration: InputDecoration(
                                                    prefixIcon: const Icon(
                                                      Icons.search,
                                                      color: Colors.black54,
                                                    ),
                                                    hintText:
                                                    "Search name / mobile / email...",
                                                    filled: true,
                                                    fillColor: Colors.white,
                                                    contentPadding:
                                                    const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                        vertical: 10),
                                                    border: OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          12),
                                                      borderSide:
                                                      const BorderSide(
                                                        color:
                                                        Color(0xFFE2E8F0),
                                                      ),
                                                    ),
                                                    enabledBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          12),
                                                      borderSide:
                                                      const BorderSide(
                                                        color:
                                                        Color(0xFFE2E8F0),
                                                      ),
                                                    ),
                                                    focusedBorder:
                                                    OutlineInputBorder(
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          12),
                                                      borderSide:
                                                      const BorderSide(
                                                        color:
                                                        Color(0xFF0EA5E9),
                                                      ),
                                                    ),
                                                    suffixIcon:
                                                    _searchCtrl.text.isEmpty
                                                        ? null
                                                        : IconButton(
                                                      icon: const Icon(
                                                          Icons.clear),
                                                      onPressed: () {
                                                        _searchCtrl
                                                            .clear();
                                                        setState(() {
                                                          _filterTexts =
                                                          null;
                                                        });
                                                      },
                                                    ),
                                                  ),
                                                  onChanged: (v) {
                                                    setState(() {
                                                      _filterTexts =
                                                      v.trim().isEmpty
                                                          ? null
                                                          : v.trim().split(
                                                          RegExp(r"\s+"));
                                                    });
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                          actions: const [],
                                          headingRowHeight: 40,
                                          dataRowHeight: 56,
                                          rowsPerPage: _rowsPerPage,
                                          source: WebDataTableSource(
                                            filterTexts: _filterTexts,
                                            selectedRowKeys: _selectedRowKeys,
                                            columns: [
                                              WebDataColumn(
                                                name: 'sno',
                                                label: _headerCell(text: 'S.NO'),
                                                sortable: false,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: Text(
                                                      value.toString(),
                                                      style: const TextStyle(
                                                          fontWeight:
                                                          FontWeight.w800),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (_) => '',
                                              ),
                                              WebDataColumn(
                                                name: 'profile',
                                                label: _headerCell(text: 'PROFILE IMAGE'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.center,
                                                    child: SizedBox(
                                                      width: 88,
                                                      child: ImageUrlsCell(urls: value, textStyle: kCellStyle),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) => (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'userName',
                                                label:
                                                _headerCell(text: 'USER NAME'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 220,
                                                      child: Text(
                                                        (value ?? '—').toString(),
                                                        overflow:
                                                        TextOverflow.ellipsis,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                          FontWeight.w700,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) =>
                                                    (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'mobileNo',
                                                label:
                                                _headerCell(text: 'MOBILE NO'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 180,
                                                      child: Text(
                                                        (value ?? '—').toString(),
                                                        overflow:
                                                        TextOverflow.ellipsis,
                                                        style: kCellStyle,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) =>
                                                    (v ?? '').toString(),
                                              ),
                                              WebDataColumn(
                                                name: 'emailId',
                                                label:
                                                _headerCell(text: 'EMAIL ID'),
                                                sortable: true,
                                                dataCell: (value) => DataCell(
                                                  Align(
                                                    alignment: Alignment.centerLeft,
                                                    child: SizedBox(
                                                      width: 320,
                                                      child: Text(
                                                        (value ?? '—').toString(),
                                                        overflow:
                                                        TextOverflow.ellipsis,
                                                        style: kCellStyle,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                                filterText: (v) =>
                                                    (v ?? '').toString(),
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
}

// ✅ Mobile format helper
String _fmtMobile(String raw) {
  final s = raw.replaceAll(RegExp(r'\D'), '');
  if (s.length == 10) {
    return '${s.substring(0, 5)} ${s.substring(5)}';
  }
  return raw;
}

class ImageUrlsCell extends StatelessWidget {
  final String urls;
  final TextStyle textStyle;
  const ImageUrlsCell({super.key, required this.urls, required this.textStyle});

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return Text('—', style: textStyle);

    print("url===${urls}");

    final url = urls.trim();
    if (url.isEmpty) return Text('—', style: textStyle);

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 44,
        width: 44,
        child: FutureBuilder<Uint8List?>(
          future: _getImageBytes(url),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 1.5)),
              );
            }

            if (snapshot.hasData && snapshot.data != null) {
              return Image.memory(
                snapshot.data!,
                height: 45,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              );
            }

            return const Icon(Icons.person, size: 30);
          },
        ),
      ),
    );
  }
}

Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
  if (imgValue == null) return null;

  final imgStr = imgValue.toString().trim();
  if (kDebugMode) {
    print("imgStr ===> $imgStr");
  }

  // If it's already a URL, let Image.network handle elsewhere or return null.
  if (imgStr.startsWith('http://') || imgStr.startsWith('https://')) {
    return null;
  }

  // your helper: fetch by id/base64
  return await Base64ImageHelper.fetchImageBytesById(imgStr);
}
