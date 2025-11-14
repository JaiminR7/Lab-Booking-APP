import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/booking.dart';

class BookingStorage {
  static const _key = 'bookings_v1';

  static Future<List<Booking>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final List<dynamic> arr = jsonDecode(raw) as List<dynamic>;
    return arr.map((e) => Booking.fromJson(e as Map<String, dynamic>)).toList();
  }

  static Future<void> save(List<Booking> all) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(all.map((b) => b.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
