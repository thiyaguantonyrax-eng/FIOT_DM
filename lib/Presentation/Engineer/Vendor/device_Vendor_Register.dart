import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:fiotplatform_web/Models/Engineer/vendors/vendor_Device_Register_Model.dart';

/// You can change this to your brand color
const Color _primaryColor = Color(0xFF2563EB);
const Color _yellowButtonColor = Color(0xFFF1B04C);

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

class _VendorDeviceRegisterDialog extends StatefulWidget {
  const _VendorDeviceRegisterDialog({super.key, this.initial});

  final VendorDeviceRegistration? initial;

  @override
  State<_VendorDeviceRegisterDialog> createState() =>
      _VendorDeviceRegisterDialogState();
}

/// Helper row for attachment fields (multiple)
class _AttachmentRow {
  final TextEditingController nameCtrl;
  final TextEditingController urlCtrl;
  String? pickedFileName;

  _AttachmentRow({
    String? initialName,
    String? initialUrl,
  })  : nameCtrl = TextEditingController(text: initialName ?? ''),
        urlCtrl = TextEditingController(text: initialUrl ?? '');

  void dispose() {
    nameCtrl.dispose();
    urlCtrl.dispose();
  }
}

class _VendorDeviceRegisterDialogState
    extends State<_VendorDeviceRegisterDialog> {
  final _formKey = GlobalKey<FormState>();

  // Basic fields
  late final TextEditingController _deviceNameCtrl;
  late final TextEditingController _modelCtrl;
  late final TextEditingController _manufacturingCtrl;
  late final TextEditingController _versionCtrl;

  // Main datasheet (this is also an attachment conceptually)
  late final TextEditingController _datasheetNameCtrl;
  late final TextEditingController _datasheetUrlCtrl;

  bool _saving = false;

  bool _uploadingDatasheet = false;
  bool _uploadingAttachment = false;

  String? _pickedDatasheetName;

  // Multiple attachments (each attachment has Name + URL textfield)
  final List<_AttachmentRow> _attachments = [];

  @override
  void initState() {
    super.initState();

    // main fields
    _deviceNameCtrl =
        TextEditingController(text: widget.initial?.deviceName ?? '');
    _modelCtrl = TextEditingController(text: widget.initial?.model ?? '');
    _manufacturingCtrl =
        TextEditingController(text: widget.initial?.manufacturing ?? '');
    _versionCtrl = TextEditingController(text: widget.initial?.version ?? '');

    // main datasheet (single attachment)
    _datasheetNameCtrl = TextEditingController();
    _datasheetUrlCtrl =
        TextEditingController(text: widget.initial?.dataSheetUrl ?? '');

    // multiple attachments from initial model (if any)
    if (widget.initial?.attachments != null) {
      for (final att in widget.initial!.attachments!) {
        _attachments.add(
          _AttachmentRow(
            initialName: att.fileName,
            initialUrl: att.fileUrl,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _deviceNameCtrl.dispose();
    _modelCtrl.dispose();
    _manufacturingCtrl.dispose();
    _versionCtrl.dispose();
    _datasheetNameCtrl.dispose();
    _datasheetUrlCtrl.dispose();

    for (final r in _attachments) {
      r.dispose();
    }

    super.dispose();
  }

  void _onCancel() {
    Navigator.of(context).pop();
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final List<DeviceAttachment> attachments = _attachments
        .where((row) =>
    row.nameCtrl.text.trim().isNotEmpty ||
        row.urlCtrl.text.trim().isNotEmpty)
        .map((row) => DeviceAttachment(
        fileName: row.nameCtrl.text.trim(),
        fileUrl: row.urlCtrl.text.trim(),
      ),
    ).toList();

    final result = VendorDeviceRegistration(
      deviceId: widget.initial?.deviceId,
      deviceName: _deviceNameCtrl.text.trim(),
      model: _modelCtrl.text.trim(),
      manufacturing: _manufacturingCtrl.text.trim(),
      version: _versionCtrl.text.trim(),
      // Single datasheet URL (this is your "datasheet attachment")
      dataSheetUrl: _datasheetUrlCtrl.text.trim().isEmpty
          ? null
          : _datasheetUrlCtrl.text.trim(),
      attachments: attachments.isEmpty ? null : attachments,
    );

    Navigator.of(context).pop(result);
  }

  InputDecoration _dec(String label, {IconData? icon}) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(
        fontSize: 13,
      ),
      prefixIcon: icon != null ? Icon(icon, size: 20) : null,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  // ─────────────────────────────────────────────
  // FILE PICK + UPLOAD for MAIN DATASHEET (single attachment)
  // ─────────────────────────────────────────────

  Future<void> _pickAndUploadDatasheet() async {
    try {
      setState(() => _uploadingDatasheet = true);

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        setState(() => _uploadingDatasheet = false);
        return;
      }

      final file = result.files.first;
      if (file.bytes == null) {
        setState(() => _uploadingDatasheet = false);
        return;
      }

      _pickedDatasheetName = file.name;

      final url = await _uploadAttachmentToServer(file);

      if (url != null && mounted) {
        setState(() {
          _datasheetNameCtrl.text = file.name;
          _datasheetUrlCtrl.text = url;
        });
      }
    } catch (e) {
      debugPrint("Datasheet upload error: $e");
    } finally {
      if (mounted) setState(() => _uploadingDatasheet = false);
    }
  }

  // ─────────────────────────────────────────────
  // FILE PICK + UPLOAD for ATTACHMENT ROWS (multiple attachments)
  // ─────────────────────────────────────────────

  Future<void> _pickAndUploadAttachment(_AttachmentRow row) async {
    try {
      setState(() => _uploadingAttachment = true);

      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        setState(() => _uploadingAttachment = false);
        return;
      }

      final file = result.files.first;
      if (file.bytes == null) {
        setState(() => _uploadingAttachment = false);
        return;
      }

      final url = await _uploadAttachmentToServer(file);

      if (url != null && mounted) {
        setState(() {
          row.pickedFileName = file.name;
          // If name is empty, fill with file name
          if (row.nameCtrl.text.trim().isEmpty) {
            row.nameCtrl.text = file.name;
          }
          row.urlCtrl.text = url;
        });
      }
    } catch (e) {
      debugPrint("Attachment upload error: $e");
    } finally {
      if (mounted) setState(() => _uploadingAttachment = false);
    }
  }

  /// Change URL and response mapping as per your API.
  Future<String?> _uploadAttachmentToServer(PlatformFile file) async {
    // 🔹 Replace with your actual API URL
    final uri = Uri.parse(
      'https://your-api-domain.com/api/vendor/uploadAttachment', // TODO: change
    );

    final request = http.MultipartRequest('POST', uri);

    request.files.add(
      http.MultipartFile.fromBytes(
        'file', // field name expected by API
        file.bytes!,
        filename: file.name,
      ),
    );

    final response = await request.send();

    if (response.statusCode == 200) {
      final body = await response.stream.bytesToString();
      final data = jsonDecode(body) as Map<String, dynamic>;

      // 🔹 Change 'fileUrl' to whatever your API returns
      return data['fileUrl'] as String?;
    } else {
      debugPrint('Upload failed: ${response.statusCode}');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    const sectionTitleStyle = TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 16,
    );

    const fieldLabelStyle = TextStyle(
      fontWeight: FontWeight.w600,
      fontSize: 13,
      color: Color(0xFF374151),
    );

    const helperTextStyle = TextStyle(
      fontSize: 12,
      color: Colors.grey,
    );

    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      title: const Text(
        'Vendor Device Registration',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Basic Information", style: sectionTitleStyle),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Device Name", style: fieldLabelStyle),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _deviceNameCtrl,
                            decoration: _dec(
                              'Enter Device Name',
                              icon: Icons.device_hub,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter device name'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Model", style: fieldLabelStyle),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _modelCtrl,
                            decoration: _dec(
                              'Enter Model',
                              icon: Icons.confirmation_num,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter model'
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Manufacturing", style: fieldLabelStyle),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _manufacturingCtrl,
                            decoration: _dec(
                              'Enter Manufacturing',
                              icon: Icons.factory_outlined,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter manufacturing'
                                : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("Version", style: fieldLabelStyle),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _versionCtrl,
                            decoration: _dec(
                              'Enter Version',
                              icon: Icons.tag_outlined,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Enter version'
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text("Datasheet (Attachment)", style: sectionTitleStyle),
                const SizedBox(height: 8),
                Card(
                  elevation: 1.5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.description_outlined),
                            const SizedBox(width: 8),
                            const Text(
                              'Main Datasheet File',
                              style: fieldLabelStyle,
                            ),
                            const Spacer(),
                            _uploadingDatasheet
                                ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: _yellowButtonColor,
                                foregroundColor: Colors.black87,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 12,
                                ),
                                side: BorderSide(
                                  color: _yellowButtonColor,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              onPressed: _pickAndUploadDatasheet,
                              icon: const Icon(Icons.upload_file),
                              label: Text(
                                _pickedDatasheetName == null
                                    ? 'Upload Datasheet'
                                    : 'Change Datasheet',
                              ),
                            ),
                          ],
                        ),
                        if (_pickedDatasheetName != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Selected: $_pickedDatasheetName',
                            style: helperTextStyle,
                          ),
                        ],
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text("Other Attachments", style: sectionTitleStyle),
                const SizedBox(height: 8),
                Card(
                  elevation: 1.5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.attachment),
                            const SizedBox(width: 8),
                            const Text(
                              "Attachments",
                              style: fieldLabelStyle,
                            ),
                            const Spacer(),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: _yellowButtonColor,
                                foregroundColor: Colors.black87,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 22,
                                  vertical: 12,
                                ),
                                side: BorderSide(
                                  color: _yellowButtonColor,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              icon: const Icon(Icons.add,color: Colors.white,),
                              label: const Text("Add Attachment",style: TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                              ),),
                              onPressed: () {
                                setState(() {
                                  _attachments.add(_AttachmentRow());
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        if (_attachments.isEmpty)
                          const Text(
                            "No attachments added.",
                            style: helperTextStyle,
                          ),

                        if (_attachments.isNotEmpty)
                          Column(
                            children: List.generate(_attachments.length, (i) {
                              final row = _attachments[i];
                              return Container(
                                margin:
                                const EdgeInsets.symmetric(vertical: 6),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                      children: [
                                        const Icon(
                                          Icons.insert_drive_file,
                                          color: Colors.blueGrey,
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                            children: [
                                              TextFormField(
                                                controller: row.nameCtrl,
                                                decoration: _dec(
                                                  'Attachment Name',
                                                  icon:
                                                  Icons.text_fields_rounded,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Row(
                                                children: [
                                                  if (row.pickedFileName != null)
                                                    Padding(
                                                      padding:
                                                      const EdgeInsets.only(
                                                          top: 4.0),
                                                      child: Text(
                                                        'Selected: ${row.pickedFileName}',
                                                        style: helperTextStyle,
                                                      ),
                                                    ),
                                                  _uploadingAttachment
                                                      ? const SizedBox(
                                                    width: 18,
                                                    height: 18,
                                                    child:
                                                    CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                    ),
                                                  )
                                                      : OutlinedButton.icon(
                                                    style: OutlinedButton
                                                        .styleFrom(
                                                      backgroundColor:
                                                      _yellowButtonColor,
                                                      foregroundColor:
                                                      Colors
                                                          .black87,
                                                      padding:
                                                       EdgeInsets.symmetric(
                                                        horizontal: 16,
                                                        vertical: 10,
                                                      ),
                                                      side: BorderSide(
                                                        color:
                                                        _yellowButtonColor,
                                                      ),
                                                      shape:
                                                      RoundedRectangleBorder(
                                                        borderRadius:
                                                        BorderRadius
                                                            .circular(
                                                            8),
                                                      ),
                                                    ),
                                                    onPressed: () =>
                                                        _pickAndUploadAttachment(
                                                            row),
                                                    icon: const Icon(
                                                        Icons
                                                            .upload_file,color: Colors.white,),
                                                    label: Text(
                                                      row.pickedFileName ==
                                                          null
                                                          ? 'Upload'
                                                          : 'Change',style: TextStyle(
                                                    fontSize: 13,
                                                    color: Colors.white,
                                                    )
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_forever,
                                            color: Colors.red,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              final removed =
                                              _attachments.removeAt(i);
                                              removed.dispose();
                                            });
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actionsPadding:
      const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      actions: [
        TextButton(
          onPressed: _saving ? null : _onCancel,
          style: TextButton.styleFrom(
            foregroundColor: Colors.grey[700],
          ),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _onSave,
          style: ElevatedButton.styleFrom(
            backgroundColor: _primaryColor,
            foregroundColor: Colors.white,
            shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: _saving
              ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
              : const Text('Save'),
        ),
      ],
    );
  }
}
