class ProductModel {
  final int? id;
  final String name;
  final String category;
  final int price;
  final int stock;
  final String sizeInfo;
  final String description;
  final bool isOriginal;

  ProductModel({
    this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    this.sizeInfo = 'All Size / S-XL',
    required this.description,
    this.isOriginal = true,
  });

  ProductModel copyWith({
    int? id,
    String? name,
    String? category,
    int? price,
    int? stock,
    String? sizeInfo,
    String? description,
    bool? isOriginal,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      sizeInfo: sizeInfo ?? this.sizeInfo,
      description: description ?? this.description,
      isOriginal: isOriginal ?? this.isOriginal,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'stock': stock,
      'size_info': sizeInfo,
      'description': description,
      'is_original': isOriginal ? 1 : 0,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      price: map['price'] as int,
      stock: map['stock'] as int,
      sizeInfo: (map['size_info'] as String?) ?? 'All Size',
      description: map['description'] as String,
      isOriginal: (map['is_original'] as int? ?? 1) == 1,
    );
  }
}