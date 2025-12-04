import 'dart:convert';
import 'package:cargopro/views/objects/object_detail_page.dart';
import 'package:cargopro/views/objects/objects_form_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/objects_controller.dart';
import '../../models/api_object.dart';

class ObjectsListPage extends StatefulWidget {
  const ObjectsListPage({super.key});

  @override
  State<ObjectsListPage> createState() => _ObjectsListPageState();
}

class _ObjectsListPageState extends State<ObjectsListPage> {
  final ObjectsController controller = Get.find<ObjectsController>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Safety: if not loaded yet, controller.onInit already triggers fetch in your controller.
    // But you can force refresh once:
    // controller.fetchObjects(reset: true);

    _scrollController.addListener(() {
      if (_scrollController.position.maxScrollExtent -
              _scrollController.position.pixels <
          200) {
        if (!controller.isMoreLoading.value && controller.hasMore.value) {
          controller.fetchObjects(); // loads next page
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String dataSummary(Map<String, dynamic> data) {
    if (data.isEmpty) return '{}';
    // show up to 3 key:val pairs
    final entries = data.entries.take(3).map((e) {
      final v = e.value;
      if (v is Map || v is List)
        return '${e.key}: ${jsonEncode(v).replaceAll(RegExp(r'\s+'), '')}';
      return '${e.key}: $v';
    }).toList();
    return '{ ${entries.join(', ')}${data.length > 3 ? ', ...' : ''} }';
  }

  @override
  Widget build(BuildContext context) {
    print('ObjectsListPage uses controller hash=${controller.hashCode}');
    return Scaffold(
      appBar: AppBar(
        title: const Text('Objects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Assuming AuthController exists and has signOut()
              // Get.find<AuthController>().signOut();
              Get.offAllNamed('/login'); // or use your auth logout flow
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.objects.isEmpty) {
          // initial loading
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.objects.isEmpty) {
          // empty state (after loading)
          return RefreshIndicator(
            onRefresh: controller.refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(height: MediaQuery.of(context).size.height * 0.25),
                const Icon(Icons.inbox, size: 64, color: Colors.grey),
                const SizedBox(height: 12),
                const Center(child: Text('No objects found')),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: ElevatedButton(
                    onPressed: controller.fetchObjects,
                    child: const Text('Retry'),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount:
                controller.objects.length + (controller.hasMore.value ? 1 : 0),
            itemBuilder: (context, index) {
              if (index >= controller.objects.length) {
                // load-more indicator row
                if (controller.isMoreLoading.value) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Center(child: CircularProgressIndicator()),
                  );
                } else {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: ElevatedButton(
                        onPressed: controller.fetchObjects,
                        child: const Text('Load more'),
                      ),
                    ),
                  );
                }
              }

              final ApiObject obj = controller.objects[index];

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  key: ValueKey(obj.id ?? obj.hashCode),
                  title: Text(obj.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'id: ${obj.id ?? '-'}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dataSummary(obj.data),
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                  onTap: () async {
                    // Option: fetch detail before navigation
                    final res = await controller.fetchObjectDetail(
                      obj.id ?? '',
                    );
                    if (res != null) {
                      Get.to(() => ObjectDetailPage(objectId: obj.id!));
                    } else {
                      Get.snackbar('Error', 'Failed to load detail');
                    }
                  },
                ),
              );
            },
          ),
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to create form page if you have one:
          Get.to(() => ObjectsFormPage());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
