class Facility {
  final int? id;
  final String name;
  final String category;
  final String description;
  final int stock;
  final DateTime? createdAt;

  Facility({
    this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.stock,
    this.createdAt,
  });

  factory Facility.fromJson(Map<String, dynamic> json) {
    return Facility(
      id: json['id'] as int?,
      name: json['name'] as String,
      category: json['category'] as String? ?? 'Lainnya',
      description: json['description'] as String? ?? '',
      stock: json['stock'] as int,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'category': category,
      'description': description,
      'stock': stock,
    };
  }
}
