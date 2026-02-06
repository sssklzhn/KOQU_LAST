// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../models/book.dart';
// import '../services/api_service.dart';

// class BookReaderScreen extends StatefulWidget {
//   final Book book;
//   final int initialPage;

//   const BookReaderScreen({
//     super.key,
//     required this.book,
//     this.initialPage = 0,
//   });

//   @override
//   _BookReaderScreenState createState() => _BookReaderScreenState();
// }

// class _BookReaderScreenState extends State<BookReaderScreen> {
//   final ApiService _apiService = ApiService();
//   int _currentPage = 0;
//   bool _isLoading = true;
//   bool _isSaving = false;
//   String? _coverImageUrl;
//   String? _pdfUrl;

//   @override
//   void initState() {
//     super.initState();
//     _currentPage = widget.initialPage;
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     try {
//       // Сурет пен PDF URL жүктеу
//       final coverUrl = await widget.book.getCoverImageUrl();
//       final pdfUrl = await widget.book.getBookFileUrl();
      
//       // Прогресті жүктеу
//       await _loadReadingProgress();
      
//       if (mounted) {
//         setState(() {
//           _coverImageUrl = coverUrl;
//           _pdfUrl = pdfUrl;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Деректер жүктеу қатесі: $e');
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }

//   Future<void> _loadReadingProgress() async {
//     try {
//       final response = await _apiService.getReadingProgress(widget.book.id);
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         final savedPage = data['lastPage'] ?? 0;
        
//         if (savedPage > 0) {
//           if (mounted) {
//             setState(() {
//               _currentPage = savedPage - 1;
//             });
//           }
//         }
//       }
//     } catch (e) {
//       print('Прогресті жүктеу кезінде қате: $e');
//     }
//   }

//   Future<void> _saveReadingProgress() async {
//     if (_isSaving) return;
    
//     setState(() {
//       _isSaving = true;
//     });
    
//     try {
//       await _apiService.saveReadingProgress(
//         widget.book.id,
//         _currentPage + 1,
//       );
//     } catch (e) {
//       print('Прогресті сақтау кезінде қате: $e');
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSaving = false;
//         });
//       }
//     }
//   }

//   Future<void> _openPdfInBrowser() async {
//     if (_pdfUrl == null || _pdfUrl!.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('PDF файлы қолжетімді емес')),
//       );
//       return;
//     }
    
//     try {
//       if (await canLaunchUrl(Uri.parse(_pdfUrl!))) {
//         await launchUrl(
//           Uri.parse(_pdfUrl!),
//           mode: LaunchMode.externalApplication,
//         );
        
//         // Прогресті сақтау
//         await _saveReadingProgress();
        
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('PDF файлы браузерде ашылуда...'),
//             duration: Duration(seconds: 2),
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('PDF файлын ашу мүмкін емес')),
//         );
//       }
//     } catch (e) {
//       print('PDF ашу кезінде қате: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Қате: $e')),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF2D3250),
//         title: Text(
//           widget.book.title,
//           style: const TextStyle(fontSize: 16),
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//         ),
//         actions: [
//           if (_isSaving)
//             const Padding(
//               padding: EdgeInsets.all(8.0),
//               child: SizedBox(
//                 width: 20,
//                 height: 20,
//                 child: CircularProgressIndicator(
//                   strokeWidth: 2,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 children: [
//                   // Обложка книги
//                   Container(
//                     width: 200,
//                     height: 300,
//                     margin: const EdgeInsets.only(bottom: 20),
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(12),
//                       color: const Color(0xFF424769).withOpacity(0.1),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withOpacity(0.1),
//                           blurRadius: 10,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
//                         ? ClipRRect(
//                             borderRadius: BorderRadius.circular(12),
//                             child: Image.network(
//                               _coverImageUrl!,
//                               fit: BoxFit.cover,
//                               errorBuilder: (context, error, stackTrace) {
//                                 return const Icon(
//                                   Icons.book,
//                                   size: 60,
//                                   color: Color(0xFF7077A1),
//                                 );
//                               },
//                             ),
//                           )
//                         : const Icon(
//                             Icons.book,
//                             size: 60,
//                             color: Color(0xFF7077A1),
//                           ),
//                   ),

