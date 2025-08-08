// renter/models/notification_model.dart
class NotificationModel {
  final int id;
  final String message;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.message,
    required this.createdAt,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      message: json['message'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
