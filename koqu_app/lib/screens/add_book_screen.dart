// import 'dart:convert';
// import 'dart:html' as html;
// import 'package:flutter/material.dart';
// import '../services/api_service.dart';
// import 'package:flutter/services.dart';

// class AddBookScreen extends StatefulWidget {
//   const AddBookScreen({super.key});

//   @override
//   _AddBookScreenState createState() => _AddBookScreenState();
// }

// class _AddBookScreenState extends State<AddBookScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final ApiService _apiService = ApiService();
  
//   // Контроллеры
//   final TextEditingController _titleController = TextEditingController();
//   final TextEditingController _authorController = TextEditingController();
//   final TextEditingController _genreController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _pagesController = TextEditingController();
  
//   // Файлы
//   html.File? _bookFile;
//   html.File? _coverImage;
  
//   // Переменные состояния
//   String _language = 'kz';
//   bool _isLoading = false;
//   String _errorMessage = '';
//   String _successMessage = '';
//   String _bookFileName = 'PDF файл таңдаңыз...';
//   String _coverImageName = 'Сурет таңдаңыз...';
  
//   void _showError(String message) {
//     setState(() {
//       _errorMessage = message;
//       _successMessage = '';
//     });
    
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.red,
//       ),
//     );
//   }
  
//   void _showSuccess(String message) {
//     setState(() {
//       _successMessage = message;
//       _errorMessage = '';
//     });
    
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(message),
//         backgroundColor: Colors.green,
//       ),
//     );
//   }
  
//   // Выбор PDF файла
//   Future<void> _selectBookFile() async {
//     try {
//       final input = html.FileUploadInputElement();
//       input.accept = '.pdf';
//       input.click();
      
//       await input.onChange.first;
      
//       if (input.files != null && input.files!.isNotEmpty) {
//         final file = input.files!.first;
        
//         // Проверяем тип файла
//         if (!file.name.toLowerCase().endsWith('.pdf')) {
//           _showError('Тек PDF файлдар рұқсат етілген');
//           return;
//         }
        
//         // Проверяем размер файла (макс 50MB)
//         if (file.size > 50 * 1024 * 1024) {
//           _showError('Файл өлшемі тым үлкен (макс. 50MB)');
//           return;
//         }
        
//         setState(() {
//           _bookFile = file;
//           _bookFileName = '${file.name} (${_formatFileSize(file.size)})';
//         });
        
//         print('📄 Выбран файл книги: ${file.name}, размер: ${file.size} байт');
//       }
//     } catch (e) {
//       _showError('Файл таңдау қатесі: $e');
//     }
//   }
  
//   // Выбор изображения
//   Future<void> _selectCoverImage() async {
//     try {
//       final input = html.FileUploadInputElement();
//       input.accept = 'image/*';
//       input.click();
      
//       await input.onChange.first;
      
//       if (input.files != null && input.files!.isNotEmpty) {
//         final file = input.files!.first;
        
//         // Проверяем тип файла
//         if (!file.type.startsWith('image/')) {
//           _showError('Тек сурет файлдары рұқсат етілген');
//           return;
//         }
        
//         // Проверяем размер файла (макс 10MB)
//         if (file.size > 10 * 1024 * 1024) {
//           _showError('Сурет өлшемі тым үлкен (макс. 10MB)');
//           return;
//         }
        
//         setState(() {
//           _coverImage = file;
//           _coverImageName = '${file.name} (${_formatFileSize(file.size)})';
//         });
        
//         print('🖼️ Выбран файл обложки: ${file.name}, размер: ${file.size} байт');
//       }
//     } catch (e) {
//       _showError('Сурет таңдау қатесі: $e');
//     }
//   }
  
//   // Форматирование размера файла
//   String _formatFileSize(int bytes) {
//     if (bytes < 1024) return '$bytes B';
//     if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
//     return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
//   }
  
//   Future<void> _submitForm() async {
//     // Валидация формы
//     if (!_formKey.currentState!.validate()) return;
    
//     if (_bookFile == null) {
//       _showError('PDF файл таңдаңыз');
//       return;
//     }
    
