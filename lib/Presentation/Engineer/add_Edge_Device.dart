import 'dart:io' as io;
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../Helper/helper.dart';
import '../../Helper/helper_ShowDialog.dart';
import '../../Helper/image_Helper.dart';
import '../../Models/Engineer/component_Model.dart';
import '../../Models/Engineer/edge_Device_Model.dart' hide ImageUrl;
import '../../Models/all_Edge_Device_Cost.dart';
import '../../Riverpod/Images/image_upload.dart';
import '../../Riverpod/engineer_Notifier/engineer_Add.dart';
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';

class AddEdgeDeviceDialog extends ConsumerStatefulWidget {
  const AddEdgeDeviceDialog({
    super.key,
    required this.onSaved,
    this.initial, // null = add, not null = edit
  });

  final VoidCallback onSaved;
  final AdminDeviceCostData? initial;

  @override
  ConsumerState<AddEdgeDeviceDialog> createState() => _AddEdgeDeviceDialogState();
}

class _AddEdgeDeviceDialogState extends ConsumerState<AddEdgeDeviceDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _groupCtrl = TextEditingController();
  final _weightCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _configCtrl = TextEditingController(text: 'SmartConfig');

  final _datasheetNameCtrl = TextEditingController();

  final Set<String> _categories = {};
  final List<_CompDraft> _components = [];

  bool _submitting = false;
  bool _uploadingDatasheet = false;

  // Device image
  Uint8List? _imageBytes;
  String? _imageName;
  String? _existingDeviceImgUrlOrId;

  bool get isEdit => widget.initial != null;

  String? _selectedGroup;
  String? _selectedConfig;

  final List<String> _groupOptions = [
    "RT-RC01-GRP",
    "FIOT",
    "RAX",
    "Vendor",
  ];

  final List<String> _configOptions = [
    "SmartConfig",
    "GSM",
    "WiFi",
    "BLE",
  ];


  @override
  void initState() {
    super.initState();

    final initial = widget.initial;
    if (initial != null) {
      _nameCtrl.text = (initial.productName ?? '').trim();
      _codeCtrl.text = (initial.productCode ?? '').trim();
      _groupCtrl.text = (initial.group ?? '').trim();
      _configCtrl.text = (initial.configType ?? 'SmartConfig').trim();
      _descCtrl.text = (initial.Description ?? '').trim();

      // Weight can be String/double
      final w = (initial.Weight is String)
          ? (double.tryParse(initial.Weight.toString()) ?? 0.0)
          : (initial.Weight ?? 0.0);
      _weightCtrl.text = w.toString();

      _categories.addAll(initial.category);

      if ((initial.img ?? '').trim().isNotEmpty) {
        _existingDeviceImgUrlOrId = initial.img!.trim();
      }

      // existing components
      for (final c in initial.components) {
        final d = _CompDraft()
          ..id = c.componentId
          ..name.text = (c.componentName).trim()
          ..unit.text = (c.sensorUnit).trim();

        d.units.addAll(
          c.convertUnit.map((e) => e.toString().trim()).where((s) => s.isNotEmpty),
        );

        if (c.imageUrl.isNotEmpty && c.imageUrl.first.imgUrl.trim().isNotEmpty) {
          d.imageName = c.imageUrl.first.imgUrl.trim();
        }

        _components.add(d);
      }

      //_datasheetNameCtrl.text = (initial.br ?? '').trim();
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _groupCtrl.dispose();
    _weightCtrl.dispose();
    _descCtrl.dispose();
    _configCtrl.dispose();
    _datasheetNameCtrl.dispose();
    super.dispose();
  }

  InputDecoration _fieldDeco({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12),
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
    return Text(
      t,
      style: const TextStyle(
        fontSize: 14.5,
        fontWeight: FontWeight.w900,
        color: Color(0xFF0B1020),
      ),
    );
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  bool _validate() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return false;

    if (_categories.isEmpty) {
      Helper.showOverlayErrorMessage(context, "Select at least one category");
      return false;
    }

    for (final c in _components) {
      if (!c.isValid()) {
        Helper.showOverlayErrorMessage(context, "Each component needs a name (remove empty ones).");
        return false;
      }
    }

    return true;
  }

  Future<(Uint8List bytes, String filename)?> _pickImageBytes() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
      withData: true, // web needs this
    );
    if (res == null || res.files.isEmpty) return null;

    final file = res.files.first;
    final name = file.name;

    if (file.bytes != null) return (file.bytes!, name);

    if (!kIsWeb && file.path != null) {
      final bytes = await io.File(file.path!).readAsBytes();
      return (bytes, name);
    }

    return null;
  }

  Future<Uint8List?> _getImageBytes(dynamic imgValue) async {
    if (imgValue == null) return null;
    final imgStr = imgValue.toString().trim();
    if (imgStr.isEmpty) return null;

    // If ID, fetch bytes
    if (!imgStr.startsWith('http://') && !imgStr.startsWith('https://')) {
      return await Base64ImageHelper.fetchImageBytesById(imgStr);
    }
    return null; // URL -> show Image.network directly
  }

  Future<void> _pickDatasheet() async {
    try {
      setState(() => _uploadingDatasheet = true);
      final result = await FilePicker.platform.pickFiles(withData: true);
      if (result == null || result.files.isEmpty) return;
      final file = result.files.first;
      setState(() {
        _datasheetNameCtrl.text = file.name; // only store name (same as your old code)
      });
    } catch (e) {
      _snack("Datasheet pick failed: $e");
    } finally {
      if (mounted) setState(() => _uploadingDatasheet = false);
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

    if (result is Map && result['UserId'] != null) return result['UserId'].toString();

    try {
      final raw = (result as dynamic).raw;
      if (raw is Map && raw['UserId'] != null) return raw['UserId'].toString();
    } catch (_) {}

    return null;
  }

  Future<void> _uploadDeviceImageThenSave(Uint8List bytes, String filename, String userId) async {
    try {
      final result = await ref.read(imageUploadNotifier.notifier).imageUploadBytes(bytes, filename, userId);
      final url = _extractUrl(result);
      final uid = _extractUserId(result);

      if (url == null || url.isEmpty) {
        Helper.showOverlayErrorMessage(context, "Image upload failed.");
        return;
      }

      Helper.userId = uid ?? Helper.userId;
      Helper.profileImage = url;

      await _save();
    } catch (e, s) {
      debugPrint("Upload exception: $e\n$s");
      Helper.showOverlayErrorMessage(context, "Upload Failed");
    }
  }

  Future<void> _save() async {
    if (!_validate()) return;

    setState(() => _submitting = true);

    try {
      final compModels = <Component1>[];
      for (final d in _components) {
        final imgStr = (d.imageName ?? '').trim();
        compModels.add(
          Component1(
            componentId: d.id ?? 0,
            componentName: d.name.text.trim(),
            sensorUnit: d.unit.text.trim(),
            convertUnit: d.units,
            imageUrl: imgStr.isEmpty ? [] : [ImageUrl1(imgUrl: imgStr)],
          ),
        );
      }

      final datasheetFilename = _datasheetNameCtrl.text.trim();

      // device image: newly uploaded > existing > empty
      final deviceImg = Helper.profileImage.isNotEmpty ? Helper.profileImage : (_existingDeviceImgUrlOrId ?? '');

      final device = EdgeDeviceModel(
        edgeId: isEdit ? (widget.initial!.edgeId ?? 0) : 0,
        productName: _nameCtrl.text.trim(),
        productCode: _codeCtrl.text.trim(),
        configType: _configCtrl.text.trim(),
        category: _categories.toList(),
        isActive: true,
        components: compModels,
        group: _groupCtrl.text.trim(),
        environments: widget.initial?.environments ?? const [],
        img: deviceImg,
        Weight: double.tryParse(_weightCtrl.text.trim()) ?? 0.0,
        Description: _descCtrl.text.trim(),
        Secure: true,
        IsBest: false,
        IsTrending: false,
        Broucher: datasheetFilename,
      );

      final notifier = ref.read(EngineerNotifier.notifier);
      final res = isEdit ? await notifier.UpdateEdgeDevice(device) : await notifier.AddEdgeDevice(device);

      if (!mounted) return;

      final m = res.toLowerCase();

      if (m.contains("wrong")) {
        Helper.showOverlayErrorMessage(context, "Please try again");
        Navigator.of(context).pop(false);
        return;
      }

      if (m.contains("already exists")) {
        Helper.showOverlayErrorMessage(context, "Name already exists");
        return;
      }

      if (m.contains("success")) {
        await _showLoginDialog(
          context: context,
          type: LoginDialogType.success,
          title: isEdit ? "Edge Device Updated Successfully" : "Edge Device Added Successfully",
          message: "",
          primaryText: "Continue",
          onPrimary: () {},
        );

        if (!mounted) return;

        widget.onSaved();
        ref.invalidate(getAllEdgeDeviceCost);
        Navigator.of(context).pop(true);
        return;
      }

      Helper.showOverlayErrorMessage(context, res.isEmpty ? "Operation failed" : res);
    } catch (e) {
      _snack("Failed: $e");
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }


  void _openComponentPicker() {
    showDialog<List<Component>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const ComponentPickerDialog(),
    ).then((selected) {
      if (!mounted || selected == null || selected.isEmpty) return;

      final existingNames = _components.map((e) => e.name.text.trim().toLowerCase()).toSet();

      setState(() {
        for (final c in selected) {
          final name = c.componentName.trim();
          if (name.isEmpty || existingNames.contains(name.toLowerCase())) continue;

          final draft = _CompDraft()
            ..id = c.componentId
            ..name.text = name
            ..unit.text = c.sensorUnit
            ..units.addAll(
              c.convertUnit.map((e) => e.toString().trim()).where((s) => s.isNotEmpty),
            );

          if (c.imageUrl.isNotEmpty && c.imageUrl.first.imgUrl.trim().isNotEmpty) {
            draft.imageName = c.imageUrl.first.imgUrl.trim();
          }

          _components.add(draft);
          existingNames.add(name.toLowerCase());
        }
      });
    });
  }

  void _removeComponentDraft(int index) {
    setState(() => _components.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1050),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // HEADER (same as AddComponentDialog style)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                decoration: const BoxDecoration(color: Color(0xFF0B1020)),
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0EA5E9).withOpacity(.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.devices_other_rounded, color: Color(0xFF0EA5E9), size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEdit ? "Update Edge Device" : "Add Edge Device",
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
                    ),
                  ],
                ),
              ),

              // BODY
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: LayoutBuilder(
                      builder: (ctx, c) {
                        final twoCol = c.maxWidth >= 860;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (twoCol)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(width: 360, child: _leftPanel()),
                                  const SizedBox(width: 16),
                                  Expanded(child: _rightPanel()),
                                ],
                              )
                            else ...[
                              _leftPanel(),
                              const SizedBox(height: 16),
                              _rightPanel(),
                            ],

                            const SizedBox(height: 10),

                            Divider(height: 1.5,color: Colors.grey),

                            const SizedBox(height: 12),

                            // COMPONENTS SECTION
                            Row(
                              children: [
                                const Icon(Icons.extension_outlined, size: 18, color: Color(0xFF22C55E)),
                                const SizedBox(width: 8),
                                const Text(
                                  "Components",
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Text(
                                    "${_components.length}",
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
                                  ),
                                ),
                                const Spacer(),
                                FilledButton.icon(
                                  onPressed: _submitting ? null : _openComponentPicker,
                                  icon: const Icon(Icons.add, size: 18),
                                  label: const Text("Add Component"),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF22C55E),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _components.isEmpty
                                ? const Text(
                              "No components added yet.",
                              style: TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700),
                            ) : Column(
                              children: _components.asMap().entries.map((e) {
                                final i = e.key;
                                final d = e.value;
                                return _ComponentRowCard(
                                  draft: d,
                                  onRemove: _submitting ? null : () => _removeComponentDraft(i),
                                );
                              }).toList(),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),

              // FOOTER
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
                        "Fill edge device details. Add categories and components before saving.",
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF323F60),
                          fontSize: 10,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    TextButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(false),
                      child: const Text("Cancel", style: TextStyle(color: Colors.black)),
                    ),
                    const SizedBox(width: 10),
                    FilledButton.icon(
                      onPressed: _submitting
                          ? null
                          : () async {
                        if (!_validate()) return;

                        setState(() => _submitting = true);
                        try {
                          if (_imageBytes != null && _imageName != null) {
                            await _uploadDeviceImageThenSave(_imageBytes!, _imageName!, Helper.userId);
                          } else {
                            await _save();
                          }
                        } finally {
                          if (mounted) setState(() => _submitting = false);
                        }
                      },
                      icon: _submitting
                          ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                          : const Icon(Icons.save_rounded, size: 18),
                      label: Text(_submitting ? "Saving..." : (isEdit ? "Update" : "Save")),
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

  // LEFT PANEL: IMAGE + QUICK FIELDS
  Widget _leftPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle("Device Image"),
        const SizedBox(height: 10),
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
                      _imageName?.isNotEmpty == true
                          ? _imageName!
                          : (_existingDeviceImgUrlOrId != null ? "Existing image selected" : "No image selected"),
                      style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton.icon(
                    onPressed: _submitting
                        ? null
                        : () async {
                      final res = await _pickImageBytes();
                      if (res != null) {
                        final (bytes, name) = res;
                        setState(() {
                          _imageBytes = bytes;
                          _imageName = name;
                        });
                      }
                    },
                    icon: const Icon(Icons.upload_rounded, size: 18, color: Colors.white),
                    label: const Text("Choose", style: TextStyle(color: Colors.white)),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: const Color(0xFF0EA5E9),
                      side: const BorderSide(color: Color(0xFF0EA5E9)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    ),
                  ),
                  if (_imageBytes != null || _existingDeviceImgUrlOrId != null) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: "Clear",
                      onPressed: _submitting
                          ? null
                          : () {
                        setState(() {
                          _imageBytes = null;
                          _imageName = null;
                          _existingDeviceImgUrlOrId = null;
                          Helper.profileImage = '';
                        });
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),

              AspectRatio(
                aspectRatio: 16 / 10,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    color: const Color(0xFFF8FAFC),
                    alignment: Alignment.center,
                    child: _imageBytes != null
                        ? Image.memory(_imageBytes!, fit: BoxFit.contain)
                        : (_existingDeviceImgUrlOrId != null && _existingDeviceImgUrlOrId!.trim().isNotEmpty)
                        ? (_existingDeviceImgUrlOrId!.startsWith("http")
                        ? Image.network(
                      _existingDeviceImgUrlOrId!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined, size: 34),
                    )
                        : FutureBuilder<Uint8List?>(
                      future: _getImageBytes(_existingDeviceImgUrlOrId),
                      builder: (ctx, snap) {
                        if (snap.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
                        }
                        if (snap.hasData && snap.data != null) {
                          return Image.memory(snap.data!, fit: BoxFit.contain);
                        }
                        return const Icon(Icons.image_not_supported_outlined, size: 34);
                      },
                    ))
                        : const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.photo_outlined, size: 44, color: Color(0xFF94A3B8)),
                        SizedBox(height: 8),
                        Text("Upload a device image", style: TextStyle(color: Color(0xFF64748B))),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              const Text(
                "Tip: Use clear PNG/JPG (recommended 512x512 or above).",
                style: TextStyle(color: Color(0xFF7D8A9C), fontWeight: FontWeight.w600, fontSize: 10.5),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _sectionTitle("Category"),
        const SizedBox(height: 10),
        _CategoryPicker(
          initial: _categories,
          onChanged: (set) => setState(() {
            _categories
              ..clear()
              ..addAll(set);
          }),
        ),
        const SizedBox(height: 10),
        _sectionTitle("Broucher / Datasheet"),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              const Icon(Icons.description_outlined, color: Color(0xFF64748B)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _datasheetNameCtrl.text.isEmpty ? "No file selected" : _datasheetNameCtrl.text,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 10),
              _uploadingDatasheet
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                  : OutlinedButton.icon(
                onPressed: _submitting ? null : _pickDatasheet,
                icon: const Icon(Icons.upload_file, size: 18, color: Colors.white),
                label: const Text("Upload", style: TextStyle(color: Colors.white)),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFF0EA5E9),
                  side: const BorderSide(color: Color(0xFF0EA5E9)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // RIGHT PANEL: MAIN FIELDS
  Widget _rightPanel() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _sectionTitle("Product Name"),
        const SizedBox(height: 10),
        TextFormField(
          style: TextStyle(fontSize: 12),
          controller: _nameCtrl,
          decoration: _fieldDeco(hint: "e.g. IoT Room Controller"),
          validator: (v) => (v == null || v.trim().isEmpty) ? "Product name required" : null,
        ),

        const SizedBox(height: 12),
        _sectionTitle("Model Number"),
        const SizedBox(height: 10),
        TextFormField(
          style: TextStyle(fontSize: 12),
          controller: _codeCtrl,
          decoration: _fieldDeco(hint: "e.g. RT-RC01-W"),
          validator: (v) => (v == null || v.trim().isEmpty) ? "Model number required" : null,
        ),

        const SizedBox(height: 12),
        _sectionTitle("Manufacturer / Group"),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          focusColor: Colors.white,
          value: _selectedGroup,
          decoration: _fieldDeco(hint: "Select Group"),
          items: _groupOptions
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) {
            setState(() => _selectedGroup = v);
            _groupCtrl.text = v ?? ""; // ✅ keep controller updated for save payload
          },
          validator: (v) => (v == null || v.trim().isEmpty) ? "Group required" : null,
        ),

        const SizedBox(height: 12),
        _sectionTitle("Config Type"),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _selectedConfig,
          decoration: _fieldDeco(hint: "Select Config Type"),
          items: _configOptions
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) {
            setState(() => _selectedConfig = v);
            _configCtrl.text = v ?? ""; // ✅ keep controller updated for save payload
          },
          validator: (v) => (v == null || v.trim().isEmpty) ? "Config type required" : null,
        ),


        const SizedBox(height: 12),
        _sectionTitle("Weight (kg)"),
        const SizedBox(height: 10),
        TextFormField(
          style: TextStyle(fontSize: 12),
          controller: _weightCtrl,
          keyboardType: TextInputType.number,
          decoration: _fieldDeco(hint: "e.g. 1.2"),
          validator: (v) => (v == null || v.trim().isEmpty) ? "Weight required" : null,
        ),

        const SizedBox(height: 12),
        _sectionTitle("Description"),
        const SizedBox(height: 10),
        TextFormField(
          style: TextStyle(fontSize: 12),
          controller: _descCtrl,
          maxLines: 3,
          decoration: _fieldDeco(hint: "Enter device description"),
          validator: (v) => (v == null || v.trim().isEmpty) ? "Description required" : null,
        ),

      ],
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

