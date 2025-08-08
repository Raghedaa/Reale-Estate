// renter/pages/notifications_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../../Token.dart';
import 'config/NotificationModel.dart';

class NotificationsPage extends StatefulWidget {
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  late Future<List<NotificationModel>> notifications;

  @override
  void initState() {
    super.initState();
    notifications = fetchNotifications();
  }

  Future<List<NotificationModel>> fetchNotifications() async {
    final token = await Token.getToken();
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8000/api/renter/notifications'),
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final List data = json.decode(response.body);
      return data.map((json) => NotificationModel.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load notifications');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Notifications'.tr)),
      body: FutureBuilder<List<NotificationModel>>(
        future: notifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting)
            return Center(child: CircularProgressIndicator());
          if (snapshot.hasError)
            return Center(child: Text('Error: ${snapshot.error}'));

          final items = snapshot.data!;
          if (items.isEmpty)
            return Center(child: Text('No notifications found'.tr));

          return ListView.separated(
            padding: EdgeInsets.all(12),
            itemCount: items.length,
            separatorBuilder: (_, __) => Divider(),
            itemBuilder: (context, index) {
              final notification = items[index];
              return ListTile(
                title: Text(notification.message),
                subtitle: Text(
                  '${notification.createdAt.toLocal()}'.split('.')[0],
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                leading: Icon(Icons.notifications_active, color: Colors.blue),
              );
            },
          );
        },
      ),
    );
  }
}
