// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../models/book.dart';
// import '../services/api_service.dart';

// class PdfReaderScreen extends StatefulWidget {
//   final Book book;
//   final int initialPage;

//   const PdfReaderScreen({
//     super.key,
//     required this.book,
//     this.initialPage = 0,
//   });

//   @override
//   _PdfReaderScreenState createState() => _PdfReaderScreenState();
// }

// class _PdfReaderScreenState extends State<PdfReaderScreen> {
//   final ApiService _apiService = ApiService();
//   int _currentPage = 0;
//   int _totalPages = 100; // По умолчанию
//   bool _isLoading = true;
//   bool _isSaving = false;
//   final TextEditingController _pageInputController = TextEditingController();
//   bool _isPdfAvailable = false;

//   @override
//   void initState() {
//     super.initState();
//     _currentPage = widget.initialPage;
//     _pageInputController.text = (_currentPage + 1).toString();
//     _totalPages = widget.book.pages ?? 100;
//     _checkPdfAvailability();
//     _loadReadingProgress();
//   }

//   Future<void> _checkPdfAvailability() async {
//     try {
//       final pdfUrl = widget.book.bookFileUrl;
      
//       // Проверяем доступность PDF файла
//       _isPdfAvailable = true; // Предполагаем что файл доступен
      
//       setState(() {
//         _isLoading = false;
//       });
//     } catch (e) {
//       print('PDF тексеру кезінде қате: $e');
//       setState(() {
//         _isLoading = false;
//         _isPdfAvailable = false;
//       });
//     }
//   }

//   Future<void> _loadReadingProgress() async {
//     try {
//       final response = await _apiService.getReadingProgress(widget.book.id);
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         final savedPage = data['lastPage'] ?? 0;
        
//         if (savedPage > 0) {
//           setState(() {
//             _currentPage = savedPage - 1;
//             _pageInputController.text = savedPage.toString();
//           });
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
//       setState(() {
//         _isSaving = false;
//       });
//     }
//   }

//   Future<void> _openPdfInBrowser() async {
//     try {
//       final pdfUrl = widget.book.bookFileUrl;
//       print('PDF URL: $pdfUrl');
      
//       if (await canLaunchUrl(Uri.parse(pdfUrl))) {
//         await launchUrl(
//           Uri.parse(pdfUrl),
//           mode: LaunchMode.externalApplication,
//         );
        
//         // Сохраняем прогресс при открытии PDF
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

//   void _goToNextPage() {
//     if (_currentPage < _totalPages - 1) {
//       setState(() {
//         _currentPage++;
//         _pageInputController.text = (_currentPage + 1).toString();
//       });
//       _saveReadingProgress();
//     }
//   }

//   void _goToPreviousPage() {
//     if (_currentPage > 0) {
//       setState(() {
//         _currentPage--;
//         _pageInputController.text = (_currentPage + 1).toString();
//       });
//       _saveReadingProgress();
//     }
//   }

//   void _goToSpecificPage() {
//     try {
//       final pageNum = int.tryParse(_pageInputController.text);
//       if (pageNum != null && pageNum >= 1 && pageNum <= _totalPages) {
//         setState(() {
//           _currentPage = pageNum - 1;
//         });
//         _saveReadingProgress();
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('1-ден $_totalPages аралығындағы санды енгізіңіз')),
//         );
//       }
//     } catch (e) {
//       print('Бетке өту кезінде қате: $e');
//     }
//   }

//   Widget _buildBookContent() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(24),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           // Обложка книги
//           Container(
//             width: 200,
//             height: 300,
//             margin: const EdgeInsets.only(bottom: 20),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               color: const Color(0xFF424769).withOpacity(0.1),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 10,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: widget.book.hasCoverImage
//                 ? ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: Image.network(
//                       widget.book.coverImageUrl,
//                       fit: BoxFit.cover,
//                       errorBuilder: (context, error, stackTrace) {
//                         return const Icon(
//                           Icons.book,
//                           size: 60,
//                           color: Color(0xFF7077A1),
//                         );
//                       },
//                     ),
//                   )
//                 : const Icon(
//                     Icons.book,
//                     size: 60,
//                     color: Color(0xFF7077A1),
//                   ),
//           ),

//           // Название и автор
//           Text(
//             widget.book.title,
//             style: const TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//               color: Color(0xFF2D3250),
//             ),
//             textAlign: TextAlign.center,
//           ),
          
//           const SizedBox(height: 8),
          
//           Text(
//             widget.book.author,
//             style: const TextStyle(
//               fontSize: 20,
//               color: Color(0xFF7077A1),
//             ),
//             textAlign: TextAlign.center,
//           ),
          
//           const SizedBox(height: 16),
          
