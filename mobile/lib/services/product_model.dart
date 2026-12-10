class ProductModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final int stock;
  final String imageUrl;
  final int? categoryId;

  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.stock,
    required this.imageUrl,
    this.categoryId,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: int.tryParse('${json['id']}') ?? 0,
      name: (json['name'] ?? 'Produk bunga').toString(),
      description: (json['description'] ?? '').toString(),
      price: double.tryParse('${json['price']}') ?? 0,
      stock: int.tryParse('${json['stock']}') ?? 0,
      imageUrl: (json['imageUrl'] ?? json['image_url'] ?? '').toString(),
      categoryId: int.tryParse(
        '${json['categoryId'] ?? json['category_id'] ?? ''}',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'stock': stock,
      'imageUrl': imageUrl,
      'categoryId': categoryId,
    };
  }
}
