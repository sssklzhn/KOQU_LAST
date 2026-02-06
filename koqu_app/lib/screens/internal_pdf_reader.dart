// // screens/internal_pdf_reader.dart - с добавленным коллбэком
// import 'dart:convert';
// import 'dart:developer';
// import 'dart:js' as js;
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import '../models/book.dart';
// import '../services/api_service.dart';

// class InternalPdfReaderScreen extends StatefulWidget {
//   final Book book;
//   final int initialPage;
//   final Function(int)? onPageChanged; // Добавляем коллбэк

//   const InternalPdfReaderScreen({
//     super.key,
//     required this.book,
//     this.initialPage = 0,
//     this.onPageChanged,
//   });

//   @override
//   _InternalPdfReaderScreenState createState() => _InternalPdfReaderScreenState();
// }

// class _InternalPdfReaderScreenState extends State<InternalPdfReaderScreen> {
//   final ApiService _apiService = ApiService();
//   bool _isLoading = true;
//   bool _isSaving = false;
//   String? _pdfUrl;
//   String? _errorMessage;
//   int _lastPage = 0;
//   bool _useGoogleDocs = false;
//   bool _pdfLoaded = false;
//   bool _pdfViewerClosed = false;
//   bool _pdfViewerActive = false;
//   String? _currentPdfUrl;

//   @override
//   void initState() {
//     super.initState();
//     _lastPage = widget.initialPage;
    
//     log('=== InternalPdfReaderScreen ИНИЦИАЛИЗАЦИЯ ===');
//     log('Книга: ${widget.book.title}');
//     log('Начальная страница: $_lastPage');
    
//     _setupJavaScriptCallback();
//     _loadPdf();
//     _loadReadingProgress();
//   }

//   void _setupJavaScriptCallback() {
//     if (kIsWeb) {
//       // Устанавливаем коллбэк для JavaScript
//       js.context['flutterPDFCallback'] = (String event) {
//         log('📄 JavaScript callback: $event');
        
//         if (event == 'loaded' && mounted) {
//           setState(() {
//             _pdfLoaded = true;
//             _pdfViewerActive = true;
//           });
//         } else if (event == 'closed' && mounted) {
//           if (!_pdfViewerClosed) {
//             _pdfViewerClosed = true;
//             _pdfViewerActive = false;
//             // Возвращаемся назад с текущей страницей
//             Future.delayed(const Duration(milliseconds: 300), () {
//               if (mounted) {
//                 Navigator.of(context).pop(_lastPage);
//               }
//             });
//           }
//         } else if (event == 'error' && mounted) {
//           setState(() {
//             _errorMessage = 'PDF жүктелмеді. Қайта жүктеуді басыңыз.';
//             _pdfViewerActive = false;
//           });
//         }
//       };
//     }
//   }

//   Future<void> _loadPdf() async {
//     log('=== ЗАГРУЗКА PDF ===');
    
//     try {
//       // Формируем прямой URL к файлу
//       final baseUrl = 'http://192.168.1.67:5000/uploads/'; //172.20.10.2 192.168.1.67
//       String fileName = widget.book.bookFile.trim();
      
//       // Исправляем возможные ошибки в именах файлов
//       if (fileName.isEmpty) {
//         if (widget.book.title.contains('Абай жолы')) {
//           fileName = 'abaijoly.pdf';
//         } else if (widget.book.title.contains('Ғашықтар')) {
//           fileName = 'gashyqtar.pdf';
//         } else if (widget.book.title.contains('поэтикалық')) {
//           fileName = 'abay_poetry.pdf';
//         } else {
//           fileName = 'gashyqtar.pdf';
//         }
//       }
      
//       final pdfUrl = '$baseUrl$fileName';
//       log('📄 PDF URL: $pdfUrl');
      
//       if (mounted) {
//         setState(() {
//           _pdfUrl = pdfUrl;
//           _currentPdfUrl = pdfUrl;
//           _isLoading = false;
//         });
//       }
      
//       // Ждем немного чтобы Flutter успел отрендериться
//       await Future.delayed(const Duration(milliseconds: 300));
      
//       // Показываем PDF в JavaScript просмотрщике
//       _showPdfInViewer();
      
//       log('✅ PDF готов к отображению');
      
//     } catch (e) {
//       log('❌ ОШИБКА: $e');
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//           _errorMessage = 'PDF ашу мүмкін емес: ${e.toString()}';
//         });
//       }
//     }
//   }

