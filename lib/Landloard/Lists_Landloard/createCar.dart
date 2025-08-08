import 'dart:convert';

List<VehicleOwner> vehicleOwnerFromJson(String str) => List<VehicleOwner>.from(json.decode(str).map((x) => VehicleOwner.fromJson(x)));

String vehicleOwnerToJson(List<VehicleOwner> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class VehicleOwner {
  int id;
  int ownerId;
  String brand;
  String model;
  String year;
  String price;
  String city;
  List<String> images;
  String status;
  DateTime createdAt;
  DateTime updatedAt;

  VehicleOwner({
    required this.id,
    required this.ownerId,
    required this.brand,
    required this.model,
    required this.year,
    required this.price,
    required this.city,
    required this.images,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory VehicleOwner.fromJson(Map<String, dynamic> json) => VehicleOwner(
    id: json["id"],
    ownerId: json["owner_id"],
    brand: json["brand"],
    model: json["model"],
    year: json["year"],
    price: json["price"],
    city: json["city"],
    images: List<String>.from(json["images"].map((x) => x)),
    status: json["status"],
    createdAt: DateTime.parse(json["created_at"]),
    updatedAt: DateTime.parse(json["updated_at"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "owner_id": ownerId,
    "brand": brand,
    "model": model,
    "year": year,
    "price": price,
    "city": city,
    "images": List<dynamic>.from(images.map((x) => x)),
    "status": status,
    "created_at": createdAt.toIso8601String(),
    "updated_at": updatedAt.toIso8601String(),
  };
}
