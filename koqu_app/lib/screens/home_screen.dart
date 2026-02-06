// // screens/home_screen.dart - полный обновленный файл
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/auth_provider.dart';
// import '../providers/book_provider.dart';
// import 'book_detail_screen.dart';
// import 'profile_screen.dart';
// import 'search_screen.dart';
// import 'library_screen.dart'; // Импортируем новый экран библиотеки
// import '../models/book.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   int _selectedIndex = 0;

//   final List<Widget> _screens = [
//     const _HomeContent(),
//     const _CategoriesScreen(),
//     const LibraryScreen(), // Заменяем на новый LibraryScreen
//     const ProfileScreen(),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final bookProvider = Provider.of<BookProvider>(context, listen: false);
//       bookProvider.loadBooks();
//       bookProvider.loadGenres();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: _selectedIndex == 0
//           ? AppBar(
//               backgroundColor: const Color(0xFF2D3250),
//               title: GestureDetector(
//                 onTap: () {
//                   Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => const SearchScreen(),
//                     ),
//                   );
//                 },
//                 child: Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 15),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Row(
//                     children: [
//                       const Icon(Icons.search, color: Colors.white70),
//                       const SizedBox(width: 10),
//                       Text(
//                         'Кітап іздеу...',
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.7),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             )
//           : null,
//       body: _screens[_selectedIndex],
//       bottomNavigationBar: BottomNavigationBar(
//         currentIndex: _selectedIndex,
//         onTap: (index) {
//           setState(() {
//             _selectedIndex = index;
//           });
//         },
//         backgroundColor: const Color(0xFF2D3250),
//         selectedItemColor: Colors.white,
//         unselectedItemColor: Colors.white70,
//         type: BottomNavigationBarType.fixed,
//         items: const [
//           BottomNavigationBarItem(
//             icon: Icon(Icons.home),
//             label: 'Басты',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.category),
//             label: 'Жанрлар',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.library_books),
//             label: 'Кітапхана',
//           ),
//           BottomNavigationBarItem(
//             icon: Icon(Icons.person),
//             label: 'Профиль',
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _HomeContent extends StatelessWidget {
//   const _HomeContent();

//   @override
//   Widget build(BuildContext context) {
//     final bookProvider = Provider.of<BookProvider>(context);

//     return RefreshIndicator(
//       onRefresh: () => bookProvider.loadBooks(),
//       child: bookProvider.isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : bookProvider.books.isEmpty
//               ? const Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Icon(
//                         Icons.book,
//                         size: 64,
//                         color: Color(0xFF7077A1),
//                       ),
//                       SizedBox(height: 16),
//                       Text(
//                         'Кітаптар табылмады',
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
//                     return _BookCard(book: book);
//                   },
//                 ),
//     );
//   }
// }

// class _BookCard extends StatefulWidget {
//   final Book book;

//   const _BookCard({required this.book});

//   @override
//   __BookCardState createState() => __BookCardState();
// }

// class __BookCardState extends State<_BookCard> {
//   String? _coverImageUrl;
//   bool _isLoadingCover = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadCoverImage();
//   }

//   Future<void> _loadCoverImage() async {
//     try {
//       final url = await widget.book.getCoverImageUrl();
//       if (mounted) {
//         setState(() {
//           _coverImageUrl = url;
//           _isLoadingCover = false;
//         });
//       }
//     } catch (e) {
//       print('Сурет жүктеу қатесі: $e');
//       if (mounted) {
//         setState(() {
//           _isLoadingCover = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Card(
//       margin: const EdgeInsets.only(bottom: 16),
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: InkWell(
//         borderRadius: BorderRadius.circular(12),
//         onTap: () {
//           Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => BookDetailScreen(bookId: widget.book.id),
//             ),
//           );
//         },
//         child: Padding(
//           padding: const EdgeInsets.all(12),
//           child: Row(
//             children: [
//               Container(
//                 width: 80,
//                 height: 120,
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(8),
//                   color: const Color(0xFF424769).withOpacity(0.1),
//                 ),
//                 child: _isLoadingCover
//                     ? const Center(child: CircularProgressIndicator())
//                     : _coverImageUrl != null && _coverImageUrl!.isNotEmpty
//                         ? ClipRRect(
//                             borderRadius: BorderRadius.circular(8),
//                             child: Image.network(
//                               _coverImageUrl!,
//                               fit: BoxFit.cover,
//                               errorBuilder: (context, error, stackTrace) {
//                                 return const Icon(
//                                   Icons.book,
//                                   size: 40,
//                                   color: Color(0xFF7077A1),
//                                 );
//                               },
//                             ),
//                           )
//                         : const Icon(
//                             Icons.book,
//                             size: 40,
//                             color: Color(0xFF7077A1),
//                           ),
//               ),
//               const SizedBox(width: 16),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       widget.book.title,
//                       style: const TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF2D3250),
//                       ),
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       widget.book.author,
//                       style: const TextStyle(
//                         fontSize: 14,
//                         color: Color(0xFF7077A1),
//                       ),
//                     ),
//                     const SizedBox(height: 8),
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
//                         widget.book.genre,
//                         style: const TextStyle(
//                           fontSize: 12,
//                           color: Color(0xFF424769),
//                         ),
//                       ),
//                     ),
//                     if (widget.book.pages != null) ...[
//                       const SizedBox(height: 8),
//                       Text(
//                         '${widget.book.pages} бет',
//                         style: const TextStyle(
//                           fontSize: 12,
//                           color: Color(0xFF7077A1),
//                         ),
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _CategoriesScreen extends StatelessWidget {
//   const _CategoriesScreen();

//   @override
//   Widget build(BuildContext context) {
//     final bookProvider = Provider.of<BookProvider>(context);
    
//     if (bookProvider.genres.isEmpty) {
//       return const Center(child: CircularProgressIndicator());
//     }

//     return GridView.builder(
//       padding: const EdgeInsets.all(16),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         crossAxisSpacing: 16,
//         mainAxisSpacing: 16,
//         childAspectRatio: 1.5,
//       ),
//       itemCount: bookProvider.genres.length,
//       itemBuilder: (context, index) {
//         final genre = bookProvider.genres[index];
//         return Card(
//           elevation: 2,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: InkWell(
//             borderRadius: BorderRadius.circular(12),
//             onTap: () {
//               bookProvider.loadBooks(genre: genre);
//               final homeState = context.findAncestorStateOfType<_HomeScreenState>();
//               homeState?.setState(() {
//                 homeState._selectedIndex = 0;
//               });
//             },
//             child: Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(12),
//                 gradient: LinearGradient(
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                   colors: [
//                     const Color(0xFF2D3250).withOpacity(0.8),
//                     const Color(0xFF424769).withOpacity(0.8),
//                   ],
//                 ),
//               ),
//               child: Center(
//                 child: Text(
//                   genre,
//                   textAlign: TextAlign.center,
//                   style: const TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }







































// // screens/home_screen.dart - полный обновленный файл
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/auth_provider.dart';
// import '../providers/book_provider.dart';
// import 'book_detail_screen.dart';
// import 'profile_screen.dart';
// import 'search_screen.dart';
// import 'library_screen.dart';
// import '../models/book.dart';
// import 'dart:math';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   _HomeScreenState createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   int _selectedIndex = 0;
//   final PageController _pageController = PageController();

//   final List<Widget> _screens = [
//     const _HomeContent(),
//     const _CategoriesScreen(),
//     const LibraryScreen(),
//     const ProfileScreen(),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       final bookProvider = Provider.of<BookProvider>(context, listen: false);
//       bookProvider.loadBooks();
//       bookProvider.loadGenres();
//     });
//   }

//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF8F9FA),
//       appBar: _selectedIndex == 0
//           ? AppBar(
//               backgroundColor: Colors.white,
//               elevation: 1,
//               title: Row(
//                 children: [
//                   Container(
//                     width: 36,
//                     height: 36,
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFF667eea), Color(0xFF764ba2)],
//                         begin: Alignment.topLeft,
//                         end: Alignment.bottomRight,
//                       ),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Icon(
//                       Icons.menu_book_rounded,
//                       color: Colors.white,
//                       size: 20,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   const Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'KitapCity',
//                         style: TextStyle(
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                           color: Color(0xFF1a1a2e),
//                         ),
//                       ),
//                       Text(
//                         'Оқу - бұл сән',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Color(0xFF6c757d),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//               actions: [
//                 IconButton(
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => const SearchScreen(),
//                       ),
//                     );
//                   },
//                   icon: Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFf8f9fa),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Icon(
//                       Icons.search_rounded,
//                       color: Color(0xFF6c757d),
//                       size: 24,
//                     ),
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () {},
//                   icon: Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFf8f9fa),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Badge(
//                       smallSize: 8,
//                       backgroundColor: const Color(0xFFe63946),
//                       child: const Icon(
//                         Icons.notifications_outlined,
//                         color: Color(0xFF6c757d),
//                         size: 24,
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//               ],
//             )
//           : null,
//       body: PageView(
//         controller: _pageController,
//         physics: const NeverScrollableScrollPhysics(),
//         children: _screens,
//         onPageChanged: (index) {
//           setState(() {
//             _selectedIndex = index;
//           });
//         },
//       ),
//       bottomNavigationBar: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 20,
//               offset: const Offset(0, -2),
//             ),
//           ],
//           borderRadius: const BorderRadius.only(
//             topLeft: Radius.circular(20),
//             topRight: Radius.circular(20),
//           ),
//         ),
//         child: SafeArea(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 _buildNavItem(
//                   index: 0,
//                   icon: Icons.home_rounded,
//                   label: 'Басты',
//                 ),
//                 _buildNavItem(
//                   index: 1,
//                   icon: Icons.widgets_rounded,
//                   label: 'Жанрлар',
//                 ),
//                 _buildNavItem(
//                   index: 2,
//                   icon: Icons.library_books_rounded,
//                   label: 'Кітапхана',
//                 ),
//                 _buildNavItem(
//                   index: 3,
//                   icon: Icons.person_rounded,
//                   label: 'Профиль',
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildNavItem({
//     required int index,
//     required IconData icon,
//     required String label,
//   }) {
//     final isSelected = _selectedIndex == index;
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           _selectedIndex = index;
//           _pageController.jumpToPage(index);
//         });
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         decoration: isSelected
//             ? BoxDecoration(
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFF667eea), Color(0xFF764ba2)],
//                   begin: Alignment.topLeft,
//                   end: Alignment.bottomRight,
//                 ),
//                 borderRadius: BorderRadius.circular(15),
//               )
//             : null,
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               icon,
//               color: isSelected ? Colors.white : const Color(0xFF6c757d),
//               size: 22,
//             ),
//             const SizedBox(height: 4),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: 10,
//                 fontWeight: FontWeight.w600,
//                 color: isSelected ? Colors.white : const Color(0xFF6c757d),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// class _HomeContent extends StatelessWidget {
//   const _HomeContent();

//   @override
//   Widget build(BuildContext context) {
//     final bookProvider = Provider.of<BookProvider>(context);

//     return RefreshIndicator(
//       backgroundColor: Colors.white,
//       color: const Color(0xFF667eea),
//       onRefresh: () => bookProvider.loadBooks(),
//       child: bookProvider.isLoading
//           ? const _LoadingWidget()
//           : bookProvider.books.isEmpty
//               ? const _EmptyStateWidget()
//               : CustomScrollView(
//                   slivers: [
//                     SliverToBoxAdapter(
//                       child: _buildHeaderSection(),
//                     ),
//                     SliverToBoxAdapter(
//                       child: _buildFeaturedSection(bookProvider),
//                     ),
//                     SliverToBoxAdapter(
//                       child: _buildRecentlyAddedSection(bookProvider),
//                     ),
//                     SliverPadding(
//                       padding: const EdgeInsets.symmetric(horizontal: 20),
//                       sliver: SliverToBoxAdapter(
//                         child: _buildAllBooksSection(bookProvider),
//                       ),
//                     ),
//                   ],
//                 ),
//     );
//   }

//   Widget _buildHeaderSection() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Сәлеметсіз бе!',
//             style: TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF1a1a2e),
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Бүгін қандай кітап оқығысы келеді?',
//             style: TextStyle(
//               fontSize: 16,
//               color: const Color(0xFF6c757d).withOpacity(0.8),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildFeaturedSection(BookProvider bookProvider) {
//     final featuredBooks = bookProvider.books.take(min(3, bookProvider.books.length)).toList();
//     if (featuredBooks.isEmpty) return const SizedBox();

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               const Text(
//                 'Таңдаулы кітаптар',
//                 style: TextStyle(
//                   fontSize: 20,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF1a1a2e),
//                 ),
//               ),
//               TextButton(
//                 onPressed: () {},
//                 style: TextButton.styleFrom(
//                   foregroundColor: const Color(0xFF667eea),
//                 ),
//                 child: const Row(
//                   children: [
//                     Text('Барлығын көру'),
//                     SizedBox(width: 4),
//                     Icon(Icons.arrow_forward_ios_rounded, size: 12),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           SizedBox(
//             height: 220,
//             child: ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: featuredBooks.length,
//               itemBuilder: (context, index) {
//                 final book = featuredBooks[index];
//                 return Padding(
//                   padding: EdgeInsets.only(right: index == featuredBooks.length - 1 ? 0 : 16),
//                   child: _FeaturedBookCard(book: book),
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildRecentlyAddedSection(BookProvider bookProvider) {
//     // Показываем последние добавленные книги
//     final recentBooks = bookProvider.books.take(min(5, bookProvider.books.length)).toList();
//     if (recentBooks.isEmpty) return const SizedBox();

//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Жаңа қосылғандар',
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF1a1a2e),
//             ),
//           ),
//           const SizedBox(height: 12),
//           ListView.separated(
//             physics: const NeverScrollableScrollPhysics(),
//             shrinkWrap: true,
//             itemCount: recentBooks.length,
//             separatorBuilder: (context, index) => const SizedBox(height: 12),
//             itemBuilder: (context, index) {
//               final book = recentBooks[index];
//               return _RecentBookCard(book: book);
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildAllBooksSection(BookProvider bookProvider) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Padding(
//           padding: EdgeInsets.symmetric(vertical: 16),
//           child: Text(
//             'Барлық кітаптар',
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF1a1a2e),
//             ),
//           ),
//         ),
//         ListView.separated(
//           physics: const NeverScrollableScrollPhysics(),
//           shrinkWrap: true,
//           itemCount: bookProvider.books.length,
//           separatorBuilder: (context, index) => const SizedBox(height: 16),
//           itemBuilder: (context, index) {
//             final book = bookProvider.books[index];
//             return _BookCard(book: book);
//           },
//         ),
//         const SizedBox(height: 20),
//       ],
//     );
//   }

//   // Вспомогательная функция для минимума
//   int min(int a, int b) => a < b ? a : b;
// }

// class _FeaturedBookCard extends StatefulWidget {
//   final Book book;

//   const _FeaturedBookCard({required this.book});

//   @override
//   __FeaturedBookCardState createState() => __FeaturedBookCardState();
// }

// class __FeaturedBookCardState extends State<_FeaturedBookCard> {
//   String? _coverImageUrl;
//   bool _isLoadingCover = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadCoverImage();
//   }

//   Future<void> _loadCoverImage() async {
//     try {
//       final url = await widget.book.getCoverImageUrl();
//       if (mounted) {
//         setState(() {
//           _coverImageUrl = url;
//           _isLoadingCover = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoadingCover = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => BookDetailScreen(bookId: widget.book.id),
//           ),
//         );
//       },
//       child: Container(
//         width: 160,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.05),
//               blurRadius: 20,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Container(
//               height: 140,
//               decoration: BoxDecoration(
//                 color: const Color(0xFFf8f9fa),
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(16),
//                   topRight: Radius.circular(16),
//                 ),
//                 image: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
//                     ? DecorationImage(
//                         image: NetworkImage(_coverImageUrl!),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//               ),
//               child: _isLoadingCover
//                   ? const Center(child: CircularProgressIndicator())
//                   : _coverImageUrl == null || _coverImageUrl!.isEmpty
//                       ? Center(
//                           child: Icon(
//                             Icons.book_rounded,
//                             size: 50,
//                             color: const Color(0xFF6c757d).withOpacity(0.3),
//                           ),
//                         )
//                       : null,
//             ),
//             Padding(
//               padding: const EdgeInsets.all(12),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     widget.book.title,
//                     style: const TextStyle(
//                       fontSize: 14,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF1a1a2e),
//                     ),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     widget.book.author,
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: const Color(0xFF6c757d).withOpacity(0.8),
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   const SizedBox(height: 8),
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFFf0f2f5),
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                         child: Text(
//                           widget.book.genre,
//                           style: const TextStyle(
//                             fontSize: 10,
//                             color: Color(0xFF6c757d),
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ),
//                       const Spacer(),
//                       Icon(
//                         Icons.star_rounded,
//                         size: 14,
//                         color: const Color(0xFFffc107).withOpacity(0.8),
//                       ),
//                       const SizedBox(width: 4),
//                       const Text(
//                         '4.5',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Color(0xFF6c757d),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _RecentBookCard extends StatefulWidget {
//   final Book book;

//   const _RecentBookCard({required this.book});

//   @override
//   __RecentBookCardState createState() => __RecentBookCardState();
// }

// class __RecentBookCardState extends State<_RecentBookCard> {
//   String? _coverImageUrl;
//   bool _isLoadingCover = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadCoverImage();
//   }

//   Future<void> _loadCoverImage() async {
//     try {
//       final url = await widget.book.getCoverImageUrl();
//       if (mounted) {
//         setState(() {
//           _coverImageUrl = url;
//           _isLoadingCover = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoadingCover = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => BookDetailScreen(bookId: widget.book.id),
//           ),
//         );
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.03),
//               blurRadius: 10,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 70,
//               height: 90,
//               decoration: BoxDecoration(
//                 color: const Color(0xFFf8f9fa),
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(12),
//                   bottomLeft: Radius.circular(12),
//                 ),
//                 image: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
//                     ? DecorationImage(
//                         image: NetworkImage(_coverImageUrl!),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//               ),
//               child: _isLoadingCover
//                   ? const Center(
//                       child: CircularProgressIndicator(
//                         strokeWidth: 1.5,
//                       ),
//                     )
//                   : _coverImageUrl == null || _coverImageUrl!.isEmpty
//                       ? Center(
//                           child: Icon(
//                             Icons.book_rounded,
//                             size: 30,
//                             color: const Color(0xFF6c757d).withOpacity(0.3),
//                           ),
//                         )
//                       : null,
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       children: [
//                         Expanded(
//                           child: Text(
//                             widget.book.title,
//                             style: const TextStyle(
//                               fontSize: 14,
//                               fontWeight: FontWeight.bold,
//                               color: Color(0xFF1a1a2e),
//                             ),
//                             maxLines: 2,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                         Icon(
//                           Icons.bookmark_border_rounded,
//                           size: 18,
//                           color: const Color(0xFF6c757d).withOpacity(0.5),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       widget.book.author,
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: const Color(0xFF6c757d).withOpacity(0.8),
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 4,
//                           ),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFf0f2f5),
//                             borderRadius: BorderRadius.circular(6),
//                           ),
//                           child: Text(
//                             widget.book.genre,
//                             style: const TextStyle(
//                               fontSize: 10,
//                               color: Color(0xFF6c757d),
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ),
//                         const Spacer(),
//                         if (widget.book.pages != null)
//                           Text(
//                             '${widget.book.pages} бет',
//                             style: TextStyle(
//                               fontSize: 11,
//                               color: const Color(0xFF6c757d).withOpacity(0.7),
//                             ),
//                           ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _BookCard extends StatefulWidget {
//   final Book book;

//   const _BookCard({required this.book});

//   @override
//   __BookCardState createState() => __BookCardState();
// }

// class __BookCardState extends State<_BookCard> {
//   String? _coverImageUrl;
//   bool _isLoadingCover = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadCoverImage();
//   }

//   Future<void> _loadCoverImage() async {
//     try {
//       final url = await widget.book.getCoverImageUrl();
//       if (mounted) {
//         setState(() {
//           _coverImageUrl = url;
//           _isLoadingCover = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isLoadingCover = false;
//         });
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         Navigator.push(
//           context,
//           MaterialPageRoute(
//             builder: (context) => BookDetailScreen(bookId: widget.book.id),
//           ),
//         );
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.03),
//               blurRadius: 10,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 70,
//               height: 100,
//               decoration: BoxDecoration(
//                 color: const Color(0xFFf8f9fa),
//                 borderRadius: const BorderRadius.only(
//                   topLeft: Radius.circular(12),
//                   bottomLeft: Radius.circular(12),
//                 ),
//                 image: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
//                     ? DecorationImage(
//                         image: NetworkImage(_coverImageUrl!),
//                         fit: BoxFit.cover,
//                       )
//                     : null,
//               ),
//               child: _isLoadingCover
//                   ? const Center(
//                       child: CircularProgressIndicator(
//                         strokeWidth: 1.5,
//                       ),
//                     )
//                   : _coverImageUrl == null || _coverImageUrl!.isEmpty
//                       ? Center(
//                           child: Icon(
//                             Icons.book_rounded,
//                             size: 30,
//                             color: const Color(0xFF6c757d).withOpacity(0.3),
//                           ),
//                         )
//                       : null,
//             ),
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.all(12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       widget.book.title,
//                       style: const TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF1a1a2e),
//                       ),
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       widget.book.author,
//                       style: TextStyle(
//                         fontSize: 13,
//                         color: const Color(0xFF6c757d).withOpacity(0.8),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 8,
//                             vertical: 4,
//                           ),
//                           decoration: BoxDecoration(
//                             color: const Color(0xFFf0f2f5),
//                             borderRadius: BorderRadius.circular(6),
//                           ),
//                           child: Text(
//                             widget.book.genre,
//                             style: const TextStyle(
//                               fontSize: 11,
//                               color: Color(0xFF6c757d),
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ),
//                         const Spacer(),
//                         Icon(
//                           Icons.star_rounded,
//                           size: 14,
//                           color: const Color(0xFFffc107).withOpacity(0.8),
//                         ),
//                         const SizedBox(width: 4),
//                         const Text(
//                           '4.2',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Color(0xFF6c757d),
//                           ),
//                         ),
//                       ],
//                     ),
//                     if (widget.book.pages != null) ...[
//                       const SizedBox(height: 8),
//                       Row(
//                         children: [
//                           Icon(
//                             Icons.article_outlined,
//                             size: 14,
//                             color: const Color(0xFF6c757d).withOpacity(0.5),
//                           ),
//                           const SizedBox(width: 4),
//                           Text(
//                             '${widget.book.pages} бет',
//                             style: TextStyle(
//                               fontSize: 12,
//                               color: const Color(0xFF6c757d).withOpacity(0.7),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
// class _CategoriesScreen extends StatelessWidget {
//   const _CategoriesScreen();

//   @override
//   Widget build(BuildContext context) {
//     final bookProvider = Provider.of<BookProvider>(context);

//     if (bookProvider.genres.isEmpty) {
//       return const _LoadingWidget();
//     }

//     return CustomScrollView(
//       slivers: [
//         SliverAppBar(
//           backgroundColor: Colors.white,
//           elevation: 0,
//           pinned: true,
//           title: const Text(
//             'Жанрлар',
//             style: TextStyle(
//               fontSize: 24,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF1a1a2e),
//             ),
//           ),
//         ),
//         SliverPadding(
//           padding: const EdgeInsets.all(20),
//           sliver: SliverGrid(
//             gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//               crossAxisCount: 2,
//               crossAxisSpacing: 16,
//               mainAxisSpacing: 16,
//               childAspectRatio: 1.2,
//             ),
//             delegate: SliverChildBuilderDelegate(
//               (context, index) {
//                 final genre = bookProvider.genres[index];
//                 // Получаем реальное количество книг для каждого жанра
//                 final bookCount = _getBookCountForGenre(genre, bookProvider);
//                 return _GenreCard(
//                   genre: genre,
//                   bookCount: bookCount,
//                   bookProvider: bookProvider,
//                 );
//               },
//               childCount: bookProvider.genres.length,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   // Метод для получения количества книг по жанру
//   int _getBookCountForGenre(String genre, BookProvider bookProvider) {
//     if (genre == 'Барлығы') {
//       return bookProvider.books.length;
//     }
    
//     // Используем метод getBooksByGenre из BookProvider
//     final booksInGenre = bookProvider.getBooksByGenre(genre);
//     return booksInGenre.length;
//   }
// }

// class _GenreCard extends StatelessWidget {
//   final String genre;
//   final int bookCount;
//   final BookProvider bookProvider;

//   const _GenreCard({
//     required this.genre,
//     required this.bookCount,
//     required this.bookProvider,
//   });

//   @override
//   Widget build(BuildContext context) {
//     final genreColors = [
//       [const Color(0xFF667eea), const Color(0xFF764ba2)],
//       [const Color(0xFFf093fb), const Color(0xFFf5576c)],
//       [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
//       [const Color(0xFF43e97b), const Color(0xFF38f9d7)],
//       [const Color(0xFFfa709a), const Color(0xFFfee140)],
//       [const Color(0xFF30cfd0), const Color(0xFF330867)],
//     ];

//     // Генерируем индекс цвета на основе названия жанра для консистентности
//     final colorIndex = _getColorIndex(genre, genreColors.length);
//     final colors = genreColors[colorIndex];

//     // Выбираем иконку на основе жанра
//     final icon = _getIconForGenre(genre);

//     return GestureDetector(
//       onTap: () {
//         _handleGenreTap(context, genre);
//       },
//       child: Container(
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(16),
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: colors,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: colors[0].withOpacity(0.3),
//               blurRadius: 15,
//               offset: const Offset(0, 5),
//             ),
//           ],
//         ),
//         child: Stack(
//           children: [
//             Positioned(
//               right: -20,
//               bottom: -20,
//               child: Icon(
//                 icon,
//                 size: 100,
//                 color: Colors.white.withOpacity(0.1),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: Icon(
//                       icon,
//                       color: Colors.white,
//                       size: 24,
//                     ),
//                   ),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         genre,
//                         style: const TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.white,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         _getBookCountText(bookCount),
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.white.withOpacity(0.8),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // Метод обработки нажатия на жанр
//   void _handleGenreTap(BuildContext context, String genre) {
//     // Если выбран "Барлығы", загружаем все книги
//     if (genre == 'Барлығы') {
//       bookProvider.loadBooks();
//     } else {
//       // Иначе загружаем книги по жанру
//       bookProvider.loadBooks(genre: genre);
//     }
    
//     // Возвращаемся на главный экран
//     final homeState = context.findAncestorStateOfType<_HomeScreenState>();
//     homeState?.setState(() {
//       homeState._selectedIndex = 0;
//     });
    
//     // Показываем уведомление о выбранном жанре
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('$genre жанры көрсетілуде'),
//         backgroundColor: const Color(0xFF667eea),
//         duration: const Duration(seconds: 2),
//       ),
//     );
//   }

//   // Метод для получения текста с количеством книг
//   String _getBookCountText(int count) {
//     if (count == 0) {
//       return 'Кітап жоқ';
//     } else if (count == 1) {
//       return '1 кітап';
//     } else {
//       return '$count кітап';
//     }
//   }

//   // Метод для получения индекса цвета на основе жанра
//   int _getColorIndex(String genre, int totalColors) {
//     // Создаем стабильный хэш из строки жанра
//     int hash = 0;
//     for (int i = 0; i < genre.length; i++) {
//       hash = (hash << 5) - hash + genre.codeUnitAt(i);
//     }
    
//     // Абсолютное значение и модуль
//     return hash.abs() % totalColors;
//   }

//   // Метод для выбора иконки на основе жанра
//   IconData _getIconForGenre(String genre) {
//     final genreIcons = {
//       'Барлығы': Icons.all_inclusive_rounded,
//       'Роман': Icons.menu_book_rounded,
//       'Әңгіме': Icons.short_text_rounded,
//       'Пьеса': Icons.theaters_rounded,
//       'Драма': Icons.masks_rounded,
//       'Поэма': Icons.format_quote_rounded,
//       'Шығарма': Icons.create_rounded,
//       'Эссе': Icons.article_rounded,
//       'Әдебиет': Icons.library_books_rounded,
//       'Тарих': Icons.history_rounded,
//       'Фантастика': Icons.rocket_launch_rounded,
//       'Мистика': Icons.psychology_rounded,
//       'Детектив': Icons.search_rounded,
//       'Балалар': Icons.child_friendly_rounded,
//       'Оқулық': Icons.school_rounded,
//       'Ғылым': Icons.science_rounded,
//       'Философия': Icons.lightbulb_rounded,
//       'Діни': Icons.church_rounded,
//       'Өлең': Icons.format_quote_rounded,
//     };

//     // Проверяем, есть ли конкретная иконка для жанра
//     final lowerGenre = genre.toLowerCase();
    
//     for (final entry in genreIcons.entries) {
//       if (lowerGenre.contains(entry.key.toLowerCase())) {
//         return entry.value;
//       }
//     }
    
//     // Если не нашли, используем общие иконки
//     final generalIcons = [
//       Icons.auto_stories_rounded,
//       Icons.book_rounded,
//       Icons.library_books_rounded,
//       Icons.collections_bookmark_rounded,
//     ];
    
//     // Используем хэш жанра для выбора иконки
//     int hash = 0;
//     for (int i = 0; i < genre.length; i++) {
//       hash = (hash << 5) - hash + genre.codeUnitAt(i);
//     }
    
//     return generalIcons[hash.abs() % generalIcons.length];
//   }
// }
// class _LoadingWidget extends StatelessWidget {
//   const _LoadingWidget();

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             width: 60,
//             height: 60,
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFF667eea), Color(0xFF764ba2)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.circular(15),
//             ),
//             child: const Icon(
//               Icons.auto_stories_rounded,
//               color: Colors.white,
//               size: 30,
//             ),
//           ),
//           const SizedBox(height: 20),
//           const Text(
//             'Кітаптар жүктелуде...',
//             style: TextStyle(
//               fontSize: 16,
//               color: Color(0xFF6c757d),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _EmptyStateWidget extends StatelessWidget {
//   const _EmptyStateWidget();

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             width: 120,
//             height: 120,
//             decoration: BoxDecoration(
//               color: const Color(0xFFf8f9fa),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.search_off_rounded,
//               size: 60,
//               color: const Color(0xFF6c757d).withOpacity(0.3),
//             ),
//           ),
//           const SizedBox(height: 24),
//           const Text(
//             'Кітаптар табылмады',
//             style: TextStyle(
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF1a1a2e),
//             ),
//           ),
//           const SizedBox(height: 12),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 40),
//             child: Text(
//               'Қазіргі уақытта кітаптар қолжетімді емес. Кейінірек қайта көріңіз.',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 14,
//                 color: const Color(0xFF6c757d).withOpacity(0.8),
//               ),
//             ),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton(
//             onPressed: () {
//               final bookProvider = Provider.of<BookProvider>(
//                 context,
//                 listen: false,
//               );
//               bookProvider.loadBooks();
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF667eea),
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               elevation: 0,
//             ),
//             child: const Text('Қайта жүктеу'),
//           ),
//         ],
//       ),
//     );
//   }
// }








