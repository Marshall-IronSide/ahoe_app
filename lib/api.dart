import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// 10.0.2.2 means "my computer" when seen from the Android emulator.
// On a real phone, use your computer's IP instead, e.g. http://192.168.1.20:8000/api
// For Render, use your public address, e.g. 'https://ahoe-api.onrender.com/api'
const String baseUrl = 'https://ahoe-api-xs52.onrender.com/api';

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Everything the app remembers while it is running.
class Session {
  static String? token;
  static Map<String, dynamic>? user;
  static final loggedIn = ValueNotifier<bool>(false);
  static final tab = ValueNotifier<int>(0); // selected bottom-bar tab
  static final refresh = ValueNotifier<int>(0); // bump to reload lists

  // The payment being prepared
  static String serviceId = 'electricity';
  static Map<String, dynamic>? recipient;
  static bool wantsPremium = false;
  static String serviceRef = ''; // meter number, subscriber number, student id...
  static String? serviceDetails; // school name, pharmacy name, shop name...
  static double? amount; // typed amount (null when the bill is fixed)

  static bool get isPremium => user?['is_premium'] == true;
  static String get firstName => ((user?['name'] ?? '') as String).split(' ').first;
}

class Api {
  static Future<dynamic> _call(String method, String path, [Map<String, dynamic>? body]) async {
    final uri = Uri.parse('$baseUrl$path');
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (Session.token != null) 'Authorization': 'Bearer ${Session.token}',
    };

    http.Response res;
    try {
      res = method == 'GET'
          ? await http.get(uri, headers: headers).timeout(const Duration(seconds: 70))
          : await http.post(uri, headers: headers, body: jsonEncode(body ?? {})).timeout(const Duration(seconds: 70));
    } catch (_) {
      throw ApiException('Impossible de joindre le serveur. Is "php artisan serve" running?');
    }

    final data = res.body.isEmpty ? null : jsonDecode(res.body);
    if (res.statusCode >= 200 && res.statusCode < 300) return data;

    // Laravel validation errors look like {"message": "...", "errors": {"email": ["..."]}}
    if (data is Map && data['errors'] is Map && (data['errors'] as Map).isNotEmpty) {
      final first = (data['errors'] as Map).values.first;
      throw ApiException(first is List ? first.first.toString() : first.toString());
    }
    if (data is Map && data['message'] != null) throw ApiException(data['message'].toString());
    throw ApiException('Erreur ${res.statusCode}');
  }

  static Future<void> _startSession(Map data) async {
    Session.token = data['token'] as String;
    Session.user = Map<String, dynamic>.from(data['user'] as Map);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', Session.token!);
    Session.tab.value = 0;
    Session.loggedIn.value = true;
  }

  /// Called at app start: if a token was saved, try to log in with it.
  static Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('token');
    if (saved == null) return;
    Session.token = saved;
    try {
      Session.user = Map<String, dynamic>.from(await _call('GET', '/me') as Map);
      Session.loggedIn.value = true;
    } catch (_) {
      Session.token = null;
      await prefs.remove('token');
    }
  }

  static Future<void> register(String name, String email, String phone, String password) async {
    final data = await _call('POST', '/register', {
      'name': name,
      'email': email,
      'phone': phone,
      'password': password,
      'password_confirmation': password,
    });
    await _startSession(data as Map);
  }

  static Future<void> login(String email, String password) async {
    final data = await _call('POST', '/login', {'email': email, 'password': password});
    await _startSession(data as Map);
  }

  static Future<void> logout() async {
    try {
      await _call('POST', '/logout');
    } catch (_) {}
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    Session.token = null;
    Session.user = null;
    Session.tab.value = 0;
    Session.loggedIn.value = false;
  }

  static Future<void> updateProfile(String name, String phone) async {
    Session.user = Map<String, dynamic>.from(await _call('POST', '/me', {'name': name, 'phone': phone}) as Map);
    Session.refresh.value++;
  }

  static Future<void> subscribe() async {
    Session.user = Map<String, dynamic>.from(await _call('POST', '/subscribe') as Map);
  }

  static Future<List<Map<String, dynamic>>> recipients() async =>
      List<Map<String, dynamic>>.from(await _call('GET', '/recipients') as List);

  static Future<Map<String, dynamic>> createRecipient(Map<String, dynamic> body) async =>
      Map<String, dynamic>.from(await _call('POST', '/recipients', body) as Map);

  static Future<Map<String, dynamic>> quote(String service, double? amount) async {
    final query = Uri(queryParameters: {'service': service, if (amount != null) 'amount': amount.toString()}).query;
    return Map<String, dynamic>.from(await _call('GET', '/quote?$query') as Map);
  }

  static Future<List<Map<String, dynamic>>> payments() async =>
      List<Map<String, dynamic>>.from(await _call('GET', '/payments') as List);

  static Future<Map<String, dynamic>> createPayment(int recipientId) async {
    final p = await _call('POST', '/payments', {
      'recipient_id': recipientId,
      'service': Session.serviceId,
      'reference_number': Session.serviceRef,
      'details': Session.serviceDetails,
      if (Session.amount != null) 'amount_eur': Session.amount,
    });
    Session.refresh.value++;
    return Map<String, dynamic>.from(p as Map);
  }

  static Future<Map<String, dynamic>> confirmPayment(int id) async {
    final p = await _call('POST', '/payments/$id/confirm');
    Session.refresh.value++;
    return Map<String, dynamic>.from(p as Map);
  }
}
