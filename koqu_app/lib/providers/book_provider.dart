import 'dart:convert';
import 'dart:developer';
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/book.dart';

class BookProvider with ChangeNotifier {
  List<Book> _books = [];
  List<String> _genres = [];
  bool _isLoading = false;
  String _error = '';

  List<Book> get books => _books;
  List<String> get genres => _genres;
  bool get isLoading => _isLoading;
  String get error => _error;

  final ApiService _apiService = ApiService();

  Future<void> loadBooks({String? genre, String? search}) async {
    log('BookProvider: Начинаем загрузку книг (genre: $genre, search: $search)');
    
    _isLoading = true;
    _error = '';
    notifyListeners();

    try {
      final response = await _apiService.getBooks(genre: genre, search: search);
      log('BookProvider: Ответ сервера по книгам - статус: ${response.statusCode}');
      log('BookProvider: Тело ответа: ${response.body.substring(0, min(500, response.body.length))}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        
        // Проверяем структуру ответа
        log('BookProvider: Структура ответа: ${data.keys.toList()}');
        
        if (data.containsKey('books') && data['books'] is List) {
          final List<dynamic> booksData = data['books'];
          log('BookProvider: Получено ${booksData.length} книг из сервера');
          
          _books = booksData.map((bookJson) {
            try {
              final book = Book.fromJson(bookJson);
              log('BookProvider: Парсинг книги: ${book.title} (ID: ${book.id})');
              return book;
            } catch (e, stackTrace) {
              log('BookProvider: Ошибка парсинга книги: $e', error: e, stackTrace: stackTrace);
              log('BookProvider: JSON книги: $bookJson');
              return Book.empty();
            }
          }).where((book) => book.isNotEmpty && book.id.isNotEmpty).toList();
          
          log('BookProvider: Успешно загружено ${_books.length} книг');
          
          // Логируем все загруженные книги для отладки
          for (var i = 0; i < _books.length; i++) {
            final book = _books[i];
            log('BookProvider: Книга $i: ${book.title} (ID: ${book.id}, автор: ${book.author}, файл: ${book.bookFile})');
          }
          
          _error = '';
        } else if (data.containsKey('success') && data['success'] == false) {
          _error = data['error'] ?? 'Серверден қате келді';
          log('BookProvider: Сервер вернул ошибку: $_error');
        } else {
          log('BookProvider: Неверная структура ответа от сервера');
          _error = 'Сервер қате формат қайтарды';
        }
      } else {
        _error = 'Кітаптарды жүктеу кезінде қате: ${response.statusCode}';
        log('BookProvider: Ошибка загрузки книг: ${response.statusCode} ${response.body}');
      }
    } catch (e, stackTrace) {
      _error = 'Серверге қосылу мүмкін емес: $e';
      log('BookProvider: Исключение при загрузке книг: $e', 
          error: e, 
          stackTrace: stackTrace);
    }

    _isLoading = false;
    notifyListeners();
    
    log('BookProvider: Загрузка книг завершена. Книг: ${_books.length}, Ошибка: $_error');
  }