// -----------------------------------------------------------------------------//  CATEGORY PICKER
// -----------------------------------------------------------------------------
class _CategoryPicker extends StatefulWidget {
  const _CategoryPicker({required this.initial, required this.onChanged});

  final Set<String> initial;
  final ValueChanged<Set<String>> onChanged;

  @override
  State<_CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<_CategoryPicker> {
  late Set<String> _selected;

  // change options if you need
  static const List<String> _options = ['Controller', 'Monitoring'];

  @override
  void initState() {
    super.initState();
    _selected = {...widget.initial};
  }

  void _toggle(String v) {
    setState(() {
      if (_selected.contains(v)) {
        _selected.remove(v);
      } else {
        _selected.add(v);
      }
    });
    widget.onChanged(_selected);
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _options.map((o) {
        final on = _selected.contains(o);
        return InkWell(
          onTap: () => _toggle(o),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: on ? const Color(0xFFEEF2FF) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: on ? const Color(0xFF0EA5E9) : const Color(0xFFE2E8F0)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(on ? Icons.check_circle : Icons.circle_outlined,
                  size: 16, color: on ? const Color(0xFF0EA5E9) : const Color(0xFF94A3B8)),
              const SizedBox(width: 6),
              Text(o, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700)),
            ]),
          ),
        );
      }).toList(),
    );
  }
}

