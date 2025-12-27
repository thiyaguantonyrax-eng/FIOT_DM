import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../Helper/helper.dart';
import '../../../Helper/image_Helper.dart';
import '../../../Models/Engineer/edge_Device_Model.dart';
import '../../../Models/Engineer/vendors/vendor_Device_Model.dart';
import '../../../Riverpod/engineer_Notifier/engineer_Family.dart';
import 'package:fiotplatform_web/Riverpod/engineer_Notifier/vendor_Notifier/vendor_Registration.dart';

import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_family.dart';

class AddVendorDeviceDialog extends ConsumerStatefulWidget {
  final int vendorId;

  const AddVendorDeviceDialog({
    super.key,
    required this.vendorId,
  });

  @override
  ConsumerState<AddVendorDeviceDialog> createState() =>
      _AddVendorDeviceDialogState();
}

class _AddVendorDeviceDialogState extends ConsumerState<AddVendorDeviceDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _vendorDeviceNameCtrl = TextEditingController();

  bool _isSaving = false;
  EdgeDeviceModel? _selectedEdge;

  @override
  void dispose() {
    _vendorDeviceNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedEdge == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an Edge Device')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final cfgNotifier = ref.read(VendorNotifier.notifier);

    final String createdBy = Helper.userId.isNotEmpty ? Helper.userId : '0';
    final String createdDate = DateTime.now().toIso8601String();

    final payload = VendorDevice(
      vendorDeviceId: 0,
      vendorDeviceName: _vendorDeviceNameCtrl.text.trim(),
      edgeId: _selectedEdge!.edgeId.toString(),
      vendorId: widget.vendorId,
      productName: _selectedEdge!.productName,
      productCode: _selectedEdge!.productCode,
      isActive: true,
      sensors: const [],
      createdBy: createdBy,
      createdDate: createdDate,
      img: _selectedEdge!.img,
    );

    try {
      final raw = await cfgNotifier.AddVendorDevice(payload);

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
      } else if (m.contains("success")) {
        await _showStatusDialog(
          context: context,
          type: LoginDialogType.success,
          title: 'Vendor device added successfully',
          message: '',
        );
        if (!mounted) return;
        ref.refresh(getAllVendorsDevices);
        Navigator.of(context).pop(true);
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else {
        Helper.showOverlayErrorMessage(context, msg.isEmpty ? "Operation failed" : msg);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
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
            // ✅ Header
            _DialogHeader(
              title: 'Add Vendor Device',
              subtitle: 'Select Edge device and give vendor device name',
              onClose: () => Navigator.of(context).pop(false),
            ),

            // ✅ Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionTitle(
                        title: 'Edge Device',
                      ),
                      const SizedBox(height: 10),

                      asyncEdges.when(
                        loading: () => const _NiceLoader(),
                        error: (err, st) => _ErrorRow(
                          text: 'Failed to load edge devices',
                          onRetry: () => ref.invalidate(getEdgeDevice),
                        ),
                        data: (edges) {
                          final list = edges.data1; // your provider result
                          final safeSelected = list.any((e) => e.edgeId == _selectedEdge?.edgeId)
                              ? _selectedEdge
                              : null;

                          return DropdownButtonFormField<EdgeDeviceModel>(
                            value: safeSelected,
                            isExpanded: true,
                            items: list.map((e) {
                              return DropdownMenuItem<EdgeDeviceModel>(
                                value: e,
                                child: _EdgeDropdownItem(edge: e),
                              );
                            }).toList(),
                            decoration: _inputDecoration(
                              hint: 'Select an edge device',
                            ),
                            validator: (v) => v == null ? 'Please select an Edge Device' : null,
                            onChanged: (val) => setState(() => _selectedEdge = val),
                          );
                        },
                      ),

                      const SizedBox(height: 14),

                      _SectionTitle(
                        title: 'Vendor Device Name',
                      ),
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

                      const SizedBox(height: 8),
                      Text(
                        'Tip: Use a clear name for vendor mapping.',
                        style: TextStyle(
                          fontSize: 12.2,
                          color: Colors.grey.shade600,
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Responsive preview panel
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
                                    'Vendor ID: ${widget.vendorId} • '
                                        'Edge: ${_selectedEdge?.productName ?? '-'} • '
                                        'Name: ${_vendorDeviceNameCtrl.text.trim().isEmpty ? '-' : _vendorDeviceNameCtrl.text.trim()}',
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

            // ✅ Footer
            Container(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
              ),
              child: isMobile
                  ? Column(
                children: [
                  _FooterButtons(
                    isSaving: _isSaving,
                    onCancel: () => Navigator.of(context).pop(false),
                    onSave: _submit,
                    fullWidth: true,
                  ),
                ],
              )
                  : Row(
                children: [
                  Expanded(
                    child: _FooterButtons(
                      isSaving: _isSaving,
                      onCancel: () => Navigator.of(context).pop(false),
                      onSave: _submit,
                      fullWidth: false,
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

  // ---------- UI Helpers ----------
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
        borderSide: const BorderSide(color: Color(0xFF383B43), width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
    if (imgValue == null) return null;
    final imgStr = imgValue.toString().trim();
    if (imgStr.isEmpty) return null;

    // if its URL, don't fetch bytes (let UI show icon); else fetch by id
    if (imgStr.startsWith('http://') || imgStr.startsWith('https://')) return null;

    try {
      return await Base64ImageHelper.fetchImageBytesById(imgStr);
    } catch (_) {
      return null;
    }
  }

  Future<void> _showStatusDialog({
    required BuildContext context,
    required LoginDialogType type,
    required String title,
    required String message,
  }) async {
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
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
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
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// -------------------- Header --------------------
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
      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0B1220), Color(0xFF0B1220)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.22),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white.withOpacity(0.25)),
            ),
            child: const Icon(Icons.add_circle_outline_rounded, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.2,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFFDE68A),
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onClose,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.all(8),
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

/// -------------------- Section Title --------------------
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 13.8,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }
}

/// -------------------- Dropdown Item --------------------
class _EdgeDropdownItem extends StatelessWidget {
  const _EdgeDropdownItem({required this.edge});
  final EdgeDeviceModel edge;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _EdgeThumb(img: edge.img),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                edge.productName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _EdgeThumb extends ConsumerWidget {
  const _EdgeThumb({required this.img});
  final dynamic img;

  @override
  Widget build(BuildContext context, WidgetRef ref) {

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 44,
        width: 44,
        child: FutureBuilder<Uint8List?>(
          future: _getImageBytes(img),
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

            return const Icon(Icons.devices_other, size: 30);
          },
        ),
      ),
    );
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


}

/// -------------------- Footer Buttons --------------------
class _FooterButtons extends StatelessWidget {
  const _FooterButtons({
    required this.isSaving,
    required this.onCancel,
    required this.onSave,
    required this.fullWidth,
  });

  final bool isSaving;
  final VoidCallback onCancel;
  final VoidCallback onSave;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final cancel = OutlinedButton(
      onPressed: isSaving ? null : onCancel,
      style: OutlinedButton.styleFrom(
        side: const BorderSide(color: Color(0xFFE2E8F0)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: const Text(
        'Cancel',
        style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF475569)),
      ),
    );

    final save = ElevatedButton.icon(
      onPressed: isSaving ? null : onSave,
      icon: isSaving
          ? const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      )
          : const Icon(Icons.save_rounded),
      label: Text(isSaving ? 'Saving...' : 'Save'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0B1220),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
    );

    if (fullWidth) {
      return Column(
        children: [
          SizedBox(width: double.infinity, child: save),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: cancel),
        ],
      );
    }

    return Row(
      children: [
        Expanded(child: cancel),
        const SizedBox(width: 10),
        Expanded(child: save),
      ],
    );
  }
}

/// -------------------- Loading + Error --------------------
class _NiceLoader extends StatelessWidget {
  const _NiceLoader();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: const LinearProgressIndicator(minHeight: 3),
    );
  }
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow({required this.text, required this.onRetry});
  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(text, style: const TextStyle(color: Colors.black54)),
        ),
        IconButton(
          tooltip: 'Retry',
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }
}

enum LoginDialogType { success, failed, error }
