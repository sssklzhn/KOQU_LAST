// // screens/library_screen.dart - исправленный
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/library_provider.dart';
// import '../providers/auth_provider.dart';
// import '../models/book.dart';
// import '../models/reading_progress.dart';
// import 'book_detail_screen.dart';
// import '../screens/internal_pdf_reader.dart';

// class LibraryScreen extends StatefulWidget {
//   const LibraryScreen({Key? key}) : super(key: key);

//   @override
//   State<LibraryScreen> createState() => _LibraryScreenState();
// }

// class _LibraryScreenState extends State<LibraryScreen> 
//     with SingleTickerProviderStateMixin {
  
//   late TabController _tabController;
//   final List<String> _tabTitles = [
//     'Оқып жатырмын',
//     'Аяқталған',
//     'Оқығым келеді'
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 3, vsync: this);
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       _loadLibrary();
//     });
//   }

//   Future<void> _loadLibrary() async {
//     final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
//     // Проверяем авторизацию
//     if (authProvider.user == null) {
//       return;
//     }
    
//     final libraryProvider = Provider.of<LibraryProvider>(context, listen: false);
    
//     // Если библиотека уже загружена, просто обновляем
//     if (libraryProvider.isInitialized) {
//       await libraryProvider.refreshLibrary();
//     } else {
//       await libraryProvider.loadUserLibrary();
//     }
//   }

