import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/appointment.dart';
import '../models/doctor.dart';
import '../models/slot.dart';

/// Adresse d'ERPNext. Autre adresse :
///   flutter run -d chrome --dart-define=API_URL=http://192.168.1.25:8080
/// (émulateur Android : http://10.0.2.2:8080)
const String apiUrl =
    String.fromEnvironment('API_URL', defaultValue: 'http://localhost:8080');

class ApiException implements Exception {
  ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Client de l'API décrite dans docs/api.md.
class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  String? _token;
  String fullName = '';

  bool get loggedIn => _token != null;

  Future<dynamic> _call(String method,
      {Map<String, dynamic>? args, bool post = false}) async {
    final uri =
        Uri.parse('$apiUrl/api/method/healthcare.clinique_api.$method');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'token $_token',
    };
    http.Response r;
    try {
      if (post) {
        r = await http.post(uri,
            headers: {...headers, 'Content-Type': 'application/json'},
            body: jsonEncode(args ?? <String, dynamic>{}));
      } else {
        final query = args?.map((k, v) => MapEntry(k, '$v'));
        r = await http.get(uri.replace(queryParameters: query),
            headers: headers);
      }
    } catch (_) {
      throw ApiException(
          'Serveur injoignable ($apiUrl). ERPNext est-il démarré ?');
    }
    Map<String, dynamic> body = {};
    try {
      body = jsonDecode(r.body) as Map<String, dynamic>;
    } catch (_) {}
    if (r.statusCode >= 400) throw ApiException(_errorMessage(body, r.statusCode));
    return body['message'];
  }

  String _errorMessage(Map<String, dynamic> body, int code) {
    try {
      final raw = body['_server_messages'];
      if (raw is String) {
        final list = jsonDecode(raw) as List<dynamic>;
        final first = jsonDecode(list.first as String) as Map<String, dynamic>;
        return (first['message'] as String).replaceAll(RegExp(r'<[^>]*>'), '');
      }
    } catch (_) {}
    if (code == 401 || code == 403) return 'Session expirée, reconnectez-vous.';
    return 'Erreur $code';
  }

  void _setSession(dynamic m) {
    final map = m as Map<String, dynamic>;
    _token = map['token'] as String;
    fullName = (map['full_name'] ?? '') as String;
  }

  Future<void> login(String email, String password) async => _setSession(
      await _call('login', args: {'email': email, 'password': password}, post: true));

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String mobile,
    required String password,
  }) async =>
      _setSession(await _call('register_patient', post: true, args: {
        'first_name': firstName,
        'last_name': lastName,
        'email': email,
        'mobile': mobile,
        'password': password,
      }));

  void logout() {
    _token = null;
    fullName = '';
  }

  Future<List<Doctor>> doctors() async {
    final r = await _call('doctors') as List<dynamic>;
    return r.map((e) => Doctor.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<AppointmentType>> appointmentTypes() async {
    final r = await _call('appointment_types') as List<dynamic>;
    return r
        .map((e) => AppointmentType.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Slot>> slots(String practitioner, String date, String type) async {
    final r = await _call('slots', args: {
      'practitioner': practitioner,
      'date': date,
      'appointment_type': type,
    }) as List<dynamic>;
    return r.map((e) => Slot.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Appointment> book(
      String practitioner, String type, String date, String time) async {
    final r = await _call('book', post: true, args: {
      'practitioner': practitioner,
      'appointment_type': type,
      'date': date,
      'time': time,
    });
    return Appointment.fromJson(r as Map<String, dynamic>);
  }

  Future<List<Appointment>> myAppointments() async {
    final r = await _call('my_appointments') as List<dynamic>;
    return r.map((e) => Appointment.fromJson(e as Map<String, dynamic>)).toList();
  }
}
