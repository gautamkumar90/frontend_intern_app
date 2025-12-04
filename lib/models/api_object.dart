class ApiObject {
  final String? id;
  final String name;
  final Map<String, dynamic> data;

  ApiObject({
    this.id,
    required this.name,
    required this.data,
  });

  // fromJson factory for converting API response → Dart object
  factory ApiObject.fromJson(Map<String, dynamic> json) {
    return ApiObject(
      id: json['id']?.toString(),
      name: json['name'] ?? '',
      data: json['data'] != null
          ? Map<String, dynamic>.from(json['data'])
          : {},
    );
  }

  // toJson for sending data → API (POST, PUT)
  Map<String, dynamic> toJson() {
  return {
    if (id != null) 'id': id,  // only included for UPDATE, not POST
    'name': name,
    'data': data,
  };
}
}