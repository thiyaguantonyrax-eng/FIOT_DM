import 'dart:typed_data';
import 'dart:io' as io show File;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Helper/helper.dart';
import '../../Helper/helper_ShowDialog.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Engineer/home_Appliances_Model.dart';
import '../../Riverpod/Images/image_upload.dart';
import '../../Riverpod/engineer_Notifier/subscription_Add.dart';

class AddApplianceDialog extends ConsumerStatefulWidget {
  const AddApplianceDialog({
    super.key,
    this.initial, // null = Add, not null = Edit
    required this.onSaved,
  });

  final ApplianceModel? initial;
  final VoidCallback onSaved;

  @override
  ConsumerState<AddApplianceDialog> createState() => _AddApplianceDialogState();
}

class _AddApplianceDialogState extends ConsumerState<AddApplianceDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();

  bool get isEdit => widget.initial != null;

  final List<_StatusDraft> _statusDrafts = [];
  bool _submitting = false;

  static const kHint = Color(0xFF64748B);

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      final data = widget.initial!;
      _nameCtrl.text = data.applianceName;
      _categoryCtrl.text = data.category;

      final statusList = data.status;
      if (statusList.isNotEmpty) {
        for (final s in statusList) {
          _statusDrafts.add(
            _StatusDraft(
              statusName: s.statusName,
              existingImageUrl: s.image,
              isActive: s.isActive,
            ),
          );
        }
      }
    }

    if (_statusDrafts.isEmpty) _statusDrafts.add(_StatusDraft());
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _categoryCtrl.dispose();
    for (final s in _statusDrafts) {
      s.dispose();
    }
    super.dispose();
  }

  InputDecoration _fieldDeco(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: kHint),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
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
        borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 1.2),
      ),
    );
  }

  Widget _sectionTitle(String t) {
    return Row(
      children: [
        Text(
          t,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w900,
            color: Color(0xFF0B1020),
          ),
        ),
      ],
    );
  }

  bool _validate() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return false;

    if (_statusDrafts.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add at least one status')),
      );
      return false;
    }

    for (final s in _statusDrafts) {
      if (s.statusNameCtrl.text.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Status name cannot be empty')),
        );
        return false;
      }
    }

    return true;
  }

  Future<void> _save() async {
    if (!_validate()) return;

    setState(() => _submitting = true);

    try {
      final hasNewImages = _statusDrafts.any(
            (d) => d.imageBytes != null && (d.imageName?.isNotEmpty ?? false),
      );

      if (hasNewImages) {
        await _uploadAllStatusImagesThenSubmit();
      } else {
        await _submitAppliance();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String? _extractUrl(dynamic result) {
    try {
      final v = (result as dynamic).url;
      if (v is String && v.isNotEmpty) return v;
    } catch (_) {}

    if (result is Map) {
      for (final k in const ['Data', 'Url', 'URL', 'FilePath', 'filePath']) {
        final v = result[k];
        if (v is String && v.isNotEmpty) return v;
      }
    }

    try {
      final raw = (result as dynamic).raw;
      if (raw is Map) {
        for (final k in const ['Data', 'Url', 'URL', 'FilePath', 'filePath']) {
          final v = raw[k];
          if (v is String && v.isNotEmpty) return v;
        }
      }
    } catch (_) {}

    return null;
  }

  String? _extractUserId(dynamic result) {
    try {
      final v = (result as dynamic).userId;
      if (v != null) return v.toString();
    } catch (_) {}

    if (result is Map && result['UserId'] != null) {
      return result['UserId'].toString();
    }

    try {
      final raw = (result as dynamic).raw;
      if (raw is Map && raw['UserId'] != null) {
        return raw['UserId'].toString();
      }
    } catch (_) {}

    return null;
  }

  Future<void> _uploadAllStatusImagesThenSubmit() async {
    try {
      for (final draft in _statusDrafts) {
        if (draft.imageBytes != null && (draft.imageName?.isNotEmpty ?? false)) {
          final result = await ref
              .read(imageUploadNotifier.notifier)
              .imageUploadBytes(draft.imageBytes!, draft.imageName!, Helper.userId);

          final url = _extractUrl(result);
          final uid = _extractUserId(result);

          if (url == null || url.isEmpty) {
            Helper.showOverlayErrorMessage(context, "Image upload failed.");
            return;
          }

          Helper.userId = uid ?? Helper.userId;
          draft.uploadedUrl = url;
        }
      }

      await _submitAppliance();
    } catch (e, s) {
      debugPrint('Multi image upload exception: $e\n$s');
      Helper.showOverlayErrorMessage(context, "Upload Failed");
    }
  }

  Future<void> _submitAppliance() async {
    int index = 1;

    final List<ApplianceStatus> statusList = _statusDrafts.map((s) {
      final imageStr = s.uploadedUrl ?? s.existingImageUrl ?? '';

      final model = ApplianceStatus(
        statusId: index,
        statusName: s.statusNameCtrl.text.trim(),
        image: imageStr,
        isActive: s.isActive,
      );

      index++;
      return model;
    }).toList();

    final req = ApplianceModel(
      applianceId: isEdit ? (widget.initial?.applianceId ?? 0) : 0,
      applianceName: _nameCtrl.text.trim(),
      category: _categoryCtrl.text.trim(),
      type: '',
      status: statusList,
      isActive: true,
    );

    try {
      final notifier = ref.read(SubscriptionAddNotifier.notifier);

      final msg = isEdit
          ? await notifier.UpdateHomeAppliances(req)
          : await notifier.AddHomeAppliances(req);

      if (!mounted) return;

      final m = msg.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
      } else if (m.contains("success")) {
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: isEdit ? 'Appliance Updated Successfully' : 'Appliance Added Successfully',
          message: '',
          primaryText: 'Continue',
          onPrimary: () {},
        );
        if (!mounted) return;

        widget.onSaved();
        Navigator.of(context).pop(true);
      } else if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
      } else {
        Helper.showOverlayErrorMessage(context, "Operation failed");
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = isEdit ? "Update Appliance" : "Add Appliance";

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
              // ---------------- HEADER ----------------
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: const BoxDecoration(color: Color(0xFF0B1020)),
                child: Row(
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0EA5E9).withOpacity(.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.devices_other_rounded, color: Color(0xFF0EA5E9), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w900,
                          letterSpacing: .2,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                      icon: const Icon(Icons.close_rounded, color: Colors.white),
                      tooltip: "Close",
                    ),
                  ],
                ),
              ),

              // ---------------- BODY ----------------
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    child: LayoutBuilder(
                      builder: (ctx, c) {
                        final twoCol = c.maxWidth >= 760;
                        final colW = twoCol ? (c.maxWidth - 16) / 2 : c.maxWidth;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Top fields
                            Wrap(
                              spacing: 16,
                              runSpacing: 12,
                              children: [
                                SizedBox(
                                  width: colW,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _sectionTitle("Appliance Name"),
                                      const SizedBox(height: 10),
                                      TextFormField(
                                        style: TextStyle(fontSize: 12),
                                        controller: _nameCtrl,
                                        decoration: _fieldDeco("e.g. Ceiling Fan, Light"),
                                        validator: (v) => (v == null || v.trim().isEmpty) ? "Enter appliance name" : null,
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(
                                  width: colW,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      _sectionTitle("Category"),
                                      const SizedBox(height: 10),
                                      TextFormField(
                                        controller: _categoryCtrl,
                                        style: TextStyle(fontSize: 12),
                                        decoration: _fieldDeco("e.g. Home Appliance"),
                                        validator: (v) => (v == null || v.trim().isEmpty) ? "Enter category" : null,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 18),

                            // Status Header Row
                            Row(
                              children: [
                                _sectionTitle("Status List"),
                                const Spacer(),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF0EA5E9),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  onPressed: _submitting
                                      ? null
                                      : () {
                                    setState(() => _statusDrafts.add(_StatusDraft()));
                                  },
                                  icon: const Icon(Icons.add_rounded, size: 18),
                                  label: const Text("Add Status", style: TextStyle(fontWeight: FontWeight.w800)),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            // Status cards: 2 per row on wide, 1 per row on narrow
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isNarrow = constraints.maxWidth < 760;
                                final itemW = isNarrow ? constraints.maxWidth : (constraints.maxWidth - 16) / 2;

                                return Wrap(
                                  spacing: 16,
                                  runSpacing: 12,
                                  children: List.generate(_statusDrafts.length, (index) {
                                    final d = _statusDrafts[index];
                                    return SizedBox(
                                      width: itemW,
                                      child: _StatusCard(
                                        draft: d,
                                        canRemove: _statusDrafts.length > 1,
                                        disabled: _submitting,
                                        onRemove: () {
                                          setState(() => _statusDrafts.removeAt(index));
                                        },
                                      ),
                                    );
                                  }),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              // ---------------- FOOTER ----------------
              Container(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    const Text(
                      "Tip: Add statuses like ON/OFF and upload clear icons (PNG/JPG).",
                      style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF475569), fontSize: 12),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                      child: const Text("Cancel", style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _submitting ? null : _save,
                      icon: _submitting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(_submitting ? "Saving..." : (isEdit ? "Update" : "Save")),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0EA5E9),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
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
              Text(smallDetail, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black38, fontSize: 12)),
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

/// Draft state for each status
class _StatusDraft {
  _StatusDraft({
    String? statusName,
    this.existingImageUrl,
    this.isActive = true,
  }) {
    statusNameCtrl.text = statusName ?? '';
  }

  final TextEditingController statusNameCtrl = TextEditingController();
  Uint8List? imageBytes;
  String? imageName;
  String? existingImageUrl;
  String? uploadedUrl;
  bool isActive;

  void dispose() => statusNameCtrl.dispose();
}

class _StatusCard extends StatefulWidget {
  const _StatusCard({
    required this.draft,
    required this.canRemove,
    required this.onRemove,
    required this.disabled,
  });

  final _StatusDraft draft;
  final bool canRemove;
  final VoidCallback onRemove;
  final bool disabled;

  @override
  State<_StatusCard> createState() => _StatusCardState();
}

class _StatusCardState extends State<_StatusCard> {
  InputDecoration _deco(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF0EA5E9), width: 1.2)),
    );
  }

  Future<void> _pickImage() async {
    final res = await FilePicker.platform.pickFiles(type: FileType.image, allowMultiple: false, withData: true);
    if (res == null || res.files.isEmpty) return;

    final file = res.files.first;

    if (file.bytes != null) {
      setState(() {
        widget.draft.imageBytes = file.bytes;
        widget.draft.imageName = file.name;
        widget.draft.existingImageUrl = null;
        widget.draft.uploadedUrl = null;
      });
      return;
    }

    if (!kIsWeb && file.path != null) {
      final bytes = await io.File(file.path!).readAsBytes();
      setState(() {
        widget.draft.imageBytes = bytes;
        widget.draft.imageName = file.name;
        widget.draft.existingImageUrl = null;
        widget.draft.uploadedUrl = null;
      });
    }
  }

  void _clearImage() {
    setState(() {
      widget.draft.imageBytes = null;
      widget.draft.imageName = null;
      widget.draft.existingImageUrl = null;
      widget.draft.uploadedUrl = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            offset: const Offset(0, 10),
            color: Colors.black.withOpacity(0.04),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Text("Status", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0B1020))),
              const Spacer(),
              if (widget.canRemove)
                IconButton(
                  onPressed: widget.disabled ? null : widget.onRemove,
                  icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
                  tooltip: "Remove",
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: d.statusNameCtrl,
            decoration: _deco("Status Name (e.g. ON, OFF)"),
            validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter status name' : null,
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: Text(
                  d.imageName ??
                      ((d.existingImageUrl != null && d.existingImageUrl!.isNotEmpty) ? "Existing image selected" : "No image selected"),
                  style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: Color(0xFF64748B)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: widget.disabled ? null : _pickImage,
                icon: const Icon(Icons.upload_rounded, size: 18),
                label: const Text("Choose"),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: const Color(0xFF0EA5E9),
                  side: const BorderSide(color: Color(0xFF0EA5E9)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                tooltip: "Clear",
                onPressed: widget.disabled ? null : _clearImage,
                icon: const Icon(Icons.close_rounded, color: Color(0xFF64748B)),
              ),
            ],
          ),

          const SizedBox(height: 10),

          AspectRatio(
            aspectRatio: 16 / 7,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                color: const Color(0xFFF8FAFC),
                child: d.imageBytes != null
                    ? Image.memory(d.imageBytes!, fit: BoxFit.contain)
                    : (d.existingImageUrl != null && d.existingImageUrl!.isNotEmpty)
                    ? FutureBuilder<Uint8List?>(
                  future: _getImageBytes(d.existingImageUrl),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)));
                    }
                    if (snapshot.hasData && snapshot.data != null) {
                      return Image.memory(snapshot.data!, fit: BoxFit.contain);
                    }
                    return const Center(
                      child: Icon(Icons.image_not_supported_outlined, size: 30, color: Color(0xFF94A3B8)),
                    );
                  },
                )
                    : const Center(
                  child: Icon(Icons.photo_outlined, size: 34, color: Color(0xFF94A3B8)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
  if (imgValue == null) return null;

  final imgStr = imgValue.toString().trim();
  if (imgStr.isEmpty) return null;

  // If URL - skip bytes fetching (web CORS). Use Image.network if required.
  if (imgStr.startsWith('http://') || imgStr.startsWith('https://')) return null;

  return await Base64ImageHelper.fetchImageBytesById(imgStr);
}