//   void _showPdfInViewer() {
//     if (_pdfUrl == null) return;
    
//     if (kIsWeb) {
//       // Сбрасываем флаги
//       _pdfViewerClosed = false;
//       _pdfLoaded = false;
      
//       // Даем время DOM элементам инициализироваться
//       Future.delayed(const Duration(milliseconds: 100), () {
//         // Проверяем, готов ли PDF Viewer
//         final pdfViewer = js.context['pdfViewer'];
//         if (pdfViewer != null && pdfViewer['show'] != null) {
//           try {
//             final result = pdfViewer.callMethod('show', [_pdfUrl, widget.book.title, _useGoogleDocs]);
//             if (result == false) {
//               log('⚠️ PDF Viewer вернул false, возможно DOM элементы не готовы');
//               // Пробуем еще раз через секунду
//               Future.delayed(const Duration(seconds: 1), () {
//                 pdfViewer.callMethod('show', [_pdfUrl, widget.book.title, _useGoogleDocs]);
//               });
//             }
//           } catch (e) {
//             log('❌ Ошибка при вызове show PDF Viewer: $e');
//             // Запасной вариант: открываем в новой вкладке
//             _openInNewTab();
//           }
//         } else {
//           log('❌ PDF Viewer не найден в JavaScript');
//           _openInNewTab();
//         }
//       });
//     }
//   }

//   void _openInNewTab() {
//     if (_pdfUrl != null && kIsWeb) {
//       js.context.callMethod('open', [_pdfUrl, '_blank']);
//     }
//   }

//   void _hidePdfViewer() {
//     if (kIsWeb) {
//       final pdfViewer = js.context['pdfViewer'];
//       if (pdfViewer != null && pdfViewer['hide'] != null) {
//         try {
//           pdfViewer.callMethod('hide');
//         } catch (e) {
//           log('❌ Ошибка при скрытии PDF Viewer: $e');
//         }
//       }
//     }
//   }

//   Future<void> _loadReadingProgress() async {
//     try {
//       final response = await _apiService.getReadingProgress(widget.book.id);
      
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         final savedPage = data['lastPage'] ?? 0;
//         log('💾 Сохраненная страница: $savedPage');
        
//         if (mounted) {
//           setState(() {
//             _lastPage = savedPage;
//           });
//         }
//       }
//     } catch (e) {
//       log('❌ Ошибка загрузки прогресса: $e');
//     }
//   }

//   Future<void> _saveReadingProgress() async {
//     if (_isSaving) return;
    
//     log('💾 Сохраняем страницу: $_lastPage');
    
//     setState(() {
//       _isSaving = true;
//     });
    
//     try {
//       await _apiService.saveReadingProgress(
//         widget.book.id,
//         _lastPage,
//       );
//       log('✅ Прогресс сохранен');
      
//       // Вызываем коллбэк если он установлен
//       if (widget.onPageChanged != null) {
//         widget.onPageChanged!(_lastPage);
//       }
      
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Бет сақталды'),
//             duration: Duration(seconds: 2),
//           ),
//         );
//       }
//     } catch (e) {
//       log('❌ Ошибка сохранения: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Қате: ${e.toString()}'),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isSaving = false;
//         });
//       }
//     }
//   }

//   void _toggleGoogleDocs() {
//     setState(() {
//       _useGoogleDocs = !_useGoogleDocs;
//     });
    
//     if (kIsWeb) {
//       final pdfViewer = js.context['pdfViewer'];
//       if (pdfViewer != null && pdfViewer['toggleMode'] != null) {
//         pdfViewer.callMethod('toggleMode');
//       }
//     }
//   }

//   void _openExternalNewTab() {
//     if (_pdfUrl != null && kIsWeb) {
//       final pdfViewer = js.context['pdfViewer'];
//       if (pdfViewer != null && pdfViewer['openInNewTab'] != null) {
//         pdfViewer.callMethod('openInNewTab');
//       } else {
//         js.context.callMethod('open', [_pdfUrl, '_blank']);
//       }
//     }
//   }

//   @override
//   void dispose() {
//     // Очищаем коллбэк
//     if (kIsWeb) {
//       js.context['flutterPDFCallback'] = null;
//     }
//     super.dispose();
//   }

//   void _retryLoadPdf() {
//     log('🔄 Повторная загрузка');
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//       _pdfLoaded = false;
//       _pdfViewerClosed = false;
//       _pdfViewerActive = false;
//     });
//     _loadPdf();
//   }

