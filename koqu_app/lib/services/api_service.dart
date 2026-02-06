import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:html' as html;
import 'dart:async'; 
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseIp = '172.20.10.2';  //'192.168.1.67'
  static const int basePort = 5000;
  
  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIp = prefs.getString('server_ip') ?? baseIp;
    final savedPort = prefs.getString('server_port') ?? basePort.toString();
    final url = 'http://$savedIp:$savedPort/api';
    if (kDebugMode) {
      print('📡 ApiService: Base URL: $url');
    }
    return url;
  }
  
  static Future<String> getUploadUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final savedIp = prefs.getString('server_ip') ?? baseIp;
    final savedPort = prefs.getString('server_port') ?? basePort.toString();
    final url = 'http://$savedIp:$savedPort/uploads';
    if (kDebugMode) {
      print('📡 ApiService: Upload URL: $url');
    }
    return url;
  }
  
  static Future<String> getFileUrl(String fileName) async {
    if (fileName.isEmpty) return '';
    if (fileName.startsWith('http')) return fileName;
    
    final uploadUrl = await getUploadUrl();
    final url = '$uploadUrl/$fileName';
    if (kDebugMode) {
      print('📡 ApiService: File URL: $url');
    }
    return url;
  }
  
  static Future<void> saveServerSettings(String ip, String port) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('server_ip', ip);
    await prefs.setString('server_port', port);
    if (kDebugMode) {
      print('📡 ApiService: Сохранены настройки сервера: $ip:$port');
    }
  }
  
  static Future<Map<String, String>> getServerSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settings = {
      'ip': prefs.getString('server_ip') ?? baseIp,
      'port': prefs.getString('server_port') ?? basePort.toString(),
    };
    if (kDebugMode) {
      print('📡 ApiService: Текущие настройки сервера: ${settings['ip']}:${settings['port']}');
    }
    return settings;
  }
  
  Future<Map<String, String>> getHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
    if (kDebugMode) {
      print('📡 ApiService: Заголовки запроса: $headers');
    }
    return headers;
  }
  
  Future<http.Response> checkHealth() async {
    try {
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: checkHealth запрос: $url/health');
      }
      final response = await http.get(
        Uri.parse('$url/health'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: checkHealth ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: checkHealth қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> checkAuth() async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: checkAuth запрос: $url/check-auth');
      }
      final response = await http.get(
        Uri.parse('$url/check-auth'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: checkAuth ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: checkAuth қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> login(String email, String password) async {
    try {
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: login запрос: $url/login');
      }
      final response = await http.post(
        Uri.parse('$url/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: login ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: login қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> register(String name, String email, String password) async {
    try {
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: register запрос: $url/register');
      }
      final response = await http.post(
        Uri.parse('$url/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: register ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: register қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> getBooks({String? genre, String? search}) async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      
      String requestUrl = '$url/books';
      final params = <String>[];
      
      if (genre != null && genre != 'Барлығы') params.add('genre=${Uri.encodeComponent(genre)}');
      if (search != null && search.isNotEmpty) params.add('search=${Uri.encodeComponent(search)}');
      
      if (params.isNotEmpty) {
        requestUrl += '?${params.join('&')}';
      }
      
      if (kDebugMode) {
        print('📡 ApiService: getBooks запрос: $requestUrl');
        print('📡 ApiService: getBooks параметры: genre=$genre, search=$search');
      }
      
      final response = await http.get(Uri.parse(requestUrl), headers: headers)
          .timeout(const Duration(seconds: 10));
      
      if (kDebugMode) {
        print('📡 ApiService: getBooks ответ: ${response.statusCode}');
      }
      
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: getBooks қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> getGenres() async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: getGenres запрос: $url/genres');
      }
      final response = await http.get(Uri.parse('$url/genres'), headers: headers)
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: getGenres ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: getGenres қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> getBook(String id) async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      final requestUrl = '$url/books/$id';
      if (kDebugMode) {
        print('📡 ApiService: getBook запрос: $requestUrl');
      }
      final response = await http.get(Uri.parse(requestUrl), headers: headers)
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: getBook ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: getBook қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> saveReadingProgress(String bookId, int lastPage) async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: saveReadingProgress запрос: $url/reading-progress');
      }
      final response = await http.post(
        Uri.parse('$url/reading-progress'),
        headers: headers,
        body: jsonEncode({'bookId': bookId, 'lastPage': lastPage}),
      ).timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: saveReadingProgress ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: saveReadingProgress қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> getReadingProgress(String bookId) async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      final requestUrl = '$url/reading-progress/$bookId';
      if (kDebugMode) {
        print('📡 ApiService: getReadingProgress запрос: $requestUrl');
      }
      final response = await http.get(
        Uri.parse(requestUrl),
        headers: headers,
      ).timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: getReadingProgress ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: getReadingProgress қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> getProfile() async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: getProfile запрос: $url/profile');
      }
      final response = await http.get(Uri.parse('$url/profile'), headers: headers)
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: getProfile ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: getProfile қатесі: $e');
      }
      rethrow;
    }
  }
  
  // ============ ЖАҢА: БИБЛИОТЕКА МЕТОДЫ ============
  
  // Получить библиотеку пользователя
  // В api_service.dart исправьте метод getUserLibrary:

// Получить библиотеку пользователя
Future<http.Response> getUserLibrary() async {
  try {
    final headers = await getHeaders();
    final url = await getBaseUrl();
    
    // Используем новый роут библиотеки
    final requestUrl = '$url/user/library';
    
    if (kDebugMode) {
      print('📡 ApiService: getUserLibrary запрос: $requestUrl');
    }
    
    final response = await http.get(
      Uri.parse(requestUrl),
      headers: headers,
    ).timeout(const Duration(seconds: 15));
    
    if (kDebugMode) {
      print('📡 ApiService: getUserLibrary ответ: ${response.statusCode}');
      print('📡 ApiService: Тело ответа: ${response.body.length} символов');
    }
    
    return response;
  } catch (e) {
    if (kDebugMode) {
      print('📡 ApiService: getUserLibrary қатесі: $e');
    }
    rethrow;
  }
}
  
  // Получить статистику чтения
  Future<http.Response> getReadingStats() async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: getReadingStats запрос: $url/profile');
      }
      
      // Используем профиль для статистики
      final response = await http.get(Uri.parse('$url/profile'), headers: headers)
          .timeout(const Duration(seconds: 10));
      
      if (kDebugMode) {
        print('📡 ApiService: getReadingStats ответ: ${response.statusCode}');
      }
      
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: getReadingStats қатесі: $e');
      }
      rethrow;
    }
  }
  
  // Удалить книгу из библиотеки (сбросить прогресс)
  Future<http.Response> removeFromLibrary(String bookId) async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: removeFromLibrary запрос: $url/reading-progress/remove/$bookId');
      }
      
      // Создаем специальный endpoint для удаления прогресса
      final response = await http.delete(
        Uri.parse('$url/reading-progress/remove/$bookId'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));
      
      if (kDebugMode) {
        print('📡 ApiService: removeFromLibrary ответ: ${response.statusCode}');
      }
      
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: removeFromLibrary қатесі: $e');
      }
      rethrow;
    }
  }
