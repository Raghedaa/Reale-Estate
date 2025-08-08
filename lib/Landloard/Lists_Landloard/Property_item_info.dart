import 'dart:convert';

PropertyItemInfo propertyItemInfoFromJson(String str) => PropertyItemInfo.fromJson(json.decode(str));

String propertyItemInfoToJson(PropertyItemInfo data) => json.encode(data.toJson());

class PropertyItemInfo {
  int id;
  int ownerId;
  String title;
  String description;
  String city;
  dynamic address;
  String price;
  String type;
  List<dynamic> images;
  String status;
  DateTime createdAt;
  DateTime updatedAt;

  PropertyItemInfo({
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

  factory PropertyItemInfo.fromJson(Map<String, dynamic> json) => PropertyItemInfo(
    id: json["id"],
    ownerId: json["owner_id"],
    title: json["title"],
    description: json["description"],
    city: json["city"],
    address: json["address"],
    price: json["price"],
    type: json["type"],
    images: json["images"] != null ? List<String>.from(json["images"].map((x) => x.toString())) : [],
    status: json["status"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "owner_id": ownerId,
    "title": title,
    "description": description,
    "city": city,
    "address": address,
    "price": price,
    "type": type,
    "images": List<dynamic>.from(images.map((x) => x)),
    "status": status,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}
