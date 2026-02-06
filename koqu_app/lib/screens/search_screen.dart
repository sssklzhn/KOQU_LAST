// // screens/search_screen.dart - полный обновленный файл
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/book_provider.dart';
// import '../providers/library_provider.dart'; // Добавляем импорт
// import 'book_detail_screen.dart';
// import '../models/book.dart';

// class SearchScreen extends StatefulWidget {
//   const SearchScreen({super.key});

//   @override
//   _SearchScreenState createState() => _SearchScreenState();
// }

// class _SearchScreenState extends State<SearchScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   final FocusNode _searchFocusNode = FocusNode();

//   @override
//   void initState() {
//     super.initState();
//     _searchFocusNode.requestFocus();
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _searchFocusNode.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final bookProvider = Provider.of<BookProvider>(context);

//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF2D3250),
//         title: TextField(
//           controller: _searchController,
//           focusNode: _searchFocusNode,
//           autofocus: true,
//           style: const TextStyle(color: Colors.white),
//           decoration: InputDecoration(
//             hintText: 'Кітап іздеу...',
//             hintStyle: const TextStyle(color: Colors.white70),
//             border: InputBorder.none,
//             suffixIcon: IconButton(
//               icon: const Icon(Icons.close, color: Colors.white),
//               onPressed: () {
//                 _searchController.clear();
//                 bookProvider.clearBooks();
//               },
//             ),
//           ),
//           onChanged: (value) {
//             if (value.length >= 2) {
//               bookProvider.loadBooks(search: value);
//             } else {
//               bookProvider.clearBooks();
//             }
//           },
//         ),
//       ),
//       body: bookProvider.isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : bookProvider.books.isEmpty
//               ? const Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.search,
//                         size: 64,
//                         color: Color(0xFF7077A1),
//                       ),
//                       SizedBox(height: 16),
//                       Text(
//                         'Кітап іздеңіз',
//                         style: TextStyle(
//                           fontSize: 18,
//                           color: Color(0xFF424769),
//                         ),
//                       ),
//                     ],
//                   ),
//                 )
//               : ListView.builder(
//                   padding: const EdgeInsets.all(16),
//                   itemCount: bookProvider.books.length,
//                   itemBuilder: (context, index) {
//                     final book = bookProvider.books[index];
//                     return FutureBuilder<String>(
//                       future: book.getCoverImageUrl(),
//                       builder: (context, snapshot) {
//                         return Card(
//                           margin: const EdgeInsets.only(bottom: 12),
//                           elevation: 2,
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           child: InkWell(
//                             borderRadius: BorderRadius.circular(12),
//                             onTap: () {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => BookDetailScreen(bookId: book.id),
//                                 ),
//                               );
//                             },
//                             child: Padding(
//                               padding: const EdgeInsets.all(12),
//                               child: Row(
//                                 children: [
//                                   // Обложка книги
//                                   Container(
//                                     width: 60,
//                                     height: 90,
//                                     decoration: BoxDecoration(
//                                       borderRadius: BorderRadius.circular(6),
//                                       color: const Color(0xFF424769).withOpacity(0.1),
//                                     ),
//                                     child: snapshot.hasData && snapshot.data!.isNotEmpty
//                                         ? ClipRRect(
//                                             borderRadius: BorderRadius.circular(6),
//                                             child: Image.network(
//                                               snapshot.data!,
//                                               fit: BoxFit.cover,
//                                               errorBuilder: (context, error, stackTrace) {
//                                                 return const Icon(
//                                                   Icons.book,
//                                                   color: Color(0xFF7077A1),
//                                                 );
//                                               },
//                                             ),
//                                           )
//                                         : const Icon(
//                                             Icons.book,
//                                             color: Color(0xFF7077A1),
//                                           ),
//                                   ),
                                  
//                                   const SizedBox(width: 12),
                                  
//                                   // Информация о книге
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           book.title,
//                                           style: const TextStyle(
//                                             fontWeight: FontWeight.bold,
//                                             fontSize: 16,
//                                             color: Color(0xFF2D3250),
//                                           ),
//                                           maxLines: 2,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
                                        
//                                         const SizedBox(height: 4),
                                        
//                                         Text(
//                                           book.author,
//                                           style: const TextStyle(
//                                             fontSize: 14,
//                                             color: Color(0xFF7077A1),
//                                           ),
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
                                        
//                                         const SizedBox(height: 8),
                                        
//                                         Container(
//                                           padding: const EdgeInsets.symmetric(
//                                             horizontal: 8,
//                                             vertical: 4,
//                                           ),
//                                           decoration: BoxDecoration(
//                                             color: const Color(0xFF424769).withOpacity(0.1),
//                                             borderRadius: BorderRadius.circular(6),
//                                           ),
//                                           child: Text(
//                                             book.genre,
//                                             style: const TextStyle(
//                                               fontSize: 12,
//                                               color: Color(0xFF424769),
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
                                  
//                                   // Кнопка библиотеки
//                                   Consumer<LibraryProvider>(
//                                     builder: (context, libraryProvider, child) {
//                                       final isInLibrary = libraryProvider.hasBookInLibrary(book.id);
                                      
//                                       return IconButton(
//                                         icon: Icon(
//                                           isInLibrary ? Icons.bookmark : Icons.bookmark_border,
//                                           color: isInLibrary ? Colors.orange : const Color(0xFF7077A1),
//                                         ),
//                                         onPressed: () async {
//                                           if (isInLibrary) {
//                                             // Удалить из библиотеки
//                                             await _showRemoveConfirmation(book, libraryProvider);
//                                           } else {
//                                             // Добавить в библиотеку
//                                             await _addToLibrary(book, libraryProvider);
//                                           }
//                                         },
//                                         tooltip: isInLibrary 
//                                             ? 'Кітапханадан алып тастау'
//                                             : 'Кітапханаға қосу',
//                                       );
//                                     },
//                                   ),
                                  
//                                   // Стрелка для перехода к деталям
//                                   const Icon(
//                                     Icons.chevron_right,
//                                     color: Color(0xFF7077A1),
//                                     size: 20,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                         );
//                       },
//                     );
//                   },
//                 ),
//     );
//   }

//   Future<void> _addToLibrary(Book book, LibraryProvider libraryProvider) async {
//     try {
//       await libraryProvider.addToWantToRead(book);
      
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('"${book.title}" кітапханаға қосылды'),
//           backgroundColor: Colors.green,
//           duration: const Duration(seconds: 2),
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Қате: $e'),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }

//   Future<void> _showRemoveConfirmation(Book book, LibraryProvider libraryProvider) async {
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
              
//               ScaffoldMessenger.of(context).showSnackBar(
//                 SnackBar(
//                   content: Text('"${book.title}" алып тасталды'),
//                   backgroundColor: Colors.green,
//                 ),
//               );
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
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/book_provider.dart';
import '../providers/library_provider.dart';
import 'book_detail_screen.dart';
import '../models/book.dart';
import 'dart:math';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  _SearchScreenState createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A1F38),
              Color(0xFF15182E),
            ],
          ),
        ),
        child: Column(
          children: [
            // Поисковая панель
            Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).viewPadding.top + 12,
                left: 20,
                right: 20,
                bottom: 16,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1F38),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Кнопка назад
                  Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF3A3F5C),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                      onPressed: () => Navigator.pop(context),
                      splashRadius: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Поле поиска
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFF3A3F5C),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: TextField(
                        controller: _searchController,
                        focusNode: _searchFocusNode,
                        autofocus: true,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Кітап немесе авторды іздеу...',
                          hintStyle: TextStyle(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 15,
                          ),
                          border: InputBorder.none,
                          prefixIcon: Container(
                            margin: const EdgeInsets.only(left: 12, right: 8),
                            child: Icon(
                              Icons.search_rounded,
                              color: const Color(0xFF6C63FF),
                              size: 22,
                            ),
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: Colors.white70,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    _searchController.clear();
                                    bookProvider.clearBooks();
                                    setState(() {
                                      _isSearching = false;
                                    });
                                  },
                                )
                              : null,
                        ),
                        onChanged: (value) {
                          setState(() {
                            _isSearching = value.isNotEmpty;
                          });
                          if (value.length >= 2) {
                            bookProvider.loadBooks(search: value);
                          } else {
                            bookProvider.clearBooks();
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Основной контент
            Expanded(
              child: bookProvider.isLoading
                  ? Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D3250).withOpacity(0.9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                const Color(0xFF6C63FF),
                              ),
                              strokeWidth: 3,
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Кітаптар ізделуде...',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : !_isSearching
                      ? Center(
                          child: Container(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3A3F5C).withOpacity(0.5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.search_rounded,
                                    size: 48,
                                    color: const Color(0xFF6C63FF),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                const Text(
                                  'Кітап іздеңіз',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Кітап атауын немесе авторды енгізіңіз',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.6),
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 32),
                                Wrap(
                                  spacing: 12,
                                  runSpacing: 12,
                                  children: [
                                    _buildSearchSuggestion('Әдебиет'),
                                    _buildSearchSuggestion('Фантастика'),
                                    _buildSearchSuggestion('Тарих'),
                                    _buildSearchSuggestion('Роман'),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )
                      : bookProvider.books.isEmpty
                          ? Center(
                              child: Container(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(24),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF3A3F5C).withOpacity(0.5),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.search_off_rounded,
                                        size: 48,
                                        color: const Color(0xFF6C63FF),
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    const Text(
                                      'Кітап табылмады',
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      '"${_searchController.text}" сәйкес келетін кітап табылмады',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.6),
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : CustomScrollView(
                              physics: const BouncingScrollPhysics(),
                              slivers: [
                                SliverPadding(
                                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                                  sliver: SliverGrid(
                                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: size.width > 600 ? 3 : 2,
                                      crossAxisSpacing: 12,
                                      mainAxisSpacing: 16,
                                      childAspectRatio: 0.7,
                                    ),
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        final book = bookProvider.books[index];
                                        return _buildBookCard(book);
                                      },
                                      childCount: bookProvider.books.length,
                                    ),
                                  ),
                                ),
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSuggestion(String text) {
    return GestureDetector(
      onTap: () {
        final bookProvider = Provider.of<BookProvider>(context, listen: false);
        _searchController.text = text;
        _searchFocusNode.unfocus();
        bookProvider.loadBooks(search: text);
        setState(() {
          _isSearching = true;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFF3A3F5C),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF6C63FF).withOpacity(0.3),
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _buildBookCard(Book book) {
    return Consumer<LibraryProvider>(
      builder: (context, libraryProvider, child) {
        final isInLibrary = libraryProvider.hasBookInLibrary(book.id);
        
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => BookDetailScreen(bookId: book.id),
              ),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFF2D3250),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Обложка книги
                  Expanded(
                    child: FutureBuilder<String>(
                      future: book.getCoverImageUrl(),
                      builder: (context, snapshot) {
                        return Container(
                          color: const Color(0xFF3A3F5C),
                          child: Stack(
                            children: [
                              if (snapshot.hasData && snapshot.data!.isNotEmpty)
                                Image.network(
                                  snapshot.data!,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                  errorBuilder: (context, error, stackTrace) {
                                    return _buildPlaceholderCover(book);
                                  },
                                )
                              else
                                _buildPlaceholderCover(book),
                              
                              // Кнопка библиотеки
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.5),
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: Icon(
                                      isInLibrary 
                                          ? Icons.bookmark_rounded 
                                          : Icons.bookmark_outline_rounded,
                                      color: isInLibrary 
                                          ? const Color(0xFFFECA57) 
                                          : Colors.white,
                                      size: 20,
                                    ),
                                    onPressed: () async {
                                      if (isInLibrary) {
                                        await _showRemoveConfirmation(book, libraryProvider);
                                      } else {
                                        await _addToLibrary(book, libraryProvider);
                                      }
                                    },
                                    splashRadius: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  
                  // Информация о книге
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D3250),
                      border: Border(
                        top: BorderSide(
                          color: const Color(0xFF3A3F5C),
                          width: 1,
                        ),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          book.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          book.author,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF6C63FF).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: const Color(0xFF6C63FF).withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            book.genre,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: const Color(0xFF6C63FF),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPlaceholderCover(Book book) {
    return Container(
      color: const Color(0xFF3A3F5C),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.menu_book_rounded,
              color: Color(0xFF6C63FF),
              size: 40,
            ),
            const SizedBox(height: 8),
            Text(
              book.title.substring(0, min(1, book.title.length)).toUpperCase(),
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _addToLibrary(Book book, LibraryProvider libraryProvider) async {
    try {
      await libraryProvider.addToWantToRead(book);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text('"${book.title}" кітапханаға қосылды')),
            ],
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_rounded, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text('Қате: $e')),
            ],
          ),
          backgroundColor: const Color(0xFFEF4444),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _showRemoveConfirmation(Book book, LibraryProvider libraryProvider) async {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: const Color(0xFF2D3250),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bookmark_remove_rounded,
                  color: Color(0xFFEF4444),
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Кітапты алып тастау',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '"${book.title}" кітабын кітапханадан алып тастағыңыз келе ме?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: BorderSide(
                          color: const Color(0xFF3A3F5C),
                        ),
                      ),
                      child: const Text(
                        'Болдырмау',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await libraryProvider.removeFromLibrary(book.id);
                        
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Row(
                              children: [
                                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 20),
                                const SizedBox(width: 8),
                                Expanded(child: Text('"${book.title}" алып тасталды')),
                              ],
                            ),
                            backgroundColor: const Color(0xFF10B981),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Алып тастау'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}