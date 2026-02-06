import 'package:flutter/foundation.dart';

class ReadingProgress {
  final String bookId;
  final String bookTitle;
  final String? bookCover;
  final String? bookAuthor;
  final String? bookGenre;
  final int lastPage;
  final int totalPages;
  final DateTime lastReadAt;
  final DateTime? startedAt;
  final bool isFinished;
  final double progressPercentage;
  final String? bookFile;

  ReadingProgress({
    required this.bookId,
    required this.bookTitle,
    this.bookCover,
    this.bookAuthor,
    this.bookGenre,
    required this.lastPage,
    required this.totalPages,
    required this.lastReadAt,
    this.startedAt,
    this.isFinished = false,
    this.bookFile,
  }) : progressPercentage = totalPages > 0 
        ? (lastPage / totalPages).clamp(0.0, 1.0) 
        : 0.0;

  factory ReadingProgress.fromJson(Map<String, dynamic> json) {
    try {
      return ReadingProgress(
        bookId: json['bookId'] ?? json['book_id'] ?? json['_id'] ?? '',
        bookTitle: json['bookTitle'] ?? json['title'] ?? json['bookTitle'] ?? 'Атауы жоқ',
        bookCover: json['bookCover'] ?? json['coverImage'] ?? json['coverUrl'],
        bookAuthor: json['bookAuthor'] ?? json['author'],
        bookGenre: json['bookGenre'] ?? json['genre'],
        lastPage: (json['lastPage'] ?? json['currentPage'] ?? json['last_page'] ?? json['page'] ?? 0).toInt(),
        totalPages: (json['totalPages'] ?? json['pages'] ?? json['total_pages'] ?? 1).toInt(),
        lastReadAt: json['lastReadAt'] != null 
          ? DateTime.parse(json['lastReadAt']) 
          : (json['lastRead'] != null 
            ? DateTime.parse(json['lastRead'])
            : (json['updatedAt'] != null 
              ? DateTime.parse(json['updatedAt'])
              : DateTime.now())),
        startedAt: json['startedAt'] != null 
          ? DateTime.parse(json['startedAt']) 
          : (json['createdAt'] != null
            ? DateTime.parse(json['createdAt'])
            : null),
        isFinished: json['isFinished'] ?? json['completed'] ?? json['finished'] ?? false,
        bookFile: json['bookFile'] ?? json['file'],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Ошибка создания ReadingProgress: $e');
      }
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'bookId': bookId,
      'bookTitle': bookTitle,
      'bookCover': bookCover,
      'bookAuthor': bookAuthor,
      'bookGenre': bookGenre,
      'lastPage': lastPage,
      'totalPages': totalPages,
      'lastReadAt': lastReadAt.toIso8601String(),
      'startedAt': startedAt?.toIso8601String(),
      'isFinished': isFinished,
      'bookFile': bookFile,
    };
  }

  String get formattedLastRead {
    final now = DateTime.now();
    final difference = now.difference(lastReadAt);

    if (difference.inSeconds < 60) {
      return 'Жаңа';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} мин бұрын';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} сағ бұрын';
    } else if (difference.inDays == 1) {
      return 'Кеше';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} күн бұрын';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '$weeks апта бұрын';
    } else {
      final months = (difference.inDays / 30).floor();
      return '$months ай бұрын';
    }
  }

  String get progressText {
    if (isFinished) {
      return 'Аяқталды';
    } else if (lastPage == 0) {
      return 'Оқылмаған';
    } else if (lastPage >= totalPages) {
      return '100%';
    } else {
      final percentage = (progressPercentage * 100).toStringAsFixed(0);
      return '$percentage%';
    }
  }

  String get pageInfo {
    if (totalPages > 0) {
      return '$lastPage / $totalPages бет';
    }
    return '$lastPage бет';
  }

  bool get hasStarted => lastPage > 0;
  bool get isAlmostFinished => progressPercentage > 0.9 && !isFinished;

  // Цвет прогресса в зависимости от статуса
  String get progressColor {
    if (isFinished) return '#4CAF50'; // Зеленый
    if (isAlmostFinished) return '#FF9800'; // Оранжевый
    if (hasStarted) return '#2196F3'; // Синий
    return '#9E9E9E'; // Серый
  }

  @override
  String toString() {
    return 'ReadingProgress(bookId: $bookId, bookTitle: $bookTitle, progress: $progressText)';
  }
}