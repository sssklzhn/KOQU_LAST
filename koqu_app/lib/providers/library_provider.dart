// // providers/library_provider.dart - полный файл
// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import '../models/book.dart';
// import '../models/reading_progress.dart';
// import '../services/api_service.dart';

// class LibraryProvider extends ChangeNotifier {
//   final ApiService _apiService = ApiService();
  
//   // Состояние загрузки
//   bool _isLoading = false;
//   bool _isInitialized = false;
//   String? _errorMessage;
  
//   // Данные библиотеки
//   List<Book> _currentlyReadingBooks = [];
//   List<Book> _finishedBooks = [];
//   List<Book> _wantToReadBooks = [];
//   Map<String, ReadingProgress> _readingProgress = {};
//   Map<String, dynamic> _readingStats = {};
  
//   // Геттеры
//   bool get isLoading => _isLoading;
//   bool get isInitialized => _isInitialized;
//   String? get errorMessage => _errorMessage;
//   List<Book> get currentlyReadingBooks => _currentlyReadingBooks;
//   List<Book> get finishedBooks => _finishedBooks;
//   List<Book> get wantToReadBooks => _wantToReadBooks;
//   Map<String, ReadingProgress> get readingProgress => _readingProgress;
//   Map<String, dynamic> get readingStats => _readingStats;
  
//   // Получить прогресс для книги
//   ReadingProgress? getProgressForBook(String bookId) {
//     return _readingProgress[bookId];
//   }
  
//   // Получить последнюю страницу для книги
//   int getLastPageForBook(String bookId) {
//     final progress = _readingProgress[bookId];
//     return progress?.lastPage ?? 0;
//   }
  
//   // Получить процент прогресса для книги
//   double getProgressPercentageForBook(String bookId) {
//     final progress = _readingProgress[bookId];
//     return progress?.progressPercentage ?? 0.0;
//   }
  
//   // Загрузить библиотеку пользователя
//   Future<void> loadUserLibrary() async {
//     if (_isLoading) return;
    
//     _isLoading = true;
//     _errorMessage = null;
//     notifyListeners();
    
//     try {
//       // Загружаем профиль, который содержит прогресс чтения
//       final response = await _apiService.getProfile();
      
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
        
//         if (data['success'] == true && data['user'] != null) {
//           final user = data['user'];
          
//           // Очищаем предыдущие данные
//           _currentlyReadingBooks.clear();
//           _finishedBooks.clear();
//           _wantToReadBooks.clear();
//           _readingProgress.clear();
          
//           // Обрабатываем статистику
//           if (user['readingStats'] != null) {
//             _readingStats = Map<String, dynamic>.from(user['readingStats']);
//           }
          
//           // Обрабатываем книги из последнего чтения
//           if (user['readingStats'] != null && 
//               user['readingStats']['lastReadBooks'] != null) {
            
//             final lastReadBooks = user['readingStats']['lastReadBooks'] as List;
            
//             for (final bookData in lastReadBooks) {
//               try {
//                 // Создаем книгу
//                 final book = Book.fromJson(bookData);
                
//                 // Создаем прогресс чтения
//                 final progress = ReadingProgress(
//                   bookId: book.id,
//                   bookTitle: book.title,
//                   bookCover: book.coverImage,
//                   bookAuthor: book.author,
//                   bookGenre: book.genre,
//                   lastPage: bookData['lastPage'] ?? 0,
//                   totalPages: book.pages ?? 1,
//                   lastReadAt: bookData['lastRead'] != null 
//                     ? DateTime.parse(bookData['lastRead']) 
//                     : DateTime.now(),
//                   startedAt: bookData['lastRead'] != null 
//                     ? DateTime.parse(bookData['lastRead']) 
//                     : null,
//                   isFinished: (bookData['lastPage'] ?? 0) >= (book.pages ?? 1),
//                   bookFile: book.bookFile,
//                 );
                
