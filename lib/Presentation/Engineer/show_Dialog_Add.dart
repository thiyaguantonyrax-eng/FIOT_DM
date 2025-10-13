import 'dart:io' as io;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Helper/helper.dart';
import '../../Models/Engineer/component_Model.dart';
import '../../Riverpod/Images/image_upload.dart';
import '../../Riverpod/engineer_Notifier/engineer_Add.dart';

class AddComponentDialog extends ConsumerStatefulWidget {
  const AddComponentDialog({super.key, required this.onSaved});
  final VoidCallback onSaved;

  @override
  ConsumerState<AddComponentDialog> createState() => _AddComponentDialogState();
}

class _AddComponentDialogState extends ConsumerState<AddComponentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _unitCtrl = TextEditingController();
  final _chipCtrl = TextEditingController();

  final List<String> _convertUnits = [];
  Uint8List? _imageBytes;
  String? _imageName;

  bool _submitting = false;

  static const double kFontSize = 13.0;

  static const kLabelStyle = TextStyle(
    fontSize: kFontSize,
    fontWeight: FontWeight.w600,
    color: Color(0xFF0F172A),
  );

  static const kCellStyle = TextStyle(fontSize: kFontSize, color: Color(0xFF0F172A));
  static const kHint = Color(0xFF64748B);
  static const kHeaderBg = Color(0xFFF1F5F9);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _unitCtrl.dispose();
    _chipCtrl.dispose();
    super.dispose();
  }

  Future<(Uint8List bytes, String filename)?> pickImageBytes() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true, // web: needed; mobile: may still be null for large files
    );
    if (res == null || res.files.isEmpty) return null;

    final file = res.files.first; // PlatformFile
    final name = file.name;

    _imageName = name;

    if (file.bytes != null) {
      return (file.bytes!, name);
    }

    if (!kIsWeb && file.path != null) {
      final bytes = await io.File(file.path!).readAsBytes();
      return (bytes, name);
    }

    return null;
  }

  void _addChipFromCtrl() {
    final raw = _chipCtrl.text.trim();
    if (raw.isEmpty) return;
    final parts = raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    setState(() {
      _convertUnits.addAll(parts);
      _chipCtrl.clear();
    });
  }

  void _removeChip(int index) {
    setState(() => _convertUnits.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 780),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: kHeaderBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.add_box_outlined, size: 20),
                  const SizedBox(width: 8),
                  const Text('Add Component', style: kLabelStyle),
                  const Spacer(),
                  IconButton(
                    onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                    tooltip: 'Close',
                  ),
                ],
              ),
            ),

            // Content
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: LayoutBuilder(
                  builder: (context, c) {
                    final isNarrow = c.maxWidth < 640;
                    final colW = isNarrow ? double.infinity : (c.maxWidth - 16) / 2;

                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          // Row 1: Name + Sensor Unit
                          Wrap(
                            spacing: 16,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: colW,
                                child: _LabeledField(
                                  label: 'Component Name',
                                  child: TextFormField(
                                    controller: _nameCtrl,
                                    style: kCellStyle,
                                    decoration: _input('e.g. Temperature'),
                                    validator: (v) => (v == null || v.trim().isEmpty)
                                        ? 'Enter component name'
                                        : null,
                                    textInputAction: TextInputAction.next,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: colW,
                                child: _LabeledField(
                                  label: 'Sensor Unit',
                                  child: TextFormField(
                                    controller: _unitCtrl,
                                    style: kCellStyle,
                                    decoration: _input('e.g. °C, %RH'),
                                    textInputAction: TextInputAction.next,
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          // Row 2: Convert Units + Image
                          Wrap(
                            spacing: 16,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: colW,
                                child: _LabeledField(
                                  label: 'Convert Unit(s)',
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: TextField(
                                              controller: _chipCtrl,
                                              style: kCellStyle,
                                              decoration: _input('Type and press Enter or comma'),
                                              onSubmitted: (_) => _addChipFromCtrl(),
                                              onChanged: (v) {
                                                if (v.endsWith(',')) _addChipFromCtrl();
                                              },
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          OutlinedButton.icon(
                                            onPressed: _addChipFromCtrl,
                                            icon: const Icon(Icons.add, size: 18),
                                            label: const Text('Add'),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: _convertUnits.asMap().entries.map((e) {
                                          final i = e.key;
                                          final val = e.value;
                                          return Chip(
                                            label: Text(val, style: kCellStyle),
                                            padding: const EdgeInsets.symmetric(horizontal: 6),
                                            visualDensity: VisualDensity.compact,
                                            onDeleted: () => _removeChip(i),
                                          );
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: colW,
                                child: _LabeledField(
                                  label: 'Image (optional)',
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          OutlinedButton.icon(
                                            onPressed: _submitting ? null : pickImageBytes,
                                            icon: const Icon(Icons.file_upload_outlined, size: 18),
                                            label: const Text('Choose Image'),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              _imageName ?? 'No file selected',
                                              style: kCellStyle.copyWith(color: kHint),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      if (_imageBytes != null)
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: Image.memory(
                                            _imageBytes!,
                                            width: 165,
                                            height: 76,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 16),

                          Row(
                            children: [
                              const Spacer(),
                              TextButton(
                                onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                                child: const Text('Cancel'),
                              ),
                              const SizedBox(width: 8),
                              FilledButton.icon(
                                onPressed: _submitting
                                    ? null
                                    : () async {
                                  if (!_validateForm()) return;

                                  setState(() => _submitting = true);
                                  try {
                                    if (_imageBytes != null && _imageName != null) {
                                      await _uploadImageThenSubmit(_imageBytes!.toList(), _imageName!, Helper.userId);
                                    } else {
                                      await _submit(); // no image
                                    }
                                  } finally {
                                    if (mounted) setState(() => _submitting = false);
                                  }
                                },
                                icon: _submitting
                                    ? const SizedBox(
                                    width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Icon(Icons.save_outlined),
                                label: const Text('Save'),
                              ),
                            ],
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
    );
  }

  // ---------- validation ----------
  bool _validateForm() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return false;

    if (_convertUnits.any((e) => e.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Convert Unit list contains empty values. Remove them.')),
      );
      return false;
    }

    final set = _convertUnits.map((e) => e.trim().toLowerCase()).toSet();
    if (set.length != _convertUnits.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Duplicate values in Convert Unit. Please remove duplicates.')),
      );
      return false;
    }

    // If image should be mandatory, uncomment this block:
    // if (_imageBytes == null) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(content: Text('Please choose an image.')),
    //   );
    //   return false;
    // }

    return true;
  }

  // ---------- upload (bytes) then submit ----------
  Future<void> _uploadImageThenSubmit(List<int> bytes, String filename, String userId) async {
    try {
      // Call your notifier -> must use MultipartFile.fromBytes in API layer (web-safe)
      final result = await ref
          .read(imageUploadNotifier.notifier)
          .imageUploadBytes(bytes.toList(), filename, userId);

      // Extract URL/userId regardless of return shape (Map or object)
      final url = _extractUrl(result);
      final uid = _extractUserId(result);

      if (url == null || url.isEmpty) {
        Helper.showOverlayErrorMessage(context, "Image upload failed.");
        return;
      }

      Helper.userId = uid ?? Helper.userId;
      Helper.profileImage = url;

      Future.delayed(Duration(seconds: 10),(){
         _submit();
      });
    } catch (e, s) {
      debugPrint('Image upload exception: $e\n$s');
      Helper.showOverlayErrorMessage(context, "Upload Failed");
    }
  }

  // Try to read common shapes: object.url or map['Data']
  String? _extractUrl(dynamic result) {
    try {
      // object with url getter
      final v = (result as dynamic).url;
      if (v is String && v.isNotEmpty) return v;
    } catch (_) {}
    try {
      // map with Data
      if (result is Map && result['Data'] is String) return result['Data'] as String;
    } catch (_) {}
    try {
      // object.raw map
      final raw = (result as dynamic).raw;
      if (raw is Map && raw['Data'] is String) return raw['Data'] as String;
    } catch (_) {}
    return null;
  }

  String? _extractUserId(dynamic result) {
    try {
      final v = (result as dynamic).userId;
      if (v != null) return v.toString();
    } catch (_) {}
    try {
      if (result is Map && result['UserId'] != null) return result['UserId'].toString();
    } catch (_) {}
    try {
      final raw = (result as dynamic).raw;
      if (raw is Map && raw['UserId'] != null) return raw['UserId'].toString();
    } catch (_) {}
    return null;
  }

  // ---------- submit the component ----------
  Future<void> _submit() async {
    // if you want to re-check: if (!_validateForm()) return;

    final req = Component(
      componentId: 0,
      componentName: _nameCtrl.text.trim(),
      sensorUnit: _unitCtrl.text.trim(),
      convertUnit: _convertUnits,
      imageUrl: (Helper.profileImage.isEmpty)
          ? <ImageUrl>[]
          : <ImageUrl>[ImageUrl(imgUrl: Helper.profileImage)],
    );

    try {
      final ok = await ref.read(EngineerNotifier.notifier).AddEngineerComponent(req);
      if (!mounted) return;

      if (ok == true) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Component added.')));
        widget.onSaved();
        Navigator.of(context).pop();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Save failed')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e')));
    }
  }

  // ---------- UI helpers ----------
  InputDecoration _input(String hint) => InputDecoration(
    hintText: hint,
    hintStyle: kCellStyle.copyWith(color: kHint),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  static const double kFontSize = 13.0;
  static const kLabelStyle = TextStyle(
    fontSize: kFontSize,
    fontWeight: FontWeight.w600,
    color: Color(0xFF0F172A),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: kLabelStyle),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}
