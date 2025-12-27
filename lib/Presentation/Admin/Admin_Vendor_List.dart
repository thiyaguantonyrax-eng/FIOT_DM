import 'dart:convert';
import 'package:fiotplatform_web/Presentation/Engineer/Vendor/vendor_Device_Add_Dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fiotplatform_web/Models/Engineer/vendors/vendor_Lists.dart' show VendorData;
import 'package:fiotplatform_web/Presentation/Engineer/Vendor/vendor_Registration.dart';
import 'package:fiotplatform_web/Riverpod/engineer_Notifier/vendor_Notifier/vendor_Registration.dart' show VendorNotifier;
import 'package:fiotplatform_web/Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart' show getAllVendors;
import 'package:fiotplatform_web/Helper/helper.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const double _kFontSize = 13.0;

const TextStyle _kCellStyle = TextStyle(
  fontSize: _kFontSize,
  color: Color(0xFF0F172A),
);

const Color _kHeaderBgColor = Color(0xFF52596C);

const TextStyle _kHeaderTextStyle = TextStyle(
  fontSize: _kFontSize,
  fontWeight: FontWeight.w700,
  color: Color(0xFF0F172A),
);

class VendorTableWeb extends ConsumerStatefulWidget {
  const VendorTableWeb({super.key});

  @override
  ConsumerState<VendorTableWeb> createState() => _VendorTableWebState();
}

