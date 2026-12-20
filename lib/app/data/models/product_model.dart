class ProductModel {
  String id;
  String name;
  String category;
  int price;
  int stock;

  ProductModel({
    required this.id,
    required this.name,
    this.category = 'Umum',
    required this.price,
    required this.stock,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'price': price,
    'stock': stock,
  };

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    id: json['id'],
    name: json['name'],
    category: json['category'] ?? 'Umum',
    price: json['price'],
    stock: json['stock'],
  );
}