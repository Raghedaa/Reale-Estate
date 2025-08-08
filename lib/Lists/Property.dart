class Property {
  Property({
    required this.id,
    required this.ownerId,
    required this.title,
    required this.description,
    required this.city,
    required this.address,
    required this.price,
    required this.type,
    required this.images,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  final int? id;
  final int? ownerId;
  final String? title;
  final String? description;
  final String? city;
  final String? address;
  final String? price;
  final String? type;
  final List<String> images;
  final String? status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory Property.fromJson(Map<String, dynamic> json){
    return Property(
      id: json["id"],
      ownerId: json["owner_id"],
      title: json["title"],
      description: json["description"],
      city: json["city"],
      address: json["address"],
      price: json["price"],
      type: json["type"],
      images: json["images"] == null ? [] : List<String>.from(json["images"]!.map((x) => x)),
      status: json["status"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
      updatedAt: DateTime.tryParse(json["updated_at"] ?? ""),
    );
  }

}
