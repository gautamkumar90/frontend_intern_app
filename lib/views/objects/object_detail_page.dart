import 'dart:convert';
import 'package:cargopro/views/objects/objects_form_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/objects_controller.dart';
import '../../models/api_object.dart';

class ObjectDetailPage extends StatelessWidget {
  final String objectId;
  const ObjectDetailPage({super.key, required this.objectId});

  @override
  Widget build(BuildContext context) {
    final ObjectsController controller = Get.find<ObjectsController>();

    // attempt to set current if not already
    if (controller.current.value == null || controller.current.value!.id != objectId) {
      controller.fetchObjectDetail(objectId);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Object detail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // navigate to edit form with controller.current.value
              Get.to(() => ObjectsFormPage(initial: controller.current.value));
              // Get.snackbar('Info', 'Edit not implemented');
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final confirmed = await Get.dialog<bool>(
                    AlertDialog(
                      title: const Text('Delete object'),
                      content: const Text('Are you sure you want to delete this object?'),
                      actions: [
                        TextButton(onPressed: () => Get.back(result: false), child: const Text('Cancel')),
                        TextButton(onPressed: () => Get.back(result: true), child: const Text('Delete')),
                      ],
                    ),
                  ) ??
                  false;
              if (confirmed) {
                final success = await controller.deleteObject(objectId);
                if (success) Get.back(); // go back to list
              }
            },
          )
        ],
      ),
      body: Obx(() {
        if (controller.isDetailLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final ApiObject? current = controller.current.value;
        if (current == null) {
          return const Center(child: Text('Failed to load object details'));
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(current.name, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text('ID: ${current.id ?? '-'}'),
                const SizedBox(height: 12),
                const Text('Data:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                // pretty-printed JSON
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    const JsonEncoder.withIndent('  ').convert(current.data),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
