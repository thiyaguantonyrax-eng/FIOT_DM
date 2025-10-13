import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:fiotplatform_web/Riverpod/engineer_Notifier/engineer_Add.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../Models/Engineer/component_Model.dart';
import '../../Models/Engineer/edge_Device_Model.dart' hide ImageUrl;
import '../../Riverpod/engineer_Notifier/engineer_Family.dart';

class AddEdgeDeviceDialog extends ConsumerStatefulWidget {
  const AddEdgeDeviceDialog({super.key, required this.onSaved});
  final VoidCallback onSaved;

  @override
  ConsumerState<AddEdgeDeviceDialog> createState() => _AddEdgeDeviceDialogState();
}

class _AddEdgeDeviceDialogState extends ConsumerState<AddEdgeDeviceDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _configCtrl = TextEditingController(text: 'SmartConfig');

  final Set<String> _categories = {};
  final List<_CompDraft> _components = [];
  Uint8List? _deviceImgBytes;
  String? _deviceImgName;

  bool _submitting = false;

  static const double kFontSize = 13.0;
  static const kHeaderBg = Color(0xFFF3F4F6);
  static const kLabel = TextStyle(fontSize: kFontSize, fontWeight: FontWeight.w600);
  static const kText = TextStyle(fontSize: kFontSize);

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _configCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeviceImage() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    if (r != null && r.files.isNotEmpty && r.files.first.bytes != null) {
      setState(() {
        _deviceImgBytes = r.files.first.bytes!;
        _deviceImgName = r.files.first.name;
      });
    }
  }

  void _removeComponentDraft(int i) {
    setState(() => _components.removeAt(i));
  }

  bool _validate() {
    final ok = _formKey.currentState?.validate() ?? false;
    if (!ok) return false;
    if (_categories.isEmpty) {
      _snack('Select at least one category.');
      return false;
    }
    for (final c in _components) {
      if (!c.isValid()) {
        _snack('Each component needs a name. Remove empty ones.');
        return false;
      }
    }
    return true;
  }

  void _snack(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  Future<void> _save() async {

    if (!_validate()) return;
    setState(() => _submitting = true);

    try {

      String deviceImgUrl = '';

      final compModels = <Component1>[];
      for (final d in _components) {
        String compImgUrl = '';

        compModels.add(
          Component1(
            componentId: 0,
            componentName: d.name.text.trim(),
            sensorUnit: d.unit.text.trim(),
            convertUnit: d.units,
            imageUrl: compImgUrl.isEmpty ? [] : [ImageUrl1(imgUrl: compImgUrl)],
          ),
        );
      }

      final device = EdgeDeviceModel(
        edgeId: 0,
        productName: _nameCtrl.text.trim(),
        productCode: _codeCtrl.text.trim(),
        configType: _configCtrl.text.trim(),
        category: _categories.toList(),
        isActive: true,
        components: compModels,
        group: null,
        environments: const [],
        img: deviceImgUrl,
      );

      final ok = await ref.read(EngineerNotifier.notifier).AddEdgeDevice(device);
      if (!mounted) return;
      if (ok != null) {
        _snack('Edge device added.');
        widget.onSaved();
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) _snack('Failed: $e');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // title
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: kHeaderBg,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.memory_outlined, size: 20),
                    const SizedBox(width: 8),
                    const Text('Add Edge Device', style: kLabel),
                    const Spacer(),
                    IconButton(
                      onPressed: _submitting ? null : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),

              // content
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: LayoutBuilder(builder: (context, c) {
                    final isNarrow = c.maxWidth < 680;
                    final colW = isNarrow ? double.infinity : (c.maxWidth - 16) / 2;
                    return SingleChildScrollView(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                width: colW,
                                child: _Labeled('Device Image (optional)',
                                    Row(
                                      children: [
                                        OutlinedButton.icon(
                                          onPressed: _submitting ? null : _pickDeviceImage,
                                          icon: const Icon(Icons.file_upload_outlined, size: 18),
                                          label: const Text('Choose Image'),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _deviceImgName ?? 'No file selected',
                                            style: kText.copyWith(color: const Color(0xFF64748B)),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    )),
                              ),
                            ],
                          ),
                          if (_deviceImgBytes != null)
                            Row(
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.memory(_deviceImgBytes!, width: 170, height: 100),
                                  ),
                                ),
                              ],
                            ),
                          Wrap(
                            spacing: 16,
                            runSpacing: 12,
                            children: [
                              SizedBox(
                                width: colW,
                                child: _Labeled('Product Name',
                                    TextFormField(
                                      controller: _nameCtrl,
                                      style: kText,
                                      decoration: _input('e.g. IoT Room Controller'),
                                      validator: (v) =>
                                      (v == null || v.trim().isEmpty) ? 'Enter product name' : null,
                                    )),
                              ),
                              SizedBox(
                                width: colW,
                                child: _Labeled('Product Code',
                                    TextFormField(
                                      controller: _codeCtrl,
                                      style: kText,
                                      decoration: _input('e.g. RT-RC01-W'),
                                      validator: (v) =>
                                      (v == null || v.trim().isEmpty) ? 'Enter product code' : null,
                                    )),
                              ),
                              SizedBox(
                                width: colW,
                                child: _Labeled('Config Type',
                                    TextFormField(
                                      controller: _configCtrl,
                                      style: kText,
                                      decoration: _input('e.g. SmartConfig / GSM'),
                                      validator: (v) =>
                                      (v == null || v.trim().isEmpty) ? 'Enter config type' : null,
                                    )),
                              ),
                              SizedBox(
                                width: colW,
                                child: _Labeled('Category (multi-select)',
                                    _CategoryPicker(
                                      initial: _categories,
                                      onChanged: (s) => setState(() => _categories
                                        ..clear()
                                        ..addAll(s)),
                                    )),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Text('Components', style: kLabel),
                              const Spacer(),
                              OutlinedButton.icon(
                                onPressed: () => _openComponentPicker(context), // <-- change here
                                icon: const Icon(Icons.add),
                                label: const Text('Add Component'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Column(
                            children: _components.asMap().entries.map((e) {
                              final i = e.key;
                              final d = e.value;
                              return _ComponentCard(
                                draft: d,
                                onRemove: () => _removeComponentDraft(i),
                              );
                            }).toList(),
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
                                onPressed: _submitting ? null : _save,
                                icon: _submitting
                                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                                    : const Icon(Icons.save_outlined),
                                label: const Text('Save'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _input(String hint) => InputDecoration(
    hintText: hint,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );

  void _openComponentPicker(BuildContext context) {
    showDialog<List<Component>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ComponentPickerDialog(),
    ).then((selected) {
      if (!mounted || selected == null || selected.isEmpty) return;

      // Append to your local drafts, avoid duplicates by name
      final existingNames = _components.map((e) => e.name.text.trim().toLowerCase()).toSet();
      setState(() {
        for (final c in selected) {
          final name = c.componentName.trim();
          if (name.isEmpty || existingNames.contains(name.toLowerCase())) continue;

          final draft = _CompDraft()
            ..name.text = name
            ..unit.text = c.sensorUnit
            ..units.addAll(c.convertUnit
                .map((e) => e.toString().trim())
                .where((s) => s.isNotEmpty));

          // we keep URL in draft's imageName as a hint; bytes are null (user can keep URL or change)
          if (c.imageUrl.isNotEmpty && c.imageUrl.first.imgUrl.trim().isNotEmpty) {
            draft.imageName = c.imageUrl.first.imgUrl.trim(); // store URL label
            // If you want to actually keep the URL (no re-upload), set later when building payload:
            // compModels.add(ImageUrl(imgUrl: draft.imageName!))
          }

          _components.add(draft);
          existingNames.add(name.toLowerCase());
        }
      });
    });
  }

}

class ComponentPickerDialog extends ConsumerStatefulWidget {
  const ComponentPickerDialog({super.key});

  @override
  ConsumerState<ComponentPickerDialog> createState() => _ComponentPickerDialogState();
}

class _ComponentPickerDialogState extends ConsumerState<ComponentPickerDialog> {
  final _searchCtrl = TextEditingController();
  final Set<int> _selectedIds = {}; // ComponentId selected

  static const double kFontSize = 13.0;
  static const kHeaderBg = Color(0x63AEACAC);
  static const kTitle = TextStyle(fontSize: kFontSize, fontWeight: FontWeight.w700);
  static const kText = TextStyle(fontSize: kFontSize);

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final asyncRaw = ref.watch(getEdgeComponents);

    final AsyncValue<List<Component>> asyncList = asyncRaw.whenData((data) {

      if (data is List<Component>) return data.data;
      try {
        final list = (data as dynamic).data as List<Component>;
        return list;
      } catch (_) {
        return <Component>[];
      }
    });

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820, maxHeight: 640),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: kHeaderBg,
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.extension_outlined, size: 20),
                  const SizedBox(width: 8),
                  const Text('Select Components', style: kTitle),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),

            // search
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchCtrl,
                style: kText,
                decoration: InputDecoration(
                  hintText: 'Search components…',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),

            // list
            Expanded(
              child: asyncList.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Failed to load components: $e', style: kText),
                ),
                data: (list) {
                  final q = _searchCtrl.text.trim().toLowerCase();
                  final filtered = q.isEmpty
                      ? list
                      : list.where((c) {
                    final name = c.componentName.toLowerCase();
                    final unit = c.sensorUnit.toLowerCase();
                    return name.contains(q) || unit.contains(q);
                  }).toList();

                  if (filtered.isEmpty) {
                    return const Center(child: Text('No components found.'));
                  }

                  // responsive grid on wide, list on narrow
                  return LayoutBuilder(
                    builder: (context, c) {
                      final isGrid = c.maxWidth >= 640;
                      if (!isGrid) {
                        return ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                          itemBuilder: (_, i) => _ComponentTile(
                            c: filtered[i],
                            selected: _selectedIds.contains(filtered[i].componentId),
                            onChanged: (on) {
                              setState(() {
                                if (on) _selectedIds.add(filtered[i].componentId);
                                else _selectedIds.remove(filtered[i].componentId);
                              });
                            },
                          ),
                          separatorBuilder: (_, __) => const Divider(height: 1),
                          itemCount: filtered.length,
                        );
                      }

                      // grid
                      final cross = (c.maxWidth ~/ 280).clamp(3, 4);
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cross,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 3.2,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (_, i) {
                          final comp = filtered[i];
                          final on = _selectedIds.contains(comp.componentId);
                          return _ComponentCardSelectable(
                            c: comp,
                            selected: on,
                            onChanged: (val) {
                              setState(() {
                                if (val) _selectedIds.add(comp.componentId);
                                else _selectedIds.remove(comp.componentId);
                              });
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),

            // footer
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Text('${_selectedIds.length} selected', style: kText),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: asyncList.hasValue && _selectedIds.isNotEmpty
                        ? () {
                      final all = asyncList.value!;
                      final picked = all.where((c) => _selectedIds.contains(c.componentId)).toList();
                      Navigator.of(context).pop(picked);
                    }
                        : null,
                    icon: const Icon(Icons.add_task_outlined),
                    label: const Text('Add'),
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

class _ComponentTile extends StatelessWidget {
  const _ComponentTile({required this.c, required this.selected, required this.onChanged});
  final Component c;
  final bool selected;
  final ValueChanged<bool> onChanged;

  static const double kThumb = 32;

  @override
  Widget build(BuildContext context) {
    final url = (c.imageUrl.isNotEmpty ? c.imageUrl.first.imgUrl : '').trim();
    return ListTile(
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: kThumb,
          height: kThumb,
          color: const Color(0xFFF8FAFC),
          child: url.isEmpty
              ? const Icon(Icons.image_outlined, size: 18, color: Color(0xFF94A3B8))
              : Image.network(url, fit: BoxFit.contain,
              errorBuilder: (c, e, s) => const Icon(Icons.broken_image_outlined, size: 18)),
        ),
      ),
      title: Text(c.componentName, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(c.sensorUnit.isEmpty ? '—' : c.sensorUnit, maxLines: 1),
      trailing: Checkbox(value: selected, onChanged: (v) => onChanged(v ?? false)),
      onTap: () => onChanged(!selected),
    );
  }
}

class _ComponentCardSelectable extends StatelessWidget {
  const _ComponentCardSelectable({required this.c, required this.selected, required this.onChanged});
  final Component c;
  final bool selected;
  final ValueChanged<bool> onChanged;

  static const double kThumbW = 26;
  static const double kThumbH = 18;

  @override
  Widget build(BuildContext context) {
    final url = (c.imageUrl.isNotEmpty ? c.imageUrl.first.imgUrl : '').trim();

    return InkWell(
      onTap: () => onChanged(!selected),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: selected ? const Color(0xFF6366F1) : const Color(0xFFE5E7EB)),
          color: selected ? const Color(0xFFEEF2FF) : Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Container(
                width: kThumbW,
                height: kThumbH,
                color: const Color(0xFFF8FAFC),
                child: url.isEmpty
                    ? const Icon(Icons.image_outlined, size: 18, color: Color(0xFF94A3B8))
                    : Image.network(url, fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => const Icon(Icons.broken_image_outlined, size: 18)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.componentName, maxLines: 1, overflow: TextOverflow.ellipsis,style: TextStyle(fontSize: 13),),
                  Text(c.sensorUnit.isEmpty ? '—' : c.sensorUnit,
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                ],
              ),
            ),
            Checkbox(value: selected, onChanged: (v) => onChanged(v ?? false)),
          ],
        ),
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const _Labeled(this.label, this.child);
  final String label;
  final Widget child;
  static const kLabel = TextStyle(fontSize: 13, fontWeight: FontWeight.w600);
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: kLabel),
      const SizedBox(height: 6),
      child,
    ]);
  }
}

class _CategoryPicker extends StatefulWidget {
  const _CategoryPicker({required this.initial, required this.onChanged});
  final Set<String> initial;
  final ValueChanged<Set<String>> onChanged;
  @override
  State<_CategoryPicker> createState() => _CategoryPickerState();
}

class _CategoryPickerState extends State<_CategoryPicker> {
  late Set<String> _selected;
  static const _options = ['Controller', 'Monitoring'];
  @override
  void initState() { super.initState(); _selected = {...widget.initial}; }
  void _toggle(String v) {
    setState(() {
      if (_selected.contains(v)) { _selected.remove(v); } else { _selected.add(v); }
    });
    widget.onChanged(_selected);
  }
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8, runSpacing: 8,
      children: _options.map((o) {
        final on = _selected.contains(o);
        return InkWell(
          onTap: () => _toggle(o),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: on ? const Color(0xFFEEF2FF) : Colors.white,
              border: Border.all(color: on ? const Color(0xFF6366F1) : const Color(0xFFE5E7EB)),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(on ? Icons.check_circle : Icons.circle_outlined, size: 16,
                  color: on ? const Color(0xFF4F46E5) : const Color(0xFF9CA3AF)),
              const SizedBox(width: 6),
              Text(o, style: const TextStyle(fontSize: 12.5)),
            ]),
          ),
        );
      }).toList(),
    );
  }
}

