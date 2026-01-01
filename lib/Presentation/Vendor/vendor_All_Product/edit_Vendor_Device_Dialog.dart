import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../Helper/helper.dart';
import '../../../Helper/helper_ShowDialog.dart';
import '../../../Models/Engineer/edge_Device_Model.dart';
import '../../../Models/Engineer/vendors/vendor_Device_Model.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Family.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_Registration.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';

class EditVendorDeviceDialog extends ConsumerStatefulWidget {
  final VendorDevice device;

  const EditVendorDeviceDialog({
    super.key,
    required this.device,
  });

  @override
  ConsumerState<EditVendorDeviceDialog> createState() => _EditVendorDeviceDialogState();
}

class _EditVendorDeviceDialogState extends ConsumerState<EditVendorDeviceDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _vendorDeviceNameCtrl;
  late final TextEditingController _productNameCtrl;
  late final TextEditingController _productCodeCtrl;

  bool _isSaving = false;
  EdgeDeviceModel? _selectedEdge;
  late bool _isActive;

  @override
  void initState() {
    super.initState();
    _vendorDeviceNameCtrl = TextEditingController(text: widget.device.vendorDeviceName);
    _productNameCtrl = TextEditingController(text: widget.device.productName);
    _productCodeCtrl = TextEditingController(text: widget.device.productCode);
    _isActive = widget.device.isActive;
  }

  @override
  void dispose() {
    _vendorDeviceNameCtrl.dispose();
    _productNameCtrl.dispose();
    _productCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final cfgNotifier = ref.read(VendorNotifier.notifier);

    final payload = VendorDevice(
      vendorDeviceId: widget.device.vendorDeviceId,
      vendorDeviceName: _vendorDeviceNameCtrl.text.trim(),
      edgeId: _selectedEdge?.edgeId.toString() ?? widget.device.edgeId,
      vendorId: widget.device.vendorId,
      productName: _selectedEdge?.productName ?? _productNameCtrl.text.trim(),
      productCode: _selectedEdge?.productCode ?? _productCodeCtrl.text.trim(),
      isActive: _isActive,
      sensors: widget.device.sensors,
      createdBy: widget.device.createdBy,
      createdDate: widget.device.createdDate,
      img: _selectedEdge?.img ?? widget.device.img,
    );

    try {
      print("ffxg"+payload.toString());
      final raw = await cfgNotifier.UpdateVendorDevice(payload);

      final Map<String, dynamic>? response = switch (raw) {
        Map<String, dynamic> m => m,
        String s => () {
          try {
            return (jsonDecode(s) as Map<String, dynamic>);
          } catch (_) {
            return null;
          }
        }(),
        _ => null,
      };

      if (response == null) {
        if (!mounted) return;
        Helper.showOverlayErrorMessage(context, "Request failed (invalid JSON).");
        return;
      }

      String _asString(dynamic v) => v?.toString() ?? "";
      int _asInt(dynamic v) {
        if (v is int) return v;
        if (v is String) return int.tryParse(v) ?? 0;
        return 0;
      }

      final dynamic data = response['Data'];
      final String msg = switch (data) {
        Map m => _asString(m['Msg']),
        _ => _asString(data),
      };

      final int userId = _asInt(response['UserId'] ?? (data is Map ? data['UserId'] : null));
      if (userId > 0) Helper.userId = userId.toString();

      if (!mounted) return;

      final m = msg.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("success") || m.contains("updated")) {
        await _showStatusDialog(
          context: context,
          type: LoginDialogType.success,
          title: 'Vendor device updated successfully',
          message: '',
        );
        if (!mounted) return;
        ref.invalidate(getAllVendorsDevices);
        Navigator.of(context).pop(true);
      } else {
        Helper.showOverlayErrorMessage(context, msg.isEmpty ? "Operation failed" : msg);
      }
    } catch (e) {
      if (mounted) {
        Helper.showOverlayErrorMessage(context, 'Error: $e');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final asyncEdges = ref.watch(getEdgeDevice);

    final w = MediaQuery.sizeOf(context).width;
    final isMobile = w < 620;

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 720,
          maxHeight: MediaQuery.sizeOf(context).height * 0.86,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            _DialogHeader(
              title: 'Edit Vendor Device',
              subtitle: 'Update device information',
              onClose: () => Navigator.of(context).pop(false),
            ),

            // Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Device ID (Read-only)
                      _SectionTitle(title: 'Device ID'),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Text(
                          widget.device.vendorDeviceId.toString(),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Edge Device (Optional - can change)
                      _SectionTitle(title: 'Edge Device (Optional)'),
                      const SizedBox(height: 10),
                      asyncEdges.when(
                        loading: () => const Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        error: (err, st) => Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'Failed to load edge devices',
                            style: TextStyle(color: Colors.red.shade700),
                          ),
                        ),
                        data: (edges) {
                          final list = edges.data1;
                          return DropdownButtonFormField<EdgeDeviceModel>(
                            value: _selectedEdge,
                            isExpanded: true,
                            items: [
                              DropdownMenuItem<EdgeDeviceModel>(
                                value: null,
                                child: Text(
                                  'Keep current: ${widget.device.productName}',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ),
                              ...list.map((e) {
                                return DropdownMenuItem<EdgeDeviceModel>(
                                  value: e,
                                  child: Row(
                                    children: [
                                      Icon(Icons.devices_rounded, size: 16, color: Colors.grey.shade600),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          '${e.productName} (${e.productCode})',
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                            ],
                            decoration: _inputDecoration(
                              hint: 'Select to change edge device',
                            ),
                            onChanged: (val) => setState(() => _selectedEdge = val),
                          );
                        },
                      ),

                      const SizedBox(height: 14),

                      // Vendor Device Name
                      _SectionTitle(title: 'Vendor Device Name'),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _vendorDeviceNameCtrl,
                        cursorColor: Colors.grey,
                        decoration: _inputDecoration(
                          hint: 'Ex: THAPS-W Vendor Edition',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter device name'
                            : null,
                      ),

                      const SizedBox(height: 14),

                      // Product Name (editable if not changing edge)
                      _SectionTitle(title: 'Product Name'),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _productNameCtrl,
                        enabled: _selectedEdge == null,
                        cursorColor: Colors.grey,
                        decoration: _inputDecoration(
                          hint: 'Product name',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter product name'
                            : null,
                      ),

                      const SizedBox(height: 14),

                      // Product Code (editable if not changing edge)
                      _SectionTitle(title: 'Product Code'),
                      const SizedBox(height: 10),
                      TextFormField(
                        controller: _productCodeCtrl,
                        enabled: _selectedEdge == null,
                        cursorColor: Colors.grey,
                        decoration: _inputDecoration(
                          hint: 'Product code',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Enter product code'
                            : null,
                      ),

                      const SizedBox(height: 14),

                      // Status Toggle
                      _SectionTitle(title: 'Status'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isActive ? Icons.check_circle : Icons.cancel,
                              color: _isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _isActive ? 'Active' : 'Inactive',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: _isActive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                ),
                              ),
                            ),
                            Switch(
                              value: _isActive,
                              activeColor: const Color(0xFF10B981),
                              onChanged: (val) => setState(() => _isActive = val),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Preview panel
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFDE68A)),
                              ),
                              child: const Icon(
                                Icons.info_outline_rounded,
                                color: Color(0xFFB45309),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Preview',
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Device: ${_vendorDeviceNameCtrl.text.trim().isEmpty ? '-' : _vendorDeviceNameCtrl.text.trim()} • '
                                        'Product: ${_selectedEdge?.productName ?? _productNameCtrl.text.trim()} • '
                                        'Status: ${_isActive ? 'Active' : 'Inactive'}',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: Color(0xFF475569),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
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

            // Footer
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: _isSaving ? null : () => Navigator.of(context).pop(false),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _isSaving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0EA5E9),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              'Update Device',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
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
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEF4444)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }
}

class _DialogHeader extends StatelessWidget {
  const _DialogHeader({
    required this.title,
    required this.subtitle,
    required this.onClose,
  });

  final String title;
  final String subtitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0EA5E9), Color(0xFF0284C7)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(18),
          topRight: Radius.circular(18),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              LucideIcons.pencil,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 13.5,
        fontWeight: FontWeight.w900,
        color: Color(0xFF0F172A),
      ),
    );
  }
}

Future<void> _showStatusDialog({
  required BuildContext context,
  required LoginDialogType type,
  required String title,
  required String message,
}) async {
  return showDialog(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            type == LoginDialogType.success ? Icons.check_circle : Icons.error,
            color: type == LoginDialogType.success ? Colors.green : Colors.red,
            size: 60,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          if (message.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(fontSize: 14),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