// screens/home_screen.dart - полный обновленный файл
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/book_provider.dart';
import 'book_detail_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';
import 'library_screen.dart';
import '../models/book.dart';
import 'dart:math';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  final List<Widget> _screens = [
    const _HomeContent(),
    const _CategoriesScreen(),
    const LibraryScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final bookProvider = Provider.of<BookProvider>(context, listen: false);
      bookProvider.loadBooks();
      bookProvider.loadGenres();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _selectedIndex == 0
          ? AppBar(
              backgroundColor: Colors.white,
              elevation: 1,
              title: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OquApp',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1a1a2e),
                        ),
                      ),
                      Text(
                        'Оқу - бұл сән',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF6c757d),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SearchScreen(),
                      ),
                    );
                  },
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFf8f9fa),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.search_rounded,
                      color: Color(0xFF6c757d),
                      size: 24,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFf8f9fa),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Badge(
                      smallSize: 8,
                      backgroundColor: const Color(0xFFe63946),
                      child: const Icon(
                        Icons.notifications_outlined,
                        color: Color(0xFF6c757d),
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            )
          : null,
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: _screens,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -2),
            ),
          ],
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(
                  index: 0,
                  icon: Icons.home_rounded,
                  label: 'Басты',
                ),
                _buildNavItem(
                  index: 1,
                  icon: Icons.widgets_rounded,
                  label: 'Жанрлар',
                ),
                _buildNavItem(
                  index: 2,
                  icon: Icons.library_books_rounded,
                  label: 'Кітапхана',
                ),
                _buildNavItem(
                  index: 3,
                  icon: Icons.person_rounded,
                  label: 'Профиль',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedIndex = index;
          _pageController.jumpToPage(index);
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: isSelected
            ? BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(15),
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? Colors.white : const Color(0xFF6c757d),
              size: 22,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF6c757d),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent();

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context);

    return RefreshIndicator(
      backgroundColor: Colors.white,
      color: const Color(0xFF667eea),
      onRefresh: () => bookProvider.loadBooks(),
      child: bookProvider.isLoading
          ? const _LoadingWidget()
          : bookProvider.books.isEmpty
              ? const _EmptyStateWidget()
              : CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: _buildHeaderSection(),
                    ),
                    SliverToBoxAdapter(
                      child: _buildFeaturedSection(bookProvider),
                    ),
                    SliverToBoxAdapter(
                      child: _buildRecentlyAddedSection(bookProvider),
                    ),
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      sliver: SliverToBoxAdapter(
                        child: _buildAllBooksSection(bookProvider),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildHeaderSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Сәлеметсіз бе!',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a1a2e),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Бүгін қандай кітап оқығысы келеді?',
            style: TextStyle(
              fontSize: 16,
              color: const Color(0xFF6c757d).withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 20),
          
          // Адаптивный баннер
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final bannerHeight = screenWidth < 350 ? 120.0 : 140.0;
              final titleFontSize = screenWidth < 350 ? 16.0 : 18.0;
              final subTitleFontSize = screenWidth < 350 ? 12.0 : 14.0;
              
              return Container(
                height: bannerHeight,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF667eea).withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Icon(
                        Icons.auto_stories_rounded,
                        size: bannerHeight * 0.5,
                        color: Colors.white.withOpacity(0.2),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.all(screenWidth < 350 ? 12 : 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'ЖАҢАЛЫҚ',
                              style: TextStyle(
                                fontSize: screenWidth < 350 ? 10 : 12,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '1000+ кітапқа тегін қол жетім',
                            style: TextStyle(
                              fontSize: titleFontSize,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: screenWidth < 350 ? 4 : 6),
                          Text(
                            'Айына тек \$9.99',
                            style: TextStyle(
                              fontSize: subTitleFontSize,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedSection(BookProvider bookProvider) {
    final featuredBooks = bookProvider.books.take(min(3, bookProvider.books.length)).toList();
    if (featuredBooks.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Таңдаулы кітаптар',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1a1a2e),
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF667eea),
                ),
                child: const Row(
                  children: [
                    Text('Барлығын көру'),
                    SizedBox(width: 4),
                    Icon(Icons.arrow_forward_ios_rounded, size: 12),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Адаптивная высота для карточек
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              
              // Определяем размер карточек в зависимости от ширины экрана
              double cardWidth;
              if (screenWidth < 350) {
                cardWidth = (screenWidth - 48) / 2; // 16*3 = 48 отступы
              } else if (screenWidth < 600) {
                cardWidth = (screenWidth - 64) / 2.5; // 16*4 = 64 отступы
              } else {
                cardWidth = 180;
              }
              
              final cardHeight = cardWidth * 1.6; // Пропорция 1:1.6
              
              return SizedBox(
                height: cardHeight + 60, // Высота карточки + отступы
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: featuredBooks.length,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemBuilder: (context, index) {
                    final book = featuredBooks[index];
                    return Container(
                      margin: EdgeInsets.only(
                        right: index == featuredBooks.length - 1 ? 0 : 12,
                      ),
                      width: cardWidth,
                      child: _AdaptiveFeaturedBookCard(
                        book: book,
                        cardHeight: cardHeight,
                        cardWidth: cardWidth,
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecentlyAddedSection(BookProvider bookProvider) {
    final recentBooks = bookProvider.books.take(min(5, bookProvider.books.length)).toList();
    if (recentBooks.isEmpty) return const SizedBox();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Жаңа қосылғандар',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a1a2e),
            ),
          ),
          const SizedBox(height: 12),
          
          // Используем ListView с адаптивными карточками
          LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = constraints.maxWidth;
              final cardHeight = screenWidth < 350 ? 90.0 : 100.0;
              final imageWidth = screenWidth < 350 ? 60.0 : 70.0;
              
              return ListView.separated(
                physics: const NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemCount: recentBooks.length,
                separatorBuilder: (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final book = recentBooks[index];
                  return _AdaptiveRecentBookCard(
                    book: book,
                    cardHeight: cardHeight,
                    imageWidth: imageWidth,
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAllBooksSection(BookProvider bookProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 16),
          child: Text(
            'Барлық кітаптар',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a1a2e),
            ),
          ),
        ),
        ListView.separated(
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: bookProvider.books.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          itemBuilder: (context, index) {
            final book = bookProvider.books[index];
            return _BookCard(book: book);
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  // Вспомогательная функция для минимума
  int min(int a, int b) => a < b ? a : b;
}

class _AdaptiveFeaturedBookCard extends StatefulWidget {
  final Book book;
  final double cardHeight;
  final double cardWidth;

  const _AdaptiveFeaturedBookCard({
    required this.book,
    required this.cardHeight,
    required this.cardWidth,
  });

  @override
  __AdaptiveFeaturedBookCardState createState() => __AdaptiveFeaturedBookCardState();
}

class __AdaptiveFeaturedBookCardState extends State<_AdaptiveFeaturedBookCard> {
  String? _coverImageUrl;
  bool _isLoadingCover = true;

  @override
  void initState() {
    super.initState();
    _loadCoverImage();
  }

  Future<void> _loadCoverImage() async {
    try {
      final url = await widget.book.getCoverImageUrl();
      if (mounted) {
        setState(() {
          _coverImageUrl = url;
          _isLoadingCover = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCover = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookDetailScreen(bookId: widget.book.id),
          ),
        );
      },
      child: Container(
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
            // Обложка книги с адаптивной высотой
            Container(
              height: widget.cardHeight * 0.65, // 65% высоты карточки
              decoration: BoxDecoration(
                color: const Color(0xFFf8f9fa),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
                image: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(_coverImageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _isLoadingCover
                  ? const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : _coverImageUrl == null || _coverImageUrl!.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.book_rounded,
                            size: widget.cardWidth * 0.2,
                            color: const Color(0xFF6c757d).withOpacity(0.3),
                          ),
                        )
                      : null,
            ),
            
            // Информация о книге
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(widget.cardWidth * 0.04), // 4% от ширины
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Название книги с адаптивным шрифтом
                    Text(
                      widget.book.title,
                      style: TextStyle(
                        fontSize: max(12, widget.cardWidth * 0.065), // 6.5% от ширины
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1a1a2e),
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    // Автор
                    Text(
                      widget.book.author,
                      style: TextStyle(
                        fontSize: max(10, widget.cardWidth * 0.05), // 5% от ширины
                        color: const Color(0xFF6c757d).withOpacity(0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    // Жанр и рейтинг
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: widget.cardWidth * 0.03,
                              vertical: widget.cardWidth * 0.015,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFf0f2f5),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              widget.book.genre,
                              style: TextStyle(
                                fontSize: max(9, widget.cardWidth * 0.045), // 4.5% от ширины
                                color: const Color(0xFF6c757d),
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                        SizedBox(width: widget.cardWidth * 0.02),
                        Icon(
                          Icons.star_rounded,
                          size: max(12, widget.cardWidth * 0.055), // 5.5% от ширины
                          color: const Color(0xFFffc107).withOpacity(0.8),
                        ),
                        SizedBox(width: widget.cardWidth * 0.01),
                        Text(
                          '4.5',
                          style: TextStyle(
                            fontSize: max(10, widget.cardWidth * 0.05), // 5% от ширины
                            color: const Color(0xFF6c757d),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdaptiveRecentBookCard extends StatefulWidget {
  final Book book;
  final double cardHeight;
  final double imageWidth;

  const _AdaptiveRecentBookCard({
    required this.book,
    required this.cardHeight,
    required this.imageWidth,
  });

  @override
  __AdaptiveRecentBookCardState createState() => __AdaptiveRecentBookCardState();
}

class __AdaptiveRecentBookCardState extends State<_AdaptiveRecentBookCard> {
  String? _coverImageUrl;
  bool _isLoadingCover = true;

  @override
  void initState() {
    super.initState();
    _loadCoverImage();
  }

  Future<void> _loadCoverImage() async {
    try {
      final url = await widget.book.getCoverImageUrl();
      if (mounted) {
        setState(() {
          _coverImageUrl = url;
          _isLoadingCover = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCover = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookDetailScreen(bookId: widget.book.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Обложка книги
            Container(
              width: widget.imageWidth,
              height: widget.cardHeight,
              decoration: BoxDecoration(
                color: const Color(0xFFf8f9fa),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                image: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(_coverImageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _isLoadingCover
                  ? const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 1.5),
                      ),
                    )
                  : _coverImageUrl == null || _coverImageUrl!.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.book_rounded,
                            size: widget.imageWidth * 0.4,
                            color: const Color(0xFF6c757d).withOpacity(0.3),
                          ),
                        )
                      : null,
            ),
            
            // Информация о книге
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.book.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1a1a2e),
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(
                          Icons.bookmark_border_rounded,
                          size: 18,
                          color: const Color(0xFF6c757d).withOpacity(0.5),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.book.author,
                      style: TextStyle(
                        fontSize: 12,
                        color: const Color(0xFF6c757d).withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFf0f2f5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.book.genre,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF6c757d),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (widget.book.pages != null)
                          Text(
                            '${widget.book.pages} бет',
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
            ),
          ],
        ),
      ),
    );
  }
}

class _BookCard extends StatefulWidget {
  final Book book;

  const _BookCard({required this.book});

  @override
  __BookCardState createState() => __BookCardState();
}

class __BookCardState extends State<_BookCard> {
  String? _coverImageUrl;
  bool _isLoadingCover = true;

  @override
  void initState() {
    super.initState();
    _loadCoverImage();
  }

  Future<void> _loadCoverImage() async {
    try {
      final url = await widget.book.getCoverImageUrl();
      if (mounted) {
        setState(() {
          _coverImageUrl = url;
          _isLoadingCover = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingCover = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookDetailScreen(bookId: widget.book.id),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 70,
              height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFf8f9fa),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
                image: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(_coverImageUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
              ),
              child: _isLoadingCover
                  ? const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 1.5,
                      ),
                    )
                  : _coverImageUrl == null || _coverImageUrl!.isEmpty
                      ? Center(
                          child: Icon(
                            Icons.book_rounded,
                            size: 30,
                            color: const Color(0xFF6c757d).withOpacity(0.3),
                          ),
                        )
                      : null,
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.book.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a1a2e),
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.book.author,
                      style: TextStyle(
                        fontSize: 13,
                        color: const Color(0xFF6c757d).withOpacity(0.8),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFf0f2f5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            widget.book.genre,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Color(0xFF6c757d),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: const Color(0xFFffc107).withOpacity(0.8),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          '4.2',
                          style: TextStyle(
                            fontSize: 12,
                            color: Color(0xFF6c757d),
                          ),
                        ),
                      ],
                    ),
                    if (widget.book.pages != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            Icons.article_outlined,
                            size: 14,
                            color: const Color(0xFF6c757d).withOpacity(0.5),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.book.pages} бет',
                            style: TextStyle(
                              fontSize: 12,
                              color: const Color(0xFF6c757d).withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriesScreen extends StatelessWidget {
  const _CategoriesScreen();

  @override
  Widget build(BuildContext context) {
    final bookProvider = Provider.of<BookProvider>(context);

    if (bookProvider.genres.isEmpty) {
      return const _LoadingWidget();
    }

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          pinned: true,
          title: const Text(
            'Жанрлар',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1a1a2e),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 1.2,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final genre = bookProvider.genres[index];
                // Получаем реальное количество книг для каждого жанра
                final bookCount = _getBookCountForGenre(genre, bookProvider);
                return _GenreCard(
                  genre: genre,
                  bookCount: bookCount,
                  bookProvider: bookProvider,
                );
              },
              childCount: bookProvider.genres.length,
            ),
          ),
        ),
      ],
    );
  }

  // Метод для получения количества книг по жанру
  int _getBookCountForGenre(String genre, BookProvider bookProvider) {
    if (genre == 'Барлығы') {
      return bookProvider.books.length;
    }
    
    // Используем метод getBooksByGenre из BookProvider
    final booksInGenre = bookProvider.getBooksByGenre(genre);
    return booksInGenre.length;
  }
}

class _GenreCard extends StatelessWidget {
  final String genre;
  final int bookCount;
  final BookProvider bookProvider;

  const _GenreCard({
    required this.genre,
    required this.bookCount,
    required this.bookProvider,
  });

  @override
  Widget build(BuildContext context) {
    final genreColors = [
      [const Color(0xFF667eea), const Color(0xFF764ba2)],
      [const Color(0xFFf093fb), const Color(0xFFf5576c)],
      [const Color(0xFF4facfe), const Color(0xFF00f2fe)],
      [const Color(0xFF43e97b), const Color(0xFF38f9d7)],
      [const Color(0xFFfa709a), const Color(0xFFfee140)],
      [const Color(0xFF30cfd0), const Color(0xFF330867)],
    ];

    // Генерируем индекс цвета на основе названия жанра для консистентности
    final colorIndex = _getColorIndex(genre, genreColors.length);
    final colors = genreColors[colorIndex];

    // Выбираем иконку на основе жанра
    final icon = _getIconForGenre(genre);

    return GestureDetector(
      onTap: () {
        _handleGenreTap(context, genre);
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
          boxShadow: [
            BoxShadow(
              color: colors[0].withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              bottom: -20,
              child: Icon(
                icon,
                size: 100,
                color: Colors.white.withOpacity(0.1),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      icon,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        genre,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _getBookCountText(bookCount),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Метод обработки нажатия на жанр
  void _handleGenreTap(BuildContext context, String genre) {
    // Если выбран "Барлығы", загружаем все книги
    if (genre == 'Барлығы') {
      bookProvider.loadBooks();
    } else {
      // Иначе загружаем книги по жанру
      bookProvider.loadBooks(genre: genre);
    }
    
    // Возвращаемся на главный экран
    final homeState = context.findAncestorStateOfType<_HomeScreenState>();
    homeState?.setState(() {
      homeState._selectedIndex = 0;
    });
    
    // Показываем уведомление о выбранном жанре
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$genre жанры көрсетілуде'),
        backgroundColor: const Color(0xFF667eea),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Метод для получения текста с количеством книг
  String _getBookCountText(int count) {
    if (count == 0) {
      return 'Кітап жоқ';
    } else if (count == 1) {
      return '1 кітап';
    } else {
      return '$count кітап';
    }
  }

  // Метод для получения индекса цвета на основе жанра
  int _getColorIndex(String genre, int totalColors) {
    // Создаем стабильный хэш из строки жанра
    int hash = 0;
    for (int i = 0; i < genre.length; i++) {
      hash = (hash << 5) - hash + genre.codeUnitAt(i);
    }
    
    // Абсолютное значение и модуль
    return hash.abs() % totalColors;
  }

  // Метод для выбора иконки на основе жанра
  IconData _getIconForGenre(String genre) {
    final genreIcons = {
      'Барлығы': Icons.all_inclusive_rounded,
      'Роман': Icons.menu_book_rounded,
      'Әңгіме': Icons.short_text_rounded,
      'Пьеса': Icons.theaters_rounded,
      'Драма': Icons.masks_rounded,
      'Поэма': Icons.format_quote_rounded,
      'Шығарма': Icons.create_rounded,
      'Эссе': Icons.article_rounded,
      'Әдебиет': Icons.library_books_rounded,
      'Тарих': Icons.history_rounded,
      'Фантастика': Icons.rocket_launch_rounded,
      'Мистика': Icons.psychology_rounded,
      'Детектив': Icons.search_rounded,
      'Балалар': Icons.child_friendly_rounded,
      'Оқулық': Icons.school_rounded,
      'Ғылым': Icons.science_rounded,
      'Философия': Icons.lightbulb_rounded,
      'Діни': Icons.church_rounded,
      'Өлең': Icons.format_quote_rounded,
    };

    // Проверяем, есть ли конкретная иконка для жанра
    final lowerGenre = genre.toLowerCase();
    
    for (final entry in genreIcons.entries) {
      if (lowerGenre.contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }
    
    // Если не нашли, используем общие иконки
    final generalIcons = [
      Icons.auto_stories_rounded,
      Icons.book_rounded,
      Icons.library_books_rounded,
      Icons.collections_bookmark_rounded,
    ];
    
    // Используем хэш жанра для выбора иконки
    int hash = 0;
    for (int i = 0; i < genre.length; i++) {
      hash = (hash << 5) - hash + genre.codeUnitAt(i);
    }
    
    return generalIcons[hash.abs() % generalIcons.length];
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
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: Colors.white,
              size: 30,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Кітаптар жүктелуде...',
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

class _EmptyStateWidget extends StatelessWidget {
  const _EmptyStateWidget();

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
              Icons.search_off_rounded,
              size: 60,
              color: const Color(0xFF6c757d).withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Кітаптар табылмады',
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
              'Қазіргі уақытта кітаптар қолжетімді емес. Кейінірек қайта көріңіз.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: const Color(0xFF6c757d).withOpacity(0.8),
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              final bookProvider = Provider.of<BookProvider>(
                context,
                listen: false,
              );
              bookProvider.loadBooks();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF667eea),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
            ),
            child: const Text('Қайта жүктеу'),
          ),
        ],
      ),
    );
  }
}