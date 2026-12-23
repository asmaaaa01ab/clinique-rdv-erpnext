import 'dart:async';
import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models/appointment.dart';
import '../models/doctor.dart';
import '../models/slot.dart';

/// Adresse d'ERPNext, lue dans le fichier mobile/.env (clé API_URL).
/// Exemples : http://localhost:8000 (Chrome), http://10.0.2.2:8000 (émulateur Android).
String get apiUrl => dotenv.env['API_URL'] ?? 'http://localhost:8000';

/// Toute l'API est dans l'app Frappe clinique_api (voir docs/api.md).
const String _api = 'clinique_api.api';

const Duration _timeout = Duration(seconds: 15);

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

  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  String? _token;
  String fullName = '';

  bool get loggedIn => _token != null;

  /// À appeler au démarrage : recharge le jeton enregistré sur l'appareil.
  Future<void> restoreSession() async {
    _token = await _storage.read(key: 'token');
    fullName = await _storage.read(key: 'full_name') ?? '';
  }

  Future<void> _saveSession(Map<String, dynamic> m) async {
    _token = m['token'] as String;
    fullName = (m['full_name'] ?? '') as String;
    await _storage.write(key: 'token', value: _token);
    await _storage.write(key: 'full_name', value: fullName);
  }

  Future<void> logout() async {
    _token = null;
    fullName = '';
    await _storage.delete(key: 'token');
    await _storage.delete(key: 'full_name');
  }

  Future<dynamic> _call(String method,
      {String ns = _api,
      Map<String, dynamic>? args,
      bool post = false}) async {
    final uri = Uri.parse('$apiUrl/api/method/$ns.$method');
    final headers = <String, String>{
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'token $_token',
    };
    http.Response r;
    try {
      if (post) {
        r = await http
            .post(uri,
                headers: {...headers, 'Content-Type': 'application/json'},
                body: jsonEncode(args ?? <String, dynamic>{}))
            .timeout(_timeout);
      } else {
        final query = args?.map((k, v) => MapEntry(k, '$v'));
        r = await http
            .get(uri.replace(queryParameters: query), headers: headers)
            .timeout(_timeout);
      }
    } on TimeoutException {
      throw ApiException('Le serveur met trop de temps à répondre. Réessayez.');
    } catch (_) {
      throw ApiException(
          'Impossible de joindre le serveur. Vérifiez votre connexion.');
    }
    Map<String, dynamic> body = {};
    try {
      body = jsonDecode(r.body) as Map<String, dynamic>;
    } catch (_) {}
    if (r.statusCode >= 400) {
      // Jeton refusé alors qu'on était connecté : la session n'est plus valide.
      if (r.statusCode == 401 && _token != null) await logout();
      throw ApiException(_errorMessage(body, r.statusCode));
    }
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
    switch (code) {
      case 401:
        return 'E-mail ou mot de passe incorrect.';
      case 403:
        return 'Session expirée, reconnectez-vous.';
      case 409:
        return 'Un compte existe déjà avec cet e-mail.';
      case 429:
        return 'Trop de tentatives, réessayez dans quelques minutes.';
    }
    if (code >= 500) return 'Erreur du serveur, réessayez plus tard.';
    return 'Erreur $code';
  }

  // --- Authentification (clinique_api.api) ---

  Future<void> login(String email, String password) async {
    final m = await _call('login',
        ns: _api,
        post: true,
        args: {'email': email, 'password': password}) as Map<String, dynamic>;
    await _saveSession(m);
  }

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String mobile,
    required String password,
    required String sex,
  }) async {
    await _call('register_patient', ns: _api, post: true, args: {
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'mobile': mobile,
      'password': password,
      'sex': sex,
    });
    await login(email, password);
  }

  // --- Médecins, créneaux et rendez-vous ---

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

  /// Rendez-vous du patient, du plus proche au plus lointain.
  Future<List<Appointment>> myAppointments() async {
    final r = await _call('my_appointments', args: {'limit': 100}) as List<dynamic>;
    final list = r
        .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
        .toList();
    list.sort((a, b) => '${a.date} ${a.time}'.compareTo('${b.date} ${b.time}'));
    return list;
  }

  Future<Appointment> cancelAppointment(String id) async {
    final r = await _call('cancel_appointment',
        post: true, args: {'appointment': id});
    return Appointment.fromJson(r as Map<String, dynamic>);
  }
}