//     setState(() {
//       _isLoading = true;
//       _errorMessage = '';
//       _successMessage = '';
//     });
    
//     try {
//       print('📤 Начинаем загрузку книги...');
      
//       // Загружаем файл
//       final response = await _apiService.uploadBookWebWithFiles(
//         title: _titleController.text,
//         author: _authorController.text,
//         genre: _genreController.text,
//         description: _descriptionController.text.isNotEmpty 
//             ? _descriptionController.text 
//             : null,
//         pages: _pagesController.text.isNotEmpty 
//             ? int.tryParse(_pagesController.text) 
//             : null,
//         language: _language,
//         bookFile: _bookFile,
//         coverImage: _coverImage,
//       );
      
//       final data = json.decode(response.body);
      
//       print('📥 Ответ сервера: $data');
      
//       if (response.statusCode == 201 || (data['success'] == true)) {
//         _showSuccess(data['message'] ?? 'Кітап сәтті қосылды!');
        
//         // Очистить форму через 2 секунды
//         Future.delayed(const Duration(seconds: 2), () {
//           if (mounted) {
//             _resetForm();
//           }
//         });
//       } else {
//         _showError(data['error'] ?? 'Қате пайда болды (код: ${response.statusCode})');
//       }
//     } catch (e) {
//       print('❌ Ошибка при отправке: $e');
//       _showError('Жүктеу қатесі: $e');
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     }
//   }
  
//   // Сброс формы
//   void _resetForm() {
//     _formKey.currentState?.reset();
//     setState(() {
//       _language = 'kz';
//       _bookFile = null;
//       _coverImage = null;
//       _bookFileName = 'PDF файл таңдаңыз...';
//       _coverImageName = 'Сурет таңдаңыз...';
//     });
//   }
  
//   Future<void> _addSampleBooks() async {
//     setState(() {
//       _isLoading = true;
//     });
    
//     try {
//       final response = await _apiService.addSampleBooks();
//       final data = json.decode(response.body);
      
//       if (data['success'] == true) {
//         _showSuccess('${data['added']} кітап қосылды');
//       } else {
//         _showError(data['error'] ?? 'Үлгі кітаптарды қосу қатесі');
//       }
//     } catch (e) {
//       _showError('Қате: $e');
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }
  
