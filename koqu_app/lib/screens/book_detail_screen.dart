// // screens/book_detail_screen.dart
// import 'dart:convert';
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/auth_provider.dart';
// import '../providers/book_provider.dart';
// import '../providers/library_provider.dart'; // Добавляем импорт библиотеки
// import '../services/api_service.dart';
// import '../models/book.dart';
// import 'internal_pdf_reader.dart';

// class BookDetailScreen extends StatefulWidget {
//   final String bookId;

//   const BookDetailScreen({super.key, required this.bookId});

//   @override
//   _BookDetailScreenState createState() => _BookDetailScreenState();
// }

// class _BookDetailScreenState extends State<BookDetailScreen> {
//   Book? _book;
//   int _lastPage = 0;
//   bool _isLoading = true;
//   String? _coverImageUrl;
//   bool _isAddingToLibrary = false;
//   bool _isInLibrary = false;
//   String? _libraryStatus; // "reading", "finished", "want_to_read"

//   @override
//   void initState() {
//     super.initState();
//     print('BookDetailScreen инициализирован для bookId: ${widget.bookId}');
//     _loadBook();
//     _loadReadingProgress();
//     _checkLibraryStatus();
//   }

//   Future<void> _loadBook() async {
//     print('Начинаем загрузку книги с ID: ${widget.bookId}');
//     try {
//       final bookProvider = Provider.of<BookProvider>(context, listen: false);
//       final book = await bookProvider.getBook(widget.bookId);
      
//       if (book != null) {
//         print('Книга найдена: ${book.title}');
        
//         // Суретті жүктеу
//         try {
//           final coverUrl = await book.getCoverImageUrl();
//           print('URL обложки: $coverUrl');
          
//           if (coverUrl.isNotEmpty) {
//             // Проверяем доступность изображения
//             try {
//               final client = HttpClient();
//               final request = await client.headUrl(Uri.parse(coverUrl));
//               final response = await request.close();
//               final statusCode = response.statusCode;
//               print('Статус обложки: $statusCode');
              