//                 // Сохраняем прогресс
//                 _readingProgress[book.id] = progress;
                
//                 // Распределяем по категориям
//                 if (progress.isFinished) {
//                   _finishedBooks.add(book);
//                 } else if (progress.hasStarted) {
//                   _currentlyReadingBooks.add(book);
//                 } else {
//                   _wantToReadBooks.add(book);
//                 }
                
//               } catch (e) {
//                 if (kDebugMode) {
//                   print('❌ Ошибка обработки книги: $e');
//                 }
//               }
//             }
//           }
          
//           // Обрабатываем прогресс чтения из основного объекта user
//           if (user['readingProgress'] != null && 
//               user['readingProgress'] is List) {
            
//             final progressList = user['readingProgress'] as List;
            
//             for (final progressData in progressList) {
//               try {
//                 // Получаем детали книги (если доступны)
//                 // Здесь можно загрузить детали книги по bookId при необходимости
//                 final bookId = progressData['bookId'];
                
//                 // Создаем прогресс из данных
//                 final progress = ReadingProgress(
//                   bookId: bookId,
//                   bookTitle: progressData['bookTitle'] ?? 'Кітап',
//                   lastPage: progressData['lastPage'] ?? 0,
//                   totalPages: progressData['totalPages'] ?? 1,
//                   lastReadAt: progressData['lastRead'] != null 
//                     ? DateTime.parse(progressData['lastRead']) 
//                     : DateTime.now(),
//                   isFinished: progressData['lastPage'] >= (progressData['totalPages'] ?? 1),
//                 );
                
//                 // Сохраняем прогресс
//                 _readingProgress[bookId] = progress;
                
//               } catch (e) {
//                 if (kDebugMode) {
//                   print('❌ Ошибка обработки прогресса: $e');
//                 }
//               }
//             }
//           }
          
//           _isInitialized = true;
          
//           if (kDebugMode) {
//             print('✅ Библиотека загружена:');
//             print('   Читаю сейчас: ${_currentlyReadingBooks.length}');
//             print('   Прочитано: ${_finishedBooks.length}');
//             print('   Хочу прочитать: ${_wantToReadBooks.length}');
//             print('   Всего прогрессов: ${_readingProgress.length}');
//           }
//         } else {
//           _errorMessage = 'Кітапхана деректері табылмады';
//         }
//       } else {
//         _errorMessage = 'Сервер қатесі: ${response.statusCode}';
//       }
//     } catch (e) {
//       _errorMessage = 'Қате: ${e.toString()}';
//       if (kDebugMode) {
//         print('❌ Ошибка загрузки библиотеки: $e');
//       }
//     } finally {
//       _isLoading = false;
//       notifyListeners();
//     }
//   }
  
//   // Обновить прогресс чтения
//   Future<void> updateReadingProgress({
//     required String bookId,
//     required int page,
//     required String bookTitle,
//     int? totalPages,
//     bool isFinished = false,
//   }) async {
//     try {
//       // Сохраняем на сервере
//       await _apiService.saveReadingProgress(bookId, page);
      
//       // Обновляем локально
//       final existingProgress = _readingProgress[bookId];
      
//       if (existingProgress != null) {
//         final updatedProgress = ReadingProgress(
//           bookId: existingProgress.bookId,
//           bookTitle: existingProgress.bookTitle,
//           bookCover: existingProgress.bookCover,
//           bookAuthor: existingProgress.bookAuthor,
//           bookGenre: existingProgress.bookGenre,
//           lastPage: page,
//           totalPages: totalPages ?? existingProgress.totalPages,
//           lastReadAt: DateTime.now(),
//           startedAt: existingProgress.startedAt,
//           isFinished: isFinished,
//           bookFile: existingProgress.bookFile,
//         );
        
//         _readingProgress[bookId] = updatedProgress;
        