//   void _fillExampleData() {
//     setState(() {
//       _titleController.text = 'Ғашықтар';
//       _authorController.text = 'Ілияс Есенберлин';
//       _genreController.text = 'Әдебиет';
//       _descriptionController.text = 'Қазақ даласының табиғаты мен адамдардың өмірі туралы шығарма';
//       _pagesController.text = '280';
//     });
//   }
  
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF2D3250),
//         title: const Text('Кітап қосу'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.help),
//             tooltip: 'Анықтама',
//             onPressed: () {
//               showDialog(
//                 context: context,
//                 builder: (context) => AlertDialog(
//                   title: const Text('Кітап қосу туралы'),
//                   content: const Text(
//                     'Кітап қосу үшін:\n'
//                     '1. Кітап ақпаратын толтырыңыз\n'
//                     '2. PDF файлды таңдаңыз (міндетті)\n'
//                     '3. Сурет таңдаңыз (міндетті емес)\n'
//                     '4. "Кітап қосу" түймесін басыңыз\n'
//                     '\nҚолдау көрсетілетін файлдар:\n'
//                     '• PDF файлдар (макс. 50MB)\n'
//                     '• Суреттер: JPG, PNG (макс. 10MB)'
//                   ),
//                   actions: [
//                     TextButton(
//                       onPressed: () => Navigator.pop(context),
//                       child: const Text('Түсінікті'),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(20),
//               child: Form(
//                 key: _formKey,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Заголовок
//                     const Text(
//                       'Жаңа кітап қосу',
//                       style: TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF2D3250),
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     const Text(
//                       'Компьютерден PDF файлды жүктеңіз',
//                       style: TextStyle(
//                         color: Color(0xFF7077A1),
//                       ),
//                     ),
                    
//                     const SizedBox(height: 20),
                    
//                     // Сообщения об ошибке/успехе
//                     if (_errorMessage.isNotEmpty)
//                       Container(
//                         padding: const EdgeInsets.all(12),
//                         margin: const EdgeInsets.only(bottom: 15),
//                         decoration: BoxDecoration(
//                           color: Colors.red.shade50,
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(color: Colors.red.shade200),
//                         ),
//                         child: Row(
//                           children: [
//                             const Icon(Icons.error, color: Colors.red),
//                             const SizedBox(width: 10),
//                             Expanded(child: Text(_errorMessage)),
//                           ],
//                         ),
//                       ),
                    
//                     if (_successMessage.isNotEmpty)
//                       Container(
//                         padding: const EdgeInsets.all(12),
//                         margin: const EdgeInsets.only(bottom: 15),
//                         decoration: BoxDecoration(
//                           color: Colors.green.shade50,
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(color: Colors.green.shade200),
//                         ),
//                         child: Row(
//                           children: [
//                             const Icon(Icons.check_circle, color: Colors.green),
//                             const SizedBox(width: 10),
//                             Expanded(child: Text(_successMessage)),
//                           ],
//                         ),
//                       ),
                    
//                     // Основная форма
//                     _buildTextField(
//                       controller: _titleController,
//                       label: 'Кітап атауы*',
//                       hint: 'Мысалы: Абай жолы',
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Атауын енгізіңіз';
//                         }
//                         return null;
//                       },
//                     ),
                    
//                     const SizedBox(height: 15),
                    
//                     _buildTextField(
//                       controller: _authorController,
//                       label: 'Автор*',
//                       hint: 'Мысалы: Мухтар Ауэзов',
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Авторды енгізіңіз';
//                         }
//                         return null;
//                       },
//                     ),
                    
//                     const SizedBox(height: 15),
                    
//                     _buildTextField(
//                       controller: _genreController,
//                       label: 'Жанр*',
//                       hint: 'Мысалы: Әдебиет, Тарих',
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Жанрды енгізіңіз';
//                         }
//                         return null;
//                       },
//                     ),
                    
//                     const SizedBox(height: 15),
                    
//                     _buildTextField(
//                       controller: _descriptionController,
//                       label: 'Сипаттама',
//                       hint: 'Кітап сипаттамасы',
//                       maxLines: 3,
//                     ),
                    
//                     const SizedBox(height: 15),
                    
//                     Row(
//                       children: [
//                         Expanded(
//                           flex: 2,
//                           child: _buildTextField(
//                             controller: _pagesController,
//                             label: 'Беттер саны',
//                             hint: 'Мысалы: 250',
//                             keyboardType: TextInputType.number,
//                           ),
//                         ),
//                         const SizedBox(width: 15),
//                         Expanded(
//                           flex: 2,
//                           child: _buildDropdown(),
//                         ),
//                       ],
//                     ),
                    
//                     const SizedBox(height: 20),
                    
//                     // Выбор файлов
//                     const Text(
//                       'Файлдарды жүктеу',
//                       style: TextStyle(
//                         fontSize: 18,
//                         fontWeight: FontWeight.w600,
//                         color: Color(0xFF2D3250),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
                    
//                     // PDF файл
//                     Card(
//                       elevation: 2,
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Row(
//                               children: [
//                                 Icon(Icons.picture_as_pdf, color: Colors.red),
//                                 SizedBox(width: 10),
//                                 Text(
//                                   'PDF файл*',
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 16,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 10),
//                             Text(
//                               _bookFileName,
//                               style: TextStyle(
//                                 color: _bookFile != null 
//                                     ? Colors.green 
//                                     : Colors.grey[700],
//                               ),
//                             ),
//                             const SizedBox(height: 15),
//                             ElevatedButton.icon(
//                               icon: const Icon(Icons.attach_file),
//                               label: const Text('PDF файл таңдау'),
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: const Color(0xFF2D3250),
//                               ),
//                               onPressed: _selectBookFile,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
                    
//                     const SizedBox(height: 15),
                    
//                     // Обложка
//                     Card(
//                       elevation: 2,
//                       child: Padding(
//                         padding: const EdgeInsets.all(16),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             const Row(
//                               children: [
//                                 Icon(Icons.image, color: Colors.blue),
//                                 SizedBox(width: 10),
//                                 Text(
//                                   'Кітап обложкасы (міндетті емес)',
//                                   style: TextStyle(
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 16,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 10),
//                             Text(
//                               _coverImageName,
//                               style: TextStyle(
//                                 color: _coverImage != null 
//                                     ? Colors.green 
//                                     : Colors.grey[700],
//                               ),
//                             ),
//                             const SizedBox(height: 15),
//                             OutlinedButton.icon(
//                               icon: const Icon(Icons.photo),
//                               label: const Text('Сурет таңдау'),
//                               style: OutlinedButton.styleFrom(
//                                 side: const BorderSide(color: Color(0xFF2D3250)),
//                               ),
//                               onPressed: _selectCoverImage,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
                    