//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF2D3250),
//         title: const Text('Менің кітапханам'),
//         centerTitle: true,
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: () async {
//               await _loadLibrary();
//               if (mounted) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   const SnackBar(
//                     content: Text('Кітапхана жаңартылды'),
//                     duration: Duration(seconds: 1),
//                   ),
//                 );
//               }
//             },
//             tooltip: 'Жаңарту',
//           ),
//         ],
//         bottom: TabBar(
//           controller: _tabController,
//           indicatorColor: Colors.white,
//           labelColor: Colors.white,
//           unselectedLabelColor: Colors.white70,
//           tabs: _tabTitles.map((title) => Tab(text: title)).toList(),
//         ),
//       ),
//       body: Consumer<LibraryProvider>(
//         builder: (context, libraryProvider, child) {
//           // Проверяем авторизацию
//           final authProvider = Provider.of<AuthProvider>(context, listen: false);
//           if (authProvider.user == null) {
//             return _buildNotAuthenticated();
//           }
          
//           if (libraryProvider.isLoading && !libraryProvider.isInitialized) {
//             return const Center(
//               child: CircularProgressIndicator(),
//             );
//           }

//           if (libraryProvider.errorMessage != null) {
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(
//                     Icons.error_outline,
//                     size: 64,
//                     color: Colors.red,
//                   ),
//                   const SizedBox(height: 16),
//                   Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: Text(
//                       'Қате: ${libraryProvider.errorMessage}',
//                       style: const TextStyle(
//                         color: Color(0xFF424769),
//                         fontSize: 16,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   ElevatedButton(
//                     onPressed: () => _loadLibrary(),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF2D3250),
//                     ),
//                     child: const Text('Қайта жүктеу'),
//                   ),
//                 ],
//               ),
//             );
//           }

//           if (!libraryProvider.isInitialized) {
//             return const Center(
//               child: CircularProgressIndicator(),
//             );
//           }

//           return TabBarView(
//             controller: _tabController,
//             children: [
//               _buildCurrentlyReadingTab(libraryProvider),
//               _buildFinishedTab(libraryProvider),
//               _buildWantToReadTab(libraryProvider),
//             ],
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildNotAuthenticated() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           const Icon(
//             Icons.library_books,
//             size: 80,
//             color: Color(0xFF7077A1),
//           ),
//           const SizedBox(height: 20),
//           const Text(
//             'Кітапханаға кіру керек',
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF2D3250),
//             ),
//           ),
//           const SizedBox(height: 10),
//           const Padding(
//             padding: EdgeInsets.symmetric(horizontal: 40),
//             child: Text(
//               'Кітапханаңызды көру үшін жүйеге кіріңіз',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: Color(0xFF7077A1),
//               ),
//             ),
//           ),
//           const SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: () {
//               // Навигация к экрану входа
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF2D3250),
//             ),
//             child: const Text('Жүйеге кіру'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCurrentlyReadingTab(LibraryProvider libraryProvider) {
//     final books = libraryProvider.currentlyReadingBooks;
    
//     if (books.isEmpty) {
//       return _buildEmptyState(
//         icon: Icons.menu_book,
//         title: 'Оқып жатқан кітаптар жоқ',
//         subtitle: 'Кітаптар тізімінен оқуды бастаңыз немесе "Оқығым келеді" қосыңыз',
//         actionText: 'Кітаптар тізіміне өту',
//         onAction: () {
//           // Навигация к списку книг
//         },
//       );
//     }

//     return RefreshIndicator(
//       onRefresh: () => libraryProvider.refreshLibrary(),
//       child: ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: books.length,
//         itemBuilder: (context, index) {
//           final book = books[index];
//           final progress = libraryProvider.getProgressForBook(book.id);
//           return _buildBookCard(book, progress, libraryProvider);
//         },
//       ),
//     );
//   }

//   Widget _buildFinishedTab(LibraryProvider libraryProvider) {
//     final books = libraryProvider.finishedBooks;
    
//     if (books.isEmpty) {
//       return _buildEmptyState(
//         icon: Icons.check_circle,
//         title: 'Аяқталған кітаптар жоқ',
//         subtitle: 'Кітаптарды оқып аяқтаңыз',
//         actionText: null,
//         onAction: null,
//       );
//     }

//     return RefreshIndicator(
//       onRefresh: () => libraryProvider.refreshLibrary(),
//       child: ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: books.length,
//         itemBuilder: (context, index) {
//           final book = books[index];
//           final progress = libraryProvider.getProgressForBook(book.id);
//           return _buildBookCard(book, progress, libraryProvider);
//         },
//       ),
//     );
//   }

//   Widget _buildWantToReadTab(LibraryProvider libraryProvider) {
//     final books = libraryProvider.wantToReadBooks;
    
//     if (books.isEmpty) {
//       return _buildEmptyState(
//         icon: Icons.bookmark_add,
//         title: 'Оқығым келеді кітаптар жоқ',
//         subtitle: 'Кітаптар тізімінен қосыңыз',
//         actionText: 'Кітаптар тізіміне өту',
//         onAction: () {
//           // Навигация к списку книг
//         },
//       );
//     }

//     return RefreshIndicator(
//       onRefresh: () => libraryProvider.refreshLibrary(),
//       child: ListView.builder(
//         padding: const EdgeInsets.all(16),
//         itemCount: books.length,
//         itemBuilder: (context, index) {
//           final book = books[index];
//           return _buildWantToReadCard(book, libraryProvider);
//         },
//       ),
//     );
//   }

//   Widget _buildBookCard(
//     Book book, 
//     ReadingProgress? progress,
//     LibraryProvider libraryProvider,
//   ) {
//     final isFinished = progress?.isFinished ?? false;
//     final currentPage = progress?.lastPage ?? 0;
//     final totalPages = progress?.totalPages ?? (book.pages ?? 1);
//     final progressPercentage = (totalPages > 0 ? currentPage / totalPages : 0.0).toDouble();

//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: () {
//           _openBookDetail(book);
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Обложка книги
//               Container(
//                 width: 80,
//                 height: 120,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(8),
//                   color: const Color(0xFF424769).withOpacity(0.1),
//                 ),
//                 child: FutureBuilder<String>(
//                   future: book.getCoverImageUrl(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return _buildBookIcon();
//                     }
                    
//                     if (snapshot.hasData && snapshot.data!.isNotEmpty) {
//                       return ClipRRect(
//                         borderRadius: BorderRadius.circular(8),
//                         child: Image.network(
//                           snapshot.data!,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return _buildBookIcon();
//                           },
//                           loadingBuilder: (context, child, loadingProgress) {
//                             if (loadingProgress == null) return child;
//                             return _buildBookIcon();
//                           },
//                         ),
//                       );
//                     }
//                     return _buildBookIcon();
//                   },
//                 ),
//               ),
              
//               const SizedBox(width: 12),
              
//               // Информация о книге и прогрессе
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Заголовок и автор
//                     Text(
//                       book.title,
//                       style: const TextStyle(
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF2D3250),
//                       ),
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                     ),
                    