  Future<void> loadGenres() async {
    log('BookProvider: Начинаем загрузку жанров');
    
    try {
      final response = await _apiService.getGenres();
      log('BookProvider: Ответ сервера по жанрам - статус: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        
        if (data.containsKey('success') && data['success'] == true) {
          final List<dynamic> genresData = data['genres'] ?? [];
          log('BookProvider: Получено ${genresData.length} жанров');
          
          _genres = genresData.whereType<String>().toList();
          
          // Добавляем "Все" как первый элемент, если его нет
          if (_genres.isNotEmpty && !_genres.contains('Барлығы')) {
            _genres.insert(0, 'Барлығы');
          }
          
          log('BookProvider: Успешно загружено ${_genres.length} жанров: $_genres');
        } else {
          log('BookProvider: Ошибка в ответе сервера по жанрам: ${data['error']}');
        }
      } else {
        log('BookProvider: Ошибка загрузки жанров: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      log('BookProvider: Ошибка загрузки жанров: $e', 
          error: e, 
          stackTrace: stackTrace);
    }
    notifyListeners();
  }

  Future<Book?> getBook(String id) async {
    log('BookProvider: Запрос книги с ID: $id');
    
    if (id.isEmpty) {
      log('BookProvider: Пустой ID книги');
      return null;
    }
    
    try {
      // Сначала проверяем в кэше
      final cachedBook = _books.firstWhere(
        (book) => book.id == id,
        orElse: () => Book.empty(),
      );
      
      if (cachedBook.id.isNotEmpty) {
        log('BookProvider: Книга найдена в кэше: ${cachedBook.title}');
        return cachedBook;
      }
      
      log('BookProvider: Книга не найдена в кэше, запрашиваем с сервера');
      final response = await _apiService.getBook(id);
      log('BookProvider: Ответ сервера по книге $id - статус: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        
        if (data.containsKey('success') && data['success'] == true && data.containsKey('book')) {
          final bookJson = data['book'];
          log('BookProvider: Данные книги получены: ${bookJson['title'] ?? 'без названия'}');
          
          final book = Book.fromJson(bookJson);
          
          // Добавляем в кэш
          if (!_books.any((b) => b.id == book.id)) {
            _books.add(book);
            log('BookProvider: Книга добавлена в кэш');
          }
          
          return book;
        } else {
          log('BookProvider: Неверная структура ответа для книги');
          return null;
        }
      } else {
        log('BookProvider: Ошибка получения книги: ${response.statusCode}');
        return null;
      }
    } catch (e, stackTrace) {
      log('BookProvider: Исключение при получении книги: $e', 
          error: e, 
          stackTrace: stackTrace);
      return null;
    }
  }

  Future<List<Book>> searchBooks(String query) async {
    log('BookProvider: Поиск книг по запросу: "$query"');
    
    if (query.isEmpty) {
      log('BookProvider: Пустой поисковый запрос');
      return [];
    }
    
    try {
      final response = await _apiService.getBooks(search: query);
      log('BookProvider: Ответ сервера по поиску - статус: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        
        if (data.containsKey('books') && data['books'] is List) {
          final List<dynamic> booksData = data['books'];
          log('BookProvider: Найдено ${booksData.length} книг по запросу "$query"');
          
          final List<Book> results = booksData.map((bookJson) {
            try {
              return Book.fromJson(bookJson);
            } catch (e) {
              log('BookProvider: Ошибка парсинга книги при поиске: $e');
              return Book.empty();
            }
          }).where((book) => book.id.isNotEmpty).toList();
          
          log('BookProvider: Успешно найдено ${results.length} книг');
          return results;
        }
      }
      log('BookProvider: Ошибка поиска книг: ${response.statusCode}');
      return [];
    } catch (e, stackTrace) {
      log('BookProvider: Исключение при поиске книг: $e', 
          error: e, 
          stackTrace: stackTrace);
      return [];
    }
  }

  List<Book> getBooksByGenre(String genre) {
    log('BookProvider: Фильтрация книг по жанру: "$genre"');
    
    if (genre == 'Барлығы' || genre.isEmpty) {
      log('BookProvider: Возвращаем все книги (${_books.length})');
      return _books;
    }
    
    final filteredBooks = _books.where((book) => book.genre == genre).toList();
    log('BookProvider: Найдено ${filteredBooks.length} книг в жанре "$genre"');
    return filteredBooks;
  }

  void clearBooks() {
    log('BookProvider: Очистка списка книг');
    _books = [];
    notifyListeners();
  }

  void clearError() {
    log('BookProvider: Очистка ошибки');
    _error = '';
    notifyListeners();
  }

  bool hasBooks() => _books.isNotEmpty;
  bool hasGenres() => _genres.isNotEmpty;
  
  // Вспомогательная функция для минимума
  int min(int a, int b) => a < b ? a : b;
}