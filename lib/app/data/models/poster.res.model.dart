class PosterResModel {
  final bool success;
  final List<Poster> data;

  PosterResModel({required this.success, required this.data});

  factory PosterResModel.fromJson(Map<String, dynamic> json) => PosterResModel(
    success: json["success"],
    data: List<Poster>.from(json["data"].map((x) => Poster.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Poster {
  final int id;
  final String title;
  final int isActive;
  final String image;
  final String? buttonText;
  final int? targetProductId;
  final DateTime createdAt;
  final DateTime updatedAt;

  Poster({
    required this.id,
    required this.title,
    required this.isActive,
    required this.image,
    this.buttonText,
    this.targetProductId,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Poster.fromJson(Map<String, dynamic> json) => Poster(
    id: json["id"],
    title: json["title"],
    isActive: json["is_active"],
    image: json["image"],
    buttonText: json["button_text"],
    targetProductId: json["target_product_id"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "title": title,
    "is_active": isActive,
    "image": image,
    "button_text": buttonText,
    "target_product_id": targetProductId,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}