// -----------------------------------------------------------------------------//  COMPONENT PICKER DIALOG (uses getEdgeComponents)
// -----------------------------------------------------------------------------
class ComponentPickerDialog extends ConsumerStatefulWidget {
  const ComponentPickerDialog({super.key});

  @override
  ConsumerState<ComponentPickerDialog> createState() => _ComponentPickerDialogState();
}

class _ComponentPickerDialogState extends ConsumerState<ComponentPickerDialog> {
  final _searchCtrl = TextEditingController();
  final Set<int> _selectedIds = {};

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final asyncRaw = ref.watch(getEdgeComponents);

    final AsyncValue<List<Component>> asyncList = asyncRaw.whenData((data) {
      try {
        if (data is List<Component>) return data.data;
        return (data as dynamic).data as List<Component>;
      } catch (_) {
        return <Component>[];
      }
    });

    return Dialog(
      elevation: 8,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900, maxHeight: 650),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: const BoxDecoration(color: Color(0xFF0B1020)),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0EA5E9).withOpacity(.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.extension_outlined, color: Color(0xFF0EA5E9), size: 18),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      "Select Components",
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Search
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                decoration: InputDecoration(
                  hintText: "Search components...",
                  prefixIcon: const Icon(Icons.search),
                  filled: true,
                  fillColor: const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),

            // List
            Expanded(
              child: asyncList.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text("Failed: $e")),
                data: (list) {
                  final q = _searchCtrl.text.trim().toLowerCase();
                  final filtered = q.isEmpty
                      ? list
                      : list.where((c) {
                    return c.componentName.toLowerCase().contains(q) ||
                        c.sensorUnit.toLowerCase().contains(q);
                  }).toList();

                  if (filtered.isEmpty) return const Center(child: Text("No components found"));

                  return GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: filtered.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,        // ✅ 3 items per row
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 3.6,    // ✅ adjusts card width/height (tweak if needed)
                    ),
                    itemBuilder: (_, i) {
                      final c = filtered[i];
                      final on = _selectedIds.contains(c.componentId);

                      return _PickerTile(
                        c: c,
                        selected: on,
                        onChanged: (val) {
                          setState(() {
                            if (val) {
                              _selectedIds.add(c.componentId);
                            } else {
                              _selectedIds.remove(c.componentId);
                            }
                          });
                        },
                      );
                    },
                  );
                },
              ),
            ),
            // Footer
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Row(
                children: [
                  Text("${_selectedIds.length} selected", style: const TextStyle(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text("Cancel", style: TextStyle(color: Colors.black)),
                  ),
                  const SizedBox(width: 10),
                  FilledButton.icon(
                    onPressed: asyncList.hasValue && _selectedIds.isNotEmpty
                        ? () {
                      final all = asyncList.value!;
                      final picked = all.where((c) => _selectedIds.contains(c.componentId)).toList();
                      Navigator.of(context).pop(picked);
                    }
                        : null,
                    icon: const Icon(Icons.add_task_outlined),
                    label: const Text("Add"),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF0EA5E9),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.c,
    required this.selected,
    required this.onChanged,
  });

  final Component c;
  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final url = (c.imageUrl.isNotEmpty ? c.imageUrl.first.imgUrl : '').trim();

    return InkWell(
      onTap: () => onChanged(!selected),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFEEF2FF) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? const Color(0xFF0EA5E9) : const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 44,
                height: 36,
                color: const Color(0xFFF8FAFC),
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

                    return const Icon(Icons.devices_other, size: 30);
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.componentName, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 2),
                  Text(
                    c.sensorUnit.isEmpty ? "—" : c.sensorUnit,
                    style: const TextStyle(color: Color(0xFF64748B), fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            Checkbox(
              value: selected,
              onChanged: (v) => onChanged(v ?? false),
              activeColor: const Color(0xFF0EA5E9),
            ),
          ],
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

// -----------------------------------------------------------------------------//  COMPONENT DRAFT + DISPLAY CARD
// -----------------------------------------------------------------------------
class _CompDraft {
  int? id;
  final TextEditingController name = TextEditingController();
  final TextEditingController unit = TextEditingController();
  final List<String> units = [];
  Uint8List? imageBytes; // optional
  String? imageName; // url or id

  bool isValid() => name.text.trim().isNotEmpty;
}

class _ComponentRowCard extends StatelessWidget {
  const _ComponentRowCard({
    required this.draft,
    required this.onRemove,
  });

  final _CompDraft draft;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final name = draft.name.text.trim().isEmpty ? "-" : draft.name.text.trim();
    final unit = draft.unit.text.trim().isEmpty ? "-" : draft.unit.text.trim();
    final image = draft.imageName!.isEmpty ? "-" : draft.imageName;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _kv("Component", name),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: _kv("Sensor Unit", unit),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 4,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Convert Units",
                    style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF6B7280)),
                  ),
                  const SizedBox(height: 6),
                  draft.units.isEmpty
                      ? const Text("-", style: TextStyle(color: Color(0xFF94A3B8), fontWeight: FontWeight.w700))
                      : Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: draft.units.map((u) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7ED),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFF0EA5E9)),
                        ),
                        child: Text(
                          u,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: _kv1("Sensor Image", image!),
            ),
            const SizedBox(width: 10),
            IconButton(
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline, color: Color(0xFFDC2626)),
              tooltip: "Remove",
            ),
          ],
        ),
        const SizedBox(height: 5),
        Divider(color: Colors.grey,height: 1.5),
        const SizedBox(height: 5),
      ],
    );
  }


  Widget _kv(String k, String v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          k,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 6),
        Text(
          v,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
        ),
      ],
    );
  }

  Widget _kv1(String k, String v) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          k,
          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF6B7280)),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 44,
            height: 36,
            color: const Color(0xFFF8FAFC),
            child: FutureBuilder<Uint8List?>(
              future: _getImageBytes(v),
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
        ),
      ],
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