//   void _manualClose() {
//     _hidePdfViewer();
//     if (mounted) {
//       // Возвращаем текущую страницу при закрытии
//       Navigator.of(context).pop(_lastPage);
//     }
//   }

//   // Метод для обновления текущей страницы
//   void _updatePage(int page) {
//     if (page != _lastPage) {
//       _lastPage = page;
      
//       // Автосохранение каждые 5 страниц
//       if (page % 5 == 0) {
//         _saveReadingProgress();
//       }
      
//       // Вызываем коллбэк
//       if (widget.onPageChanged != null) {
//         widget.onPageChanged!(page);
//       }
//     }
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
//               _isLoading ? 'Жүктелуде...' : 
//               (_pdfLoaded ? 'PDF ашылды' : 
//               (_pdfViewerActive ? 'PDF ашылуда...' : 'PDF жабылды')),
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
//           if (_errorMessage == null && _pdfUrl != null)
//             PopupMenuButton<String>(
//               icon: const Icon(Icons.more_vert),
//               onSelected: (value) {
//                 if (value == 'toggle_viewer') {
//                   _toggleGoogleDocs();
//                 } else if (value == 'new_tab') {
//                   _openExternalNewTab();
//                 } else if (value == 'close_manual') {
//                   _manualClose();
//                 }
//               },
//               itemBuilder: (context) => [
//                 PopupMenuItem(
//                   value: 'toggle_viewer',
//                   child: Text(_useGoogleDocs ? 'Тікелей ашу' : 'Google Docs арқылы ашу'),
//                 ),
//                 const PopupMenuItem(
//                   value: 'new_tab',
//                   child: Text('Жаңа қойрықшада ашу'),
//                 ),
//                 const PopupMenuItem(
//                   value: 'close_manual',
//                   child: Text('Қолмен жабу'),
//                 ),
//               ],
//             ),
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _retryLoadPdf,
//             tooltip: 'Қайта жүктеу',
//           ),
//         ],
//       ),
//       body: _buildBody(),
//       floatingActionButton: _buildFab(),
//     );
//   }

//   Widget _buildBody() {
//     if (_isLoading) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             CircularProgressIndicator(),
//             SizedBox(height: 20),
//             Text(
//               'PDF жүктелуде...',
//               style: TextStyle(color: Color(0xFF7077A1)),
//             ),
//           ],
//         ),
//       );
//     }