//         // Обновляем списки
//         _reorganizeBooks();
//       } else {
//         // Создаем новый прогресс
//         final newProgress = ReadingProgress(
//           bookId: bookId,
//           bookTitle: bookTitle,
//           lastPage: page,
//           totalPages: totalPages ?? 1,
//           lastReadAt: DateTime.now(),
//           startedAt: DateTime.now(),
//           isFinished: isFinished,
//         );
        
//         _readingProgress[bookId] = newProgress;
//       }
      
//       notifyListeners();
      
//     } catch (e) {
//       if (kDebugMode) {
//         print('❌ Ошибка обновления прогресса: $e');
//       }
//       rethrow;
//     }
//   }
  
//   // Добавить книгу в "Хочу прочитать"
//   Future<void> addToWantToRead(Book book) async {
//     try {
//       // Создаем начальный прогресс (0 страниц)
//       final progress = ReadingProgress(
//         bookId: book.id,
//         bookTitle: book.title,
//         bookCover: book.coverImage,
//         bookAuthor: book.author,
//         bookGenre: book.genre,
//         lastPage: 0,
//         totalPages: book.pages ?? 1,
//         lastReadAt: DateTime.now(),
//         startedAt: DateTime.now(),
//         isFinished: false,
//         bookFile: book.bookFile,
//       );
      
//       // Сохраняем прогресс на сервере
//       await _apiService.saveReadingProgress(book.id, 0);
      
//       // Добавляем локально
//       _readingProgress[book.id] = progress;
//       _wantToReadBooks.add(book);
      
//       notifyListeners();
      
//     } catch (e) {
//       if (kDebugMode) {
//         print('❌ Ошибка добавления книги: $e');
//       }
//       rethrow;
//     }
//   }
  
//   // Удалить книгу из библиотеки
//   Future<void> removeFromLibrary(String bookId) async {
//     try {
//       // Удаляем с сервера
//       await _apiService.removeFromLibrary(bookId);
      
//       // Удаляем локально
//       _readingProgress.remove(bookId);
//       _currentlyReadingBooks.removeWhere((book) => book.id == bookId);
//       _finishedBooks.removeWhere((book) => book.id == bookId);
//       _wantToReadBooks.removeWhere((book) => book.id == bookId);
      
//       notifyListeners();
      
//     } catch (e) {
//       if (kDebugMode) {
//         print('❌ Ошибка удаления книги: $e');
//       }
//       rethrow;
//     }
//   }
  
//   // Отметить книгу как прочитанную
//   Future<void> markAsFinished(String bookId, int totalPages) async {
//     try {
//       await updateReadingProgress(
//         bookId: bookId,
//         page: totalPages,
//         bookTitle: 'Кітап',
//         totalPages: totalPages,
//         isFinished: true,
//       );
      
//       notifyListeners();
      
//     } catch (e) {
//       if (kDebugMode) {
//         print('❌ Ошибка отметки как прочитанной: $e');
//       }
//       rethrow;
//     }
//   }
  
//   // Отметить книгу как непрочитанную
//   Future<void> markAsUnread(String bookId) async {
//     try {
//       await updateReadingProgress(
//         bookId: bookId,
//         page: 0,
//         bookTitle: 'Кітап',
//         isFinished: false,
//       );
      
//       notifyListeners();
      
//     } catch (e) {
//       if (kDebugMode) {
//         print('❌ Ошибка отметки как непрочитанной: $e');
//       }
//       rethrow;
//     }
//   }
  
//   // Реорганизовать книги по категориям
//   void _reorganizeBooks() {
//     // Очищаем списки
//     final allBooks = <Book>[];
//     allBooks.addAll(_currentlyReadingBooks);
//     allBooks.addAll(_finishedBooks);
//     allBooks.addAll(_wantToReadBooks);
    
//     // Очищаем списки
//     _currentlyReadingBooks.clear();
//     _finishedBooks.clear();
//     _wantToReadBooks.clear();
    
