// NotificationModel.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../Token.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../Token.dart';
// lib/models/NotificationModel.dart
import 'dart:convert';

class NotificationModel {
  final String id;
  final String type;
  final String message;
  final DateTime createdAt;
  final int? bookingId;
  final String? status;

  NotificationModel({
    required this.id,
    required this.type,
    required this.message,
    required this.createdAt,
    this.bookingId,
    this.status,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    try {
      // معالجة البيانات سواء كانت String أو Map مباشرة
      final data = json['data'] is String ?
      jsonDecode(json['data']) :
      json['data'] ?? {};

      return NotificationModel(
        id: json['id']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        message: data['message']?.toString() ?? 'No message',
        createdAt: DateTime.parse(json['created_at']?.toString() ?? DateTime.now().toString()),
        bookingId: int.tryParse(data['booking_id']?.toString() ?? ''),
        status: data['status']?.toString(),
      );
    } catch (e) {
      print('Error parsing notification: $e');
      print('JSON data: $json');
      rethrow;
    }
  }
}







// RenterNotificationsPage.dart

// lib/renter/pages/notifications_page.dart


class RenterNotificationsPage extends StatefulWidget {
  @override
  _RenterNotificationsPageState createState() => _RenterNotificationsPageState();
}

class _RenterNotificationsPageState extends State<RenterNotificationsPage> {
  late Future<List<NotificationModel>> _notifications;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  // دالة تحميل الإشعارات الأساسية
  Future<void> _loadNotifications() async {
    setState(() {
      _notifications = _fetchNotifications();
    });
  }

  // دالة جلب البيانات من API
  Future<List<NotificationModel>> _fetchNotifications() async {
    final token = await Token.getToken();
    if (token == null) throw Exception('No token found');

    try {
      final response = await http.get(
        Uri.parse('http://10.0.2.2:8000/api/owner/notifications'),
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return (data['notifications'] as List)
            .map((json) => NotificationModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load notifications: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching notifications: $e');
      throw Exception('Failed to load notifications. Please check your connection.');
    }
  }

  // دالة التحديث المطلوبة للـ RefreshIndicator
  Future<void> _refreshNotifications() async {
    await _loadNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('الإشعارات'),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadNotifications,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshNotifications,
        child: FutureBuilder<List<NotificationModel>>(
          future: _notifications,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('حدث خطأ في تحميل الإشعارات'),
                    SizedBox(height: 10),
                    Text(
                      snapshot.error.toString(),
                      style: TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _loadNotifications,
                      child: Text('إعادة المحاولة'),
                    ),
                  ],
                ),
              );
            }

            final notifications = snapshot.data ?? [];
            if (notifications.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.notifications_off, size: 50, color: Colors.grey),
                    SizedBox(height: 20),
                    Text('لا توجد إشعارات حالية'),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notification = notifications[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  child: ListTile(
                    leading: Icon(
                      notification.status == 'approved'
                          ? Icons.check_circle
                          : Icons.notifications,
                      color: notification.status == 'approved'
                          ? Colors.green
                          : Colors.blue,
                    ),
                    title: Text(notification.message),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(DateFormat('yyyy-MM-dd HH:mm').format(notification.createdAt)),
                        if (notification.status != null)
                          Chip(
                            label: Text(
                              notification.status == 'approved'
                                  ? 'موافق'
                                  : 'معلق',
                              style: TextStyle(color: Colors.white),
                            ),
                            backgroundColor: notification.status == 'approved'
                                ? Colors.green
                                : Colors.orange,
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}