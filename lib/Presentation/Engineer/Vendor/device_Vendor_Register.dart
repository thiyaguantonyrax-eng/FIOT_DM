import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fiotplatform_web/Models/Engineer/vendors/vendor_Device_Register_Model.dart';
import '../../../Helper/helper.dart';
import '../../../Helper/helper_ShowDialog.dart';
import '../../../Riverpod/engineer_Notifier/vendor_Notifier/vendor_Registration.dart';

const Color kBtn = Color(0xFF6B7280);

const LinearGradient gTitle = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF6B7280), Color(0xFF9CA3AF)],
);

const LinearGradient gBlue = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF2563EB), Color(0xFF60A5FA)],
);

const LinearGradient gPurple = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF7C3AED), Color(0xFFC4B5FD)],
);

const LinearGradient gGreen = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF16A34A), Color(0xFF86EFAC)],
);

const LinearGradient gOrange = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFF97316), Color(0xFFFED7AA)],
);

const LinearGradient gPink = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFDB2777), Color(0xFFF9A8D4)],
);

const LinearGradient gTeal = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFF0D9488), Color(0xFF5EEAD4)],
);

Future<VendorDeviceRegistration?> showVendorDeviceRegisterDialog(
    BuildContext context, {
      VendorDeviceRegistration? initial,
    }) {
  return showDialog<VendorDeviceRegistration>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _VendorDeviceRegisterDialog(initial: initial),
  );
}

class _VendorDeviceRegisterDialog extends ConsumerStatefulWidget {
  const _VendorDeviceRegisterDialog({super.key, this.initial});
  final VendorDeviceRegistration? initial;

  @override
  ConsumerState<_VendorDeviceRegisterDialog> createState() =>
      _VendorDeviceRegisterDialogState();
}

class _AttachmentRow {
  final TextEditingController nameCtrl;
  final TextEditingController urlCtrl;
  String? pickedFileName;
  bool isUploading = false;

  _AttachmentRow({String? initialName, String? initialUrl})
      : nameCtrl = TextEditingController(text: initialName ?? ''),
        urlCtrl = TextEditingController(text: initialUrl ?? '');

  void dispose() {
    nameCtrl.dispose();
    urlCtrl.dispose();
  }
}

class GradientText extends StatelessWidget {
  const GradientText(
      this.text, {
        super.key,
        required this.gradient,
        this.style,
        this.maxLines = 1,
      });

  final String text;
  final LinearGradient gradient;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) =>
          gradient.createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
      blendMode: BlendMode.srcIn,
      child: Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      ),
    );
  }
}

class _VendorDeviceRegisterDialogState extends ConsumerState<_VendorDeviceRegisterDialog> {

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _deviceNameCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _manufacturerCtrl;  // ✅ FIXED: Changed from _manufacturingCtrl
  late final TextEditingController _versionCtrl;
  late final TextEditingController _remarksCtrl;
  late final TextEditingController _datasheetNameCtrl;
  late final TextEditingController _datasheetUrlCtrl;

  bool _saving = false;
  bool _uploadingDatasheet = false;

  final List<_AttachmentRow> _attachments = [];

  bool get isEdit => widget.initial != null;

  @override
  void initState() {
    super.initState();

    _deviceNameCtrl = TextEditingController(text: widget.initial?.deviceName ?? "");
    _modelCtrl = TextEditingController(text: widget.initial?.model ?? "");
    _manufacturerCtrl = TextEditingController(text: widget.initial?.manufacturer ?? "");  // ✅ FIXED
    _versionCtrl = TextEditingController(text: widget.initial?.version ?? "");
    _remarksCtrl = TextEditingController(text: widget.initial?.remarks ?? "");

    final ds = widget.initial?.datasheetURL ?? "";  // ✅ FIXED: Changed from dataSheetUrl
    _datasheetUrlCtrl = TextEditingController(text: ds);
    _datasheetNameCtrl = TextEditingController(text: ds.isNotEmpty ? ds.split('/').last : "");

    // ✅ FIXED: Changed from attachments to attachements (single object)
    if (widget.initial?.attachements != null) {
      final att = widget.initial!.attachements!;
      final row = _AttachmentRow(
        initialName: att.fileName,
        initialUrl: att.fileURL,  // ✅ FIXED: Changed from fileUrl
      );
      row.pickedFileName = att.fileName;
      _attachments.add(row);
    }
  }