class _ComponentCard extends StatefulWidget {
  const _ComponentCard({required this.draft, required this.onRemove});
  final _CompDraft draft;
  final VoidCallback onRemove;

  @override
  State<_ComponentCard> createState() => _ComponentCardState();
}

class _ComponentCardState extends State<_ComponentCard> {
  final _chipCtrl = TextEditingController();
  @override
  void dispose() { _chipCtrl.dispose(); super.dispose(); }

  Future<void> _pick() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    if (r != null && r.files.isNotEmpty && r.files.first.bytes != null) {
      setState(() {
        widget.draft.imageBytes = r.files.first.bytes;
        widget.draft.imageName = r.files.first.name;
      });
    }
  }

  void _addUnit() {
    final raw = _chipCtrl.text.trim();
    if (raw.isEmpty) return;
    final parts = raw.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty);
    setState(() {
      widget.draft.units.addAll(parts);
      _chipCtrl.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0.2,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(
            children: [
              const Text('Component', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              const Spacer(),
              IconButton(onPressed: widget.onRemove, icon: const Icon(Icons.delete_outline))
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 16, runSpacing: 12,
            children: [
              SizedBox(
                width: 260,
                child: TextFormField(
                  controller: widget.draft.name,
                  decoration: _input('Name'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Required' : null,
                ),
              ),
              SizedBox(
                width: 180,
                child: TextFormField(
                  controller: widget.draft.unit,
                  decoration: _input('Sensor Unit (e.g., °C)'),
                ),
              ),
              SizedBox(
                width: 360,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Convert Units', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Row(children: [
                    Expanded(child: TextField(
                      controller: _chipCtrl,
                      decoration: _input('Type and Enter / comma'),
                      onSubmitted: (_) => _addUnit(),
                      onChanged: (v) { if (v.endsWith(',')) _addUnit(); },
                    )),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(onPressed: _addUnit, icon: const Icon(Icons.add, size: 18), label: const Text('Add')),
                  ]),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6, runSpacing: 6,
                    children: widget.draft.units.asMap().entries.map((e) {
                      final i = e.key; final t = e.value;
                      return Chip(label: Text(t), onDeleted: () => setState(() => widget.draft.units.removeAt(i)));
                    }).toList(),
                  )
                ]),
              ),
              SizedBox(
                width: 260,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('Image (optional)', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Row(children: [
                    OutlinedButton.icon(onPressed: _pick, icon: const Icon(Icons.file_upload_outlined, size: 18), label: const Text('Choose')),
                    const SizedBox(width: 8),
                    Expanded(child: Text(widget.draft.imageName ?? 'No file', overflow: TextOverflow.ellipsis)),
                  ]),
                  const SizedBox(height: 6),
                  if (widget.draft.imageBytes != null)
                    ClipRRect(borderRadius: BorderRadius.circular(8),
                        child: Image.memory(widget.draft.imageBytes!, width: 120, height: 80, fit: BoxFit.cover))
                ]),
              )
            ],
          ),
        ]),
      ),
    );
  }

  InputDecoration _input(String hint) => InputDecoration(
    hintText: hint,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
  );
}

class _CompDraft {
  final TextEditingController name = TextEditingController();
  final TextEditingController unit = TextEditingController();
  final List<String> units = [];
  Uint8List? imageBytes;
  String? imageName;

  bool isValid() => name.text.trim().isNotEmpty;
}