//               if (statusCode == 200) {
//                 if (mounted) {
//                   setState(() {
//                     _book = book;
//                     _coverImageUrl = coverUrl;
//                     _isLoading = false;
//                   });
//                 }
//               } else {
//                 print('Обложка недоступна (статус: $statusCode)');
//                 if (mounted) {
//                   setState(() {
//                     _book = book;
//                     _isLoading = false;
//                   });
//                 }
//               }
//               client.close();
//             } catch (e) {
//               print('Ошибка проверки обложки: $e');
//               if (mounted) {
//                 setState(() {
//                   _book = book;
//                   _isLoading = false;
//                 });
//               }
//             }
//           } else {
//             print('URL обложки пустой');
//             if (mounted) {
//               setState(() {
//                 _book = book;
//                 _isLoading = false;
//               });
//             }
//           }
//         } catch (e) {
//           print('Ошибка получения URL обложки: $e');
//           if (mounted) {
//             setState(() {
//               _book = book;
//               _isLoading = false;
//             });
//           }
//         }
//       } else {
//         print('Книга не найдена!');
//         if (mounted) {
//           setState(() {
//             _isLoading = false;
//           });
//         }
//       }
//     } catch (e) {
//       print('Ошибка загрузки книги: $e');
//       print('Тип ошибки: ${e.runtimeType}');
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _loadReadingProgress() async {
//     try {
//       print('Загружаем прогресс чтения');
//       final authProvider = Provider.of<AuthProvider>(context, listen: false);
//       if (authProvider.user != null) {
//         final apiService = ApiService();
//         final response = await apiService.getReadingProgress(widget.bookId);
//         print('Ответ прогресса: ${response.statusCode}');
        
//         if (response.statusCode == 200) {
//           final data = jsonDecode(response.body);
//           final lastPage = data['lastPage'] ?? 0;
//           print('Последняя страница: $lastPage');
          
//           if (mounted) {
//             setState(() {
//               _lastPage = lastPage;
//             });
//           }
//         }
//       }
//     } catch (e) {
//       print('Ошибка загрузки прогресса: $e');
//     }
//   }

//   Future<void> _checkLibraryStatus() async {
//     try {
//       final libraryProvider = Provider.of<LibraryProvider>(context, listen: false);
      
//       // Проверяем, загружена ли библиотека
//       if (!libraryProvider.isInitialized) {
//         await libraryProvider.loadUserLibrary();
//       }
      
//       // Проверяем статус книги
//       if (mounted) {
//         setState(() {
//           _isInLibrary = libraryProvider.hasBookInLibrary(widget.bookId);
//           _libraryStatus = libraryProvider.getBookStatus(widget.bookId);
//         });
//       }
      
//       print('Статус книги в библиотеке: $_isInLibrary ($_libraryStatus)');
//     } catch (e) {
//       print('Ошибка проверки статуса библиотеки: $e');
//     }
//   }

//   Future<void> _addToLibrary() async {
//     if (_book == null || _isAddingToLibrary) return;
    
//     setState(() {
//       _isAddingToLibrary = true;
//     });
    
//     try {
//       final libraryProvider = Provider.of<LibraryProvider>(context, listen: false);
//       await libraryProvider.addToWantToRead(_book!);
      
//       if (mounted) {
//         setState(() {
//           _isInLibrary = true;
//           _libraryStatus = 'want_to_read';
//           _isAddingToLibrary = false;
//         });
        
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('"${_book!.title}" кітапханаға қосылды'),
//             backgroundColor: Colors.green,
//             duration: const Duration(seconds: 2),
//           ),
//         );
//       }
//     } catch (e) {
//       print('Ошибка добавления в библиотеку: $e');
//       if (mounted) {
//         setState(() {
//           _isAddingToLibrary = false;
//         });
        
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Қате: $e'),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _removeFromLibrary() async {
//     if (_book == null) return;
    
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Кітапты алып тастау'),
//         content: Text(
//           '"${_book!.title}" кітабын кітапханадан алып тастағыңыз келе ме?',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Болдырмау'),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.pop(context);
              
//               try {
//                 final libraryProvider = Provider.of<LibraryProvider>(context, listen: false);
//                 await libraryProvider.removeFromLibrary(widget.bookId);
                
//                 if (mounted) {
//                   setState(() {
//                     _isInLibrary = false;
//                     _libraryStatus = null;
//                   });
//                 }
                
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text('"${_book!.title}" алып тасталды'),
//                     backgroundColor: Colors.green,
//                   ),
//                 );
//               } catch (e) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text('Қате: $e'),
//                     backgroundColor: Colors.red,
//                   ),
//                 );
//               }
//             },
//             child: const Text(
//               'Алып тастау',
//               style: TextStyle(color: Colors.red),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _getLibraryStatusText() {
//     switch (_libraryStatus) {
//       case 'reading':
//         return 'Оқып жатырмын';
//       case 'finished':
//         return 'Аяқталған';
//       case 'want_to_read':
//         return 'Оқығым келеді';
//       default:
//         return '';
//     }
//   }

//   Color _getLibraryStatusColor() {
//     switch (_libraryStatus) {
//       case 'reading':
//         return Colors.blue;
//       case 'finished':
//         return Colors.green;
//       case 'want_to_read':
//         return Colors.orange;
//       default:
//         return Colors.grey;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     print('Построение BookDetailScreen: isLoading=$_isLoading, book=${_book?.title}');
    
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF2D3250),
//         title: Text(
//           _isLoading ? 'Жүктелуде...' : _book?.title ?? 'Кітап',
//         ),
//         actions: [
//           if (_book != null && !_isLoading)
//             Consumer<LibraryProvider>(
//               builder: (context, libraryProvider, child) {
//                 return IconButton(
//                   icon: _isAddingToLibrary
//                       ? const SizedBox(
//                           width: 20,
//                           height: 20,
//                           child: CircularProgressIndicator(
//                             strokeWidth: 2,
//                             color: Colors.white,
//                           ),
//                         )
//                       : Icon(
//                           _isInLibrary ? Icons.bookmark : Icons.bookmark_add,
//                           color: _isInLibrary ? Colors.orange : Colors.white,
//                         ),
//                   onPressed: _isAddingToLibrary
//                       ? null
//                       : _isInLibrary
//                           ? _removeFromLibrary
//                           : _addToLibrary,
//                   tooltip: _isInLibrary
//                       ? 'Кітапханадан алып тастау'
//                       : 'Кітапханаға қосу',
//                 );
//               },
//             ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : _book == null
//               ? const Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(Icons.error_outline, size: 64, color: Colors.red),
//                       SizedBox(height: 16),
//                       Text('Кітап табылмады'),
//                     ],
//                   ),
//                 )
//               : _buildBookDetails(),
//     );
//   }