  @override
  void dispose() {
    _deviceNameCtrl.dispose();
    _modelCtrl.dispose();
    _manufacturerCtrl.dispose();  // ✅ FIXED
    _versionCtrl.dispose();
    _remarksCtrl.dispose();
    _datasheetNameCtrl.dispose();
    _datasheetUrlCtrl.dispose();
    for (final x in _attachments) {
      x.dispose();
    }
    super.dispose();
  }

  Widget _sectionHeader({
    required String title,
    String? subtitle,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: Color(0xFF111827),
                  ),
                ),
                if (subtitle != null && subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fieldTitle({
    required String title,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 13,
              color: Color(0xFF111827),
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _dec(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF9CA3AF)),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kBtn, width: 1.2),
      ),
      isDense: true,
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  Widget _FieldBlock({
    required LinearGradient iconGradient,
    required String title,
    required Widget field,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _fieldTitle(title: title),
        SizedBox(height: 44, child: field),
      ],
    );
  }

  ButtonStyle _btn() => ElevatedButton.styleFrom(
    backgroundColor: kBtn,
    foregroundColor: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
  );

  ButtonStyle _btnOutline() => OutlinedButton.styleFrom(
    foregroundColor: Colors.white,
    backgroundColor: kBtn,
    side: const BorderSide(color: kBtn),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );

  Widget _card({
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x08000000), blurRadius: 10, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader(
            title: title,
            subtitle: subtitle,
          ),
          child,
        ],
      ),
    );
  }

  Future<void> _pickDatasheet() async {
    try {
      setState(() => _uploadingDatasheet = true);

      final result = await FilePicker.platform.pickFiles(withData: true);
      if (result == null) {
        setState(() => _uploadingDatasheet = false);
        return;
      }

      final file = result.files.first;
      setState(() {
        _datasheetNameCtrl.text = file.name;
        _datasheetUrlCtrl.text = file.name;
        _uploadingDatasheet = false;
      });
    } catch (e) {
      setState(() => _uploadingDatasheet = false);
      if (mounted) {
        Helper.showOverlayErrorMessage(context, "Datasheet pick failed");
      }
    }
  }

  Future<void> _pickAttachment(_AttachmentRow row) async {
    setState(() => row.isUploading = true);

    final result = await FilePicker.platform.pickFiles(withData: true);
    if (result == null) {
      setState(() => row.isUploading = false);
      return;
    }

    final file = result.files.first;
    setState(() {
      row.pickedFileName = file.name;
      row.urlCtrl.text = file.name;
      if (row.nameCtrl.text.trim().isEmpty) row.nameCtrl.text = file.name;
      row.isUploading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    const helperTextStyle = TextStyle(fontSize: 12, color: Color(0xFF6B7280));

    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: const BoxDecoration(color: Color(0xFF0B1020)),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: kBtn.withOpacity(.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.app_registration, color: kBtn, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEdit ? "Update Vendor Device" : "Vendor Device Registration",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .2,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      tooltip: "Close",
                    ),
                  ],
                ),
              ),

              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: LayoutBuilder(
                      builder: (ctx, c) {
                        final twoCol = c.maxWidth >= 780;

                        final basicInfo = _card(
                          title: "Basic Information",
                          subtitle: "Enter device details like name, model and version",
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _FieldBlock(
                                      iconGradient: gPurple,
                                      title: "Device Name",
                                      field: TextFormField(
                                        style: const TextStyle(fontSize: 12),
                                        controller: _deviceNameCtrl,
                                        decoration: _dec("Enter Device Name"),
                                        validator: (v) => v!.trim().isEmpty
                                            ? "Enter device name"
                                            : null,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _FieldBlock(
                                      iconGradient: gTeal,
                                      title: "Model",
                                      field: TextFormField(
                                        style: const TextStyle(fontSize: 12),
                                        controller: _modelCtrl,
                                        decoration: _dec("Enter Model"),
                                        validator: (v) =>
                                        v!.trim().isEmpty ? "Enter model" : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: _FieldBlock(
                                      iconGradient: gOrange,
                                      title: "Manufacturer",  // ✅ FIXED: Changed label
                                      field: TextFormField(
                                        style: const TextStyle(fontSize: 12),
                                        controller: _manufacturerCtrl,  // ✅ FIXED
                                        decoration: _dec("Enter Manufacturer"),
                                        validator: (v) => v!.trim().isEmpty
                                            ? "Enter manufacturer"
                                            : null,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _FieldBlock(
                                      iconGradient: gPink,
                                      title: "Version",
                                      field: TextFormField(
                                        style: const TextStyle(fontSize: 12),
                                        controller: _versionCtrl,
                                        decoration: _dec("Enter Version"),
                                        validator: (v) => v!.trim().isEmpty
                                            ? "Enter version"
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              _fieldTitle(
                                title: "Remarks",
                              ),
                              TextFormField(
                                style: const TextStyle(fontSize: 12),
                                controller: _remarksCtrl,
                                maxLines: 2,
                                decoration: _dec("Enter Remarks"),
                              ),
                            ],
                          ),
                        );

                        final datasheet = _card(
                          title: "Datasheet",
                          subtitle: "Upload main datasheet for verification",
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _fieldTitle(
                                      title: "Main Datasheet File",
                                    ),
                                  ),
                                  _uploadingDatasheet
                                      ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                      : OutlinedButton.icon(
                                    style: _btnOutline(),
                                    icon: const Icon(Icons.upload_file, size: 18),
                                    label: const Text("Upload"),
                                    onPressed: _pickDatasheet,
                                  ),
                                ],
                              ),
                              if (_datasheetNameCtrl.text.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    "Selected: ${_datasheetNameCtrl.text}",
                                    style: helperTextStyle,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                          ),
                        );

                        final attachments = _card(
                          title: "Other Attachments",
                          subtitle: "Add certificates, images, documents (optional)",
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: _fieldTitle(
                                      title: "Attachment Files",
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    style: _btnOutline(),
                                    icon: const Icon(Icons.add),
                                    label: const Text("Add"),
                                    onPressed: () => setState(
                                          () => _attachments.add(_AttachmentRow()),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              if (_attachments.isEmpty)
                                const Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text("No attachments added.", style: helperTextStyle),
                                ),
                              Column(
                                children: List.generate(_attachments.length, (index) {
                                  final row = _attachments[index];
                                  return Container(
                                    margin: const EdgeInsets.symmetric(vertical: 8),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF9FAFB),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFE5E7EB)),
                                    ),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              _fieldTitle(
                                                title: "Attachment Name",
                                              ),
                                              SizedBox(
                                                height: 44,
                                                child: TextFormField(
                                                  style: const TextStyle(fontSize: 12),
                                                  controller: row.nameCtrl,
                                                  decoration: _dec("Enter attachment title"),
                                                ),
                                              ),
                                              const SizedBox(height: 10),
                                              Row(
                                                children: [
                                                  row.isUploading
                                                      ? const SizedBox(
                                                    height: 20,
                                                    width: 20,
                                                    child:
                                                    CircularProgressIndicator(strokeWidth: 2),
                                                  )
                                                      : OutlinedButton.icon(
                                                    style: _btnOutline(),
                                                    icon: const Icon(Icons.upload_file),
                                                    label: Text(row.pickedFileName == null
                                                        ? "Upload"
                                                        : "Change"),
                                                    onPressed: () => _pickAttachment(row),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  if (row.pickedFileName != null)
                                                    Expanded(
                                                      child: Text(
                                                        "Selected: ${row.pickedFileName}",
                                                        style: helperTextStyle,
                                                        overflow: TextOverflow.ellipsis,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_forever, color: Colors.red),
                                          onPressed: () {
                                            setState(() {
                                              final rm = _attachments.removeAt(index);
                                              rm.dispose();
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        );

                        if (twoCol) {
                          return Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: basicInfo),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        datasheet,
                                        const SizedBox(height: 16),
                                        attachments,
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                        }

                        return Column(
                          children: [
                            basicInfo,
                            const SizedBox(height: 16),
                            datasheet,
                            const SizedBox(height: 16),
                            attachments,
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              Container(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Fill all required details, then Save.",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF323F60),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      style: TextButton.styleFrom(foregroundColor: Colors.black),
                      child: const Text("Cancel"),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _saving ? null : _onSave,
                      icon: _saving
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(_saving ? "Saving..." : "Save"),
                      style: FilledButton.styleFrom(
                        backgroundColor: kBtn,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ],
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      // ✅ FIXED: Changed to single Attachments object (not array)
      String attachmentFileName = "";
      String attachmentFileURL = "";

      if (_attachments.isNotEmpty) {
        final firstAttachment = _attachments.first;
        attachmentFileName = firstAttachment.nameCtrl.text.trim();
        attachmentFileURL = firstAttachment.pickedFileName?.trim() ?? "";
      }

      final datasheetFilename = _datasheetUrlCtrl.text.trim();

      // ✅ FIXED: Using correct field names and types
      final result = VendorDeviceRegistration(
        deviceId: widget.initial?.deviceId ?? 0,  // ✅ int, not string
        deviceName: _deviceNameCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        manufacturer: _manufacturerCtrl.text.trim(),  // ✅ FIXED
        version: _versionCtrl.text.trim(),
        datasheetURL: datasheetFilename,  // ✅ FIXED
        requestBy: int.tryParse(Helper.userId) ?? 0,  // ✅ Added
        requestedDate: DateTime.now().toIso8601String(),  // ✅ Added
        status: "Pending",  // ✅ Added
        flag: 0,  // ✅ Added
        readytoUse: ReadyToUse(date: "", flag: 0),  // ✅ Added
        remarks: _remarksCtrl.text.trim(),
        isActive: true,
        attachements: Attachments(  // ✅ FIXED: Single object, not array
          fileName: attachmentFileName,
          fileURL: attachmentFileURL,
        ),
        reviewedDate: "",
        reviewedBy: "",
        approvedDate: "",
        approvedBy: "",
        approvedKey: "",
        verifiedDate: "",
        verifiedBy: "",
        verifiedKey: "",
        rejectedDate: "",
        rejectedBy: "",
      );

      final cfgNotifier = ref.read(VendorNotifier.notifier);

      final raw = isEdit
          ? await cfgNotifier.UpdateVendorDeviceRegis(result)
          : await cfgNotifier.AddVendorDeviceRegis(result);

      final Map<String, dynamic>? response = switch (raw) {
        Map<String, dynamic> m => m,
        String s => () {
          try {
            return jsonDecode(s) as Map<String, dynamic>;
          } catch (_) {
            return null;
          }
        }(),
        _ => null,
      };

      if (response == null) {
        if (!mounted) return;
        Helper.showOverlayErrorMessage(context, "Invalid response");
        return;
      }

      String _asString(dynamic v) => v?.toString() ?? "";

      final dynamic data = response["Data"];
      final String msg = switch (data) {
        Map m => _asString(m["Msg"]),
        _ => _asString(data),
      };

      if (!mounted) return;

      if (msg.toLowerCase().contains("success")) {
        await showLoginSuccessDialog(context);
        Navigator.pop(context, result);
      } else if (msg.toLowerCase().contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Error: $e")));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> showLoginSuccessDialog(BuildContext context) {
    return _showLoginDialog(
      context: context,
      type: LoginDialogType.success,
      title: "Saved Successfully",
      message: "",
      primaryText: "Continue",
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
        fg = const Color(0xFFF59E0B);
        icon = Icons.warning_rounded;
        break;
    }

    return showDialog<void>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, color: fg, size: 38),
            ),
            const SizedBox(height: 16),
            Text(title,
                style:
                const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            const SizedBox(height: 8),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54)),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onPrimary();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: kBtn,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(primaryText),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}