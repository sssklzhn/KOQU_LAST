import 'dart:convert';
import '../services/api_service.dart';

class Book {
  final String id;
  final String title;
  final String author;
  final String? description;
  final String genre;
  final String? coverImage;
  final String bookFile;
  final String? fileType;
  final int? pages;
  final String language;
  final DateTime createdAt;
  final Map<String, dynamic>? addedBy;

  Book({
    required this.id,
    required this.title,
    required this.author,
    this.description,
    required this.genre,
    this.coverImage,
    required this.bookFile,
    this.fileType = 'pdf',
    this.pages,
    required this.language,
    required this.createdAt,
    this.addedBy,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    try {
      final id = json['_id'] ?? json['id'] ?? '';
      final title = json['title']?.toString().trim() ?? 'Атауы жоқ';
      final author = json['author']?.toString().trim() ?? 'Автор белгісіз';
      final genre = json['genre']?.toString().trim() ?? 'Әдебиет';
      final bookFile = json['bookFile']?.toString().trim() ?? '';
      final language = json['language']?.toString().trim() ?? 'kz';
      
      // Обработка страниц
      int? pages;
      if (json['pages'] != null) {
        if (json['pages'] is int) {
          pages = json['pages'];
        } else if (json['pages'] is String) {
          pages = int.tryParse(json['pages']);
        }
      }
      
      // Обработка даты
      DateTime createdAt;
      try {
        createdAt = DateTime.parse(json['createdAt']?.toString() ?? DateTime.now().toIso8601String());
      } catch (e) {
        createdAt = DateTime.now();
      }
      
      return Book(
        id: id,
        title: title,
        author: author,
        description: json['description']?.toString().trim(),
        genre: genre,
        coverImage: json['coverImage']?.toString().trim(),
        bookFile: bookFile,
        fileType: (json['fileType']?.toString().trim() ?? 'pdf').toLowerCase(),
        pages: pages,
        language: language,
        createdAt: createdAt,
        addedBy: json['addedBy'] is Map ? Map<String, dynamic>.from(json['addedBy']) : null,
      );
    } catch (e) {
      print('Ошибка при создании Book из JSON: $e');
      print('JSON данные: $json');
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'author': author,
      'description': description,
      'genre': genre,
      'coverImage': coverImage,
      'bookFile': bookFile,
      'fileType': fileType,
      'pages': pages,
      'language': language,
      'createdAt': createdAt.toIso8601String(),
      'addedBy': addedBy,
    };
  }

  // Проверяем, есть ли обложка
  bool get hasCoverImage => coverImage != null && 
      coverImage!.trim().isNotEmpty && 
      coverImage!.trim().toLowerCase() != 'null' &&
      !coverImage!.trim().toLowerCase().contains('undefined') &&
      !coverImage!.trim().toLowerCase().contains('default');

  // Проверяем, есть ли файл книги
  bool get hasBookFile => bookFile.trim().isNotEmpty && 
      bookFile.trim().toLowerCase() != 'null' &&
      !bookFile.trim().toLowerCase().contains('undefined');

  // ЖАҢА: URL для обложки (async)
  Future<String> getCoverImageUrl() async {
    if (!hasCoverImage) {
      print('Книга $title: обложка не доступна');
      return '';
    }
    
    final cover = coverImage!.trim();
    
    // Если уже полный URL, возвращаем как есть
    if (cover.startsWith('http://') || cover.startsWith('https://')) {
      print('Книга $title: обложка с прямым URL: $cover');
      return cover;
    }
    
    try {
      // Иначе формируем URL через ApiService
      final url = await ApiService.getFileUrl(cover);
      print('Книга $title: сформирован URL обложки: $url');
      return url;
    } catch (e) {
      print('Ошибка получения URL обложки для книги $title: $e');
      return '';
    }
  }

  // ЖАҢА: URL для файла книги (async)
  Future<String> getBookFileUrl() async {
    if (!hasBookFile) {
      print('Книга $title: файл книги не доступен');
      return '';
    }
    
    final file = bookFile.trim();
    
    // Если уже полный URL, возвращаем как есть
    if (file.startsWith('http://') || file.startsWith('https://')) {
      print('Книга $title: файл книги с прямым URL: $file');
      return file;
    }
    
    try {
      // Иначе формируем URL через ApiService
      final url = await ApiService.getFileUrl(file);
      print('Книга $title: сформирован URL файла книги: $url');
      return url;
    } catch (e) {
      print('Ошибка получения URL файла книги для $title: $e');
      return '';
    }
  }

  // Проверяем, является ли файл PDF
  bool get isPdf {
    if (fileType?.toLowerCase() == 'pdf') return true;
    if (bookFile.trim().toLowerCase().endsWith('.pdf')) return true;
    return false;
  }

  // Получаем расширение файла
  String get fileExtension {
    if (fileType?.isNotEmpty == true) {
      return fileType!.toLowerCase();
    }
    
    if (bookFile.trim().contains('.')) {
      final parts = bookFile.trim().split('.');
      if (parts.length > 1) {
        return parts.last.toLowerCase();
      }
    }
    
    return 'pdf'; // По умолчанию
  }

  // Получаем имя файла без пути
  String get fileName {
    if (bookFile.trim().contains('/')) {
      final parts = bookFile.trim().split('/');
      return parts.last;
    }
    return bookFile.trim();
  }

  // Получаем имя добавленного
  String get addedByName {
    if (addedBy is Map<String, dynamic>) {
      return addedBy!['name']?.toString() ?? 
             addedBy!['username']?.toString() ?? 
             'Белгісіз';
    }
    return 'Белгісіз';
  }

  // Получаем email добавленного
  String get addedByEmail {
    if (addedBy is Map<String, dynamic>) {
      return addedBy!['email']?.toString() ?? '';
    }
    return '';
  }

  // Форматированная дата добавления
  String get formattedDate {
    return '${createdAt.day.toString().padLeft(2, '0')}.'
           '${createdAt.month.toString().padLeft(2, '0')}.'
           '${createdAt.year}';
  }

  // Дата для отображения (например: "12 қаңтар 2024")
  String get displayDate {
    final monthNames = [
      'қаңтар', 'ақпан', 'наурыз', 'сәуір', 'мамыр', 'маусым',
      'шілде', 'тамыз', 'қыркүйек', 'қазан', 'қараша', 'желтоқсан'
    ];
    
    return '${createdAt.day} ${monthNames[createdAt.month - 1]} ${createdAt.year}';
  }

  // Короткое описание (если длинное)
  String get shortDescription {
    if (description == null || description!.trim().isEmpty) {
      return 'Сипаттама жоқ';
    }
    
    final desc = description!.trim();
    
    if (desc.length <= 100) {
      return desc;
    }
    
    return '${desc.substring(0, 100)}...';
  }

  // Очень короткое описание (для карточек)
  String get veryShortDescription {
    if (description == null || description!.trim().isEmpty) {
      return '';
    }
    
    final desc = description!.trim();
    
    if (desc.length <= 50) {
      return desc;
    }
    
    return '${desc.substring(0, 50)}...';
  }

  // Прогресс чтения в процентах (для отображения)
  double getProgressPercentage(int currentPage) {
    if (pages == null || pages == 0 || currentPage <= 0) return 0.0;
    return (currentPage / pages!).clamp(0.0, 1.0);
  }

  // Форматированный процент прогресса
  String getFormattedProgress(int currentPage) {
    final percentage = getProgressPercentage(currentPage) * 100;
    return '${percentage.toStringAsFixed(1)}%';
  }

  // Форматированная информация о страницах
  String get pagesInfo {
    if (pages == null || pages == 0) {
      return 'Беттер саны белгісіз';
    }
    return '$pages бет';
  }

  // Информация о книге в одну строку
  String get shortInfo {
    return '$author • $genre • $pagesInfo';
  }

  // Проверяем, валидна ли книга
  bool get isValid {
    return id.trim().isNotEmpty && 
           title.trim().isNotEmpty && 
           author.trim().isNotEmpty && 
           hasBookFile;
  }

  // Проверяем, является ли книга пустой
  bool get isEmpty => id.trim().isEmpty;
  bool get isNotEmpty => !isEmpty;

  // Для отладки
  void printDebugInfo() {
    print('=== Информация о книге ===');
    print('ID: $id');
    print('Название: $title');
    print('Автор: $author');
    print('Жанр: $genre');
    print('Описание: ${description ?? "нет"}');
    print('Обложка: $coverImage');
    print('Файл книги: $bookFile');
    print('Тип файла: $fileType');
    print('Страницы: $pages');
    print('Язык: $language');
    print('Добавлено: $formattedDate');
    print('Добавил: $addedByName');
    print('isValid: $isValid');
    print('hasCoverImage: $hasCoverImage');
    print('hasBookFile: $hasBookFile');
    print('isPdf: $isPdf');
    print('==========================');
  }

  @override
  String toString() {
    return 'Book{id: "$id", title: "$title", author: "$author", genre: "$genre", isValid: $isValid}';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Book &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  // Создаем копию книги с обновленными полями
  Book copyWith({
    String? id,
    String? title,
    String? author,
    String? description,
    String? genre,
    String? coverImage,
    String? bookFile,
    String? fileType,
    int? pages,
    String? language,
    DateTime? createdAt,
    Map<String, dynamic>? addedBy,
  }) {
    return Book(
      id: id ?? this.id,
      title: title ?? this.title,
      author: author ?? this.author,
      description: description ?? this.description,
      genre: genre ?? this.genre,
      coverImage: coverImage ?? this.coverImage,
      bookFile: bookFile ?? this.bookFile,
      fileType: fileType ?? this.fileType,
      pages: pages ?? this.pages,
      language: language ?? this.language,
      createdAt: createdAt ?? this.createdAt,
      addedBy: addedBy ?? this.addedBy,
    );
  }

  // Пустая книга (для заглушек)
  factory Book.empty() => Book(
    id: '',
    title: '',
    author: '',
    genre: '',
    bookFile: '',
    language: 'kz',
    createdAt: DateTime.now(),
  );

  // Демо книга (для тестирования)
  factory Book.demo() => Book(
    id: 'demo_001',
    title: 'Абай жолы',
    author: 'Мұхтар Әуезов',
    description: 'Қазақтың ұлы жазушысы Мұхтар Әуезовтің "Абай жолы" романы - қазақ әдебиетінің алтын қорының бірі. Бұл шығармада Абай Құнанбаевтың өмір жолы мен шығармашылығы терең зерделенген.',
    genre: 'Роман',
    coverImage: 'abay_joly_cover.jpg',
    bookFile: 'abay_joly.pdf',
    fileType: 'pdf',
    pages: 450,
    language: 'kz',
    createdAt: DateTime(2024, 1, 15),
    addedBy: {
      'name': 'Администратор',
      'email': 'admin@koqu.kz',
      'role': 'admin'
    },
  );

  // Создать тестовую книгу
  factory Book.test({
    String? id,
    String? title,
    String? author,
    String? genre,
    String? bookFile,
    int? pages,
  }) {
    return Book(
      id: id ?? 'test_${DateTime.now().millisecondsSinceEpoch}',
      title: title ?? 'Тест кітап',
      author: author ?? 'Тест автор',
      description: 'Бұл тест кітаптың сипаттамасы.',
      genre: genre ?? 'Әдебиет',
      coverImage: 'test_cover.jpg',
      bookFile: bookFile ?? 'test_book.pdf',
      fileType: 'pdf',
      pages: pages ?? 100,
      language: 'kz',
      createdAt: DateTime.now(),
      addedBy: {'name': 'Тест пайдаланушы'},
    );
  }

  // Создать из списка JSON
  static List<Book> listFromJson(List<dynamic> jsonList) {
    try {
      return jsonList.map((json) {
        if (json is Map<String, dynamic>) {
          return Book.fromJson(json);
        }
        return Book.empty();
      }).where((book) => book.isValid).toList();
    } catch (e) {
      print('Ошибка при создании списка книг из JSON: $e');
      return [];
    }
  }

  // Конвертировать в список JSON
  static List<Map<String, dynamic>> listToJson(List<Book> books) {
    return books.map((book) => book.toJson()).toList();
  }

  // Фильтровать список книг
  static List<Book> filterByGenre(List<Book> books, String genre) {
    if (genre.isEmpty || genre == 'Барлығы') {
      return books;
    }
    return books.where((book) => book.genre == genre).toList();
  }

  // Поиск в списке книг
  static List<Book> search(List<Book> books, String query) {
    if (query.isEmpty) {
      return books;
    }
    
    final lowerQuery = query.toLowerCase().trim();
    return books.where((book) {
      return book.title.toLowerCase().contains(lowerQuery) ||
             book.author.toLowerCase().contains(lowerQuery) ||
             book.genre.toLowerCase().contains(lowerQuery) ||
             (book.description?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  // Сортировка книг
  static List<Book> sort(List<Book> books, {bool byDate = false, bool ascending = true}) {
    final sortedBooks = List<Book>.from(books);
    
    if (byDate) {
      sortedBooks.sort((a, b) {
        final comparison = a.createdAt.compareTo(b.createdAt);
        return ascending ? comparison : -comparison;
      });
    } else {
      sortedBooks.sort((a, b) {
        final comparison = a.title.toLowerCase().compareTo(b.title.toLowerCase());
        return ascending ? comparison : -comparison;
      });
    }
    
    return sortedBooks;
  }
}