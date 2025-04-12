class CategoryResModel {
  final List<Category> data;

  CategoryResModel({required this.data});

  factory CategoryResModel.fromJson(Map<String, dynamic> json) {
    return CategoryResModel(
      data:
          (json['data'] as List)
              .map((item) => Category.fromJson(item))
              .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'data': data.map((category) => category.toJson()).toList()};
  }
}

class Category {
  final int id;
  final String name;
  final String image;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;

  Category({
    required this.id,
    required this.name,
    required this.image,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      image: json['image'] as String,
      description: json['description'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'image': image,
      'description': description,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}
