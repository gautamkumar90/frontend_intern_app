import 'package:dio/dio.dart';
import '../models/api_object.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: 'https://api.restful-api.dev/objects',
      connectTimeout: Duration(milliseconds: 8000),
      receiveTimeout: Duration(milliseconds: 8000),
    ),
  );

  /// ---------------------
  /// GET: Fetch List
  /// ---------------------
  Future<List<ApiObject>> fetchObjects({int page = 1, int limit = 20}) async {
    // This API does not support pagination officially,
    // but we mimic it using query params.
    final res = await _dio.get('');
    final data = res.data as List;
    return data.map((e) => ApiObject.fromJson(e)).toList();
  }

  /// ---------------------
  /// GET: Fetch a single object by ID
  /// ---------------------
  Future<ApiObject> fetchObject(String id) async {
    final res = await _dio.get('/$id');
    return ApiObject.fromJson(res.data);
  }

  /// ---------------------
  /// POST: Create new object
  /// ---------------------
  Future<ApiObject> createObject(ApiObject obj) async {
  final res = await _dio.post('', data: obj.toJson());
  return ApiObject.fromJson(res.data);
}

  /// ---------------------
  /// PUT: Update object by ID
  /// ---------------------
  Future<ApiObject> updateObject(String id, ApiObject updatedObj) async {
    final res = await _dio.put('/$id', data: updatedObj.toJson());
    return ApiObject.fromJson(res.data);
  }

  /// ---------------------
  /// DELETE: Delete object by ID
  /// ---------------------
  Future<void> deleteObject(String id) async {
    await _dio.delete('/$id');
  }
}
