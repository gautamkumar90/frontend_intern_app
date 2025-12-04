import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../models/api_object.dart';
import '../../controllers/objects_controller.dart';

/// ObjectsFormPage
/// - If [initial] is null => Create mode
/// - If [initial] is provided => Edit mode (PUT)
class ObjectsFormPage extends StatefulWidget {
  final ApiObject? initial;
  const ObjectsFormPage({super.key, this.initial});

  @override
  State<ObjectsFormPage> createState() => _ObjectsFormPageState();
}

class _ObjectsFormPageState extends State<ObjectsFormPage> {
  final ObjectsController controller = Get.find<ObjectsController>();

  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  // dynamic list of key/value controllers so user can add/remove pairs
  final List<TextEditingController> _keyControllers = [];
  final List<TextEditingController> _valueControllers = [];

  final RxBool _isSubmitting = false.obs;
  final RxString _jsonPreview = ''.obs;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    final initialData = widget.initial?.data ?? <String, dynamic>{};

    if (initialData.isNotEmpty) {
      initialData.forEach((k, v) {
        _keyControllers.add(TextEditingController(text: k));
        // For values, if it's a Map/List, show pretty-printed JSON; else toString()
        if (v is Map || v is List) {
          _valueControllers.add(
            TextEditingController(
              text: JsonEncoder.withIndent('  ').convert(v),
            ),
          );
        } else {
          _valueControllers.add(
            TextEditingController(text: v?.toString() ?? ''),
          );
        }
      });
    }

    // Always ensure at least one empty pair for convenience
    if (_keyControllers.isEmpty) {
      _addPair();
    }

    _updateJsonPreview();
  }

  void safePop() {
    // prefer Navigator (context is available inside State)
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
      return;
    }
    // fallback to Get.back()
    Get.back();
  }

  void _addPair({String key = '', String value = ''}) {
    _keyControllers.add(TextEditingController(text: key));
    _valueControllers.add(TextEditingController(text: value));
    _updateJsonPreview();
    setState(() {}); // update UI for added row
  }

  void _removePair(int index) {
    if (index < 0 || index >= _keyControllers.length) return;
    _keyControllers[index].dispose();
    _valueControllers[index].dispose();
    _keyControllers.removeAt(index);
    _valueControllers.removeAt(index);
    _updateJsonPreview();
    setState(() {});
  }

  /// Build the Map<String,dynamic> from current key/value rows.
  /// For each value try to parse JSON (if it looks like JSON) otherwise keep as primitive/string.
  Map<String, dynamic> _buildDataMap() {
    final Map<String, dynamic> out = {};
    for (int i = 0; i < _keyControllers.length; i++) {
      final k = _keyControllers[i].text.trim();
      final vRaw = _valueControllers[i].text.trim();

      if (k.isEmpty) continue; // skip empty keys

      dynamic v;
      // Try to parse vRaw as JSON if it starts with { [ " or digits/true/false/null
      if (vRaw.isEmpty) {
        v = '';
      } else {
        final shouldTryJson =
            vRaw.startsWith('{') ||
            vRaw.startsWith('[') ||
            vRaw.startsWith('"') ||
            vRaw == 'true' ||
            vRaw == 'false' ||
            vRaw == 'null' ||
            RegExp(r'^-?\d+(\.\d+)?$').hasMatch(vRaw);

        if (shouldTryJson) {
          try {
            v = jsonDecode(vRaw);
          } catch (_) {
            // fall back to string if parsing failed
            v = vRaw;
          }
        } else {
          v = vRaw;
        }
      }

      out[k] = v;
    }
    return out;
  }

  void _updateJsonPreview() {
    final map = _buildDataMap();
    try {
      final pretty = JsonEncoder.withIndent('  ').convert(map);
      _jsonPreview.value = pretty;
    } catch (e) {
      _jsonPreview.value = '{}';
    }
  }

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) {
      Get.snackbar('Validation', 'Please fix the errors in the form');
      return;
    }
    final name = _nameController.text.trim();
    final data = _buildDataMap(); // keep your existing builder

    final newObj = ApiObject(id: widget.initial?.id, name: name, data: data);

    try {
      _isSubmitting.value = true;
      final created = await controller.createObject(newObj);
      // created contains server id etc.
      safePop(); // close form
      // Optional: show snackbar here instead of controller
      // Get.snackbar('Success', 'Created ${created.name}');
    } catch (e) {
      // controller already shows snackbar; you can show additional message
    } finally {
      _isSubmitting.value = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    for (final c in _keyControllers) c.dispose();
    for (final c in _valueControllers) c.dispose();
    super.dispose();
  }

  Widget _buildPairRow(int index) {
    final keyCtrl = _keyControllers[index];
    final valueCtrl = _valueControllers[index];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Key
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: keyCtrl,
              decoration: InputDecoration(
                labelText: 'Key',
                hintText: 'e.g. color',
              ),
              validator: (v) {
                // allow empty so user can remove, but if there are duplicates or empty when others exist, warn on submit
                return null;
              },
              onChanged: (_) => _updateJsonPreview(),
            ),
          ),
          const SizedBox(width: 12),
          // Value (multiline)
          Expanded(
            flex: 5,
            child: TextFormField(
              controller: valueCtrl,
              decoration: InputDecoration(
                labelText: 'Value',
                hintText: 'e.g. "red" or {"w":100}',
              ),
              maxLines: null,
              keyboardType: TextInputType.multiline,
              onChanged: (_) => _updateJsonPreview(),
              validator: (v) {
                // no specific validation here; we'll validate JSON-like values on submit if necessary
                return null;
              },
            ),
          ),
          const SizedBox(width: 8),
          // Remove button
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle, color: Colors.red),
                tooltip: 'Remove',
                onPressed: () {
                  // ensure at least one pair remains
                  if (_keyControllers.length > 1) {
                    _removePair(index);
                  } else {
                    // clear inputs instead
                    keyCtrl.clear();
                    valueCtrl.clear();
                    _updateJsonPreview();
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print('ObjectsFormPage uses controller hash=${controller.hashCode}');
    final isEdit = widget.initial != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Object' : 'Create Object')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  children: [
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        hintText: 'Enter object name',
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Name required'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Data (key → value)',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        TextButton.icon(
                          onPressed: () => _addPair(),
                          icon: const Icon(Icons.add),
                          label: const Text('Add field'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    // Key-Value rows
                    ...List.generate(
                      _keyControllers.length,
                      (i) => _buildPairRow(i),
                    ),

                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 8),
                    const Text(
                      'JSON Preview',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Obx(() {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SelectableText(
                            _jsonPreview.value,
                            style: const TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                            ),
                          ),
                        ),
                      );
                    }),

                    const SizedBox(height: 18),
                    // Validation hint
                    const Text(
                      'Tip: For nested values enter valid JSON, e.g. {"w":100} or [1,2,3]. Numbers/true/false/null will be parsed automatically.',
                    ),
                  ],
                ),
              ),
            ),

            // Buttons (Cancel / Save)
            Obx(() {
              final busy =
                  _isSubmitting.value || controller.isActionInProgress.value;
              return Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: busy ? null : () => Get.back(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: busy ? null : _onSave,
                      child: busy
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(isEdit ? 'Save changes' : 'Create object'),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