//   Widget _buildBookDetails() {
//     print('Построение деталей книги: ${_book!.title}');
    
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Статус библиотеки
//           if (_isInLibrary && _libraryStatus != null)
//             Container(
//               margin: const EdgeInsets.only(bottom: 16),
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               decoration: BoxDecoration(
//                 color: _getLibraryStatusColor().withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: _getLibraryStatusColor()),
//               ),
//               child: Row(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Icon(
//                     _libraryStatus == 'reading'
//                         ? Icons.menu_book
//                         : _libraryStatus == 'finished'
//                             ? Icons.check_circle
//                             : Icons.bookmark,
//                     size: 16,
//                     color: _getLibraryStatusColor(),
//                   ),
//                   const SizedBox(width: 8),
//                   Text(
//                     _getLibraryStatusText(),
//                     style: TextStyle(
//                       color: _getLibraryStatusColor(),
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
          
//           // Обложка книги
//           Center(
//             child: Container(
//               width: 200,
//               height: 300,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(12),
//                 color: const Color(0xFF424769).withOpacity(0.1),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.1),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
//                   ? ClipRRect(
//                       borderRadius: BorderRadius.circular(12),
//                       child: Image.network(
//                         _coverImageUrl!,
//                         fit: BoxFit.cover,
//                         loadingBuilder: (context, child, loadingProgress) {
//                           if (loadingProgress == null) return child;
//                           print('Загрузка обложки: ${loadingProgress.cumulativeBytesLoaded}/${loadingProgress.expectedTotalBytes}');
//                           return const Center(
//                             child: CircularProgressIndicator(),
//                           );
//                         },
//                         errorBuilder: (context, error, stackTrace) {
//                           print('Ошибка загрузки обложки: $error');
//                           return const Center(
//                             child: Icon(
//                               Icons.book,
//                               size: 80,
//                               color: Color(0xFF7077A1),
//                             ),
//                           );
//                         },
//                       ),
//                     )
//                   : const Center(
//                       child: Icon(
//                         Icons.book,
//                         size: 80,
//                         color: Color(0xFF7077A1),
//                       ),
//                     ),
//             ),
//           ),
//           const SizedBox(height: 24),
          
//           // Название книги
//           Text(
//             _book!.title,
//             style: const TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF2D3250),
//             ),
//           ),
//           const SizedBox(height: 8),
          
//           // Автор
//           Text(
//             _book!.author,
//             style: const TextStyle(
//               fontSize: 18,
//               color: Color(0xFF7077A1),
//             ),
//           ),
//           const SizedBox(height: 20),
          
//           // Жанр
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//             decoration: BoxDecoration(
//               color: const Color(0xFF424769).withOpacity(0.1),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Text(
//               _book!.genre,
//               style: const TextStyle(
//                 color: Color(0xFF424769),
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//           const SizedBox(height: 20),
          
//           // Описание
//           if (_book!.description != null) ...[
//             const Text(
//               'Сипаттама',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xFF2D3250),
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               _book!.description!,
//               style: const TextStyle(
//                 fontSize: 16,
//                 color: Color(0xFF424769),
//                 height: 1.5,
//               ),
//             ),
//             const SizedBox(height: 20),
//           ],
          
//           // Информация о страницах
//           if (_book!.pages != null)
//             Text(
//               'Беттер саны: ${_book!.pages}',
//               style: const TextStyle(
//                 color: Color(0xFF7077A1),
//               ),
//             ),
//           const SizedBox(height: 10),
          
//           // Язык книги
//           Text(
//             'Тілі: ${_book!.language.toUpperCase()}',
//             style: const TextStyle(
//               color: Color(0xFF7077A1),
//             ),
//           ),
//           const SizedBox(height: 30),
          
//           // Кнопка чтения
//           SizedBox(
//             width: double.infinity,
//             height: 50,
//             child: ElevatedButton(
//               onPressed: () {
//                 print('Открываем PDF читалку для книги: ${_book!.title}');
//                 print('Начальная страница: ${_lastPage > 0 ? _lastPage - 1 : 0}');
//                 Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                     builder: (context) => InternalPdfReaderScreen(
//                       book: _book!,
//                       initialPage: _lastPage > 0 ? _lastPage - 1 : 0,
//                     ),
//                   ),
//                 );
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2D3250),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               child: Text(
//                 _lastPage > 0 ? 'Оқуды жалғастыру' : 'Оқуға бастау',
//                 style: const TextStyle(fontSize: 18),
//               ),
//             ),
//           ),
          
//           // Кнопка добавления в библиотеку
//           const SizedBox(height: 12),
//           SizedBox(
//             width: double.infinity,
//             height: 50,
//             child: ElevatedButton.icon(
//               onPressed: _isAddingToLibrary
//                   ? null
//                   : _isInLibrary
//                       ? _removeFromLibrary
//                       : _addToLibrary,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: _isInLibrary
//                     ? const Color(0xFF424769)
//                     : const Color(0xFF2D3250),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               icon: _isAddingToLibrary
//                   ? const SizedBox(
//                       width: 20,
//                       height: 20,
//                       child: CircularProgressIndicator(
//                         strokeWidth: 2,
//                         color: Colors.white,
//                       ),
//                     )
//                   : Icon(
//                       _isInLibrary ? Icons.bookmark_remove : Icons.bookmark_add,
//                     ),
//               label: Text(
//                 _isAddingToLibrary
//                     ? 'Қосылуда...'
//                     : _isInLibrary
//                         ? 'Кітапханадан алып тастау'
//                         : 'Кітапханаға қосу',
//                 style: const TextStyle(fontSize: 16),
//               ),
//             ),
//           ),
          
//           // Информация о прогрессе
//           if (_lastPage > 0) ...[
//             const SizedBox(height: 20),
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: const Color(0xFFF6F5F2),
//                 borderRadius: BorderRadius.circular(12),
//                 border: Border.all(
//                   color: const Color(0xFF424769).withOpacity(0.3),
//                 ),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const Text(
//                     'Оқу прогрессі',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF2D3250),
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Соңғы оқылған бет: $_lastPage',
//                     style: const TextStyle(
//                       fontSize: 16,
//                       color: Color(0xFF424769),
//                     ),
//                   ),
//                   if (_book!.pages != null && _book!.pages! > 0) ...[
//                     const SizedBox(height: 10),
//                     LinearProgressIndicator(
//                       value: _lastPage / _book!.pages!,
//                       backgroundColor: const Color(0xFF424769).withOpacity(0.2),
//                       color: const Color(0xFF2D3250),
//                       minHeight: 8,
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       '${((_lastPage / _book!.pages!) * 100).toStringAsFixed(1)}% оқылды',
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: Color(0xFF7077A1),
//                       ),
//                     ),
//                   ],
//                 ],
//               ),
//             ),
//           ],
          
//           // Информация о файле
//           const SizedBox(height: 20),
//           Container(
//             padding: const EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF6F5F2),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Файл туралы ақпарат',
//                   style: TextStyle(
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF2D3250),
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   'Формат: ${_book!.fileType?.toUpperCase() ?? 'PDF'}',
//                   style: const TextStyle(
//                     color: Color(0xFF424769),
//                   ),
//                 ),
//                 if (_book!.fileName.isNotEmpty)
//                   Text(
//                     'Файл атауы: ${_book!.fileName}',
//                     style: const TextStyle(
//                       color: Color(0xFF424769),
//                     ),
//                   ),
//                 Text(
//                   'Қосылған: ${_book!.formattedDate}',
//                   style: const TextStyle(
//                     color: Color(0xFF424769),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
// screens/book_detail_screen.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import '../providers/library_provider.dart';
import '../services/api_service.dart';
import '../models/book.dart';
import 'internal_pdf_reader.dart';

