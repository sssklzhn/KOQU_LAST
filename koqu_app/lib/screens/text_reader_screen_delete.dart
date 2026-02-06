import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/book.dart';
import '../services/api_service.dart';

class TextReaderScreen extends StatefulWidget {
  final Book book;
  final int initialPage;

  const TextReaderScreen({
    super.key,
    required this.book,
    this.initialPage = 0,
  });

  @override
  _TextReaderScreenState createState() => _TextReaderScreenState();
}

class _TextReaderScreenState extends State<TextReaderScreen> {
  final ApiService _apiService = ApiService();
  String _textContent = '';
  List<String> _pages = [];
  int _currentPage = 0;
  bool _isLoading = true;
  bool _isSaving = false;
  final ScrollController _scrollController = ScrollController();
  String? _bookFileUrl;

  @override
  void initState() {
    super.initState();
    _currentPage = widget.initialPage;
    _loadTextContent();
  }

  Future<void> _loadTextContent() async {
    try {
      // ЖАҢА: bookFileUrl алу
      _bookFileUrl = await widget.book.getBookFileUrl();
      
      if (_bookFileUrl == null || _bookFileUrl!.isEmpty) {
        throw Exception('Кітап файлы табылмады');
      }
      
      final response = await http.get(Uri.parse(_bookFileUrl!));
      
      if (response.statusCode == 200) {
        setState(() {
          _textContent = utf8.decode(response.bodyBytes);
          _splitIntoPages();
          _isLoading = false;
        });
        
        // Прогресті жүктеу
        await _loadReadingProgress();
      } else {
        throw Exception('Кітап жүктеу сәтсіз: ${response.statusCode}');
      }
    } catch (e) {
      print('Текст жүктеу кезінде қате: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _splitIntoPages() {
    final words = _textContent.split(' ');
    final pages = <String>[];
    String currentPage = '';
    int wordCount = 0;
    
    for (final word in words) {
      currentPage += '$word ';
      wordCount++;
      
      // Шамамен 250 сөз бір бетке
      if (wordCount >= 250) {
        pages.add(currentPage);
        currentPage = '';
        wordCount = 0;
      }
    }
    
    if (currentPage.isNotEmpty) {
      pages.add(currentPage);
    }
    
    setState(() {
      _pages = pages;
    });
  }

  Future<void> _loadReadingProgress() async {
    try {
      final response = await _apiService.getReadingProgress(widget.book.id);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final savedPage = data['lastPage'] ?? 0;
        
        if (savedPage > 0) {
          setState(() {
            _currentPage = savedPage - 1;
          });
          
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollController.animateTo(
              0,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          });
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
      setState(() {
        _isSaving = false;
      });
    }
  }

  void _goToNextPage() {
    if (_currentPage < _pages.length - 1) {
      setState(() {
        _currentPage++;
      });
      _saveReadingProgress();
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _goToPreviousPage() {
    if (_currentPage > 0) {
      setState(() {
        _currentPage--;
      });
      _saveReadingProgress();
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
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
              'Бет: ${_currentPage + 1}${_pages.isNotEmpty ? '/${_pages.length}' : ''}',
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
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pages.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error,
                        size: 64,
                        color: Colors.red,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Кітап мазмұны бос немесе қолжетімсіз',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF424769),
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Кітап PDF форматта болуы мүмкін',
                        style: TextStyle(
                          color: Color(0xFF7077A1),
                        ),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  controller: _scrollController,
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    color: const Color(0xFFF6F5F2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Кітап туралы ақпарат
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.only(bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.book.title,
                                style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D3250),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.book.author,
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Color(0xFF7077A1),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF424769).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  widget.book.genre,
                                  style: const TextStyle(
                                    color: Color(0xFF424769),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Кітап мазмұны
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Бет ${_currentPage + 1}',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D3250),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _pages[_currentPage],
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.8,
                                  color: Color(0xFF424769),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 20),
                        
                        // Прогресс
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF424769).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Прогресс',
                                style: const TextStyle(
                                  color: Color(0xFF2D3250),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${_currentPage + 1} / ${_pages.length} бет',
                                style: const TextStyle(
                                  color: Color(0xFF7077A1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        color: const Color(0xFF2D3250),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.first_page, color: Colors.white),
              onPressed: () {
                setState(() {
                  _currentPage = 0;
                });
                _saveReadingProgress();
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
            ),
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: _currentPage > 0 ? _goToPreviousPage : null,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${_currentPage + 1}',
                style: const TextStyle(
                  color: Color(0xFF2D3250),
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward, color: Colors.white),
              onPressed: _currentPage < _pages.length - 1 ? _goToNextPage : null,
            ),
            IconButton(
              icon: const Icon(Icons.last_page, color: Colors.white),
              onPressed: () {
                setState(() {
                  _currentPage = _pages.length - 1;
                });
                _saveReadingProgress();
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}

//КЕРЕК ЕМЕС ФАЙЛ МЫНАУ ШШС