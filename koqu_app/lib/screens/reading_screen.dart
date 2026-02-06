// // screens/reading_screen.dart - полный обновленный файл
// import 'package:flutter/material.dart';
// import '../models/book.dart';
// import 'internal_pdf_reader.dart';

// class ReadingScreen extends StatefulWidget {
//   final Book book;
//   final int initialPage;

//   const ReadingScreen({
//     super.key,
//     required this.book,
//     this.initialPage = 0,
//   });

//   @override
//   State<ReadingScreen> createState() => _ReadingScreenState();
// }

// class _ReadingScreenState extends State<ReadingScreen> {
//   int _currentPage = 0;
//   bool _isSaving = false;

//   @override
//   void initState() {
//     super.initState();
//     _currentPage = widget.initialPage;
//   }

//   Future<void> _saveProgress() async {
//     if (_isSaving) return;
    
//     setState(() {
//       _isSaving = true;
//     });
    
//     try {
//       // Здесь вызов API для сохранения прогресса
//       // await ApiService().saveReadingProgress(widget.book.id, _currentPage);
      
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Прогресс сақталды'),
//             duration: Duration(seconds: 2),
//           ),
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Қате: $e'),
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

//   void _onPageChanged(int page) {
//     if (_currentPage != page) {
//       _currentPage = page;
      
//       // Автосохранение каждые 5 страниц или в конце
//       if (page % 5 == 0 || page >= (widget.book.pages ?? 0)) {
//         _saveProgress();
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         // Сохраняем прогресс при закрытии
//         await _saveProgress();
        
//         // Возвращаем текущую страницу в библиотеку
//         Navigator.of(context).pop(_currentPage);
//         return false; // Предотвращаем стандартное поведение
//       },
//       child: Scaffold(
//         appBar: AppBar(
//           backgroundColor: const Color(0xFF2D3250),
//           title: Text(
//             widget.book.title,
//             style: const TextStyle(fontSize: 16),
//             maxLines: 1,
//             overflow: TextOverflow.ellipsis,
//           ),
//           leading: IconButton(
//             icon: const Icon(Icons.arrow_back),
//             onPressed: () async {
//               await _saveProgress();
//               Navigator.of(context).pop(_currentPage);
//             },
//           ),
//           actions: [
//             if (_isSaving)
//               const Padding(
//                 padding: EdgeInsets.all(8.0),
//                 child: SizedBox(
//                   width: 20,
//                   height: 20,
//                   child: CircularProgressIndicator(
//                     strokeWidth: 2,
//                     color: Colors.white,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         body: InternalPdfReaderScreen(
//           book: widget.book,
//           initialPage: widget.initialPage,
//           onPageChanged: _onPageChanged,
//         ),
//         floatingActionButton: FloatingActionButton(
//           backgroundColor: const Color(0xFF2D3250),
//           child: Icon(_isSaving ? Icons.done : Icons.save),
//           onPressed: _isSaving ? null : _saveProgress,
//           tooltip: 'Прогресті сақтау',
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/book.dart';
import 'internal_pdf_reader.dart';

class ReadingScreen extends StatefulWidget {
  final Book book;
  final int initialPage;

  const ReadingScreen({
    super.key,
    required this.book,
    this.initialPage = 0,
  });

  @override
  State<ReadingScreen> createState() => _ReadingScreenState();
}