class _VendorTableWebState extends ConsumerState<VendorTableWeb> {
  final ScrollController _verticalController = ScrollController();
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncList = ref.watch(getAllVendors);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  const Icon(Icons.store_mall_directory, size: 30),
                  const SizedBox(width: 8),
                  const Text(
                    'Vendors',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontSize: 20,
                    ),
                  ),
                  const Spacer(),
                  // Add vendor
                  InkWell(
                    onTap: () async {
                      final result = await showDialog<bool>(
                        context: context,
                        barrierDismissible: false,
                        builder: (_) => const VendorRegisterDialog(),
                      );
                      if (result == true && mounted) {
                        ref.invalidate(getAllVendors);
                      }
                    },
                    child: const CircleAvatar(
                      backgroundColor: Colors.black,
                      child: Icon(Icons.add, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),

            asyncList.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text('Failed to load: $e', style: _kCellStyle),
              ),
              data: (resp) {
                final List<VendorData> items = resp.data;
                return LayoutBuilder(
                  builder: (context, constraints) {
                    return Scrollbar(
                      controller: _verticalController,
                      thumbVisibility: true,
                      child: SingleChildScrollView(
                        controller: _verticalController,
                        padding: const EdgeInsets.only(bottom: 12),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minWidth: constraints.maxWidth),
                          child: Theme(
                            data: Theme.of(context).copyWith(
                              dataTableTheme: const DataTableThemeData(
                                headingRowColor: WidgetStatePropertyAll(_kHeaderBgColor),
                                headingRowHeight: 44,
                              ),
                            ),
                            child: DataTable(
                              headingTextStyle: _kHeaderTextStyle,
                              dataTextStyle: _kCellStyle,
                              columns: const [
                                DataColumn(label: Text('S.No',style: TextStyle(color: Colors.white),)),
                                DataColumn(label: Row(
                                  children: [
                                    Text('Vendor Name',style: TextStyle(color: Colors.white),),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.person, size: 18,color: Colors.white),
                                  ],
                                )),
                                DataColumn(label: Row(
                                  children: [
                                    Text('Mobile No',style: TextStyle(color: Colors.white)),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.phone, size: 18,color: Colors.white),
                                  ],
                                )),
                                DataColumn(label: Row(
                                  children: [
                                    Text('Email Id',style: TextStyle(color: Colors.white),),
                                    const SizedBox(width: 8),
                                    const Icon(Icons.email, size: 18,color: Colors.white),
                                  ],
                                )),
                                DataColumn(label: Text('Actions',style: TextStyle(color: Colors.white),)),
                              ],
                              rows: List<DataRow>.generate(items.length, (index) {
                                final v = items[index];
                                final vendorName = (v.vendorName).trim();
                                final mobile = (v.mobileNo).trim();
                                final email = (v.emailId).trim();

                                final List<DataCell> cells = [

                                  DataCell(SizedBox(
                                    width: 60,
                                    child: Text(
                                      '${index + 1}',
                                      style: _kCellStyle,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )),

                                  DataCell(SizedBox(
                                    width: 260,
                                    child: Text(
                                      vendorName.isEmpty ? '—' : vendorName,
                                      style: _kCellStyle,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )),

                                  DataCell(SizedBox(
                                    width: 160,
                                    child: Text(
                                      mobile.isEmpty ? '—' : _fmtMobile(mobile),
                                      style: _kCellStyle,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )),

                                  DataCell(SizedBox(
                                    width: 260,
                                    child: Text(
                                      email.isEmpty ? '—' : email,
                                      style: _kCellStyle,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  )),



                                  DataCell(
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [

                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            /*_iconButton(
                                              icon: LucideIcons.plus,
                                              tooltip: "Add",
                                              color: Colors.green.shade600,
                                              onPressed:() async {
                                                final result = await showDialog<bool>(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (_) => AddVendorDeviceDialog(vendorId: v.vendorId),
                                                );
                                                if (result == true && mounted) {
                                                  ref.invalidate(getAllVendors);
                                                }
                                              },
                                            ),
                                            SizedBox(width: 8),*/
                                            _iconButton(
                                              icon: LucideIcons.pencil,
                                              tooltip: "Edit",
                                              color: Colors.amber.shade700,
                                              onPressed:() async {
                                                final result = await showDialog<bool>(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (_) => VendorRegisterDialog(
                                                    initialData: {
                                                      'VendorId': v.vendorId,
                                                      'VendorName': v.vendorName,
                                                      'MobileNo': v.mobileNo,
                                                      'EmailId': v.emailId,
                                                      'RoleName': v.roleName,
                                                      'Password': v.password,
                                                    },
                                                  ),
                                                );
                                                if (result == true && mounted) {
                                                  ref.invalidate(getAllVendors);
                                                }
                                              },
                                            ),
                                            SizedBox(width: 8),
                                            _iconButton(
                                              icon: LucideIcons.delete,
                                              tooltip: "Delete",
                                              color: Colors.red.shade600,
                                              onPressed:() async {
                                                final confirm = await showDialog<bool>(
                                                  context: context,
                                                  barrierDismissible: false,
                                                  builder: (_) => DeleteVendorDialog(vendorId: v.vendorId ?? 0),
                                                );
                                                if (confirm == true && mounted) {
                                                  ref.invalidate(getAllVendors);
                                                }
                                              },
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),

                                ];
                                assert(cells.length == 5, 'Row ${index + 1} does not have 5 cells');
                                return DataRow.byIndex(index: index, cells: cells);
                              }),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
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
        borderRadius: BorderRadius.circular(8),
        onTap: onPressed,
        child: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
      ),
    );
  }
}

class DeleteVendorDialog extends ConsumerStatefulWidget {
  const DeleteVendorDialog({super.key, required this.vendorId});
  final int vendorId;

  @override
  ConsumerState<DeleteVendorDialog> createState() => _DeleteVendorDialogState();
}

class _DeleteVendorDialogState extends ConsumerState<DeleteVendorDialog> {
  bool _isSubmitting = false;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Delete vendor?'),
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
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('Delete'),
        ),
      ],
    );
  }

  Future<void> _delete() async {
    setState(() => _isSubmitting = true);

    final notifier = ref.read(VendorNotifier.notifier);

    try {
      final ok = await notifier.DeleteVendor(widget.vendorId);
      if (!mounted) return;

      final m = ok.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("success")) {
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: 'Delete Successful',
          message: '',
          primaryText: 'Continue',
          onPrimary: () {},
        );
        if (!mounted) return;
        Navigator.of(context).pop(true); // tell caller to refresh
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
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
        fg = const Color(0xFFF59E0B);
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
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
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
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                          : (type == LoginDialogType.failed ? const Color(0xFFDC2626) : Colors.black),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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

String _fmtMobile(String raw) {
  final s = raw.replaceAll(RegExp(r'\D'), '');
  if (s.length == 10) return '${s.substring(0, 5)} ${s.substring(5)}'; // 98765 43210
  return raw;
}

String safeToText(dynamic v) {
  if (v == null) return 'null';
  if (v is String || v is num || v is bool) return v.toString();
  try {
    return jsonEncode(v);
  } catch (_) {
    return v.toString();
  }
}

enum LoginDialogType { success, failed, error }