//                     const SizedBox(height: 4),
                    
//                     Text(
//                       book.author,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: Color(0xFF7077A1),
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
                    
//                     const SizedBox(height: 8),
                    
//                     // Жанр
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 8,
//                         vertical: 4,
//                       ),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF424769).withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(6),
//                       ),
//                       child: Text(
//                         book.genre,
//                         style: const TextStyle(
//                           fontSize: 12,
//                           color: Color(0xFF424769),
//                         ),
//                       ),
//                     ),
                    
//                     const SizedBox(height: 12),
                    
//                     // Прогресс - ИСПРАВЛЕННЫЙ УЧАСТОК
//                     if (progress != null) ...[
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // Индикатор прогресса
//                           LinearProgressIndicator(
//                             value: progressPercentage,
//                             backgroundColor: const Color(0xFF424769).withOpacity(0.2),
//                             color: isFinished 
//                               ? Colors.green 
//                               : progressPercentage > 0.9
//                                 ? Colors.orange
//                                 : Colors.blue,
//                             minHeight: 6,
//                             borderRadius: BorderRadius.circular(3),
//                           ),
                          
//                           const SizedBox(height: 4),
                          
//                           // Информация о страницах
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text(
//                                 '$currentPage / $totalPages бет',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w500,
//                                   color: isFinished 
//                                     ? Colors.green 
//                                     : progressPercentage > 0.9
//                                       ? Colors.orange
//                                       : Colors.blue,
//                                 ),
//                               ),
                              
//                               if (progress.lastReadAt != null)
//                                 Text(
//                                   _formatLastRead(progress.lastReadAt!),
//                                   style: const TextStyle(
//                                     fontSize: 11,
//                                     color: Color(0xFF7077A1),
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                     ],
                    
//                     // Кнопки действий
//                     Row(
//                       children: [
//                         Expanded(
//                           child: ElevatedButton(
//                             onPressed: () {
//                               _openBookReader(book, currentPage);
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF2D3250),
//                               minimumSize: const Size(double.infinity, 36),
//                               padding: const EdgeInsets.symmetric(horizontal: 8),
//                             ),
//                             child: Text(
//                               isFinished ? 'Қайта оқу' : 'Оқуды жалғастыру',
//                               style: const TextStyle(fontSize: 12),
//                             ),
//                           ),
//                         ),
                        
//                         const SizedBox(width: 8),
                        
//                         PopupMenuButton<String>(
//                           icon: const Icon(Icons.more_vert, size: 20),
//                           onSelected: (value) {
//                             _handleBookAction(value, book, libraryProvider);
//                           },
//                           itemBuilder: (context) => [
//                             const PopupMenuItem(
//                               value: 'remove',
//                               child: Text('Кітапханадан алып тастау'),
//                             ),
//                             if (isFinished)
//                               const PopupMenuItem(
//                                 value: 'mark_unread',
//                                 child: Text('Қайта оқу деп белгілеу'),
//                               )
//                             else if (currentPage > 0 && !isFinished)
//                               const PopupMenuItem(
//                                 value: 'mark_finished',
//                                 child: Text('Аяқталды деп белгілеу'),
//                               ),
//                           ],
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildWantToReadCard(Book book, LibraryProvider libraryProvider) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 12),
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: () {
//           _openBookDetail(book);
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(12),
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               // Обложка книги
//               Container(
//                 width: 70,
//                 height: 100,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(6),
//                   color: const Color(0xFF424769).withOpacity(0.1),
//                 ),
//                 child: FutureBuilder<String>(
//                   future: book.getCoverImageUrl(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return _buildBookIcon();
//                     }
                    
//                     if (snapshot.hasData && snapshot.data!.isNotEmpty) {
//                       return ClipRRect(
//                         borderRadius: BorderRadius.circular(6),
//                         child: Image.network(
//                           snapshot.data!,
//                           fit: BoxFit.cover,
//                           errorBuilder: (context, error, stackTrace) {
//                             return _buildBookIcon();
//                           },
//                           loadingBuilder: (context, child, loadingProgress) {
//                             if (loadingProgress == null) return child;
//                             return _buildBookIcon();
//                           },
//                         ),
//                       );
//                     }
//                     return _buildBookIcon();
//                   },
//                 ),
//               ),
              
//               const SizedBox(width: 12),
              
//               // Информация о книге
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       book.title,
//                       style: const TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF2D3250),
//                       ),
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                     ),
                    