Future<http.Response> uploadBookWebWithFiles({
  required String title,
  required String author,
  required String genre,
  String? description,
  int? pages,
  String language = 'kz',
  html.File? bookFile,
  html.File? coverImage,
}) async {
  try {
    final token = await _getToken();
    final url = await getBaseUrl();
    
    if (kDebugMode) {
      print('📡 ApiService: uploadBookWebWithFiles запрос: $url/admin/books/web-upload');
    }
    
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('$url/admin/books/web-upload'),
    );
    
    request.headers['Authorization'] = 'Bearer $token';
    
    // Добавляем текстовые поля
    request.fields['title'] = title;
    request.fields['author'] = author;
    request.fields['genre'] = genre;
    if (description != null) request.fields['description'] = description;
    if (pages != null) request.fields['pages'] = pages.toString();
    request.fields['language'] = language;
    
    // Добавляем файл книги
    if (bookFile != null) {
      final bytes = await _readFileAsBytes(bookFile);
      final multipartFile = http.MultipartFile.fromBytes(
        'bookFile',
        bytes,
        filename: bookFile.name,
      );
      request.files.add(multipartFile);
    }
    
    // Добавляем обложку если есть
    if (coverImage != null) {
      final bytes = await _readFileAsBytes(coverImage);
      final multipartFile = http.MultipartFile.fromBytes(
        'coverImage',
        bytes,
        filename: coverImage.name,
      );
      request.files.add(multipartFile);
    }
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (kDebugMode) {
      print('📡 ApiService: uploadBookWebWithFiles ответ: ${response.statusCode}');
      print('📡 ApiService: Тело ответа: ${response.body}');
    }
    
    return response;
  } catch (e) {
    if (kDebugMode) {
      print('📡 ApiService: uploadBookWebWithFiles қатесі: $e');
    }
    rethrow;
  }
}