//                     const SizedBox(height: 30),
                    
//                     // Кнопки
//                     Column(
//                       crossAxisAlignment: CrossAxisAlignment.stretch,
//                       children: [
//                         ElevatedButton.icon(
//                           icon: const Icon(Icons.add_circle),
//                           label: const Text('Кітап қосу'),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xFF2D3250),
//                             padding: const EdgeInsets.symmetric(vertical: 15),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                           ),
//                           onPressed: _submitForm,
//                         ),
                        
//                         const SizedBox(height: 15),
                        
//                         Row(
//                           children: [
//                             Expanded(
//                               child: OutlinedButton.icon(
//                                 icon: const Icon(Icons.library_add),
//                                 label: const Text('Үлгі кітаптарды қосу'),
//                                 style: OutlinedButton.styleFrom(
//                                   padding: const EdgeInsets.symmetric(vertical: 15),
//                                   side: const BorderSide(color: Color(0xFF2D3250)),
//                                 ),
//                                 onPressed: _addSampleBooks,
//                               ),
//                             ),
//                             const SizedBox(width: 10),
//                             OutlinedButton.icon(
//                               icon: const Icon(Icons.auto_stories),
//                               label: const Text('Үлгілер'),
//                               style: OutlinedButton.styleFrom(
//                                 padding: const EdgeInsets.symmetric(
//                                   horizontal: 20,
//                                   vertical: 15,
//                                 ),
//                                 side: const BorderSide(color: Color(0xFF424769)),
//                               ),
//                               onPressed: _fillExampleData,
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
                    
//                     // Подсказка
//                     const SizedBox(height: 20),
//                     Card(
//                       color: const Color(0xFFF6F5F2),
//                       child: Padding(
//                         padding: const EdgeInsets.all(12),
//                         child: Row(
//                           children: [
//                             const Icon(Icons.info, color: Color(0xFF2D3250)),
//                             const SizedBox(width: 10),
//                             Expanded(
//                               child: Text(
//                                 'PDF файл міндетті түрде қажет. Сурет таңдау міндетті емес.',
//                                 style: TextStyle(
//                                   color: Colors.grey[700],
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
  
//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     String? hint,
//     int maxLines = 1,
//     TextInputType? keyboardType,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       decoration: InputDecoration(
//         labelText: label,
//         hintText: hint,
//         border: const OutlineInputBorder(),
//         filled: true,
//         fillColor: Colors.white,
//       ),
//       maxLines: maxLines,
//       keyboardType: keyboardType,
//       validator: validator,
//     );
//   }
  
