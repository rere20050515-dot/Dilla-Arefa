class ItemModel {
  final String id;
  final String name;
  final int stock;

  ItemModel({
    required this.id,
    required this.name,
    required this.stock,
  });

  factory ItemModel.fromMap(String id, Map<String, dynamic> data) {
    return ItemModel(
      id: id,
      name: data['name'] ?? '',
      stock: (data['stock'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'stock': stock,
    };
  }

  ItemModel copyWith({
    String? id,
    String? name,
    int? stock,
  }) {
    return ItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      stock: stock ?? this.stock,
    );
  }
}