//           // Жанр
//           Container(
//             padding: const EdgeInsets.symmetric(
//               horizontal: 16,
//               vertical: 8,
//             ),
//             decoration: BoxDecoration(
//               color: const Color(0xFF424769).withOpacity(0.1),
//               borderRadius: BorderRadius.circular(20),
//             ),
//             child: Text(
//               widget.book.genre,
//               style: const TextStyle(
//                 color: Color(0xFF424769),
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
          
//           const SizedBox(height: 20),
          
//           // Описание книги
//           if (widget.book.description != null)
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 5,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Text(
//                 widget.book.description!,
//                 style: const TextStyle(
//                   fontSize: 16,
//                   height: 1.6,
//                   color: Color(0xFF424769),
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
          
//           const SizedBox(height: 30),
          
//           // Информация о книге
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF6F5F2),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(
//                 color: const Color(0xFF424769).withOpacity(0.3),
//               ),
//             ),
//             child: Column(
//               children: [
//                 const Text(
//                   'Кітап туралы ақпарат',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF2D3250),
//                   ),
//                 ),
                
//                 const SizedBox(height: 10),
                
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceAround,
//                   children: [
//                     _buildInfoItem('Беттер', '${widget.book.pages ?? 100}'),
//                     _buildInfoItem('Тілі', widget.book.language),
//                     _buildInfoItem('Формат', 'PDF'),
//                   ],
//                 ),
//               ],
//             ),
//           ),
          
//           const SizedBox(height: 30),
          
//           // Инструкция по чтению
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: const Color(0xFF2D3250),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: Column(
//               children: [
//                 const Icon(
//                   Icons.info,
//                   color: Colors.white,
//                   size: 40,
//                 ),
                
//                 const SizedBox(height: 10),
                
//                 const Text(
//                   'Кітапты оқу үшін',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.white,
//                   ),
//                 ),
                
//                 const SizedBox(height: 10),
                
//                 Text(
//                   _isPdfAvailable
//                       ? '"PDF Ашу" батырмасын басыңыз. Кітап браузерде ашылады. Бет нөмірін төмендегі батырмалармен өзгерте аласыз.'
//                       : 'Кітап қолжетімді емес. Басқа кітапты таңдаңыз.',
//                   style: const TextStyle(
//                     color: Colors.white70,
//                     height: 1.5,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoItem(String title, String value) {
//     return Column(
//       children: [
//         Text(
//           title,
//           style: const TextStyle(
//             color: Color(0xFF7077A1),
//             fontSize: 14,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: const TextStyle(
//             color: Color(0xFF2D3250),
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildProgressAndControls() {
//     return Column(
//       children: [
//         // Прогресс бар
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           color: const Color(0xFFF6F5F2),
//           child: Column(
//             children: [
//               LinearProgressIndicator(
//                 value: (_currentPage + 1) / _totalPages,
//                 backgroundColor: const Color(0xFF424769).withOpacity(0.2),
//                 color: const Color(0xFF2D3250),
//                 minHeight: 8,
//                 borderRadius: BorderRadius.circular(4),
//               ),
//               const SizedBox(height: 8),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text(
//                     'Бет ${_currentPage + 1}',
//                     style: const TextStyle(
//                       color: Color(0xFF2D3250),
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   Text(
//                     '$_totalPages беттің ${((_currentPage + 1) / _totalPages * 100).toStringAsFixed(1)}%',
//                     style: const TextStyle(
//                       color: Color(0xFF7077A1),
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
        
//         // Навигация
//         Container(
//           padding: const EdgeInsets.all(16),
//           color: const Color(0xFF2D3250),
//           child: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               IconButton(
//                 icon: const Icon(Icons.first_page, color: Colors.white),
//                 onPressed: () {
//                   setState(() {
//                     _currentPage = 0;
//                     _pageInputController.text = '1';
//                   });
//                   _saveReadingProgress();
//                 },
//               ),
//               IconButton(
//                 icon: const Icon(Icons.arrow_back, color: Colors.white),
//                 onPressed: _currentPage > 0 ? _goToPreviousPage : null,
//               ),
              
//               // Поле ввода страницы
//               Container(
//                 width: 120,
//                 height: 40,
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   children: [
//                     Expanded(
//                       child: TextField(
//                         controller: _pageInputController,
//                         keyboardType: TextInputType.number,
//                         textAlign: TextAlign.center,
//                         style: const TextStyle(
//                           color: Color(0xFF2D3250),
//                           fontWeight: FontWeight.bold,
//                         ),
//                         decoration: const InputDecoration(
//                           border: InputBorder.none,
//                           contentPadding: EdgeInsets.symmetric(horizontal: 8),
//                         ),
//                         onSubmitted: (_) => _goToSpecificPage(),
//                       ),
//                     ),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8),
//                       color: const Color(0xFF424769),
//                       child: Text(
//                         '/$_totalPages',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
              
//               IconButton(
//                 icon: const Icon(Icons.arrow_forward, color: Colors.white),
//                 onPressed: _currentPage < _totalPages - 1 ? _goToNextPage : null,
//               ),
//               IconButton(
//                 icon: const Icon(Icons.last_page, color: Colors.white),
//                 onPressed: () {
//                   setState(() {
//                     _currentPage = _totalPages - 1;
//                     _pageInputController.text = _totalPages.toString();
//                   });
//                   _saveReadingProgress();
//                 },
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF2D3250),
//         title: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               widget.book.title,
//               style: const TextStyle(fontSize: 16),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//             ),
//             Text(
//               '${_currentPage + 1}/$_totalPages бет',
//               style: const TextStyle(fontSize: 12),
//             ),
//           ],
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
//           if (_isPdfAvailable)
//             IconButton(
//               icon: const Icon(Icons.picture_as_pdf),
//               onPressed: _openPdfInBrowser,
//               tooltip: 'PDF ашу',
//             ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : Column(
//               children: [
//                 Expanded(
//                   child: _buildBookContent(),
//                 ),
//                 _buildProgressAndControls(),
//               ],
//             ),
//       floatingActionButton: _isPdfAvailable
//           ? FloatingActionButton.extended(
//               backgroundColor: const Color(0xFF2D3250),
//               icon: const Icon(Icons.picture_as_pdf),
//               label: const Text('PDF Ашу'),
//               onPressed: _openPdfInBrowser,
//             )
//           : null,
//     );
//   }

//   @override
//   void dispose() {
//     _pageInputController.dispose();
//     super.dispose();
//   }
// }
// pdf_reader_screen.dart файлы
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/book.dart';
import '../services/api_service.dart';

class PdfReaderScreen extends StatefulWidget {
  final Book book;
  final int initialPage;

  const PdfReaderScreen({
    super.key,
    required this.book,
    this.initialPage = 0,
  });

  @override
  _PdfReaderScreenState createState() => _PdfReaderScreenState();
}

class _PdfReaderScreenState extends State<PdfReaderScreen> {
  final ApiService _apiService = ApiService();
  int _currentPage = 0;
  int _totalPages = 100;
  bool _isLoading = true;
  bool _isSaving = false;
  final TextEditingController _pageInputController = TextEditingController();
  bool _isPdfAvailable = false;
  String? _coverImageUrl;
  String? _pdfUrl;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _pageInputController.text = (_currentPage + 1).toString();
    _totalPages = widget.book.pages ?? 100;
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      // Сурет пен PDF URL жүктеу
      final coverUrl = await widget.book.getCoverImageUrl();
      final pdfUrl = await widget.book.getBookFileUrl();
      
      // PDF қолжетімділігін тексеру
      _isPdfAvailable = pdfUrl.isNotEmpty;
      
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
          _isPdfAvailable = false;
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
        
        if (savedPage > 0) {
          if (mounted) {
            setState(() {
              _currentPage = savedPage - 1;
              _pageInputController.text = savedPage.toString();
            });
          }
        }
      }
    } catch (e) {
      print('Прогресті жүктеу кезінде қате: $e');
    }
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PDF файлы қолжетімді емес')),
      );
      return;
    }
    
    try {
      if (await canLaunchUrl(Uri.parse(_pdfUrl!))) {
        await launchUrl(
          Uri.parse(_pdfUrl!),
          mode: LaunchMode.externalApplication,
        );
        
        await _saveReadingProgress();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('PDF файлы браузерде ашылуда...'),
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PDF файлын ашу мүмкін емес')),
        );
      }
    } catch (e) {
      print('PDF ашу кезінде қате: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Қате: $e')),
      );
    }
  }

  void _goToNextPage() {
    if (_currentPage < _totalPages - 1) {
      setState(() {
        _currentPage++;
        _pageInputController.text = (_currentPage + 1).toString();
      });
      _saveReadingProgress();
    }
  }

  void _goToPreviousPage() {
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
        _pageInputController.text = (_currentPage + 1).toString();
      });
      _saveReadingProgress();
    }
  }

  void _goToSpecificPage() {
    try {
      final pageNum = int.tryParse(_pageInputController.text);
      if (pageNum != null && pageNum >= 1 && pageNum <= _totalPages) {
        setState(() {
          _currentPage = pageNum - 1;
        });
        _saveReadingProgress();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('1-ден $_totalPages аралығындағы санды енгізіңіз')),
        );
      }
    } catch (e) {
      print('Бетке өту кезінде қате: $e');
    }
  }

  Widget _buildBookContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Обложка книги
          Container(
            width: 200,
            height: 300,
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: const Color(0xFF424769).withOpacity(0.1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: _coverImageUrl != null && _coverImageUrl!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _coverImageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.book,
                          size: 60,
                          color: Color(0xFF7077A1),
                        );
                      },
                    ),
                  )
                : const Icon(
                    Icons.book,
                    size: 60,
                    color: Color(0xFF7077A1),
                  ),
          ),

          // Название и автор
          Text(
            widget.book.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3250),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 8),
          
          Text(
            widget.book.author,
            style: const TextStyle(
              fontSize: 20,
              color: Color(0xFF7077A1),
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 16),
          
          // Жанр
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF424769).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              widget.book.genre,
              style: const TextStyle(
                color: Color(0xFF424769),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Описание книги
          if (widget.book.description != null)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                widget.book.description!,
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  color: Color(0xFF424769),
                ),
                textAlign: TextAlign.center,
              ),
            ),
          
          const SizedBox(height: 30),
          
          // Информация о книге
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F5F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF424769).withOpacity(0.3),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Кітап туралы ақпарат',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3250),
                  ),
                ),
                
                const SizedBox(height: 10),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildInfoItem('Беттер', '${widget.book.pages ?? 100}'),
                    _buildInfoItem('Тілі', widget.book.language),
                    _buildInfoItem('Формат', 'PDF'),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 30),
          
          // Инструкция по чтению
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF2D3250),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.info,
                  color: Colors.white,
                  size: 40,
                ),
                
                const SizedBox(height: 10),
                
                const Text(
                  'Кітапты оқу үшін',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                
                const SizedBox(height: 10),
                
                Text(
                  _isPdfAvailable
                      ? '"PDF Ашу" батырмасын басыңыз. Кітап браузерде ашылады. Бет нөмірін төмендегі батырмалармен өзгерте аласыз.'
                      : 'Кітап қолжетімді емес. Басқа кітапты таңдаңыз.',
                  style: const TextStyle(
                    color: Colors.white70,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Color(0xFF7077A1),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Color(0xFF2D3250),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressAndControls() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          color: const Color(0xFFF6F5F2),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: (_currentPage + 1) / _totalPages,
                backgroundColor: const Color(0xFF424769).withOpacity(0.2),
                color: const Color(0xFF2D3250),
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Бет ${_currentPage + 1}',
                    style: const TextStyle(
                      color: Color(0xFF2D3250),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '$_totalPages беттің ${((_currentPage + 1) / _totalPages * 100).toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Color(0xFF7077A1),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        Container(
          padding: const EdgeInsets.all(16),
          color: const Color(0xFF2D3250),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.first_page, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _currentPage = 0;
                    _pageInputController.text = '1';
                  });
                  _saveReadingProgress();
                },
              ),
              IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: _currentPage > 0 ? _goToPreviousPage : null,
              ),
              
              Container(
                width: 120,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _pageInputController,
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF2D3250),
                          fontWeight: FontWeight.bold,
                        ),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onSubmitted: (_) => _goToSpecificPage(),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      color: const Color(0xFF424769),
                      child: Text(
                        '/$_totalPages',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              IconButton(
                icon: const Icon(Icons.arrow_forward, color: Colors.white),
                onPressed: _currentPage < _totalPages - 1 ? _goToNextPage : null,
              ),
              IconButton(
                icon: const Icon(Icons.last_page, color: Colors.white),
                onPressed: () {
                  setState(() {
                    _currentPage = _totalPages - 1;
                    _pageInputController.text = _totalPages.toString();
                  });
                  _saveReadingProgress();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D3250),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.book.title,
              style: const TextStyle(fontSize: 16),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '${_currentPage + 1}/$_totalPages бет',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            ),
          if (_isPdfAvailable)
            IconButton(
              icon: const Icon(Icons.picture_as_pdf),
              onPressed: _openPdfInBrowser,
              tooltip: 'PDF ашу',
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: _buildBookContent(),
                ),
                _buildProgressAndControls(),
              ],
            ),
      floatingActionButton: _isPdfAvailable
          ? FloatingActionButton.extended(
              backgroundColor: const Color(0xFF2D3250),
              icon: const Icon(Icons.picture_as_pdf),
              label: const Text('PDF Ашу'),
              onPressed: _openPdfInBrowser,
            )
          : null,
    );
  }

  @override
  void dispose() {
    _pageInputController.dispose();
    super.dispose();
  }
}

//КЕРЕК ЕМЕС ФАЙЛ МЫНАУ ШШС