class _ReadingScreenState extends State<ReadingScreen> {
  int _currentPage = 0;
  bool _isSaving = false;
  bool _showControls = true;
  Timer? _hideControlsTimer;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _startHideControlsTimer();
  }

  void _startHideControlsTimer() {
    _hideControlsTimer?.cancel();
    _hideControlsTimer = Timer(const Duration(seconds: 3), () {
      if (mounted && _showControls) {
        setState(() {
          _showControls = false;
        });
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
    if (_showControls) {
      _startHideControlsTimer();
    }
  }

  Future<void> _saveProgress() async {
    if (_isSaving) return;
    
    setState(() {
      _isSaving = true;
    });
    
    try {
      // Здесь вызов API для сохранения прогресса
      // await ApiService().saveReadingProgress(widget.book.id, _currentPage);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Прогресс сақталды'),
            backgroundColor: const Color(0xFF43e97b),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Қате: $e'),
            backgroundColor: const Color(0xFFe63946),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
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

  void _onPageChanged(int page) {
    if (_currentPage != page) {
      setState(() {
        _currentPage = page;
        _showControls = true;
      });
      
      _startHideControlsTimer();
      
      // Автосохранение каждые 5 страниц или в конце
      if (page % 5 == 0 || page >= (widget.book.pages ?? 0)) {
        _saveProgress();
      }
    }
  }

  @override
  void dispose() {
    _hideControlsTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final totalPages = widget.book.pages ?? 0;
    final progress = totalPages > 0 ? _currentPage / totalPages : 0.0;

    return WillPopScope(
      onWillPop: () async {
        // Сохраняем прогресс при закрытии
        await _saveProgress();
        
        // Возвращаем текущую страницу в библиотеку
        Navigator.of(context).pop(_currentPage);
        return false; // Предотвращаем стандартное поведение
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // PDF Reader
            Positioned.fill(
              child: GestureDetector(
                onTap: _toggleControls,
                child: InternalPdfReaderScreen(
                  book: widget.book,
                  initialPage: widget.initialPage,
                  onPageChanged: _onPageChanged,
                ),
              ),
            ),
            
            // Верхняя панель управления
            AnimatedPositioned(
              top: _showControls ? 0 : -100,
              left: 0,
              right: 0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withOpacity(0.8),
                      Colors.black.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            // Кнопка назад
                            GestureDetector(
                              onTap: () async {
                                await _saveProgress();
                                Navigator.of(context).pop(_currentPage);
                              },
                              child: Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.arrow_back_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                              ),
                            ),
                            
                            const SizedBox(width: 16),
                            
                            // Информация о книге
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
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
                            
                            // Индикатор сохранения
                            if (_isSaving)
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  shape: BoxShape.circle,
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.all(8),
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Прогресс бар
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: progress,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF667eea),
                                    Color(0xFF764ba2),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 8),
                        
                        // Информация о страницах
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Бет $_currentPage',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              '${(progress * 100).toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                            Text(
                              totalPages > 0 ? '$totalPages бет' : '?',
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
            ),
            
            // Нижняя панель управления
            AnimatedPositioned(
              bottom: _showControls ? 0 : -100,
              left: 0,
              right: 0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withOpacity(0.8),
                      Colors.black.withOpacity(0.3),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Быстрая навигация
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.skip_previous_rounded),
                                    color: Colors.white,
                                    onPressed: _currentPage > 0
                                        ? () {
                                            // Навигация к предыдущей странице
                                            // Вызываем callback с предыдущей страницей
                                            _onPageChanged(_currentPage - 1);
                                          }
                                        : null,
                                  ),
                                  const SizedBox(width: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF667eea),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      '${_currentPage + 1}',
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  IconButton(
                                    icon: const Icon(Icons.skip_next_rounded),
                                    color: Colors.white,
                                    onPressed: totalPages > 0 && _currentPage < totalPages - 1
                                        ? () {
                                            // Навигация к следующей странице
                                            _onPageChanged(_currentPage + 1);
                                          }
                                        : null,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Кнопки действий
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            // Кнопка быстрого сохранения
                            _buildActionButton(
                              icon: _isSaving 
                                  ? Icons.check_rounded 
                                  : Icons.bookmark_border_rounded,
                              label: 'Сақтау',
                              onTap: _saveProgress,
                              color: const Color(0xFF667eea),
                            ),
                            
                            // Кнопка настройки отображения
                            _buildActionButton(
                              icon: Icons.settings_rounded,
                              label: 'Баптау',
                              onTap: () {
                                // Настройки отображения
                              },
                              color: Colors.white,
                            ),
                            
                            // Кнопка быстрого перехода
                            _buildActionButton(
                              icon: Icons.search_rounded,
                              label: 'Табу',
                              onTap: () {
                                // Поиск по тексту
                              },
                              color: Colors.white,
                            ),
                            
                            // Кнопка выхода
                            _buildActionButton(
                              icon: Icons.close_rounded,
                              label: 'Шығу',
                              onTap: () async {
                                await _saveProgress();
                                Navigator.of(context).pop(_currentPage);
                              },
                              color: const Color(0xFFe63946),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            
            // Индикатор текущей страницы (по центру)
            if (!_showControls)
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '${_currentPage + 1}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            
            // Кнопка показа/скрытия управления
            if (!_showControls)
              Positioned(
                bottom: 16,
                right: 16,
                child: GestureDetector(
                  onTap: _toggleControls,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.menu_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withOpacity(0.3),
              ),
            ),
            child: Icon(
              icon,
              color: color,
              size: 22,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.white.withOpacity(0.8),
          ),
        ),
      ],
    );
  }
}