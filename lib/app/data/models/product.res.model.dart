class ProductResModel {
  bool? success;
  List<Product>? data;

  ProductResModel({this.success, this.data});

  ProductResModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <Product>[];
      json['data'].forEach((v) {
        data!.add(new Product.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Product {
  int? id;
  String? name;
  String? description;
  String? mediaUpload;
  String? price;
  int? quantity;
  String? discount;
  String? colors;
  String? sizes;
  int? categoryId;
  int? subcategoryId;
  int? brandId;
  String? createdAt;
  String? updatedAt;
  Category? category;
  Subcategory? subcategory;
  Brand? brand;

  Product({
    this.id,
    this.name,
    this.description,
    this.mediaUpload,
    this.price,
    this.quantity,
    this.discount,
    this.colors,
    this.sizes,
    this.categoryId,
    this.subcategoryId,
    this.brandId,
    this.createdAt,
    this.updatedAt,
    this.category,
    this.subcategory,
    this.brand,
  });

  Product.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    description = json['description'];
    mediaUpload = json['mediaUpload'];
    price = json['price'];
    quantity = json['quantity'];
    discount = json['discount'];
    colors = json['colors'];
    sizes = json['sizes'];
    categoryId = json['category_id'];
    subcategoryId = json['subcategory_id'];
    brandId = json['brand_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    category =
        json['category'] != null
            ? new Category.fromJson(json['category'])
            : null;
    subcategory =
        json['subcategory'] != null
            ? new Subcategory.fromJson(json['subcategory'])
            : null;
    brand = json['brand'] != null ? new Brand.fromJson(json['brand']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    data['mediaUpload'] = this.mediaUpload;
    data['price'] = this.price;
    data['quantity'] = this.quantity;
    data['discount'] = this.discount;
    data['colors'] = this.colors;
    data['sizes'] = this.sizes;
    data['category_id'] = this.categoryId;
    data['subcategory_id'] = this.subcategoryId;
    data['brand_id'] = this.brandId;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    if (this.category != null) {
      data['category'] = this.category!.toJson();
    }
    if (this.subcategory != null) {
      data['subcategory'] = this.subcategory!.toJson();
    }
    if (this.brand != null) {
      data['brand'] = this.brand!.toJson();
    }
    return data;
  }
}

class Category {
  int? id;
  String? name;
  String? image;
  String? description;
  String? createdAt;
  String? updatedAt;

  Category({
    this.id,
    this.name,
    this.image,
    this.description,
    this.createdAt,
    this.updatedAt,
  });

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    description = json['description'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['image'] = this.image;
    data['description'] = this.description;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Subcategory {
  int? id;
  String? name;
  int? categoryId;
  String? createdAt;
  String? updatedAt;

  Subcategory({
    this.id,
    this.name,
    this.categoryId,
    this.createdAt,
    this.updatedAt,
  });

  Subcategory.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    categoryId = json['category_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['category_id'] = this.categoryId;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}

class Brand {
  int? id;
  String? name;
  String? image;
  int? subcategoryId;
  String? createdAt;
  String? updatedAt;

  Brand({
    this.id,
    this.name,
    this.image,
    this.subcategoryId,
    this.createdAt,
    this.updatedAt,
  });

  Brand.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    image = json['image'];
    subcategoryId = json['subcategory_id'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['image'] = this.image;
    data['subcategory_id'] = this.subcategoryId;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}