// Вспомогательный метод для чтения файла
Future<List<int>> _readFileAsBytes(html.File file) async {
  final completer = Completer<List<int>>();
  final reader = html.FileReader();
  
  reader.onLoad.listen((event) {
    completer.complete(reader.result as List<int>);
  });
  
  reader.onError.listen((error) {
    completer.completeError(error);
  });
  
  reader.readAsArrayBuffer(file);
  return completer.future;
}
  // ============ ЖАҢА: АДМИН МЕТОДЫ ============
  
  // Добавить тестовые книги
  Future<http.Response> addSampleBooks() async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: addSampleBooks запрос: $url/admin/sample-books');
      }
      
      final response = await http.post(
        Uri.parse('$url/admin/sample-books'),
        headers: headers,
      ).timeout(const Duration(seconds: 10));
      
      if (kDebugMode) {
        print('📡 ApiService: addSampleBooks ответ: ${response.statusCode}');
      }
      
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: addSampleBooks қатесі: $e');
      }
      rethrow;
    }
  }
  
  // Создать администратора
  Future<http.Response> createAdmin(String name, String email, String password) async {
    try {
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: createAdmin запрос: $url/create-admin');
      }
      
      final response = await http.post(
        Uri.parse('$url/create-admin'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'name': name, 'email': email, 'password': password}),
      ).timeout(const Duration(seconds: 10));
      
      if (kDebugMode) {
        print('📡 ApiService: createAdmin ответ: ${response.statusCode}');
      }
      
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: createAdmin қатесі: $e');
      }
      rethrow;
    }
  }
  
  // Загрузить новую книгу с файлами
  Future<http.Response> uploadBook({
    required String title,
    required String author,
    required String genre,
    String? description,
    int? pages,
    String language = 'kz',
    File? coverImage,
    File? bookFile,
  }) async {
    try {
      final token = await _getToken();
      final url = await getBaseUrl();
      
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$url/admin/books'),
      );
      
      request.headers['Authorization'] = 'Bearer $token';
      request.fields['title'] = title;
      request.fields['author'] = author;
      request.fields['genre'] = genre;
      if (description != null) request.fields['description'] = description;
      if (pages != null) request.fields['pages'] = pages.toString();
      request.fields['language'] = language;
      
      if (coverImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'coverImage',
          coverImage.path,
        ));
      }
      
      if (bookFile != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'bookFile',
          bookFile.path,
        ));
      }
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (kDebugMode) {
        print('📡 ApiService: uploadBook ответ: ${response.statusCode}');
      }
      
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: uploadBook қатесі: $e');
      }
      rethrow;
    }
  }
  
  // Admin endpoints
  Future<http.Response> getUsers() async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: getUsers запрос: $url/admin/users');
      }
      final response = await http.get(Uri.parse('$url/admin/users'), headers: headers)
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: getUsers ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: getUsers қатесі: $e');
      }
      rethrow;
    }
  }
  
  Future<http.Response> deleteUser(String userId) async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      final requestUrl = '$url/admin/users/$userId';
      if (kDebugMode) {
        print('📡 ApiService: deleteUser запрос: $requestUrl');
      }
      final response = await http.delete(
        Uri.parse(requestUrl),
        headers: headers,
      ).timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: deleteUser ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: deleteUser қатесі: $e');
      }
      rethrow;
    }
  }
  // В api_service.dart добавьте:
Future<http.Response> uploadBookWeb(Map<String, dynamic> bookData) async {
  try {
    final headers = await getHeaders();
    final url = await getBaseUrl();
    if (kDebugMode) {
      print('📡 ApiService: uploadBookWeb запрос: $url/admin/books');
    }
    
    final response = await http.post(
      Uri.parse('$url/admin/books'),
      headers: headers,
      body: jsonEncode(bookData),
    ).timeout(const Duration(seconds: 10));
    
    if (kDebugMode) {
      print('📡 ApiService: uploadBookWeb ответ: ${response.statusCode}');
    }
    
    return response;
  } catch (e) {
    if (kDebugMode) {
      print('📡 ApiService: uploadBookWeb қатесі: $e');
    }
    rethrow;
  }
}
  Future<http.Response> getStatistics() async {
    try {
      final headers = await getHeaders();
      final url = await getBaseUrl();
      if (kDebugMode) {
        print('📡 ApiService: getStatistics запрос: $url/admin/statistics');
      }
      final response = await http.get(Uri.parse('$url/admin/statistics'), headers: headers)
          .timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        print('📡 ApiService: getStatistics ответ: ${response.statusCode}');
      }
      return response;
    } catch (e) {
      if (kDebugMode) {
        print('📡 ApiService: getStatistics қатесі: $e');
      }
      rethrow;
    }
  }
  
  // Приватный метод для получения токена
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}