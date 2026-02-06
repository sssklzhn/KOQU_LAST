import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';
import '../models/user.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String _error = '';

  User? get user => _user;
  bool get isLoading => _isLoading;
  String get error => _error;
  bool get isAdmin => _user?.role == 'admin';
  bool get isAuthenticated => _user != null;

  final ApiService _apiService = ApiService();

  AuthProvider() {
    print('🔧 AuthProvider инициализирован');
    _loadUser();
  }

  Future<void> _loadUser() async {
    print('👤 Загрузка пользователя из SharedPreferences...');
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    
    if (token != null && token.isNotEmpty) {
      print('🔑 Токен найден в SharedPreferences');
      try {
        _isLoading = true;
        notifyListeners();
        
        print('📡 Проверка аутентификации через API...');
        final response = await _apiService.checkAuth();
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          print('✅ Аутентификация успешна');
          print('📊 Данные пользователя: $data');
          
          if (data['success'] == true && data['user'] != null) {
            _user = User.fromJson(data['user']);
            print('👤 Пользователь загружен: ${_user?.name}');
          } else {
            print('⚠️ Некорректный ответ от сервера');
            await _clearAuthData();
          }
        } else {
          print('❌ Ошибка аутентификации: ${response.statusCode}');
          print('📝 Тело ответа: ${response.body}');
          await _clearAuthData();
        }
      } catch (e, stackTrace) {
        print('❌ Исключение при проверке аутентификации: $e');
        print('📝 Stack trace: $stackTrace');
        await _clearAuthData();
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    } else {
      print('🔓 Токен не найден, пользователь не аутентифицирован');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _clearAuthData() async {
    print('🗑️ Очистка данных аутентификации...');
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _user = null;
    _error = '';
  }

  Future<bool> login(String email, String password) async {
    print('🔐 Попытка входа для: $email');
    
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      print('📡 Отправка запроса на сервер...');
      final response = await _apiService.login(email, password);
      print('📡 Ответ сервера: ${response.statusCode}');
      print('📡 Тело ответа: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('✅ Вход успешен');
        
        if (data['success'] == true) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', data['token']);
          _user = User.fromJson(data['user']);
          _error = '';
          _isLoading = false;
          
          print('👤 Пользователь установлен: ${_user?.name}');
          print('🎭 Роль: ${_user?.role}');
          print('🔑 Токен сохранен');
          
          notifyListeners();
          return true;
        } else {
          _error = data['error'] ?? 'Қате орын алды';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        final errorData = json.decode(response.body);
        _error = errorData['error'] ?? 'Қате email немесе пароль';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e, stackTrace) {
      print('❌ Исключение при входе: $e');
      print('📝 Stack trace: $stackTrace');
      _error = 'Серверге қосылу мүмкін емес: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String name, String email, String password) async {
    print('📝 Попытка регистрации для: $email');
    
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final response = await _apiService.register(name, email, password);
      
      if (response.statusCode == 201) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', data['token']);
          _user = User.fromJson(data['user']);
          _error = '';
          _isLoading = false;
          notifyListeners();
          return true;
        } else {
          _error = data['error'] ?? 'Тіркеу кезінде қате';
          _isLoading = false;
          notifyListeners();
          return false;
        }
      } else {
        final errorData = json.decode(response.body);
        _error = errorData['error'] ?? 'Тіркеу кезінде қате';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Серверге қосылу мүмкін емес';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    print('🚪 Выход из системы...');
    await _clearAuthData();
    notifyListeners();
  }

  void clearError() {
    _error = '';
    notifyListeners();
  }

  Future<bool> checkAuth() async {
    print('🔐 Проверка аутентификации...');
    
    try {
      final response = await _apiService.checkAuth();
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true && data['user'] != null) {
          _user = User.fromJson(data['user']);
          print('✅ Пользователь аутентифицирован: ${_user?.name}');
          notifyListeners();
          return true;
        }
      }
      
      print('❌ Пользователь не аутентифицирован');
      await logout();
      return false;
      
    } catch (e) {
      print('❌ Ошибка проверки аутентификации: $e');
      await logout();
      return false;
    }
  }
}