//                   // Информация о книге
//                   Text(
//                     widget.book.title,
//                     style: const TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                       color: Color(0xFF2D3250),
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
                  
//                   const SizedBox(height: 8),
                  
//                   Text(
//                     widget.book.author,
//                     style: const TextStyle(
//                       fontSize: 20,
//                       color: Color(0xFF7077A1),
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
                  
//                   const SizedBox(height: 16),
                  
//                   Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 8,
//                     ),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF424769).withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Text(
//                       widget.book.genre,
//                       style: const TextStyle(
//                         color: Color(0xFF424769),
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ),
                  
//                   const SizedBox(height: 20),
                  
//                   if (widget.book.description != null)
//                     Text(
//                       widget.book.description!,
//                       style: const TextStyle(
//                         fontSize: 16,
//                         color: Color(0xFF424769),
//                         height: 1.6,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
                  
//                   const SizedBox(height: 30),
                  
//                   // Прогресс чтения
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFF6F5F2),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(
//                         color: const Color(0xFF424769).withOpacity(0.3),
//                       ),
//                     ),
//                     child: Column(
//                       children: [
//                         const Text(
//                           'Оқу прогрессі',
//                           style: TextStyle(
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                             color: Color(0xFF2D3250),
//                           ),
//                         ),
                        
//                         const SizedBox(height: 10),
                        
//                         Text(
//                           'Соңғы оқылған бет: ${_currentPage + 1}',
//                           style: const TextStyle(
//                             fontSize: 16,
//                             color: Color(0xFF424769),
//                           ),
//                         ),
                        
//                         const SizedBox(height: 10),
                        
//                         LinearProgressIndicator(
//                           value: widget.book.pages != null && widget.book.pages! > 0
//                               ? (_currentPage + 1) / widget.book.pages!
//                               : 0,
//                           backgroundColor: const Color(0xFF424769).withOpacity(0.2),
//                           color: const Color(0xFF2D3250),
//                           minHeight: 8,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                       ],
//                     ),
//                   ),
                  
//                   const SizedBox(height: 40),
                  
//                   // Кнопка открытия PDF
//                   SizedBox(
//                     width: double.infinity,
//                     height: 60,
//                     child: ElevatedButton.icon(
//                       onPressed: _openPdfInBrowser,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: const Color(0xFF2D3250),
//                         shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 24,
//                           vertical: 16,
//                         ),
//                       ),
//                       icon: const Icon(Icons.picture_as_pdf, size: 28),
//                       label: const Text(
//                         'PDF кітапты ашу',
//                         style: TextStyle(fontSize: 20),
//                       ),
//                     ),
//                   ),
                  
//                   const SizedBox(height: 16),
                  
//                   // Инструкция
//                   Container(
//                     padding: const EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFF6F5F2),
//                       borderRadius: BorderRadius.circular(12),
//                       border: Border.all(
//                         color: const Color(0xFF424769).withOpacity(0.3),
//                       ),
//                     ),
//                     child: const Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Нұсқаулық:',
//                           style: TextStyle(
//                             fontWeight: FontWeight.bold,
//                             color: Color(0xFF2D3250),
//                           ),
//                         ),
                        
//                         SizedBox(height: 8),
                        
//                         Text(
//                           '1. "PDF кітапты ашу" батырмасын басыңыз\n'
//                           '2. PDF браузерде ашылады\n'
//                           '3. Бет нөмірін қолмен енгізіп, прогресс сақтаңыз\n'
//                           '4. Келесі рет кіргенде, соңғы оқылған бетіңіз сақталады',
//                           style: TextStyle(
//                             color: Color(0xFF424769),
//                             height: 1.5,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
                  
//                   const SizedBox(height: 20),
                  
//                   // Ручное обновление прогресса
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       ElevatedButton(
//                         onPressed: () {
//                           if (_currentPage > 0) {
//                             setState(() {
//                               _currentPage--;
//                             });
//                             _saveReadingProgress();
//                           }
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: const Color(0xFF424769),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                         child: const Text('← Алдыңғы бет'),
//                       ),
                      
//                       const SizedBox(width: 16),
                      
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 8,
//                         ),
//                         decoration: BoxDecoration(
//                           color: const Color(0xFF2D3250),
//                           borderRadius: BorderRadius.circular(8),
//                         ),
//                         child: Text(
//                           '${_currentPage + 1}',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
                      
//                       const SizedBox(width: 16),
                      
//                       ElevatedButton(
//                         onPressed: () {
//                           setState(() {
//                             _currentPage++;
//                           });
//                           _saveReadingProgress();
//                         },
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: const Color(0xFF424769),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                         ),
//                         child: const Text('Келесі бет →'),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/book.dart';
import '../services/api_service.dart';
import 'dart:async';

class BookReaderScreen extends StatefulWidget {
  final Book book;
  final int initialPage;

  const BookReaderScreen({
    super.key,
    required this.book,
    this.initialPage = 0,
  });

  @override
  _BookReaderScreenState createState() => _BookReaderScreenState();
}

class _BookReaderScreenState extends State<BookReaderScreen> {
  final ApiService _apiService = ApiService();
  int _currentPage = 0;
  bool _isLoading = true;
  bool _isSaving = false;
  String? _coverImageUrl;
  String? _pdfUrl;
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _loadData();
    _pageController.addListener(_onPageChanged);
  }

  @override
  void dispose() {
    _pageController.removeListener(_onPageChanged);
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged() {
    final newPage = _pageController.page?.round() ?? 0;
    if (newPage != _currentPage) {
      setState(() {
        _currentPage = newPage;
      });
      _debouncedSaveProgress();
    }
  }

  Future<void> _loadData() async {
    try {
      final coverUrl = await widget.book.getCoverImageUrl();
      final pdfUrl = await widget.book.getBookFileUrl();
      
      await _loadReadingProgress();
      
      if (mounted) {
        setState(() {
          _coverImageUrl = coverUrl;
          _pdfUrl = pdfUrl;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Деректер жүктеу қатесі: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadReadingProgress() async {
    try {
      final response = await _apiService.getReadingProgress(widget.book.id);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final savedPage = data['lastPage'] ?? 0;
        
        if (savedPage > 0 && mounted) {
          setState(() {
            _currentPage = savedPage - 1;
          });
          _pageController.jumpToPage(_currentPage);
        }
      }
    } catch (e) {
      print('Прогресті жүктеу кезінде қате: $e');
    }
  }

  Timer? _saveTimer;
  void _debouncedSaveProgress() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), _saveReadingProgress);
  }

  Future<void> _saveReadingProgress() async {
    if (_isSaving) return;
    
    setState(() {
      _isSaving = true;
    });
    
    try {
      await _apiService.saveReadingProgress(
        widget.book.id,
        _currentPage + 1,
      );
    } catch (e) {
      print('Прогресті сақтау кезінде қате: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<void> _openPdfInBrowser() async {
    if (_pdfUrl == null || _pdfUrl!.isEmpty) {
      _showSnackbar('PDF файлы қолжетімді емес', isError: true);
      return;
    }
    
    try {
      if (await canLaunchUrl(Uri.parse(_pdfUrl!))) {
        await launchUrl(
          Uri.parse(_pdfUrl!),
          mode: LaunchMode.externalApplication,
        );
        
        await _saveReadingProgress();
        
        _showSnackbar('PDF файлы браузерде ашылуда...');
      } else {
        _showSnackbar('PDF файлын ашу мүмкін емес', isError: true);
      }
    } catch (e) {
      print('PDF ашу кезінде қате: $e');
      _showSnackbar('Қате: $e', isError: true);
    }
  }

  void _showSnackbar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? const Color(0xFFe63946) : const Color(0xFF43e97b),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _goToPreviousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToNextPage() {
    if (widget.book.pages == null || _currentPage < widget.book.pages! - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _isLoading
          ? const _LoadingWidget()
          : Column(
              children: [
                // AppBar с прогрессом
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFF667eea),
                        const Color(0xFF764ba2),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(20),
                      bottomRight: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      child: Column(
                        children: [
                          // Заголовок и кнопка назад
                          Row(
                            children: [
                              IconButton(
                                icon: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.arrow_back_rounded,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                onPressed: () => Navigator.pop(context),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      widget.book.title,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      widget.book.author,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white.withOpacity(0.8),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              if (_isSaving)
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Padding(
                                    padding: EdgeInsets.all(8),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  ),
                                )
                              else
                                IconButton(
                                  icon: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.2),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.check_circle_outline_rounded,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                  ),
                                  onPressed: _saveReadingProgress,
                                  tooltip: 'Прогресті сақтау',
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          
                          // Прогресс бар
                          Row(
                            children: [
                              Text(
                                '${_currentPage + 1}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: widget.book.pages != null && widget.book.pages! > 0
                                      ? (_currentPage + 1) / widget.book.pages!
                                      : 0,
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  color: Colors.white,
                                  minHeight: 6,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${widget.book.pages ?? '?'}',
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
                  ),
                ),
                
                // Основной контент
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: widget.book.pages ?? 100,
                    onPageChanged: (page) {
                      setState(() {
                        _currentPage = page;
                      });
                      _debouncedSaveProgress();
                    },
                    itemBuilder: (context, index) {
                      return _buildPageContent(index + 1);
                    },
                  ),
                ),
                
                // Нижняя панель навигации
                Container(
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 20,
                        offset: const Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Кнопка предыдущей страницы
                        ElevatedButton(
                          onPressed: _currentPage > 0 ? _goToPreviousPage : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFf0f2f5),
                            foregroundColor: const Color(0xFF1a1a2e),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.arrow_back_rounded, size: 18),
                              SizedBox(width: 8),
                              Text('Алдыңғы'),
                            ],
                          ),
                        ),
                        
                        // Номер текущей страницы
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_currentPage + 1}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        
                        // Кнопка следующей страницы
                        ElevatedButton(
                          onPressed: (widget.book.pages == null || _currentPage < widget.book.pages! - 1)
                              ? _goToNextPage
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFf0f2f5),
                            foregroundColor: const Color(0xFF1a1a2e),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          child: const Row(
                            children: [
                              Text('Келесі'),
                              SizedBox(width: 8),
                              Icon(Icons.arrow_forward_rounded, size: 18),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openPdfInBrowser,
        backgroundColor: const Color(0xFF667eea),
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.picture_as_pdf_rounded),
        label: const Text('PDF ашу'),
      ),
    );
  }

  Widget _buildPageContent(int pageNumber) {
    return Container(
      color: const Color(0xFFF8F9FA),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Обложка на первой странице
          if (pageNumber == 1) ...[
            Container(
              width: 180,
              height: 260,
              margin: const EdgeInsets.only(bottom: 30),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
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
            const SizedBox(height: 20),
            
            // Информация о книге на первой странице
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  Text(
                    widget.book.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1a1a2e),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.book.author,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      color: const Color(0xFF6c757d).withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFFf0f2f5),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      widget.book.genre,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6c757d),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            if (widget.book.description != null) ...[
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Text(
                  widget.book.description!,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: const Color(0xFF6c757d).withOpacity(0.9),
                    height: 1.6,
                  ),
                ),
              ),
            ],
          ] else ...[
            // Содержимое обычной страницы
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Бет $pageNumber',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1a1a2e),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Бұл беттің мазмұны қазіргі уақытта қолжетімді емес. '
                          'Толық кітапты оқу үшін "PDF ашу" батырмасын басыңыз.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: const Color(0xFF6c757d).withOpacity(0.8),
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Индикатор прогресса
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFf0f2f5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Прогресс',
                              style: TextStyle(
                                fontSize: 14,
                                color: const Color(0xFF6c757d).withOpacity(0.7),
                              ),
                            ),
                            Text(
                              '${((_currentPage + 1) / (widget.book.pages ?? 100) * 100).toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF667eea),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: (_currentPage + 1) / (widget.book.pages ?? 100),
                          backgroundColor: const Color(0xFFdee2e6),
                          color: const Color(0xFF667eea),
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          
          // Инструкция на первой странице
          if (pageNumber == 1) ...[
            const SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFf0f2f5),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFFdee2e6),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF667eea),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.info_outline_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Нұсқаулық',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1a1a2e),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '• Төмендегі "PDF ашу" батырмасымен кітаптың толық нұсқасына қол жеткізе аласыз\n'
                      '• Беттер арасында сол жақтағы түймелермен навигациялаңыз\n'
                      '• Прогресс автоматты түрде сақталады',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF6c757d),
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LoadingWidget extends StatelessWidget {
  const _LoadingWidget();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Center(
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
      ),
    );
  }
}