//                     const SizedBox(height: 4),
                    
//                     Text(
//                       book.author,
//                       style: const TextStyle(
//                         fontSize: 13,
//                         color: Color(0xFF7077A1),
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
                    
//                     const SizedBox(height: 8),
                    
//                     // Жанр
//                     Container(
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 6,
//                         vertical: 2,
//                       ),
//                       decoration: BoxDecoration(
//                         color: const Color(0xFF424769).withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       child: Text(
//                         book.genre,
//                         style: const TextStyle(
//                           fontSize: 11,
//                           color: Color(0xFF424769),
//                         ),
//                       ),
//                     ),
                    
//                     const SizedBox(height: 12),
                    
//                     // Кнопки
//                     Row(
//                       children: [
//                         Expanded(
//                           child: ElevatedButton(
//                             onPressed: () {
//                               _openBookReader(book, 0);
//                             },
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color(0xFF2D3250),
//                               minimumSize: const Size(double.infinity, 32),
//                               padding: const EdgeInsets.symmetric(horizontal: 8),
//                             ),
//                             child: const Text(
//                               'Оқуды бастау',
//                               style: TextStyle(fontSize: 12),
//                             ),
//                           ),
//                         ),
                        
//                         const SizedBox(width: 8),
                        
//                         IconButton(
//                           icon: const Icon(Icons.close, size: 18),
//                           onPressed: () {
//                             _showRemoveConfirmation(book, libraryProvider);
//                           },
//                           color: const Color(0xFF7077A1),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildBookIcon() {
//     return const Center(
//       child: Icon(
//         Icons.book,
//         size: 40,
//         color: Color(0xFF7077A1),
//       ),
//     );
//   }

//   Widget _buildEmptyState({
//     required IconData icon,
//     required String title,
//     required String subtitle,
//     required String? actionText,
//     required VoidCallback? onAction,
//   }) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             icon,
//             size: 64,
//             color: const Color(0xFF7077A1),
//           ),
//           const SizedBox(height: 16),
//           Text(
//             title,
//             style: const TextStyle(
//               fontSize: 18,
//               color: Color(0xFF424769),
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 40),
//             child: Text(
//               subtitle,
//               style: const TextStyle(
//                 color: Color(0xFF7077A1),
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ),
//           if (actionText != null && onAction != null) ...[
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: onAction,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF2D3250),
//               ),
//               child: Text(actionText),
//             ),
//           ],
//         ],
//       ),
//     );
//   }

//   void _openBookDetail(Book book) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => BookDetailScreen(bookId: book.id),
//       ),
//     );
//   }

//   void _openBookReader(Book book, int initialPage) async {
//     final result = await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => InternalPdfReaderScreen(
//           book: book,
//           initialPage: initialPage,
//         ),
//       ),
//     );
    
//     // Обновляем библиотеку после чтения
//     if (result != null && mounted) {
//       final libraryProvider = context.read<LibraryProvider>();
//       await libraryProvider.refreshLibrary();
//     }
//   }

//   void _handleBookAction(
//     String action, 
//     Book book, 
//     LibraryProvider libraryProvider,
//   ) async {
//     switch (action) {
//       case 'remove':
//         _showRemoveConfirmation(book, libraryProvider);
//         break;
        