//     // Сортируем книги по дате последнего чтения
//     allBooks.sort((a, b) {
//       final progressA = _readingProgress[a.id];
//       final progressB = _readingProgress[b.id];
      
//       final dateA = progressA?.lastReadAt ?? DateTime(1970);
//       final dateB = progressB?.lastReadAt ?? DateTime(1970);
      
//       return dateB.compareTo(dateA);
//     });
    
//     // Распределяем по категориям
//     for (final book in allBooks) {
//       final progress = _readingProgress[book.id];
      
//       if (progress != null) {
//         if (progress.isFinished) {
//           _finishedBooks.add(book);
//         } else if (progress.hasStarted) {
//           _currentlyReadingBooks.add(book);
//         } else {
//           _wantToReadBooks.add(book);
//         }
//       }
//     }
//   }
  
//   // Обновить библиотеку
//   Future<void> refreshLibrary() async {
//     await loadUserLibrary();
//   }
  
//   // Очистить библиотеку
//   void clearLibrary() {
//     _currentlyReadingBooks.clear();
//     _finishedBooks.clear();
//     _wantToReadBooks.clear();
//     _readingProgress.clear();
//     _readingStats.clear();
//     _errorMessage = null;
//     _isInitialized = false;
//     notifyListeners();
//   }
  
//   // Получить статистику
//   int get totalBooksInLibrary => 
//       _currentlyReadingBooks.length + _finishedBooks.length + _wantToReadBooks.length;
  
//   int get totalPagesRead {
//     int total = 0;
//     for (final progress in _readingProgress.values) {
//       total += progress.lastPage;
//     }
//     return total;
//   }
  
//   // Проверить, есть ли книга в библиотеке
//   bool hasBookInLibrary(String bookId) {
//     return _readingProgress.containsKey(bookId);
//   }
  
//   // Получить статус книги
//   String getBookStatus(String bookId) {
//     final progress = _readingProgress[bookId];
//     if (progress == null) return 'not_in_library';
//     if (progress.isFinished) return 'finished';
//     if (progress.hasStarted) return 'reading';
//     return 'want_to_read';
//   }
// }
// providers/library_provider.dart - полностью исправленный
import 'dart:convert';
import 'dart:developer';
import 'package:flutter/foundation.dart';
import '../models/book.dart';
import '../models/reading_progress.dart';
import '../services/api_service.dart';

class LibraryProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  // Состояние загрузки
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;
  
  // Данные библиотеки
  List<Book> _currentlyReadingBooks = [];
  List<Book> _finishedBooks = [];
  List<Book> _wantToReadBooks = [];
  Map<String, ReadingProgress> _readingProgress = {};
  Map<String, Book> _booksCache = {};
  
  // Геттеры
  bool get isLoading => _isLoading;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;
  List<Book> get currentlyReadingBooks => _currentlyReadingBooks;
  List<Book> get finishedBooks => _finishedBooks;
  List<Book> get wantToReadBooks => _wantToReadBooks;
  Map<String, ReadingProgress> get readingProgress => _readingProgress;
  
  // Получить прогресс для книги
  ReadingProgress? getProgressForBook(String bookId) {
    return _readingProgress[bookId];
  }
  
  // Получить книгу из кэша
  Book? getBookFromCache(String bookId) {
    return _booksCache[bookId];
  }
  
  // Проверяем, есть ли книга в библиотеке
  bool hasBookInLibrary(String bookId) {
    return _readingProgress.containsKey(bookId);
  }
  
  // Получаем статус книги
  String getBookStatus(String bookId) {
    final progress = _readingProgress[bookId];
    if (progress == null) return 'not_in_library';
    if (progress.isFinished) return 'finished';
    if (progress.hasStarted) return 'reading';
    return 'want_to_read';
  }
  
  // Загрузить библиотеку пользователя
  Future<void> loadUserLibrary() async {
    if (_isLoading) return;
    
    log('📚 LibraryProvider: Загрузка библиотеки...');
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    
    try {
      final response = await _apiService.getUserLibrary();
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        log('📊 Ответ библиотеки: success=${data['success']}, library=${data['library']?.length ?? 0} книг');
        
        if (data['success'] == true) {
          // Очищаем предыдущие данные
          _currentlyReadingBooks.clear();
          _finishedBooks.clear();
          _wantToReadBooks.clear();
          _readingProgress.clear();
          _booksCache.clear();
          
          // Обрабатываем библиотеку
          if (data['library'] != null && data['library'] is List) {
            final libraryData = data['library'] as List;
            
            log('📖 Обрабатываем ${libraryData.length} книг из библиотеки');
            
            for (final item in libraryData) {
              try {
                // Создаем книгу из данных
                Book book;
                
                if (item['bookDetails'] != null) {
                  book = Book.fromJson(item['bookDetails']);
                } else {
                  // Создаем из основных полей
                  book = Book(
                    id: item['bookId'] ?? '',
                    title: item['bookTitle'] ?? 'Кітап',
                    author: item['bookAuthor'] ?? 'Автор белгісіз',
                    genre: item['bookGenre'] ?? 'Әдебиет',
                    coverImage: item['bookCover'],
                    bookFile: item['bookFile'] ?? '',
                    fileType: item['fileType'] ?? 'pdf',
                    pages: item['pages'],
                    language: item['language'] ?? 'kz',
                    createdAt: item['createdAt'] != null 
                      ? DateTime.parse(item['createdAt']) 
                      : DateTime.now(),
                    addedBy: null,
                  );
                }
                
                // Сохраняем в кэш
                _booksCache[book.id] = book;
                
                // Создаем прогресс чтения
                final progress = ReadingProgress(
                  bookId: book.id,
                  bookTitle: book.title,
                  bookCover: book.coverImage,
                  bookAuthor: book.author,
                  bookGenre: book.genre,
                  lastPage: item['lastPage'] ?? 0,
                  totalPages: item['totalPages'] ?? book.pages ?? 1,
                  lastReadAt: item['lastRead'] != null 
                    ? DateTime.parse(item['lastRead']) 
                    : DateTime.now(),
                  startedAt: item['startedAt'] != null 
                    ? DateTime.parse(item['startedAt']) 
                    : null,
                  isFinished: item['isFinished'] ?? false,
                  bookFile: book.bookFile,
                );
                
                // Сохраняем прогресс
                _readingProgress[book.id] = progress;
                
                // Распределяем по категориям
                if (progress.isFinished) {
                  _finishedBooks.add(book);
                } else if (progress.hasStarted) {
                  _currentlyReadingBooks.add(book);
                } else {
                  _wantToReadBooks.add(book);
                }
                
                log('✅ Книга обработана: ${book.title} (${progress.lastPage}/${progress.totalPages})');
                
              } catch (e) {
                log('❌ Ошибка обработки книги: $e');
                log('   Данные книги: $item');
              }
            }
          }
          
          _isInitialized = true;
          
          log('✅ Библиотека загружена успешно:');
          log('   Читаю сейчас: ${_currentlyReadingBooks.length}');
          log('   Прочитано: ${_finishedBooks.length}');
          log('   Хочу прочитать: ${_wantToReadBooks.length}');
          log('   Всего книг в кэше: ${_booksCache.length}');
          
        } else {
          _errorMessage = data['error'] ?? 'Кітапхана деректері табылмады';
          log('❌ Ошибка сервера: $_errorMessage');
        }
      } else {
        _errorMessage = 'Сервер қатесі: ${response.statusCode}';
        log('❌ Ошибка HTTP: ${response.statusCode}');
        log('   Тело ответа: ${response.body}');
      }
    } catch (e, stackTrace) {
      _errorMessage = 'Қате: ${e.toString()}';
      log('❌ Ошибка загрузки библиотеки: $e');
      log('   Stack trace: $stackTrace');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Обновить прогресс чтения
  Future<void> updateReadingProgress({
    required String bookId,
    required int page,
    required String bookTitle,
    int? totalPages,
    bool isFinished = false,
  }) async {
    try {
      log('📖 Обновление прогресса: $bookId, страница $page, закончено: $isFinished');
      
      // Сохраняем на сервере
      await _apiService.saveReadingProgress(bookId, page);
      
      // Обновляем локально
      final existingProgress = _readingProgress[bookId];
      
      if (existingProgress != null) {
        final updatedProgress = ReadingProgress(
          bookId: existingProgress.bookId,
          bookTitle: existingProgress.bookTitle,
          bookCover: existingProgress.bookCover,
          bookAuthor: existingProgress.bookAuthor,
          bookGenre: existingProgress.bookGenre,
          lastPage: page,
          totalPages: totalPages ?? existingProgress.totalPages,
          lastReadAt: DateTime.now(),
          startedAt: existingProgress.startedAt,
          isFinished: isFinished,
          bookFile: existingProgress.bookFile,
        );
        
        _readingProgress[bookId] = updatedProgress;
        
        // Реорганизуем книги
        _reorganizeBooks();
      } else {
        // Создаем новый прогресс
        final newProgress = ReadingProgress(
          bookId: bookId,
          bookTitle: bookTitle,
          lastPage: page,
          totalPages: totalPages ?? 1,
          lastReadAt: DateTime.now(),
          startedAt: DateTime.now(),
          isFinished: isFinished,
        );
        
        _readingProgress[bookId] = newProgress;
      }
      
      notifyListeners();
      
      log('✅ Прогресс обновлен');
      
    } catch (e) {
      log('❌ Ошибка обновления прогресса: $e');
      rethrow;
    }
  }
  
  // Добавить книгу в "Хочу прочитать"
  Future<void> addToWantToRead(Book book) async {
    try {
      log('➕ Добавление в "Хочу прочитать": ${book.title}');
      
      // Сохраняем прогресс на сервере (0 страниц)
      await _apiService.saveReadingProgress(book.id, 0);
      
      // Создаем прогресс
      final progress = ReadingProgress(
        bookId: book.id,
        bookTitle: book.title,
        bookCover: book.coverImage,
        bookAuthor: book.author,
        bookGenre: book.genre,
        lastPage: 0,
        totalPages: book.pages ?? 1,
        lastReadAt: DateTime.now(),
        startedAt: DateTime.now(),
        isFinished: false,
        bookFile: book.bookFile,
      );
      
      // Сохраняем в кэш
      _booksCache[book.id] = book;
      
      // Добавляем прогресс
      _readingProgress[book.id] = progress;
      
      // Реорганизуем книги
      _reorganizeBooks();
      
      notifyListeners();
      
      log('✅ Книга добавлена в "Хочу прочитать"');
      
    } catch (e) {
      log('❌ Ошибка добавления книги: $e');
      rethrow;
    }
  }
  
  // Удалить книгу из библиотеки
  Future<void> removeFromLibrary(String bookId) async {
    try {
      log('🗑️ Удаление книги из библиотеки: $bookId');
      
      // Удаляем с сервера
      await _apiService.removeFromLibrary(bookId);
      
      // Удаляем локально
      _readingProgress.remove(bookId);
      _booksCache.remove(bookId);
      
      // Реорганизуем книги
      _reorganizeBooks();
      
      notifyListeners();
      
      log('✅ Книга удалена из библиотеки');
      
    } catch (e) {
      log('❌ Ошибка удаления книги: $e');
      rethrow;
    }
  }
  
  // Отметить книгу как прочитанную
  Future<void> markAsFinished(String bookId, int totalPages) async {
    try {
      log('🏁 Отметка как прочитанной: $bookId');
      
      final progress = _readingProgress[bookId];
      if (progress != null) {
        await updateReadingProgress(
          bookId: bookId,
          page: totalPages,
          bookTitle: progress.bookTitle,
          totalPages: totalPages,
          isFinished: true,
        );
      }
      
      log('✅ Книга отмечена как прочитанная');
      
    } catch (e) {
      log('❌ Ошибка отметки как прочитанной: $e');
      rethrow;
    }
  }
  
  // Отметить книгу как непрочитанную
  Future<void> markAsUnread(String bookId) async {
    try {
      log('🔄 Отметка как непрочитанной: $bookId');
      
      final progress = _readingProgress[bookId];
      if (progress != null) {
        await updateReadingProgress(
          bookId: bookId,
          page: 0,
          bookTitle: progress.bookTitle,
          isFinished: false,
        );
      }
      
      log('✅ Книга отмечена как непрочитанная');
      
    } catch (e) {
      log('❌ Ошибка отметки как непрочитанной: $e');
      rethrow;
    }
  }
  
  // Реорганизовать книги по категориям
  void _reorganizeBooks() {
    // Очищаем списки
    final allBooks = <Book>[];
    allBooks.addAll(_currentlyReadingBooks);
    allBooks.addAll(_finishedBooks);
    allBooks.addAll(_wantToReadBooks);
    
    // Убираем дубликаты
    final uniqueBooks = <Book>[];
    final seenIds = <String>{};
    
    for (final book in allBooks) {
      if (!seenIds.contains(book.id)) {
        uniqueBooks.add(book);
        seenIds.add(book.id);
      }
    }
    
    // Очищаем списки
    _currentlyReadingBooks.clear();
    _finishedBooks.clear();
    _wantToReadBooks.clear();
    
    // Распределяем по категориям
    for (final book in uniqueBooks) {
      final progress = _readingProgress[book.id];
      
      if (progress != null) {
        if (progress.isFinished) {
          _finishedBooks.add(book);
        } else if (progress.hasStarted) {
          _currentlyReadingBooks.add(book);
        } else {
          _wantToReadBooks.add(book);
        }
      }
    }
    
    // Сортируем по дате последнего чтения
    _currentlyReadingBooks.sort((a, b) {
      final progressA = _readingProgress[a.id];
      final progressB = _readingProgress[b.id];
      final dateA = progressA?.lastReadAt ?? DateTime(1970);
      final dateB = progressB?.lastReadAt ?? DateTime(1970);
      return dateB.compareTo(dateA);
    });
    
    _finishedBooks.sort((a, b) {
      final progressA = _readingProgress[a.id];
      final progressB = _readingProgress[b.id];
      final dateA = progressA?.lastReadAt ?? DateTime(1970);
      final dateB = progressB?.lastReadAt ?? DateTime(1970);
      return dateB.compareTo(dateA);
    });
    
    _wantToReadBooks.sort((a, b) {
      final progressA = _readingProgress[a.id];
      final progressB = _readingProgress[b.id];
      final dateA = progressA?.lastReadAt ?? DateTime(1970);
      final dateB = progressB?.lastReadAt ?? DateTime(1970);
      return dateB.compareTo(dateA);
    });
  }
  
  // Обновить библиотеку
  Future<void> refreshLibrary() async {
    await loadUserLibrary();
  }
  
  // Очистить библиотеку
  void clearLibrary() {
    _currentlyReadingBooks.clear();
    _finishedBooks.clear();
    _wantToReadBooks.clear();
    _readingProgress.clear();
    _booksCache.clear();
    _errorMessage = null;
    _isInitialized = false;
    notifyListeners();
  }
  
  // Получить статистику
  int get totalBooksInLibrary => _readingProgress.length;
  
  int get totalPagesRead {
    int total = 0;
    for (final progress in _readingProgress.values) {
      total += progress.lastPage;
    }
    return total;
  }
}