import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Helper/helper.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Engineer/component_Model.dart';

class AddComponentDialog extends ConsumerStatefulWidget {
  const AddComponentDialog({
    super.key,
    required this.onSaved,
    this.initial,
  });

  final VoidCallback onSaved;
  final Component? initial;

  @override
  ConsumerState<AddComponentDialog> createState() => _AddComponentDialogState();
}

class _AddComponentDialogState extends ConsumerState<AddComponentDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _sensorUnitCtrl = TextEditingController();
  final _convertCtrl = TextEditingController();

  final FocusNode _convertFocus = FocusNode();

  bool _submitting = false;

  // Convert units list
  final List<String> _convertUnits = [];

  // Image selection (web-friendly)
  Uint8List? _pickedBytes;
  String? _pickedFileName;

  // Existing image preview (if edit)
  String? _existingImageIdOrUrl;

  @override
  void initState() {
    super.initState();

    final c = widget.initial;
    if (c != null) {
      _nameCtrl.text = c.componentName ?? "";
      _sensorUnitCtrl.text = c.sensorUnit ?? "";

      // convertUnit might be List / String / dynamic
      final cu = c.convertUnit;
      if (cu is List) {
        _convertUnits.addAll(cu.map((e) => e.toString()).where((e) => e.trim().isNotEmpty));
      } else if (cu != null && cu.toString().trim().isNotEmpty) {
        _convertUnits.add(cu.toString().trim());
      }

      // first image if exists
      try {
        if (c.imageUrl.isNotEmpty) {
          _existingImageIdOrUrl = c.imageUrl.first.imgUrl;
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _sensorUnitCtrl.dispose();
    _convertCtrl.dispose();
    _convertFocus.dispose();
    super.dispose();
  }

  // ---------------- UI HELPERS ----------------

  InputDecoration _fieldDeco({
    required String hint,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 13),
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

  void _addConvertUnitFromInput() {
    final raw = _convertCtrl.text.trim();
    if (raw.isEmpty) return;

    // support comma separated
    final parts = raw.split(RegExp(r"[,\n]")).map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    bool added = false;

    for (final p in parts) {
      final exists = _convertUnits.any((x) => x.toLowerCase() == p.toLowerCase());
      if (!exists) {
        _convertUnits.add(p);
        added = true;
      }
    }

    if (added) {
      setState(() {
        _convertCtrl.clear();
      });
    }
  }

  Future<void> _pickImage() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true, // IMPORTANT for web
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      if (file.bytes == null) {
        Helper.showOverlayErrorMessage(context, "Unable to read image bytes");
        return;
      }

      setState(() {
        _pickedBytes = file.bytes;
        _pickedFileName = file.name;
      });
    } catch (e) {
      Helper.showOverlayErrorMessage(context, "Image pick failed");
      if (kDebugMode) print("pick image error: $e");
    }
  }

  Future<Uint8List?> _loadExistingImageBytes(String idOrUrl) async {
    final s = idOrUrl.trim();
    if (s.isEmpty) return null;

    // If URL - we won't fetch bytes here (avoid CORS in web). Just show placeholder.
    if (s.startsWith("http://") || s.startsWith("https://")) return null;

    return await Base64ImageHelper.fetchImageBytesById(s);
  }

  // ---------------- SAVE ----------------

  /*Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) return;

    if (_convertUnits.isEmpty) {
      Helper.showOverlayErrorMessage(context, "Please add at least one Convert Unit");
      _convertFocus.requestFocus();
      return;
    }

    setState(() => _submitting = true);

    try {
      final name = _nameCtrl.text.trim();
      final sensorUnit = _sensorUnitCtrl.text.trim();

      // ✅ Build payload as per your model
      // NOTE: update fields based on your Component model structure
      final Component payload = Component(
        componentId: widget.initial?.componentId ?? 0,
        componentName: name,
        sensorUnit: sensorUnit,
        convertUnit: _convertUnits,
        // imageUrl: ... depends on your backend upload workflow
      );

      // ✅ If your backend needs image upload first, do that here:
      // - upload _pickedBytes
      // - get imageId
      // - assign into payload.imageUrl

      // ✅ Call your notifier (replace with your actual method)
      final notifier = ref.read(EngineerNotifier.notifier);

      String res;
      if (widget.initial == null) {
        // res = await notifier.AddComponent(payload, imageBytes: _pickedBytes, fileName: _pickedFileName);
        res = await notifier.AddComponent(payload); // <--- adjust to your method
      } else {
        // res = await notifier.UpdateComponent(payload, imageBytes: _pickedBytes, fileName: _pickedFileName);
        res = await notifier.UpdateComponent(payload); // <--- adjust to your method
      }

      final m = res.toLowerCase();
      if (m.contains("success")) {
        widget.onSaved();
        if (mounted) Navigator.of(context).pop(true);
      } else {
        Helper.showOverlayErrorMessage(context, res.isEmpty ? "Operation failed" : res);
      }
    } catch (e) {
      Helper.showOverlayErrorMessage(context, "Something went wrong");
      if (kDebugMode) print("save error: $e");
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }*/

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.initial != null;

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
                decoration: const BoxDecoration(
                  color: Color(0xFF0B1020),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0EA5E9).withOpacity(.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.add_box_rounded, color: Color(0xFF0EA5E9), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEdit ? "Update Component" : "Add Component",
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

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // GRID
                            if (twoCol)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: _leftFields()),
                                  const SizedBox(width: 16),
                                  Expanded(child: _rightFields()),
                                ],
                              )
                            else ...[
                              _leftFields(),
                              const SizedBox(height: 16),
                              _rightFields(),
                            ],
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              // ---------------- FOOTER ACTIONS ----------------
              Container(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    Text(
                      "Fill component details. Use Convert Units as tags (press Enter or comma).",
                      style: TextStyle(fontWeight: FontWeight.w700, color: Color(
                          0xFF323F60),fontSize: 10),
                    ),
                    Spacer(),
                    TextButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                      child: const Text("Cancel",style: TextStyle(color: Colors.black),),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: (){},
                      icon: _submitting
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(_submitting ? "Saving..." : "Save"),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF0EA5E9),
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

  // ---------------- LEFT SIDE ----------------
  Widget _leftFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle("Component Name"),
        const SizedBox(height: 10),

        TextFormField(
          controller: _nameCtrl,
          textInputAction: TextInputAction.next,
          decoration: _fieldDeco(
            hint: "e.g. Temperature",
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return "Component name is required";
            if (v.trim().length < 2) return "Enter valid name";
            return null;
          },
        ),

        const SizedBox(height: 10),
        _sectionTitle("Sensor Unit"),
        const SizedBox(height: 10),
        TextFormField(
          controller: _sensorUnitCtrl,
          textInputAction: TextInputAction.next,
          decoration: _fieldDeco(
            //label: "Sensor Unit",
            hint: "e.g. °C, %RH",
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return "Sensor unit is required";
            return null;
          },
        ),

        const SizedBox(height: 10),

        _sectionTitle("Convert Units"),
        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _convertCtrl,
                focusNode: _convertFocus,
                decoration: _fieldDeco(
                  //label: "Convert Unit(s)",
                  hint: "Type and press Enter or comma",
                ),
                onSubmitted: (_) => _addConvertUnitFromInput(),
                onChanged: (v) {
                  // auto add on comma
                  if (v.contains(",")) _addConvertUnitFromInput();
                },
              ),
            ),
            const SizedBox(width: 10),
            SizedBox(
              height: 40,
              child: FilledButton.icon(
                onPressed: _submitting ? null : _addConvertUnitFromInput,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text("Add"),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF0B1020),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
            )
          ],
        ),

        const SizedBox(height: 10),

        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: _convertUnits.isEmpty
              ? const Text(
            "No convert units added yet.",
            style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700),
          )
              : Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _convertUnits.map((e) {
              return Chip(
                label: Text(e, style: const TextStyle(fontWeight: FontWeight.w800)),
                backgroundColor: const Color(0xFFFFF7ED),
                side: const BorderSide(color: Color(0xFF0EA5E9)),
                deleteIcon: const Icon(Icons.close_rounded, size: 18),
                onDeleted: _submitting
                    ? null
                    : () {
                  setState(() => _convertUnits.remove(e));
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ---------------- RIGHT SIDE ----------------
  Widget _rightFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle("Image"),
        const SizedBox(height: 10),

        // image box
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
            color: Colors.white,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _pickedFileName?.isNotEmpty == true
                          ? _pickedFileName!
                          : (_existingImageIdOrUrl != null ? "Existing image" : "No image selected"),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _submitting ? null : _pickImage,
                    icon: const Icon(Icons.upload_rounded, size: 18,color: Colors.white),
                    label: const Text("Choose Image",style: TextStyle(color: Colors.white)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Color(0xFF0EA5E9),
                      side: const BorderSide(color: Color(0xFF0EA5E9),),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Preview area
              AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    color: const Color(0xFFF8FAFC),
                    child: _pickedBytes != null
                        ? Image.memory(_pickedBytes!, fit: BoxFit.contain)
                        : (_existingImageIdOrUrl != null
                        ? FutureBuilder<Uint8List?>(
                      future: _loadExistingImageBytes(_existingImageIdOrUrl!),
                      builder: (ctx, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                        }
                        if (snap.hasData && snap.data != null) {
                          return Image.memory(snap.data!, fit: BoxFit.contain);
                        }
                        // URL or cannot load bytes
                        return const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.image_not_supported_outlined, size: 40, color: Color(0xFF94A3B8)),
                              SizedBox(height: 8),
                              Text("Preview not available", style: TextStyle(color: Color(0xFF64748B))),
                            ],
                          ),
                        );
                      },
                    )
                        : const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.photo_outlined, size: 44, color: Color(0xFF94A3B8)),
                          SizedBox(height: 8),
                          Text("Upload a component image", style: TextStyle(color: Color(0xFF64748B))),
                        ],
                      ),
                    )),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              const Text(
                "Tip: Use clear PNG/JPG (recommended 512x512 or above).",
                style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
