
  import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';
import '../models/role_model.dart';
import '../models/associate_model.dart';
import '../models/saving_model.dart';
import '../models/credit_model.dart';
import '../models/referral_model.dart';
import '../models/sale.model.dart';
import '../models/dashboard_model.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';
  static String? _token;

  static void setToken(String token) {
    _token = token;
  }

  static Map<String, String> _getHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  // Helper para manejar errores
  static dynamic _handleResponse(http.Response response) {
    print('Response Status: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    } else {
      final error = response.body.isNotEmpty 
          ? jsonDecode(response.body)
          : {'message': 'Error desconocido'};
      throw Exception(error['message'] ?? 'Error en la solicitud');
    }
  }

  // ==================== AUTENTICACIÓN ====================
  
  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
          'firstName': firstName,
          'lastName': lastName,
          'phone': phone,
        }),
      );

      return _handleResponse(response);
    } catch (e) {
      print('Error en register: $e');
      throw Exception('Error al registrar: $e');
    }
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      return _handleResponse(response);
    } catch (e) {
      print('Error en login: $e');
      throw Exception('Error al iniciar sesión: $e');
    }
  }

  // ==================== ROLES ====================

  static Future<List<Role>> getRoles() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/roles'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return (data as List).map((json) => Role.fromJson(json)).toList();
    } catch (e) {
      print('Error en getRoles: $e');
      throw Exception('Error al obtener roles: $e');
    }
  }

  static Future<Role> getRoleById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/roles/$id'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return Role.fromJson(data);
    } catch (e) {
      print('Error en getRoleById: $e');
      throw Exception('Error: $e');
    }
  }

  static Future<List<String>> getRolePermissions(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/roles/$id/permissions'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return List<String>.from(data['permissions']);
    } catch (e) {
      print('Error en getRolePermissions: $e');
      throw Exception('Error: $e');
    }
  }

  // ==================== USUARIOS ====================

  static Future<List<User>> getUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return (data as List).map((json) => User.fromJson(json)).toList();
    } catch (e) {
      print('Error en getUsers: $e');
      throw Exception('Error al obtener usuarios: $e');
    }
  }

  static Future<User> updateUserRole(String userId, String roleId) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/users/$userId/role'),
        headers: _getHeaders(),
        body: jsonEncode({'roleId': roleId}),
      );

      final data = _handleResponse(response);
      return User.fromJson(data);
    } catch (e) {
      print('Error en updateUserRole: $e');
      throw Exception('Error: $e');
    }
  }

  static Future<User> getUserById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/$id'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return User.fromJson(data);
    } catch (e) {
      print('Error en getUserById: $e');
      throw Exception('Error: $e');
    }
  }

  // ==================== ASOCIADOS ====================

  static Future<List<Associate>> getAssociates() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/associates'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return (data as List).map((json) => Associate.fromJson(json)).toList();
    } catch (e) {
      print('Error en getAssociates: $e');
      throw Exception('Error al obtener asociados: $e');
    }
  }

  // ==================== AHORROS ====================

  static Future<Saving> createSaving(Map<String, dynamic> savingData) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/savings'),
        headers: _getHeaders(),
        body: jsonEncode(savingData),
      );

      final data = _handleResponse(response);
      return Saving.fromJson(data);
    } catch (e) {
      print('Error en createSaving: $e');
      throw Exception('Error al crear ahorro: $e');
    }
  }

  static Future<List<Saving>> getSavings() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/savings'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return (data as List).map((json) => Saving.fromJson(json)).toList();
    } catch (e) {
      print('Error en getSavings: $e');
      throw Exception('Error al obtener ahorros: $e');
    }
  }

  static Future<Saving> getSavingById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/savings/$id'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return Saving.fromJson(data);
    } catch (e) {
      print('Error en getSavingById: $e');
      throw Exception('Error: $e');
    }
  }

  // ==================== CRÉDITOS ====================

  static Future<List<Credit>> getCredits() async {
    try {
      print('🔍 Obteniendo créditos...');
      final response = await http.get(
        Uri.parse('$baseUrl/credits'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      print('✅ Créditos obtenidos: ${data.length}');
      return (data as List).map((json) => Credit.fromJson(json)).toList();
    } catch (e) {
      print('❌ Error en getCredits: $e');
      throw Exception('Error al obtener créditos: $e');
    }
  }

  static Future<Credit> getCreditById(String id) async {
    try {
      print('🔍 Obteniendo crédito $id...');
      final response = await http.get(
        Uri.parse('$baseUrl/credits/$id'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return Credit.fromJson(data);
    } catch (e) {
      print('❌ Error en getCreditById: $e');
      throw Exception('Error: $e');
    }
  }

  // ==================== REFERIDOS ====================

  static Future<List<Referral>> getReferrals() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/referrals'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return (data as List).map((json) => Referral.fromJson(json)).toList();
    } catch (e) {
      print('Error en getReferrals: $e');
      throw Exception('Error al obtener referidos: $e');
    }
  }

  static Future<Referral> getReferralById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/referrals/$id'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return Referral.fromJson(data);
    } catch (e) {
      print('Error en getReferralById: $e');
      throw Exception('Error: $e');
    }
  }

  // ==================== VENTAS ====================

  static Future<List<Sale>> getSales() async {
    try {
      print('🔍 Obteniendo ventas...');
      final response = await http.get(
        Uri.parse('$baseUrl/sales'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      print('✅ Ventas obtenidas: ${data.length}');
      return (data as List).map((json) => Sale.fromJson(json)).toList();
    } catch (e) {
      print('❌ Error en getSales: $e');
      throw Exception('Error al obtener ventas: $e');
    }
  }

  static Future<Sale> getSaleById(String id) async {
    try {
      print('🔍 Obteniendo venta $id...');
      final response = await http.get(
        Uri.parse('$baseUrl/sales/$id'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return Sale.fromJson(data);
    } catch (e) {
      print('❌ Error en getSaleById: $e');
      throw Exception('Error: $e');
    }
  }

  // ==================== DASHBOARD ====================

  static Future<DashboardData> getDashboard() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard'),
        headers: _getHeaders(),
      );

      final data = _handleResponse(response);
      return DashboardData.fromJson(data);
    } catch (e) {
      print('Error en getDashboard: $e');
      throw Exception('Error al obtener dashboard: $e');
    }
  }

  static Future<List<dynamic>> getDashboardMetrics(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/dashboard/metrics/$category'),
        headers: _getHeaders(),
      );

      return _handleResponse(response);
    } catch (e) {
      print('Error en getDashboardMetrics: $e');
      throw Exception('Error: $e');
    }
  }
}