//   Widget _buildDropdown() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Тіл',
//           style: TextStyle(
//             fontSize: 14,
//             color: Color(0xFF424769),
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         const SizedBox(height: 8),
//         DropdownButtonFormField<String>(
//           value: _language,
//           decoration: const InputDecoration(
//             border: OutlineInputBorder(),
//             filled: true,
//             fillColor: Colors.white,
//           ),
//           items: const [
//             DropdownMenuItem(
//               value: 'kz',
//               child: Text('Қазақша'),
//             ),
//             DropdownMenuItem(
//               value: 'ru',
//               child: Text('Орысша'),
//             ),
//             DropdownMenuItem(
//               value: 'en',
//               child: Text('Ағылшынша'),
//             ),
//           ],
//           onChanged: (value) {
//             setState(() {
//               _language = value ?? 'kz';
//             });
//           },
//         ),
//       ],
//     );
//   }
// }
import 'dart:convert';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'package:flutter/services.dart';

class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  _AddBookScreenState createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  final _formKey = GlobalKey<FormState>();
  final ApiService _apiService = ApiService();
  
  // Контроллеры
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _authorController = TextEditingController();
  final TextEditingController _genreController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _pagesController = TextEditingController();
  
  // Файлы
  html.File? _bookFile;
  html.File? _coverImage;
  
  // Переменные состояния
  String _language = 'kz';
  bool _isLoading = false;
  String _errorMessage = '';
  String _successMessage = '';
  String _bookFileName = 'PDF файл таңдаңыз...';
  String _coverImageName = 'Сурет таңдаңыз...';
  
  void _showError(String message) {
    setState(() {
      _errorMessage = message;
      _successMessage = '';
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
  
  void _showSuccess(String message) {
    setState(() {
      _successMessage = message;
      _errorMessage = '';
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
  
  // Выбор PDF файла
  Future<void> _selectBookFile() async {
    try {
      final input = html.FileUploadInputElement();
      input.accept = '.pdf';
      input.click();
      
      await input.onChange.first;
      
      if (input.files != null && input.files!.isNotEmpty) {
        final file = input.files!.first;
        
        // Проверяем тип файла
        if (!file.name.toLowerCase().endsWith('.pdf')) {
          _showError('Тек PDF файлдар рұқсат етілген');
          return;
        }
        
        // Проверяем размер файла (макс 50MB)
        if (file.size > 50 * 1024 * 1024) {
          _showError('Файл өлшемі тым үлкен (макс. 50MB)');
          return;
        }
        
        setState(() {
          _bookFile = file;
          _bookFileName = '${file.name} (${_formatFileSize(file.size)})';
        });
        
        print('📄 Выбран файл книги: ${file.name}, размер: ${file.size} байт');
      }
    } catch (e) {
      _showError('Файл таңдау қатесі: $e');
    }
  }
  
  // Выбор изображения
  Future<void> _selectCoverImage() async {
    try {
      final input = html.FileUploadInputElement();
      input.accept = 'image/*';
      input.click();
      
      await input.onChange.first;
      
      if (input.files != null && input.files!.isNotEmpty) {
        final file = input.files!.first;
        
        // Проверяем тип файла
        if (!file.type.startsWith('image/')) {
          _showError('Тек сурет файлдары рұқсат етілген');
          return;
        }
        
        // Проверяем размер файла (макс 10MB)
        if (file.size > 10 * 1024 * 1024) {
          _showError('Сурет өлшемі тым үлкен (макс. 10MB)');
          return;
        }
        
        setState(() {
          _coverImage = file;
          _coverImageName = '${file.name} (${_formatFileSize(file.size)})';
        });
        
        print('🖼️ Выбран файл обложки: ${file.name}, размер: ${file.size} байт');
      }
    } catch (e) {
      _showError('Сурет таңдау қатесі: $e');
    }
  }
  
  // Форматирование размера файла
  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }
  
  Future<void> _submitForm() async {
    // Валидация формы
    if (!_formKey.currentState!.validate()) return;
    
    if (_bookFile == null) {
      _showError('PDF файл таңдаңыз');
      return;
    }
    
    setState(() {
      _isLoading = true;
      _errorMessage = '';
      _successMessage = '';
    });
    
    try {
      print('📤 Начинаем загрузку книги...');
      
      // Загружаем файл
      final response = await _apiService.uploadBookWebWithFiles(
        title: _titleController.text,
        author: _authorController.text,
        genre: _genreController.text,
        description: _descriptionController.text.isNotEmpty 
            ? _descriptionController.text 
            : null,
        pages: _pagesController.text.isNotEmpty 
            ? int.tryParse(_pagesController.text) 
            : null,
        language: _language,
        bookFile: _bookFile,
        coverImage: _coverImage,
      );
      
      final data = json.decode(response.body);
      
      print('📥 Ответ сервера: $data');
      
      if (response.statusCode == 201 || (data['success'] == true)) {
        _showSuccess(data['message'] ?? 'Кітап сәтті қосылды!');
        
        // Очистить форму через 2 секунды
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) {
            _resetForm();
          }
        });
      } else {
        _showError(data['error'] ?? 'Қате пайда болды (код: ${response.statusCode})');
      }
    } catch (e) {
      print('❌ Ошибка при отправке: $e');
      _showError('Жүктеу қатесі: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  
  // Сброс формы
  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      _language = 'kz';
      _bookFile = null;
      _coverImage = null;
      _bookFileName = 'PDF файл таңдаңыз...';
      _coverImageName = 'Сурет таңдаңыз...';
    });
  }
  
  Future<void> _addSampleBooks() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      final response = await _apiService.addSampleBooks();
      final data = json.decode(response.body);
      
      if (data['success'] == true) {
        _showSuccess('${data['added']} кітап қосылды');
      } else {
        _showError(data['error'] ?? 'Үлгі кітаптарды қосу қатесі');
      }
    } catch (e) {
      _showError('Қате: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
  
  void _fillExampleData() {
    setState(() {
      _titleController.text = 'Ғашықтар';
      _authorController.text = 'Ілияс Есенберлин';
      _genreController.text = 'Әдебиет';
      _descriptionController.text = 'Қазақ даласының табиғаты мен адамдардың өмірі туралы шығарма';
      _pagesController.text = '280';
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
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
                      'Кітап жүктелуде...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Бір сәт күтіңіз',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Container(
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
              child: CustomScrollView(
                slivers: [
                  SliverAppBar(
                    expandedHeight: 120,
                    collapsedHeight: 60,
                    pinned: true,
                    floating: true,
                    backgroundColor: const Color(0xFF1A1F38),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    scrolledUnderElevation: 2,
                    flexibleSpace: FlexibleSpaceBar(
                      centerTitle: false,
                      titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
                      expandedTitleScale: 1.2,
                      title: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF3A3F5C),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.add_circle_rounded,
                              color: Color(0xFF6C63FF),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Кітап қосу',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                'Жаңа кітапты кітапханаға қосыңыз',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    actions: [
                      Container(
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF3A3F5C),
                            width: 2,
                          ),
                        ),
                        child: IconButton(
                          icon: const Icon(
                            Icons.help_outline_rounded,
                            color: Color(0xFF6C63FF),
                            size: 20,
                          ),
                          onPressed: () {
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF6C63FF).withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: const Icon(
                                              Icons.info_rounded,
                                              color: Color(0xFF6C63FF),
                                              size: 24,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          const Text(
                                            'Кітап қосу туралы',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      const Text(
                                        'Кітап қосу үшін:\n'
                                        '1. Кітап ақпаратын толтырыңыз\n'
                                        '2. PDF файлды таңдаңыз (міндетті)\n'
                                        '3. Сурет таңдаңыз (міндетті емес)\n'
                                        '4. "Кітап қосу" түймесін басыңыз\n'
                                        '\nҚолдау көрсетілетін файлдар:\n'
                                        '• PDF файлдар (макс. 50MB)\n'
                                        '• Суреттер: JPG, PNG (макс. 10MB)',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 13,
                                          height: 1.6,
                                        ),
                                      ),
                                      const SizedBox(height: 24),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton(
                                          onPressed: () => Navigator.pop(context),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: const Color(0xFF6C63FF),
                                            padding: const EdgeInsets.symmetric(vertical: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: const Text(
                                            'Түсінікті',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                          tooltip: 'Анықтама',
                        ),
                      ),
                    ],
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Форма
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D3250),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.2),
                                  blurRadius: 20,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Form(
                                key: _formKey,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Сообщения об ошибке/успехе
                                    if (_errorMessage.isNotEmpty)
                                      _buildMessageCard(
                                        message: _errorMessage,
                                        icon: Icons.error_rounded,
                                        color: const Color(0xFFEF4444),
                                        bgColor: const Color(0xFFEF4444).withOpacity(0.1),
                                      ),
                                    
                                    if (_successMessage.isNotEmpty)
                                      _buildMessageCard(
                                        message: _successMessage,
                                        icon: Icons.check_circle_rounded,
                                        color: const Color(0xFF10B981),
                                        bgColor: const Color(0xFF10B981).withOpacity(0.1),
                                      ),
                                    
                                    const SizedBox(height: 8),
                                    
                                    // Основная форма
                                    _buildTextField(
                                      controller: _titleController,
                                      label: 'Кітап атауы*',
                                      hint: 'Мысалы: Абай жолы',
                                      icon: Icons.title_rounded,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Атауын енгізіңіз';
                                        }
                                        return null;
                                      },
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    _buildTextField(
                                      controller: _authorController,
                                      label: 'Автор*',
                                      hint: 'Мысалы: Мухтар Ауэзов',
                                      icon: Icons.person_rounded,
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Авторды енгізіңіз';
                                        }
                                        return null;
                                      },
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildTextField(
                                            controller: _genreController,
                                            label: 'Жанр*',
                                            hint: 'Мысалы: Әдебиет',
                                            icon: Icons.category_rounded,
                                            validator: (value) {
                                              if (value == null || value.isEmpty) {
                                                return 'Жанрды енгізіңіз';
                                              }
                                              return null;
                                            },
                                          ),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: _buildTextField(
                                            controller: _pagesController,
                                            label: 'Беттер саны',
                                            hint: 'Мысалы: 250',
                                            icon: Icons.numbers_rounded,
                                            keyboardType: TextInputType.number,
                                          ),
                                        ),
                                      ],
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    _buildTextField(
                                      controller: _descriptionController,
                                      label: 'Сипаттама',
                                      hint: 'Кітап сипаттамасын енгізіңіз...',
                                      icon: Icons.description_rounded,
                                      maxLines: 4,
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    _buildLanguageDropdown(),
                                    
                                    const SizedBox(height: 24),
                                    
                                    // Выбор файлов
                                    const Text(
                                      'Файлдарды жүктеу',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    
                                    // PDF файл
                                    _buildFileUploadCard(
                                      icon: Icons.picture_as_pdf_rounded,
                                      title: 'PDF файл*',
                                      fileName: _bookFileName,
                                      buttonText: 'PDF файл таңдау',
                                      hasFile: _bookFile != null,
                                      onPressed: _selectBookFile,
                                      color: const Color(0xFFEF4444),
                                    ),
                                    
                                    const SizedBox(height: 12),
                                    
                                    // Обложка
                                    _buildFileUploadCard(
                                      icon: Icons.photo_library_rounded,
                                      title: 'Кітап обложкасы (міндетті емес)',
                                      fileName: _coverImageName,
                                      buttonText: 'Сурет таңдау',
                                      hasFile: _coverImage != null,
                                      onPressed: _selectCoverImage,
                                      color: const Color(0xFF4ECDC4),
                                    ),
                                    
                                    const SizedBox(height: 32),
                                    
                                    // Кнопки
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        icon: const Icon(Icons.add_circle_rounded, size: 22),
                                        label: const Padding(
                                          padding: EdgeInsets.symmetric(vertical: 4),
                                          child: Text(
                                            'Кітап қосу',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF6C63FF),
                                          foregroundColor: Colors.white,
                                          padding: const EdgeInsets.symmetric(vertical: 16),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          elevation: 0,
                                        ),
                                        onPressed: _submitForm,
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    Row(
                                      children: [
                                        Expanded(
                                          child: OutlinedButton.icon(
                                            icon: const Icon(Icons.library_add_rounded, size: 20),
                                            label: const Padding(
                                              padding: EdgeInsets.symmetric(vertical: 4),
                                              child: Text('Үлгі кітаптарды қосу'),
                                            ),
                                            style: OutlinedButton.styleFrom(
                                              padding: const EdgeInsets.symmetric(vertical: 14),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(12),
                                              ),
                                              side: BorderSide(
                                                color: const Color(0xFF6C63FF).withOpacity(0.5),
                                              ),
                                              foregroundColor: const Color(0xFF6C63FF),
                                            ),
                                            onPressed: _addSampleBooks,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        OutlinedButton.icon(
                                          icon: const Icon(Icons.auto_stories_rounded, size: 18),
                                          label: const Padding(
                                            padding: EdgeInsets.symmetric(vertical: 4),
                                            child: Text('Үлгілер'),
                                          ),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 20,
                                              vertical: 14,
                                            ),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            side: BorderSide(
                                              color: const Color(0xFF4ECDC4).withOpacity(0.5),
                                            ),
                                            foregroundColor: const Color(0xFF4ECDC4),
                                          ),
                                          onPressed: _fillExampleData,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Подсказка
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2D3250),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFF3A3F5C),
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6C63FF).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.info_rounded,
                                    color: Color(0xFF6C63FF),
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'PDF файл міндетті түрде қажет. Сурет таңдау міндетті емес.',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.8),
                                      fontSize: 13,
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
                ],
              ),
            ),
    );
  }
  
  Widget _buildMessageCard({
    required String message,
    required IconData icon,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hint,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
            filled: true,
            fillColor: const Color(0xFF3A3F5C),
            prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF6C63FF),
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFEF4444)),
            ),
            errorStyle: const TextStyle(color: Color(0xFFEF4444)),
            contentPadding: EdgeInsets.symmetric(
              horizontal: 16,
              vertical: maxLines > 1 ? 16 : 0,
            ),
          ),
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
        ),
      ],
    );
  }
  
  Widget _buildLanguageDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Тіл',
          style: TextStyle(
            color: Colors.white.withOpacity(0.9),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF3A3F5C),
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonFormField<String>(
            value: _language,
            dropdownColor: const Color(0xFF2D3250),
            icon: const Icon(Icons.arrow_drop_down_rounded, color: Color(0xFF6C63FF)),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.language_rounded, color: Color(0xFF6C63FF)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            ),
            style: const TextStyle(color: Colors.white),
            items: const [
              DropdownMenuItem(
                value: 'kz',
                child: Row(
                  children: [
                    Icon(Icons.flag_rounded, color: Colors.green, size: 16),
                    SizedBox(width: 8),
                    Text('Қазақша'),
                  ],
                ),
              ),
              DropdownMenuItem(
                value: 'ru',
                child: Row(
                  children: [
                    Icon(Icons.flag_rounded, color: Colors.red, size: 16),
                    SizedBox(width: 8),
                    Text('Орысша'),
                  ],
                ),
              ),
              DropdownMenuItem(
                value: 'en',
                child: Row(
                  children: [
                    Icon(Icons.flag_rounded, color: Colors.blue, size: 16),
                    SizedBox(width: 8),
                    Text('Ағылшынша'),
                  ],
                ),
              ),
            ],
            onChanged: (value) {
              setState(() {
                _language = value ?? 'kz';
              });
            },
          ),
        ),
      ],
    );
  }
  
  Widget _buildFileUploadCard({
    required IconData icon,
    required String title,
    required String fileName,
    required String buttonText,
    required bool hasFile,
    required VoidCallback onPressed,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF3A3F5C),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasFile ? color.withOpacity(0.5) : const Color(0xFF3A3F5C),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              fileName,
              style: TextStyle(
                color: hasFile ? color : Colors.white.withOpacity(0.6),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: Icon(Icons.attach_file_rounded, color: color, size: 18),
                label: Text(
                  buttonText,
                  style: TextStyle(color: color, fontWeight: FontWeight.w500),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  side: BorderSide(color: color),
                ),
                onPressed: onPressed,
              ),
            ),
          ],
        ),
      ),
    );
  }
}