//       case 'mark_finished':
//         await libraryProvider.markAsFinished(book.id, book.pages ?? 100);
//         break;
        
//       case 'mark_unread':
//         await libraryProvider.markAsUnread(book.id);
//         break;
//     }
//   }

//   void _showRemoveConfirmation(Book book, LibraryProvider libraryProvider) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Кітапты алып тастау'),
//         content: Text(
//           '"${book.title}" кітабын кітапханадан алып тастағыңыз келе ме?',
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Болдырмау'),
//           ),
//           TextButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               await libraryProvider.removeFromLibrary(book.id);
              
//               if (mounted) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text('"${book.title}" алып тасталды'),
//                     backgroundColor: Colors.green,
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

//   String _formatLastRead(DateTime date) {
//     final now = DateTime.now();
//     final difference = now.difference(date);

//     if (difference.inSeconds < 60) {
//       return 'Жаңа';
//     } else if (difference.inMinutes < 60) {
//       return '${difference.inMinutes} мин бұрын';
//     } else if (difference.inHours < 24) {
//       return '${difference.inHours} сағ бұрын';
//     } else if (difference.inDays == 1) {
//       return 'Кеше';
//     } else if (difference.inDays < 7) {
//       return '${difference.inDays} күн бұрын';
//     } else if (difference.inDays < 30) {
//       final weeks = (difference.inDays / 7).floor();
//       return '$weeks апта бұрын';
//     } else {
//       final months = (difference.inDays / 30).floor();
//       return '$months ай бұрын';
//     }
//   }
// }
// screens/library_screen.dart - исправленный
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/library_provider.dart';
import '../providers/auth_provider.dart';
import '../models/book.dart';
import '../models/reading_progress.dart';
import 'book_detail_screen.dart';
import '../screens/internal_pdf_reader.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({Key? key}) : super(key: key);

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> 
    with SingleTickerProviderStateMixin {
  
  late TabController _tabController;
  final List<String> _tabTitles = [
    'Оқып жатырмын',
    'Аяқталған',
    'Оқығым келеді'
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLibrary();
    });
  }

  Future<void> _loadLibrary() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    
    if (authProvider.user == null) {
      return;
    }
    
    final libraryProvider = Provider.of<LibraryProvider>(context, listen: false);
    
    if (libraryProvider.isInitialized) {
      await libraryProvider.refreshLibrary();
    } else {
      await libraryProvider.loadUserLibrary();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverAppBar(
              backgroundColor: Colors.white,
              elevation: 1,
              pinned: true,
              floating: true,
              title: const Text(
                'Менің кітапханам',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1a1a2e),
                ),
              ),
              centerTitle: true,
              actions: [
                IconButton(
                  icon: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFf0f2f5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.refresh_rounded,
                      color: Color(0xFF6c757d),
                      size: 20,
                    ),
                  ),
                  onPressed: () async {
                    await _loadLibrary();
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: const Text('Кітапхана жаңартылды'),
                          backgroundColor: const Color(0xFF43e97b),
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    }
                  },
                  tooltip: 'Жаңарту',
                ),
              ],
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(60),
                child: Container(
                  color: Colors.white,
                  child: TabBar(
                    controller: _tabController,
                    indicatorColor: const Color(0xFF667eea),
                    indicatorWeight: 3,
                    indicatorPadding: const EdgeInsets.symmetric(horizontal: 16),
                    labelColor: const Color(0xFF1a1a2e),
                    unselectedLabelColor: const Color(0xFF6c757d),
                    labelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    unselectedLabelStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.normal,
                    ),
                    tabs: _tabTitles.map((title) => Tab(text: title)).toList(),
                  ),
                ),
              ),
            ),
          ];
        },
        body: Consumer<LibraryProvider>(
          builder: (context, libraryProvider, child) {
            final authProvider = Provider.of<AuthProvider>(context, listen: false);
            
            if (authProvider.user == null) {
              return _buildNotAuthenticated();
            }
            
            if (libraryProvider.isLoading && !libraryProvider.isInitialized) {
              return const _LoadingWidget();
            }

            if (libraryProvider.errorMessage != null) {
              return _buildErrorView(libraryProvider);
            }

            if (!libraryProvider.isInitialized) {
              return const _LoadingWidget();
            }

            return TabBarView(
              controller: _tabController,
              children: [
                _buildCurrentlyReadingTab(libraryProvider),
                _buildFinishedTab(libraryProvider),
                _buildWantToReadTab(libraryProvider),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildNotAuthenticated() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFf0f2f5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.library_books_rounded,
                size: 60,
                color: Color(0xFF6c757d),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Кітапханаға кіру керек',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1a1a2e),
              ),
            ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Кітапханаңызды көру үшін жүйеге кіріңіз',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Color(0xFF6c757d),
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () {
                // Navigation to login screen
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667eea),
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              child: const Text(
                'Жүйеге кіру',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(LibraryProvider libraryProvider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: const Color(0xFFf0f2f5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 60,
                color: const Color(0xFFe63946).withOpacity(0.8),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Жүктеу қатесі',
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
                'Қате: ${libraryProvider.errorMessage}',
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF6c757d),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => _loadLibrary(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667eea),
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Қайта жүктеу'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentlyReadingTab(LibraryProvider libraryProvider) {
    final books = libraryProvider.currentlyReadingBooks;
    
    if (books.isEmpty) {
      return _buildEmptyState(
        icon: Icons.auto_stories_rounded,
        title: 'Оқып жатқан кітаптар жоқ',
        subtitle: 'Кітаптар тізімінен оқуды бастаңыз немесе "Оқығым келеді" қосыңыз',
        actionText: 'Кітаптар тізіміне өту',
        onAction: () {
          // Navigation to books list
        },
      );
    }

    return RefreshIndicator(
      backgroundColor: Colors.white,
      color: const Color(0xFF667eea),
      onRefresh: () => libraryProvider.refreshLibrary(),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Барлығы ${books.length} кітап',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6c757d),
                    ),
                  ),
                  if (books.isNotEmpty)
                    Text(
                      'Жалпы прогресс: ${_calculateTotalProgress(libraryProvider.currentlyReadingBooks, libraryProvider)}%',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF667eea),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final book = books[index];
                final progress = libraryProvider.getProgressForBook(book.id);
                return _buildBookCard(book, progress, libraryProvider);
              },
              childCount: books.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinishedTab(LibraryProvider libraryProvider) {
    final books = libraryProvider.finishedBooks;
    
    if (books.isEmpty) {
      return _buildEmptyState(
        icon: Icons.check_circle_rounded,
        title: 'Аяқталған кітаптар жоқ',
        subtitle: 'Кітаптарды оқып аяқтаңыз',
        actionText: null,
        onAction: null,
      );
    }

    return RefreshIndicator(
      backgroundColor: Colors.white,
      color: const Color(0xFF667eea),
      onRefresh: () => libraryProvider.refreshLibrary(),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Барлығы ${books.length} кітап',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6c757d),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final book = books[index];
                final progress = libraryProvider.getProgressForBook(book.id);
                return _buildBookCard(book, progress, libraryProvider);
              },
              childCount: books.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWantToReadTab(LibraryProvider libraryProvider) {
    final books = libraryProvider.wantToReadBooks;
    
    if (books.isEmpty) {
      return _buildEmptyState(
        icon: Icons.bookmark_add_rounded,
        title: 'Оқығым келеді кітаптар жоқ',
        subtitle: 'Кітаптар тізімінен қосыңыз',
        actionText: 'Кітаптар тізіміне өту',
        onAction: () {
          // Navigation to books list
        },
      );
    }

    return RefreshIndicator(
      backgroundColor: Colors.white,
      color: const Color(0xFF667eea),
      onRefresh: () => libraryProvider.refreshLibrary(),
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            sliver: SliverToBoxAdapter(
              child: Text(
                'Барлығы ${books.length} кітап',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6c757d),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final book = books[index];
                return _buildWantToReadCard(book, libraryProvider);
              },
              childCount: books.length,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookCard(
    Book book, 
    ReadingProgress? progress,
    LibraryProvider libraryProvider,
  ) {
    final isFinished = progress?.isFinished ?? false;
    final currentPage = progress?.lastPage ?? 0;
    final totalPages = progress?.totalPages ?? (book.pages ?? 1);
    final progressPercentage = (totalPages > 0 ? currentPage / totalPages : 0.0).toDouble();
    final daysAgo = progress?.lastReadAt != null 
        ? _calculateDaysAgo(progress!.lastReadAt!)
        : null;

    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openBookDetail(book),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Обложка книги
                Container(
                  width: 80,
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: const Color(0xFFf0f2f5),
                  ),
                  child: FutureBuilder<String>(
                    future: book.getCoverImageUrl(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: _BookIcon());
                      }
                      
                      if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            snapshot.data!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(child: _BookIcon());
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(child: _BookIcon());
                            },
                          ),
                        );
                      }
                      return const Center(child: _BookIcon());
                    },
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Информация о книге и прогрессе
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Заголовок и автор
                      Text(
                        book.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1a1a2e),
                          height: 1.3,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Text(
                        book.author,
                        style: TextStyle(
                          fontSize: 14,
                          color: const Color(0xFF6c757d).withOpacity(0.9),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Жанр
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFf0f2f5),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          book.genre,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6c757d),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Прогресс
                      if (progress != null) ...[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Прогресс бар с информацией
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Прогресс',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: const Color(0xFF6c757d).withOpacity(0.7),
                                            ),
                                          ),
                                          Text(
                                            '${(progressPercentage * 100).toStringAsFixed(1)}%',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: isFinished 
                                                ? const Color(0xFF43e97b)
                                                : const Color(0xFF667eea),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      LinearProgressIndicator(
                                        value: progressPercentage,
                                        backgroundColor: const Color(0xFFf0f2f5),
                                        color: isFinished 
                                          ? const Color(0xFF43e97b)
                                          : const Color(0xFF667eea),
                                        minHeight: 6,
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            '$currentPage / $totalPages бет',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: const Color(0xFF6c757d).withOpacity(0.7),
                                            ),
                                          ),
                                          if (daysAgo != null)
                                            Text(
                                              daysAgo,
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: const Color(0xFF6c757d).withOpacity(0.7),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Статус иконка
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: isFinished 
                                      ? const Color(0xFF43e97b).withOpacity(0.1)
                                      : const Color(0xFF667eea).withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isFinished ? Icons.check_circle_rounded : Icons.auto_stories_rounded,
                                    size: 18,
                                    color: isFinished 
                                      ? const Color(0xFF43e97b)
                                      : const Color(0xFF667eea),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],
                      
                      // Кнопки действий
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () => _openBookReader(book, currentPage),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF667eea),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(double.infinity, 40),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                elevation: 0,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    isFinished ? Icons.replay_rounded : Icons.play_arrow_rounded,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    isFinished ? 'Қайта оқу' : 'Оқуды жалғастыру',
                                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(width: 8),
                          
                          PopupMenuButton<String>(
                            icon: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFf0f2f5),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.more_vert_rounded,
                                size: 18,
                                color: Color(0xFF6c757d),
                              ),
                            ),
                            onSelected: (value) => _handleBookAction(value, book, libraryProvider),
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'remove',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Кітапханадан алып тастау'),
                                  ],
                                ),
                              ),
                              if (isFinished)
                                const PopupMenuItem(
                                  value: 'mark_unread',
                                  child: Row(
                                    children: [
                                      Icon(Icons.restart_alt_rounded, size: 18, color: Color(0xFF667eea)),
                                      SizedBox(width: 8),
                                      Text('Қайта оқу деп белгілеу'),
                                    ],
                                  ),
                                )
                              else if (currentPage > 0 && !isFinished)
                                const PopupMenuItem(
                                  value: 'mark_finished',
                                  child: Row(
                                    children: [
                                      Icon(Icons.check_circle_outline_rounded, size: 18, color: Color(0xFF43e97b)),
                                      SizedBox(width: 8),
                                      Text('Аяқталды деп белгілеу'),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWantToReadCard(Book book, LibraryProvider libraryProvider) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _openBookDetail(book),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Обложка книги
                Container(
                  width: 70,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: const Color(0xFFf0f2f5),
                  ),
                  child: FutureBuilder<String>(
                    future: book.getCoverImageUrl(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: _BookIcon());
                      }
                      
                      if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                        return ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            snapshot.data!,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(child: _BookIcon());
                            },
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return const Center(child: _BookIcon());
                            },
                          ),
                        );
                      }
                      return const Center(child: _BookIcon());
                    },
                  ),
                ),
                
                const SizedBox(width: 16),
                
                // Информация о книге
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1a1a2e),
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 4),
                      
                      Text(
                        book.author,
                        style: TextStyle(
                          fontSize: 13,
                          color: const Color(0xFF6c757d).withOpacity(0.9),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      const SizedBox(height: 12),
                      
                      // Жанр
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFf0f2f5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          book.genre,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6c757d),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Кнопки
                Column(
                  children: [
                    ElevatedButton(
                      onPressed: () => _openBookReader(book, 0),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF667eea),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(100, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_arrow_rounded, size: 14),
                          SizedBox(width: 4),
                          Text(
                            'Оқу',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    IconButton(
                      icon: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFf0f2f5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: Colors.red,
                        ),
                      ),
                      onPressed: () => _showRemoveConfirmation(book, libraryProvider),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String? actionText,
    required VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFf0f2f5),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 50,
                color: const Color(0xFF6c757d),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1a1a2e),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF6c757d),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF667eea),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(200, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                ),
                child: Text(actionText),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _calculateDaysAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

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

  double _calculateTotalProgress(List<Book> books, LibraryProvider libraryProvider) {
    if (books.isEmpty) return 0;
    
    double totalProgress = 0;
    int count = 0;
    
    for (final book in books) {
      final progress = libraryProvider.getProgressForBook(book.id);
      if (progress != null) {
        final totalPages = progress.totalPages;
        final currentPage = progress.lastPage;
        if (totalPages > 0) {
          totalProgress += (currentPage / totalPages) * 100;
          count++;
        }
      }
    }
    
    return count > 0 ? totalProgress / count : 0;
  }

  void _openBookDetail(Book book) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookDetailScreen(bookId: book.id),
      ),
    );
  }

  Future<void> _openBookReader(Book book, int initialPage) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => InternalPdfReaderScreen(
          book: book,
          initialPage: initialPage,
        ),
      ),
    );
    
    if (result != null && mounted) {
      final libraryProvider = context.read<LibraryProvider>();
      await libraryProvider.refreshLibrary();
    }
  }

  void _handleBookAction(
    String action, 
    Book book, 
    LibraryProvider libraryProvider,
  ) async {
    switch (action) {
      case 'remove':
        _showRemoveConfirmation(book, libraryProvider);
        break;
        
      case 'mark_finished':
        await libraryProvider.markAsFinished(book.id, book.pages ?? 100);
        break;
        
      case 'mark_unread':
        await libraryProvider.markAsUnread(book.id);
        break;
    }
  }

  void _showRemoveConfirmation(Book book, LibraryProvider libraryProvider) {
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
          '"${book.title}" кітабын кітапханадан алып тастағыңыз келе ме?',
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
              await libraryProvider.removeFromLibrary(book.id);
              
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('"${book.title}" алып тасталды'),
                    backgroundColor: const Color(0xFF43e97b),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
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
              Icons.library_books_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Кітапхана жүктелуде...',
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

class _BookIcon extends StatelessWidget {
  const _BookIcon();

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.auto_stories_rounded,
      size: 30,
      color: const Color(0xFF6c757d).withOpacity(0.3),
    );
  }
}