//     if (_errorMessage != null) {
//       return Center(
//         child: Padding(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(
//                 Icons.error_outline,
//                 size: 64,
//                 color: Colors.red[300],
//               ),
//               const SizedBox(height: 20),
//               const Text(
//                 'PDF ашу мүмкін емес',
//                 style: TextStyle(
//                   fontSize: 18,
//                   color: Color(0xFF2D3250),
//                   fontWeight: FontWeight.bold,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 10),
//               Text(
//                 _errorMessage!,
//                 style: const TextStyle(
//                   color: Color(0xFF7077A1),
//                   fontSize: 14,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               const SizedBox(height: 30),
//               ElevatedButton(
//                 onPressed: _retryLoadPdf,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF2D3250),
//                   minimumSize: const Size(200, 50),
//                 ),
//                 child: const Text(
//                   'Қайта жүктеу',
//                   style: TextStyle(fontSize: 16),
//                 ),
//               ),
//               const SizedBox(height: 16),
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: const Text(
//                   'Артқа қайту',
//                   style: TextStyle(fontSize: 16),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     // Показываем информацию о PDF
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(
//             Icons.picture_as_pdf,
//             size: 100,
//             color: const Color(0xFF2D3250),
//           ),
//           const SizedBox(height: 20),
//           Text(
//             _pdfLoaded ? 'PDF ашылды' : 
//             (_pdfViewerActive ? 'PDF ашылуда...' : 'PDF жабылды'),
//             style: const TextStyle(
//               fontSize: 18,
//               color: Color(0xFF2D3250),
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             widget.book.title,
//             style: const TextStyle(
//               color: Color(0xFF7077A1),
//               fontSize: 16,
//             ),
//             textAlign: TextAlign.center,
//           ),
//           const SizedBox(height: 10),
//           Text(
//             _currentPdfUrl != null ? 'Файл: ${_currentPdfUrl!.split('/').last}' : '',
//             style: const TextStyle(
//               color: Color(0xFF424769),
//               fontSize: 12,
//               fontStyle: FontStyle.italic,
//             ),
//           ),
//           const SizedBox(height: 20),
//           if (!_pdfLoaded && _pdfViewerActive)
//             const CircularProgressIndicator(),
//           const SizedBox(height: 20),
//           const Text(
//             'PDF толық экран режимінде ашылады',
//             style: TextStyle(
//               color: Color(0xFF424769),
//               fontSize: 14,
//               fontStyle: FontStyle.italic,
//             ),
//           ),
//           const SizedBox(height: 10),
//           const Text(
//             'Жабу үшін жоғарғы оң жақтағы түймені басыңыз',
//             style: TextStyle(
//               color: Color(0xFF7077A1),
//               fontSize: 12,
//             ),
//           ),
//           const SizedBox(height: 20),
//           ElevatedButton(
//             onPressed: _manualClose,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF2D3250),
//             ),
//             child: const Text('PDF жабу және артқа қайту'),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget? _buildFab() {
//     if (_isLoading || _errorMessage != null || !_pdfLoaded) {
//       return null;
//     }

//     return FloatingActionButton(
//       backgroundColor: const Color(0xFF2D3250),
//       child: Icon(_isSaving ? Icons.done : Icons.bookmark),
//       onPressed: _isSaving ? null : _saveReadingProgress,
//       tooltip: 'Ағымдағы бетті сақтау',
//     );
//   }
// }
// screens/internal_pdf_reader.dart - с добавленным коллбэком
import 'dart:convert';
import 'dart:developer';
import 'dart:js' as js;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/api_service.dart';

class InternalPdfReaderScreen extends StatefulWidget {
  final Book book;
  final int initialPage;
  final Function(int)? onPageChanged;

  const InternalPdfReaderScreen({
    super.key,
    required this.book,
    this.initialPage = 0,
    this.onPageChanged,
  });

  @override
  _InternalPdfReaderScreenState createState() => _InternalPdfReaderScreenState();
}

class _InternalPdfReaderScreenState extends State<InternalPdfReaderScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  bool _isSaving = false;
  String? _pdfUrl;
  String? _errorMessage;
  int _lastPage = 0;
  bool _useGoogleDocs = false;
  bool _pdfLoaded = false;
  bool _pdfViewerClosed = false;
  bool _pdfViewerActive = false;
  String? _currentPdfUrl;

  @override
  void initState() {
    super.initState();
    _lastPage = widget.initialPage;
    
    _setupJavaScriptCallback();
    _loadPdf();
    _loadReadingProgress();
  }

  void _setupJavaScriptCallback() {
    if (kIsWeb) {
      js.context['flutterPDFCallback'] = (String event) {
        log('JavaScript callback: $event');
        
        if (event == 'loaded' && mounted) {
          setState(() {
            _pdfLoaded = true;
            _pdfViewerActive = true;
          });
        } else if (event == 'closed' && mounted) {
          if (!_pdfViewerClosed) {
            _pdfViewerClosed = true;
            _pdfViewerActive = false;
            Future.delayed(const Duration(milliseconds: 300), () {
              if (mounted) {
                Navigator.of(context).pop(_lastPage);
              }
            });
          }
        } else if (event == 'error' && mounted) {
          setState(() {
            _errorMessage = 'PDF жүктелмеді. Қайта жүктеуді басыңыз.';
            _pdfViewerActive = false;
          });
        }
      };
    }
  }

  Future<void> _loadPdf() async {
    try {
      final baseUrl = 'http://172.20.10.2:5000/uploads/';
      String fileName = widget.book.bookFile.trim();
      
      if (fileName.isEmpty) {
        if (widget.book.title.contains('Абай жолы')) {
          fileName = 'abaijoly.pdf';
        } else if (widget.book.title.contains('Ғашықтар')) {
          fileName = 'gashyqtar.pdf';
        } else if (widget.book.title.contains('поэтикалық')) {
          fileName = 'abay_poetry.pdf';
        } else {
          fileName = 'gashyqtar.pdf';
        }
      }
      
      final pdfUrl = '$baseUrl$fileName';
      
      if (mounted) {
        setState(() {
          _pdfUrl = pdfUrl;
          _currentPdfUrl = pdfUrl;
          _isLoading = false;
        });
      }
      
      await Future.delayed(const Duration(milliseconds: 300));
      _showPdfInViewer();
      
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'PDF ашу мүмкін емес: ${e.toString()}';
        });
      }
    }
  }

  void _showPdfInViewer() {
    if (_pdfUrl == null) return;
    
    if (kIsWeb) {
      _pdfViewerClosed = false;
      _pdfLoaded = false;
      
      Future.delayed(const Duration(milliseconds: 100), () {
        final pdfViewer = js.context['pdfViewer'];
        if (pdfViewer != null && pdfViewer['show'] != null) {
          try {
            pdfViewer.callMethod('show', [_pdfUrl, widget.book.title, _useGoogleDocs]);
          } catch (e) {
            _openInNewTab();
          }
        } else {
          _openInNewTab();
        }
      });
    }
  }

  void _openInNewTab() {
    if (_pdfUrl != null && kIsWeb) {
      js.context.callMethod('open', [_pdfUrl, '_blank']);
    }
  }

  void _hidePdfViewer() {
    if (kIsWeb) {
      final pdfViewer = js.context['pdfViewer'];
      if (pdfViewer != null && pdfViewer['hide'] != null) {
        try {
          pdfViewer.callMethod('hide');
        } catch (e) {
          log('Error hiding PDF Viewer: $e');
        }
      }
    }
  }

  Future<void> _loadReadingProgress() async {
    try {
      final response = await _apiService.getReadingProgress(widget.book.id);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final savedPage = data['lastPage'] ?? 0;
        
        if (mounted) {
          setState(() {
            _lastPage = savedPage;
          });
        }
      }
    } catch (e) {
      log('Error loading progress: $e');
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
        _lastPage,
      );
      
      if (widget.onPageChanged != null) {
        widget.onPageChanged!(_lastPage);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Бет сақталды'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Қате: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _toggleGoogleDocs() {
    setState(() {
      _useGoogleDocs = !_useGoogleDocs;
    });
    
    if (kIsWeb) {
      final pdfViewer = js.context['pdfViewer'];
      if (pdfViewer != null && pdfViewer['toggleMode'] != null) {
        pdfViewer.callMethod('toggleMode');
      }
    }
  }

  void _openExternalNewTab() {
    if (_pdfUrl != null && kIsWeb) {
      final pdfViewer = js.context['pdfViewer'];
      if (pdfViewer != null && pdfViewer['openInNewTab'] != null) {
        pdfViewer.callMethod('openInNewTab');
      } else {
        js.context.callMethod('open', [_pdfUrl, '_blank']);
      }
    }
  }

  @override
  void dispose() {
    if (kIsWeb) {
      js.context['flutterPDFCallback'] = null;
    }
    super.dispose();
  }

  void _retryLoadPdf() {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _pdfLoaded = false;
      _pdfViewerClosed = false;
      _pdfViewerActive = false;
    });
    _loadPdf();
  }

  void _manualClose() {
    _hidePdfViewer();
    if (mounted) {
      Navigator.of(context).pop(_lastPage);
    }
  }

  void _updatePage(int page) {
    if (page != _lastPage) {
      _lastPage = page;
      
      if (page % 5 == 0) {
        _saveReadingProgress();
      }
      
      if (widget.onPageChanged != null) {
        widget.onPageChanged!(page);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          onPressed: _manualClose,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.book.title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              _getStatusText(),
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.7),
              ),
            ),
          ],
        ),
        actions: _buildAppBarActions(),
      ),
      body: _buildBody(),
      floatingActionButton: _buildFloatingActionButton(),
    );
  }

  List<Widget> _buildAppBarActions() {
    return [
      if (_isSaving)
        Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
        ),
      if (_errorMessage == null && _pdfUrl != null)
        PopupMenuButton<String>(
          icon: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.more_vert_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          onSelected: (value) => _handleMenuSelection(value),
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'toggle_viewer',
              child: Row(
                children: [
                  Icon(
                    _useGoogleDocs ? Icons.picture_as_pdf_rounded : Icons.drive_file_move_rounded,
                    color: const Color(0xFF1a1a2e),
                  ),
                  const SizedBox(width: 12),
                  Text(_useGoogleDocs ? 'Тікелей ашу' : 'Google Docs арқылы ашу'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'new_tab',
              child: Row(
                children: [
                  Icon(Icons.open_in_new_rounded, color: Color(0xFF1a1a2e)),
                  SizedBox(width: 12),
                  Text('Жаңа қойрықшада ашу'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'close_manual',
              child: Row(
                children: [
                  Icon(Icons.close_rounded, color: Color(0xFFe63946)),
                  SizedBox(width: 12),
                  Text('Қолмен жабу', style: TextStyle(color: Color(0xFFe63946))),
                ],
              ),
            ),
          ],
        ),
      IconButton(
        icon: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.refresh_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
        onPressed: _retryLoadPdf,
        tooltip: 'Қайта жүктеу',
      ),
    ];
  }

  void _handleMenuSelection(String value) {
    switch (value) {
      case 'toggle_viewer':
        _toggleGoogleDocs();
        break;
      case 'new_tab':
        _openExternalNewTab();
        break;
      case 'close_manual':
        _manualClose();
        break;
    }
  }

  String _getStatusText() {
    if (_isLoading) return 'Жүктелуде...';
    if (_pdfLoaded) return 'PDF ашылды ✓';
    if (_pdfViewerActive) return 'PDF ашылуда...';
    if (_pdfViewerClosed) return 'PDF жабылды';
    return 'PDF дайын';
  }

  Widget _buildBody() {
    if (_isLoading) {
      return _buildLoadingView();
    }

    if (_errorMessage != null) {
      return _buildErrorView();
    }

    return _buildPdfView();
  }

  Widget _buildLoadingView() {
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
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF667eea).withOpacity(0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.picture_as_pdf_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'PDF жүктелуде',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.book.title,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          const CircularProgressIndicator(
            color: Color(0xFF667eea),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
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
                color: const Color(0xFFe63946).withOpacity(0.1),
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
              'PDF ашу мүмкін емес',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _retryLoadPdf,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF667eea),
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded),
                  SizedBox(width: 10),
                  Text(
                    'Қайта жүктеу',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () => Navigator.pop(context),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white.withOpacity(0.7),
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
              child: const Text('Артқа қайту'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPdfView() {
    return Column(
      children: [
        // Progress bar
        if (_pdfViewerActive)
          Container(
            height: 4,
            color: const Color(0xFF667eea),
            child: LinearProgressIndicator(
              backgroundColor: Colors.transparent,
              color: const Color(0xFF764ba2),
            ),
          ),
        
        // Main content
        Expanded(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // PDF Icon
                Container(
                  width: 120,
                  height: 120,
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
                  child: const Icon(
                    Icons.picture_as_pdf_rounded,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 24),
                
                // Status indicator
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(
                    color: _pdfLoaded 
                        ? const Color(0xFF43e97b).withOpacity(0.1)
                        : const Color(0xFF667eea).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: _pdfLoaded 
                          ? const Color(0xFF43e97b)
                          : const Color(0xFF667eea),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _pdfLoaded ? Icons.check_circle_rounded : Icons.timelapse_rounded,
                        size: 16,
                        color: _pdfLoaded ? const Color(0xFF43e97b) : const Color(0xFF667eea),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        _pdfLoaded ? 'PDF ашылды ✓' : 'PDF ашылуда...',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _pdfLoaded ? const Color(0xFF43e97b) : const Color(0xFF667eea),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                
                // Book info
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: Column(
                    children: [
                      Text(
                        widget.book.title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          height: 1.3,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.book.author,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      
                      // File info
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.1),
                          ),
                        ),
                        child: Column(
                          children: [
                            const Row(
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: Color(0xFF667eea),
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Файл ақпараты',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _currentPdfUrl != null 
                                  ? _currentPdfUrl!.split('/').last
                                  : 'Файл атауы белгісіз',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.6),
                                fontStyle: FontStyle.italic,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                
                // Instructions
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 40),
                  child: Text(
                    'PDF толық экран режимінде ашылады\n'
                    'Жабу үшін жоғарғы сол жақтағы түймені басыңыз',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white70,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                
                // Action buttons
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: _manualClose,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: Colors.white.withOpacity(0.2)),
                        ),
                        elevation: 0,
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.close_rounded, size: 18),
                          SizedBox(width: 8),
                          Text('PDF жабу'),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget? _buildFloatingActionButton() {
    if (_isLoading || _errorMessage != null || !_pdfLoaded) {
      return null;
    }

    return FloatingActionButton(
      onPressed: _isSaving ? null : _saveReadingProgress,
      backgroundColor: const Color(0xFF667eea),
      foregroundColor: Colors.white,
      elevation: 4,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF667eea).withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(
          _isSaving ? Icons.check_rounded : Icons.bookmark_add_rounded,
          size: 24,
        ),
      ),
    );
  }
}