class BookDetailScreen extends StatefulWidget {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  @override
  _BookDetailScreenState createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  Book? _book;
  int _lastPage = 0;
  bool _isLoading = true;
  String? _coverImageUrl;
  bool _isAddingToLibrary = false;
  bool _isInLibrary = false;
  String? _libraryStatus;

  @override
  void initState() {
    super.initState();
    _loadBook();
    _loadReadingProgress();
    _checkLibraryStatus();
  }

  Future<void> _loadBook() async {
    try {
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      final book = await bookProvider.getBook(widget.bookId);
      
      if (book != null) {
        try {
          final coverUrl = await book.getCoverImageUrl();
          
          if (coverUrl.isNotEmpty) {
            try {
              final client = HttpClient();
              final request = await client.headUrl(Uri.parse(coverUrl));
              final response = await request.close();
              
              if (response.statusCode == 200 && mounted) {
                setState(() {
                  _book = book;
                  _coverImageUrl = coverUrl;
                  _isLoading = false;
                });
              } else if (mounted) {
                setState(() {
                  _book = book;
                  _isLoading = false;
                });
              }
              client.close();
            } catch (e) {
              if (mounted) {
                setState(() {
                  _book = book;
                  _isLoading = false;
                });
              }
            }
          } else if (mounted) {
            setState(() {
              _book = book;
              _isLoading = false;
            });
          }
        } catch (e) {
          if (mounted) {
            setState(() {
              _book = book;
              _isLoading = false;
            });
          }
        }
      } else if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadReadingProgress() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      if (authProvider.user != null) {
        final apiService = ApiService();
        final response = await apiService.getReadingProgress(widget.bookId);
        
        if (response.statusCode == 200 && mounted) {
          final data = jsonDecode(response.body);
          final lastPage = data['lastPage'] ?? 0;
          setState(() {
            _lastPage = lastPage;
          });
        }
      }
    } catch (e) {
      print('Ошибка загрузки прогресса: $e');
    }
  }

