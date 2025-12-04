import 'package:cargopro/services/api_services.dart';
import 'package:cargopro/views/objects/objects_list_page.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../models/api_object.dart';

class ObjectsController extends GetxController {
  final ApiService api;

  ObjectsController(this.api);

  /// Observable list of objects
  final RxList<ApiObject> objects = <ApiObject>[].obs;

  /// Currently selected object (detail screen)
  final Rxn<ApiObject> current = Rxn<ApiObject>();

  /// Loading states
  final RxBool isLoading = false.obs;
  final RxBool isMoreLoading = false.obs;
  final RxBool isDetailLoading = false.obs;
  final RxBool isActionInProgress = false.obs; // create/update/delete

  /// Pagination
  int page = 1;
  final int limit = 20;
  final RxBool hasMore = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchObjects(reset: true); // load initial page
  }

  /// Fetch list of objects. If [reset] is true, reset pagination and list.
  Future<void> fetchObjects({bool reset = false}) async {
    try {
      if (reset) {
        page = 1;
        hasMore.value = true;
        objects.clear();
      }

      // If no more pages, return early
      if (!hasMore.value && !reset) return;

      // Toggle appropriate loader
      if (page == 1) {
        isLoading.value = true;
      } else {
        isMoreLoading.value = true;
      }

      final List<ApiObject> fetched = await api.fetchObjects(
        page: page,
        limit: limit,
      );

      if (fetched.isEmpty) {
        hasMore.value = false;
      } else {
        objects.addAll(fetched);
        // If less than limit returned — no more pages
        if (fetched.length < limit) hasMore.value = false;
        page++; // next page number for subsequent calls
      }
    } catch (e, st) {
      debugPrint('fetchObjects error: $e\n$st');
      Get.snackbar('Error', _friendlyErrorMessage(e));
    } finally {
      isLoading.value = false;
      isMoreLoading.value = false;
    }
  }

  /// Reload (pull-to-refresh) convenience
  @override
  Future<void> refresh() async {
    await fetchObjects(reset: false);
  }

  /// Fetch detail for a single object and set [current]
  Future<ApiObject?> fetchObjectDetail(String id) async {
    try {
      isDetailLoading.value = true;
      final ApiObject obj = await api.fetchObject(id);
      current.value = obj;
      return obj;
    } catch (e, st) {
      debugPrint('fetchObjectDetail error: $e\n$st');
      Get.snackbar('Error', _friendlyErrorMessage(e));
      return null;
    } finally {
      isDetailLoading.value = false;
    }
  }

  /// Create new object (POST). Adds to top of list on success.
  Future<void> createObject(ApiObject newObj) async {
    try {
      isActionInProgress.value = true;
      debugPrint('createObject: before length=${objects.length}');
      final ApiObject serverObj = await api.createObject(newObj);

      // if server returned minimal data, merge with local input:
      final ApiObject toInsert = ApiObject(
        id: serverObj.id ?? newObj.id,
        name: serverObj.name.isEmpty ? newObj.name : serverObj.name,
        data: (serverObj.data.isEmpty ? newObj.data : serverObj.data),
      );

      objects.insert(0, toInsert);
      objects.refresh();
      update();

      Get.snackbar(
        'Success',
        'Object created successfully',
      );
      debugPrint('createObject: after length=${objects.length}');
    } catch (e, st) {
      debugPrint('createObject error: $e\n$st');
      Get.snackbar('Create failed', e.toString());
    } finally {
      isActionInProgress.value = false;
    }
  }

  /// Update existing object with PUT. Replaces list item on success.
  Future<void> updateObject(String id, ApiObject updatedObj) async {
    try {
      isActionInProgress.value = true;
      final ApiObject updated = await api.updateObject(id, updatedObj);
      // Find and replace in list
      final idx = objects.indexWhere((o) => o.id == id);
      if (idx != -1) {
        objects[idx] = updated;
      }
      // Update current if it's the same object
      if (current.value?.id == id) {
        current.value = updated;
      }
      Get.back(); // optionally close edit form if open
      Get.snackbar('Success', 'Object updated successfully');
    } catch (e, st) {
      debugPrint('updateObject error: $e\n$st');
      Get.snackbar('Update failed', _friendlyErrorMessage(e));
    } finally {
      isActionInProgress.value = false;
    }
  }

  /// Delete object with optimistic UI update.
  /// Returns true if deletion succeeded, false otherwise.
  Future<bool> deleteObject(String id) async {
    // Find item and index
    final idx = objects.indexWhere((o) => o.id == id);
    if (idx == -1) {
      Get.snackbar('Error', 'Item not found');
      return false;
    }

    final ApiObject removed = objects[idx];

    // Optimistically remove
    objects.removeAt(idx);

    try {
      isActionInProgress.value = true;
      await api.deleteObject(id);

      // If current detail was this object, clear it
      if (current.value?.id == id) {
        current.value = null;
      }

      Get.snackbar('Deleted', 'Object deleted successfully');
      Get.to(() => ObjectsListPage()); // go back to list if on detail page
      return true;
    } catch (e, st) {
      debugPrint('deleteObject error: $e\n$st');
      // Rollback: re-insert at previous index
      objects.insert(idx, removed);
      Get.snackbar('Delete failed', _friendlyErrorMessage(e));
      return false;
    } finally {
      isActionInProgress.value = false;
    }
  }

  /// Helper to produce a user-friendly error message from exceptions.
  /// You can expand this to handle DioError / HttpException specifics.
  String _friendlyErrorMessage(Object e) {
    final err = e.toString();
    if (err.contains('SocketException') || err.contains('Failed host lookup')) {
      return 'Network error. Please check your internet connection.';
    } else if (err.contains('404')) {
      return 'Resource not found.';
    } else if (err.contains('401') || err.contains('403')) {
      return 'Permission denied. Please login again.';
    } else if (err.contains('Invalid JSON') ||
        err.contains('FormatException')) {
      return 'Invalid data format.';
    }
    return 'An unexpected error occurred. Please try again.';
  }
}