  Future<void> _checkLibraryStatus() async {
    try {
      final libraryProvider = Provider.of<LibraryProvider>(context, listen: false);
      
      if (!libraryProvider.isInitialized) {
        await libraryProvider.loadUserLibrary();
      }
      
      if (mounted) {
        setState(() {
          _isInLibrary = libraryProvider.hasBookInLibrary(widget.bookId);
          _libraryStatus = libraryProvider.getBookStatus(widget.bookId);
        });
      }
    } catch (e) {
      print('Ошибка проверки статуса библиотеки: $e');
    }
  }

  Future<void> _addToLibrary() async {
    if (_book == null || _isAddingToLibrary) return;
    
    setState(() {
      _isAddingToLibrary = true;
    });
    
    try {
      final libraryProvider = Provider.of<LibraryProvider>(context, listen: false);
      await libraryProvider.addToWantToRead(_book!);
      
      if (mounted) {
        setState(() {
          _isInLibrary = true;
          _libraryStatus = 'want_to_read';
          _isAddingToLibrary = false;
        });
        
        _showSuccessSnackbar('"${_book!.title}" кітапханаға қосылды');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAddingToLibrary = false;
        });
        _showErrorSnackbar('Қате: $e');
      }
    }
  }

  Future<void> _removeFromLibrary() async {
    if (_book == null) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Кітапты алып тастау',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1a1a2e),
          ),
        ),
        content: Text(
          '"${_book!.title}" кітабын кітапханадан алып тастағыңыз келе ме?',
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF6c757d),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Болдырмау',
              style: TextStyle(color: Color(0xFF6c757d)),
            ),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              try {
                final libraryProvider = Provider.of<LibraryProvider>(context, listen: false);
                await libraryProvider.removeFromLibrary(widget.bookId);
                
                if (mounted) {
                  setState(() {
                    _isInLibrary = false;
                    _libraryStatus = null;
                  });
                }
                
                _showSuccessSnackbar('"${_book!.title}" алып тасталды');
              } catch (e) {
                _showErrorSnackbar('Қате: $e');
              }
            },
            child: const Text(
              'Алып тастау',
              style: TextStyle(color: Color(0xFFe63946)),
            ),
          ),
        ],
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFF43e97b),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFe63946),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _getLibraryStatusText() {
    switch (_libraryStatus) {
      case 'reading':
        return 'Оқып жатырмын';
      case 'finished':
        return 'Аяқталған';
      case 'want_to_read':
        return 'Оқығым келеді';
      default:
        return '';
    }
  }

  Color _getLibraryStatusColor() {
    switch (_libraryStatus) {
      case 'reading':
        return const Color(0xFF4facfe);
      case 'finished':
        return const Color(0xFF43e97b);
      case 'want_to_read':
        return const Color(0xFFfa709a);
      default:
        return Colors.grey;
    }
  }

  IconData _getLibraryStatusIcon() {
    switch (_libraryStatus) {
      case 'reading':
        return Icons.auto_stories_rounded;
      case 'finished':
        return Icons.check_circle_rounded;
      case 'want_to_read':
        return Icons.bookmark_rounded;
      default:
        return Icons.book_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: Color(0xFF1a1a2e),
                size: 20,
              ),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        actions: [
          if (_book != null && !_isLoading)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: IconButton(
                icon: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: _isAddingToLibrary
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF667eea),
                          ),
                        )
                      : Icon(
                          _isInLibrary ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
                          color: _isInLibrary ? const Color(0xFFfa709a) : const Color(0xFF1a1a2e),
                          size: 20,
                        ),
                ),
                onPressed: _isAddingToLibrary
                    ? null
                    : _isInLibrary
                        ? _removeFromLibrary
                        : _addToLibrary,
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const _LoadingWidget()
          : _book == null
              ? const _ErrorWidget()
              : CustomScrollView(
                  slivers: [
                    SliverAppBar(
                      expandedHeight: 280,
                      backgroundColor: Colors.transparent,
                      flexibleSpace: FlexibleSpaceBar(
                        background: _buildBookCover(),
                      ),
                    ),
                    SliverToBoxAdapter(
                      child: _buildBookDetails(),
                    ),
                  ],
                ),
    );
  }

  Widget _buildBookCover() {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                const Color(0xFF667eea).withOpacity(0.8),
                const Color(0xFF764ba2).withOpacity(0.8),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFFF8F9FA).withOpacity(0.9),
                  const Color(0xFFF8F9FA),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: 160,
            height: 220,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
                  ? Image.network(
                      _coverImageUrl!,
                      fit: BoxFit.cover,
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.auto_stories_rounded,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.auto_stories_rounded,
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                    )
                  : Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.auto_stories_rounded,
                          size: 60,
                          color: Colors.white,
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBookDetails() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 30),
          
          // Статус библиотеки
          if (_isInLibrary && _libraryStatus != null)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: _getLibraryStatusColor().withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: _getLibraryStatusColor().withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getLibraryStatusIcon(),
                    size: 20,
                    color: _getLibraryStatusColor(),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    _getLibraryStatusText(),
                    style: TextStyle(
                      fontSize: 14,
                      color: _getLibraryStatusColor(),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          
          // Название и автор
          Text(
            _book!.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a1a2e),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _book!.author,
            style: TextStyle(
              fontSize: 16,
              color: const Color(0xFF6c757d).withOpacity(0.9),
            ),
          ),
          const SizedBox(height: 20),
          
          // Жанр и метаданные
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _book!.genre,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              if (_book!.pages != null)
                Row(
                  children: [
                    Icon(
                      Icons.article_outlined,
                      size: 18,
                      color: const Color(0xFF6c757d).withOpacity(0.6),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${_book!.pages} бет',
                      style: TextStyle(
                        fontSize: 14,
                        color: const Color(0xFF6c757d).withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              const SizedBox(width: 16),
              Row(
                children: [
                  Icon(
                    Icons.language_outlined,
                    size: 18,
                    color: const Color(0xFF6c757d).withOpacity(0.6),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _book!.language.toUpperCase(),
                    style: TextStyle(
                      fontSize: 14,
                      color: const Color(0xFF6c757d).withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Рейтинг
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFffc107).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.star_rounded,
                      size: 16,
                      color: const Color(0xFFffc107),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      '4.8',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a1a2e),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '(1,234 бағалау)',
                style: TextStyle(
                  fontSize: 14,
                  color: const Color(0xFF6c757d).withOpacity(0.7),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          
          // Описание
          if (_book!.description != null) ...[
            const Text(
              'Сипаттама',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1a1a2e),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _book!.description!,
              style: TextStyle(
                fontSize: 15,
                color: const Color(0xFF6c757d).withOpacity(0.9),
                height: 1.6,
              ),
            ),
            const SizedBox(height: 28),
          ],
          
          // Прогресс чтения
          if (_lastPage > 0) ...[
            _buildReadingProgress(),
            const SizedBox(height: 24),
          ],
          
          // Основные кнопки действий
          _buildActionButtons(),
          const SizedBox(height: 24),
          
          // Информация о файле
          _buildFileInfo(),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildReadingProgress() {
    final progress = _book!.pages != null && _book!.pages! > 0
        ? _lastPage / _book!.pages!
        : 0.0;
        
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF4facfe).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.timeline_rounded,
                  size: 20,
                  color: const Color(0xFF4facfe),
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Оқу прогрессі',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1a1a2e),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Соңғы оқылған бет: $_lastPage',
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF6c757d),
            ),
          ),
          const SizedBox(height: 12),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: const Color(0xFFf0f2f5),
            color: const Color(0xFF4facfe),
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(progress * 100).toStringAsFixed(1)}% оқылды',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4facfe),
                ),
              ),
              if (_book!.pages != null)
                Text(
                  '$_lastPage / ${_book!.pages} бет',
                  style: TextStyle(
                    fontSize: 14,
                    color: const Color(0xFF6c757d).withOpacity(0.7),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        // Кнопка чтения
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF667eea).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => InternalPdfReaderScreen(
                    book: _book!,
                    initialPage: _lastPage > 0 ? _lastPage - 1 : 0,
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667eea),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 18),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _lastPage > 0 ? Icons.play_arrow_rounded : Icons.play_circle_fill_rounded,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Text(
                  _lastPage > 0 ? 'Оқуды жалғастыру' : 'Оқуға бастау',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        
        // Кнопка библиотеки
        ElevatedButton(
          onPressed: _isAddingToLibrary
              ? null
              : _isInLibrary
                  ? _removeFromLibrary
                  : _addToLibrary,
          style: ElevatedButton.styleFrom(
            backgroundColor: _isInLibrary 
                ? const Color(0xFFf8f9fa)
                : const Color(0xFFf0f2f5),
            foregroundColor: _isInLibrary 
                ? const Color(0xFFfa709a)
                : const Color(0xFF1a1a2e),
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: BorderSide(
                color: _isInLibrary 
                    ? const Color(0xFFfa709a).withOpacity(0.3)
                    : const Color(0xFFdee2e6),
              ),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_isAddingToLibrary)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF667eea),
                  ),
                )
              else
                Icon(
                  _isInLibrary 
                      ? Icons.bookmark_remove_rounded 
                      : Icons.bookmark_add_rounded,
                  size: 22,
                ),
              const SizedBox(width: 10),
              Text(
                _isAddingToLibrary
                    ? 'Қосылуда...'
                    : _isInLibrary
                        ? 'Кітапханадан алып тастау'
                        : 'Кітапханаға қосу',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFileInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 20,
                color: Color(0xFF667eea),
              ),
              SizedBox(width: 10),
              Text(
                'Файл туралы ақпарат',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1a1a2e),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            icon: Icons.picture_as_pdf_rounded,
            title: 'Формат',
            value: _book!.fileType?.toUpperCase() ?? 'PDF',
          ),
          const SizedBox(height: 12),
          if (_book!.fileName.isNotEmpty)
            Column(
              children: [
                _buildInfoRow(
                  icon: Icons.description_rounded,
                  title: 'Файл атауы',
                  value: _book!.fileName,
                ),
                const SizedBox(height: 12),
              ],
            ),
          _buildInfoRow(
            icon: Icons.calendar_today_rounded,
            title: 'Қосылған',
            value: _book!.formattedDate,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: const Color(0xFF6c757d).withOpacity(0.6),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: const Color(0xFF6c757d).withOpacity(0.7),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1a1a2e),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Кітап жүктелуде...',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF6c757d),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorWidget extends StatelessWidget {
  const _ErrorWidget();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFf8f9fa),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline_rounded,
              size: 60,
              color: const Color(0xFFe63946).withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Кітап табылмады',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a1a2e),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Бұл кітап қазір қолжетімді емес. Кейінірек қайта көріңіз.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: const Color(0xFF6c757d).withOpacity(0.8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667eea),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: const Text('Артқа қайту'),
          ),
        ],
      ),
    );
  }
}