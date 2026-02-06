// import 'dart:convert';
// import 'package:flutter/material.dart';
// import '../services/api_service.dart';

// class AdminDashboard extends StatefulWidget {
//   const AdminDashboard({super.key});

//   @override
//   _AdminDashboardState createState() => _AdminDashboardState();
// }

// class _AdminDashboardState extends State<AdminDashboard> {
//   final ApiService _apiService = ApiService();
//   Map<String, dynamic> _statistics = {};
//   bool _isLoading = true;
//   String _serverStatus = 'Байланыс тексерілуде...';

//   @override
//   void initState() {
//     super.initState();
//     _checkServerConnection();
//     _loadStatistics();
//   }

//   Future<void> _checkServerConnection() async {
//     try {
//       final response = await _apiService.checkHealth();
//       if (response.statusCode == 200) {
//         setState(() {
//           _serverStatus = '✅ Серверге қосылған';
//         });
//       } else {
//         setState(() {
//           _serverStatus = '⚠️ Сервер қатесі: ${response.statusCode}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _serverStatus = '❌ Серверге қосылу мүмкін емес';
//       });
//     }
//   }

//   Future<void> _loadStatistics() async {
//     try {
//       setState(() {
//         _isLoading = true;
//       });

//       final response = await _apiService.getStatistics();
//       final data = json.decode(response.body);
      
//       if (data['success'] == true) {
//         setState(() {
//           _statistics = data['statistics'] ?? {};
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : RefreshIndicator(
//               onRefresh: () async {
//                 await _checkServerConnection();
//                 await _loadStatistics();
//               },
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     // Приветствие
//                     const Text(
//                       'Админ панеліне қош келдіңіз!',
//                       style: TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF2D3250),
//                       ),
//                     ),
//                     const SizedBox(height: 5),
//                     Text(
//                       _serverStatus,
//                       style: TextStyle(
//                         color: _serverStatus.contains('қосылған')
//                             ? Colors.green
//                             : Colors.orange,
//                       ),
//                     ),
                    
//                     const SizedBox(height: 30),
                    
//                     // Основные карточки
//                     GridView(
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 2,
//                         crossAxisSpacing: 16,
//                         mainAxisSpacing: 16,
//                         childAspectRatio: 0.9,
//                       ),
//                       children: [
//                         _buildDashboardCard(
//                           title: 'Пайдаланушылар',
//                           value: (_statistics['totalUsers'] ?? 0).toString(),
//                           icon: Icons.people,
//                           color: const Color(0xFF2D3250),
//                           onTap: () {
//                             Navigator.pushNamed(context, '/admin/users');
//                           },
//                         ),
//                         _buildDashboardCard(
//                           title: 'Кітаптар',
//                           value: (_statistics['totalBooks'] ?? 0).toString(),
//                           icon: Icons.book,
//                           color: const Color(0xFF424769),
//                           onTap: () {
//                             Navigator.pushNamed(context, '/books');
//                           },
//                         ),
//                         _buildDashboardCard(
//                           title: 'Жанрлар',
//                           value: (_statistics['booksByGenre']?.length ?? 0).toString(),
//                           icon: Icons.category,
//                           color: const Color(0xFF7077A1),
//                           onTap: () {},
//                         ),
//                         _buildDashboardCard(
//                           title: 'Админдер',
//                           value: (_statistics['totalAdmins'] ?? 0).toString(),
//                           icon: Icons.admin_panel_settings,
//                           color: const Color(0xFFF6B17A),
//                           onTap: () {},
//                         ),
//                       ],
//                     ),
                    
//                     const SizedBox(height: 30),
                    
//                     // Быстрые действия
//                     const Text(
//                       'Жылдам әрекеттер',
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF2D3250),
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Wrap(
//                       spacing: 12,
//                       runSpacing: 12,
//                       children: [
//                         _buildActionButton(
//                           icon: Icons.add_box,
//                           label: 'Кітап қосу',
//                           onTap: () {
//                             Navigator.pushNamed(context, '/admin/add-book');
//                           },
//                         ),
//                         _buildActionButton(
//                           icon: Icons.people,
//                           label: 'Пайдаланушылар',
//                           onTap: () {
//                             Navigator.pushNamed(context, '/admin/users');
//                           },
//                         ),
//                         _buildActionButton(
//                           icon: Icons.bar_chart,
//                           label: 'Толық статистика',
//                           onTap: () {
//                             Navigator.pushNamed(context, '/admin/statistics');
//                           },
//                         ),
//                         _buildActionButton(
//                           icon: Icons.library_add,
//                           label: 'Үлгі кітаптар',
//                           onTap: () async {
//                             // Добавление тестовых книг
//                           },
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }

//   Widget _buildDashboardCard({
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Card(
//         elevation: 4,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(15),
//         ),
//         child: Container(
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(15),
//             gradient: LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [color, color.withOpacity(0.8)],
//             ),
//           ),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(icon, size: 40, color: Colors.white),
//               const SizedBox(height: 15),
//               Text(
//                 value,
//                 style: const TextStyle(
//                   fontSize: 32,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(height: 8),
//               Text(
//                 title,
//                 style: const TextStyle(
//                   fontSize: 14,
//                   color: Colors.white70,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildActionButton({
//     required IconData icon,
//     required String label,
//     required VoidCallback onTap,
//   }) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
//         decoration: BoxDecoration(
//           color: const Color(0xFFF6F5F2),
//           borderRadius: BorderRadius.circular(12),
//           border: Border.all(color: const Color(0xFF424769).withOpacity(0.2)),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(icon, color: const Color(0xFF2D3250)),
//             const SizedBox(width: 10),
//             Text(
//               label,
//               style: const TextStyle(
//                 color: Color(0xFF2D3250),
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

































// import 'dart:convert';
// import 'package:flutter/material.dart';
// import '../services/api_service.dart';

// class AdminDashboard extends StatefulWidget {
//   const AdminDashboard({super.key});

//   @override
//   _AdminDashboardState createState() => _AdminDashboardState();
// }

// class _AdminDashboardState extends State<AdminDashboard> {
//   final ApiService _apiService = ApiService();
//   Map<String, dynamic> _statistics = {};
//   bool _isLoading = true;
//   String _serverStatus = 'Байланыс тексерілуде...';
//   final Map<String, Color> _genreColors = {
//     'Fantasy': const Color(0xFF6C63FF),
//     'Science Fiction': const Color(0xFF4ECDC4),
//     'Romance': const Color(0xFFFF6B6B),
//     'Mystery': const Color(0xFFC9A1FF),
//     'Biography': const Color(0xFF45B7D1),
//     'History': const Color(0xFF96CEB4),
//     'Other': const Color(0xFFFECA57),
//   };

//   @override
//   void initState() {
//     super.initState();
//     _checkServerConnection();
//     _loadStatistics();
//   }

//   Future<void> _checkServerConnection() async {
//     try {
//       final response = await _apiService.checkHealth();
//       if (response.statusCode == 200) {
//         setState(() {
//           _serverStatus = 'Серверге қосылған';
//         });
//       } else {
//         setState(() {
//           _serverStatus = 'Сервер қатесі: ${response.statusCode}';
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _serverStatus = 'Серверге қосылу мүмкін емес';
//       });
//     }
//   }

//   Future<void> _loadStatistics() async {
//     try {
//       setState(() {
//         _isLoading = true;
//       });

//       final response = await _apiService.getStatistics();
//       final data = json.decode(response.body);
      
//       if (data['success'] == true) {
//         setState(() {
//           _statistics = data['statistics'] ?? {};
//           _isLoading = false;
//         });
//       } else {
//         setState(() {
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Color _getStatusColor(String status) {
//     if (status.contains('қосылған')) return const Color(0xFF10B981);
//     if (status.contains('қатесі')) return const Color(0xFFF59E0B);
//     return const Color(0xFFEF4444);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _isLoading
//           ? Center(
//               child: Container(
//                 padding: const EdgeInsets.all(20),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF2D3250).withOpacity(0.8),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     CircularProgressIndicator(
//                       valueColor: AlwaysStoppedAnimation<Color>(
//                         const Color(0xFF6C63FF),
//                       ),
//                       strokeWidth: 3,
//                     ),
//                     const SizedBox(height: 16),
//                     const Text(
//                       'Деректер жүктелуде...',
//                       style: TextStyle(
//                         color: Colors.white70,
//                         fontSize: 14,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           : RefreshIndicator(
//               backgroundColor: const Color(0xFF1A1F38),
//               color: const Color(0xFF6C63FF),
//               onRefresh: () async {
//                 await _checkServerConnection();
//                 await _loadStatistics();
//               },
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 child: Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // Приветствие и статус
//                       _buildHeaderSection(),
//                       const SizedBox(height: 32),
                      
//                       // Основные метрики
//                       _buildMetricsGrid(),
//                       const SizedBox(height: 32),
                      
//                       // Быстрые действия
//                       _buildQuickActions(),
//                       const SizedBox(height: 32),
                      
//                       // Статистика по жанрам (если есть)
//                       if (_statistics['booksByGenre'] != null && 
//                           (_statistics['booksByGenre'] as Map).isNotEmpty)
//                         _buildGenresSection(),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }

//   Widget _buildHeaderSection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Сәлем, Админ 👋',
//           style: TextStyle(
//             fontSize: 28,
//             fontWeight: FontWeight.w700,
//             color: Colors.white,
//             letterSpacing: -0.5,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           'Бүгінгі жағдайыңызды бақылаңыз',
//           style: TextStyle(
//             fontSize: 14,
//             color: Colors.white.withOpacity(0.7),
//           ),
//         ),
//         const SizedBox(height: 16),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//           decoration: BoxDecoration(
//             color: const Color(0xFF2D3250),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(
//               color: const Color(0xFF3A3F5C),
//             ),
//           ),
//           child: Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(6),
//                 decoration: BoxDecoration(
//                   color: _getStatusColor(_serverStatus),
//                   shape: BoxShape.circle,
//                 ),
//                 child: Icon(
//                   _serverStatus.contains('қосылған') 
//                     ? Icons.check_rounded 
//                     : _serverStatus.contains('қатесі')
//                       ? Icons.warning_amber_rounded
//                       : Icons.error_outline_rounded,
//                   size: 14,
//                   color: Colors.white,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Text(
//                   _serverStatus,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 13,
//                   ),
//                 ),
//               ),
//               Text(
//                 'Жиі: ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
//                 style: TextStyle(
//                   color: Colors.white.withOpacity(0.5),
//                   fontSize: 11,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildMetricsGrid() {
//     final metrics = [
//       {
//         'title': 'Пайдаланушылар',
//         'value': (_statistics['totalUsers'] ?? 0).toString(),
//         'icon': Icons.people_alt_rounded,
//         'color': const Color(0xFF4ECDC4),
//         'route': '/admin/users',
//       },
//       {
//         'title': 'Кітаптар',
//         'value': (_statistics['totalBooks'] ?? 0).toString(),
//         'icon': Icons.menu_book_rounded,
//         'color': const Color(0xFF6C63FF),
//         'route': '/books',
//       },
//       {
//         'title': 'Жанрлар',
//         'value': (_statistics['booksByGenre']?.length ?? 0).toString(),
//         'icon': Icons.category_rounded,
//         'color': const Color(0xFFFF6B6B),
//         'route': null,
//       },
//       {
//         'title': 'Админдер',
//         'value': (_statistics['totalAdmins'] ?? 0).toString(),
//         'icon': Icons.admin_panel_settings_rounded,
//         'color': const Color(0xFFFECA57),
//         'route': null,
//       },
//     ];

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Негізгі көрсеткіштер',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//             color: Colors.white,
//           ),
//         ),
//         const SizedBox(height: 16),
//         GridView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//             crossAxisCount: 2,
//             crossAxisSpacing: 12,
//             mainAxisSpacing: 12,
//             childAspectRatio: 0.85,
//           ),
//           itemCount: metrics.length,
//           itemBuilder: (context, index) {
//             final metric = metrics[index];
//             return _buildMetricCard(
//               title: metric['title']! as String,
//               value: metric['value']! as String,
//               icon: metric['icon'] as IconData,
//               color: metric['color'] as Color,
//               route: metric['route'] as String?,
//             );
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildMetricCard({
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//     required String? route,
//   }) {
//     return GestureDetector(
//       onTap: route != null
//           ? () => Navigator.pushNamed(context, route)
//           : null,
//       child: Container(
//         decoration: BoxDecoration(
//           color: const Color(0xFF2D3250),
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.2),
//               blurRadius: 10,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Stack(
//           children: [
//             Positioned(
//               right: -20,
//               top: -20,
//               child: Container(
//                 width: 80,
//                 height: 80,
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.1),
//                   shape: BoxShape.circle,
//                 ),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(10),
//                     decoration: BoxDecoration(
//                       color: color.withOpacity(0.15),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Icon(
//                       icon,
//                       color: color,
//                       size: 24,
//                     ),
//                   ),
//                   const Spacer(),
//                   Text(
//                     value,
//                     style: const TextStyle(
//                       fontSize: 28,
//                       fontWeight: FontWeight.w800,
//                       color: Colors.white,
//                       height: 1,
//                     ),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     title,
//                     style: TextStyle(
//                       fontSize: 13,
//                       color: Colors.white.withOpacity(0.7),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             if (route != null)
//               Positioned(
//                 bottom: 12,
//                 right: 12,
//                 child: Container(
//                   padding: const EdgeInsets.all(4),
//                   decoration: BoxDecoration(
//                     color: color.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(
//                     Icons.arrow_forward_ios_rounded,
//                     size: 12,
//                     color: color,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildQuickActions() {
//     final actions = [
//       {
//         'icon': Icons.add_circle_rounded,
//         'label': 'Кітап қосу',
//         'color': const Color(0xFF6C63FF),
//         'route': '/admin/add-book',
//       },
//       {
//         'icon': Icons.people_rounded,
//         'label': 'Пайдаланушылар',
//         'color': const Color(0xFF4ECDC4),
//         'route': '/admin/users',
//       },
//       {
//         'icon': Icons.bar_chart_rounded,
//         'label': 'Статистика',
//         'color': const Color(0xFFFECA57),
//         'route': '/admin/statistics',
//       },
//       {
//         'icon': Icons.settings_rounded,
//         'label': 'Баптаулар',
//         'color': const Color(0xFF45B7D1),
//         'route': null,
//       },
//     ];

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Жылдам әрекеттер',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//             color: Colors.white,
//           ),
//         ),
//         const SizedBox(height: 16),
//         SizedBox(
//           height: 80,
//           child: ListView.builder(
//             scrollDirection: Axis.horizontal,
//             itemCount: actions.length,
//             itemBuilder: (context, index) {
//               final action = actions[index];
//               return Container(
//                 width: 160,
//                 margin: EdgeInsets.only(
//                   right: index < actions.length - 1 ? 12 : 0,
//                 ),
//                 child: _buildActionCard(
//                   icon: action['icon'] as IconData,
//                   label: action['label'] as String,
//                   color: action['color'] as Color,
//                   route: action['route'] as String?,
//                 ),
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildActionCard({
//     required IconData icon,
//     required String label,
//     required Color color,
//     required String? route,
//   }) {
//     return GestureDetector(
//       onTap: route != null
//           ? () => Navigator.pushNamed(context, route)
//           : null,
//       child: Container(
//         decoration: BoxDecoration(
//           color: const Color(0xFF2D3250),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(
//             color: const Color(0xFF3A3F5C),
//           ),
//         ),
//         child: Padding(
//           padding: const EdgeInsets.all(16),
//           child: Row(
//             children: [
//               Container(
//                 padding: const EdgeInsets.all(10),
//                 decoration: BoxDecoration(
//                   color: color.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Icon(
//                   icon,
//                   color: color,
//                   size: 20,
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Text(
//                   label,
//                   style: const TextStyle(
//                     color: Colors.white,
//                     fontSize: 13,
//                     fontWeight: FontWeight.w500,
//                   ),
//                   maxLines: 2,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildGenresSection() {
//     final genres = _statistics['booksByGenre'] as Map<String, dynamic>;
//     final genreEntries = genres.entries.toList();
    
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Кітаптар бойынша жанрлар',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.w600,
//             color: Colors.white,
//           ),
//         ),
//         const SizedBox(height: 16),
//         Container(
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: const Color(0xFF2D3250),
//             borderRadius: BorderRadius.circular(16),
//           ),
//           child: Column(
//             children: genreEntries.map((entry) {
//               final color = _genreColors[entry.key] ?? _genreColors['Other']!;
//               return Padding(
//                 padding: const EdgeInsets.only(bottom: 12),
//                 child: Row(
//                   children: [
//                     Container(
//                       width: 12,
//                       height: 12,
//                       decoration: BoxDecoration(
//                         color: color,
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Text(
//                         entry.key,
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 13,
//                         ),
//                       ),
//                     ),
//                     Text(
//                       '${entry.value} кітап',
//                       style: TextStyle(
//                         color: Colors.white.withOpacity(0.7),
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             }).toList(),
//           ),
//         ),
//       ],
//     );
//   }
// }









import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic> _statistics = {};
  bool _isLoading = true;
  String _serverStatus = 'Байланыс тексерілуде...';
  final Map<String, Color> _genreColors = {
    'Әдебиет': const Color(0xFF6C63FF),
    'Тарих': const Color(0xFF4ECDC4),
    'Ертегі': const Color(0xFFFF6B6B),
    'Психология': const Color(0xFFC9A1FF),
    'Биография': const Color(0xFF45B7D1),
    'Фантастика': const Color(0xFF96CEB4),
    'Роман': const Color(0xFFFECA57),
    'Детектив': const Color(0xFF10B981),
    'Баска': const Color(0xFF9CA3AF),
  };

  @override
  void initState() {
    super.initState();
    _checkServerConnection();
    _loadStatistics();
  }

  Future<void> _checkServerConnection() async {
    try {
      final response = await _apiService.checkHealth();
      if (response.statusCode == 200) {
        setState(() {
          _serverStatus = 'Серверге қосылған';
        });
      } else {
        setState(() {
          _serverStatus = 'Сервер қатесі: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _serverStatus = 'Серверге қосылу мүмкін емес';
      });
    }
  }

  Future<void> _loadStatistics() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final response = await _apiService.getStatistics();
      final data = json.decode(response.body);
      
      if (data['success'] == true) {
        setState(() {
          _statistics = data['statistics'] ?? {};
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    if (status.contains('қосылған')) return const Color(0xFF10B981);
    if (status.contains('қатесі')) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final gridHeight = screenHeight * 0.25; // 25% высоты экрана

    return Scaffold(
      body: _isLoading
          ? Center(
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2D3250).withOpacity(0.8),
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
                      'Деректер жүктелуде...',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              backgroundColor: const Color(0xFF1A1F38),
              color: const Color(0xFF6C63FF),
              onRefresh: () async {
                await _checkServerConnection();
                await _loadStatistics();
              },
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Приветствие и статус
                              _buildHeaderSection(),
                              const SizedBox(height: 32),
                              
                              // Основные метрики - теперь с адаптивной высотой
                              _buildMetricsGrid(gridHeight),
                              const SizedBox(height: 32),
                              
                              // Быстрые действия
                              _buildQuickActions(),
                              const SizedBox(height: 32),
                              
                              // Статистика по жанрам (если есть)
                              _buildGenresSection(),
                              
                              // Добавляем отступ внизу для безопасной области
                              SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Сәлем, Админ 👋',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: Color.fromARGB(255, 0, 0, 0),
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Бүгінгі жағдайыңызды бақылаңыз',
          style: TextStyle(
            fontSize: 14,
            color: const Color.fromARGB(255, 0, 0, 0).withOpacity(0.7),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFF2D3250),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: const Color(0xFF3A3F5C),
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: _getStatusColor(_serverStatus),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _serverStatus.contains('қосылған') 
                    ? Icons.check_rounded 
                    : _serverStatus.contains('қатесі')
                      ? Icons.warning_amber_rounded
                      : Icons.error_outline_rounded,
                  size: 14,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _serverStatus,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                'Жиі: ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricsGrid(double gridHeight) {
    final metrics = [
      {
        'title': 'Пайдаланушылар',
        'value': (_statistics['totalUsers'] ?? 0).toString(),
        'icon': Icons.people_alt_rounded,
        'color': const Color(0xFF4ECDC4),
        'route': '/admin/users',
      },
      {
        'title': 'Кітаптар',
        'value': (_statistics['totalBooks'] ?? 0).toString(),
        'icon': Icons.menu_book_rounded,
        'color': const Color(0xFF6C63FF),
        'route': '/books',
      },
      {
        'title': 'Жанрлар',
        'value': (_statistics['booksByGenre']?.length ?? 0).toString(),
        'icon': Icons.category_rounded,
        'color': const Color(0xFFFF6B6B),
        'route': null,
      },
      {
        'title': 'Админдер',
        'value': (_statistics['totalAdmins'] ?? 0).toString(),
        'icon': Icons.admin_panel_settings_rounded,
        'color': const Color(0xFFFECA57),
        'route': null,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Негізгі көрсеткіштер',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 0, 0, 0),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: gridHeight,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.85,
            ),
            itemCount: metrics.length,
            itemBuilder: (context, index) {
              final metric = metrics[index];
              return _buildMetricCard(
                title: metric['title']! as String,
                value: metric['value']! as String,
                icon: metric['icon'] as IconData,
                color: metric['color'] as Color,
                route: metric['route'] as String?,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required String? route,
  }) {
    return GestureDetector(
      onTap: route != null
          ? () => Navigator.pushNamed(context, route)
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2D3250),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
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
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 20,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ),
                ],
              ),
            ),
            if (route != null)
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 10,
                    color: color,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    final actions = [
      {
        'icon': Icons.add_circle_rounded,
        'label': 'Кітап қосу',
        'color': const Color(0xFF6C63FF),
        'route': '/admin/add-book',
      },
      {
        'icon': Icons.people_rounded,
        'label': 'Пайдаланушылар',
        'color': const Color(0xFF4ECDC4),
        'route': '/admin/users',
      },
      {
        'icon': Icons.bar_chart_rounded,
        'label': 'Статистика',
        'color': const Color(0xFFFECA57),
        'route': '/admin/statistics',
      },
      {
        'icon': Icons.settings_rounded,
        'label': 'Баптаулар',
        'color': const Color(0xFF45B7D1),
        'route': null,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Жылдам әрекеттер',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 0, 0, 0),
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 70,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: actions.length,
            itemBuilder: (context, index) {
              final action = actions[index];
              return Container(
                width: 150,
                margin: EdgeInsets.only(
                  right: index < actions.length - 1 ? 12 : 0,
                ),
                child: _buildActionCard(
                  icon: action['icon'] as IconData,
                  label: action['label'] as String,
                  color: action['color'] as Color,
                  route: action['route'] as String?,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String label,
    required Color color,
    required String? route,
  }) {
    return GestureDetector(
      onTap: route != null
          ? () => Navigator.pushNamed(context, route)
          : null,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2D3250),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: const Color(0xFF3A3F5C),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenresSection() {
    final dynamic genresData = _statistics['booksByGenre'];
    
    if (genresData == null) {
      return Container();
    }
    
    Map<String, dynamic> genres;
    
    if (genresData is List) {
      // Конвертируем List в Map
      genres = {};
      for (var item in genresData) {
        if (item is Map<String, dynamic>) {
          final genreName = item['_id']?.toString() ?? 'Белгісіз';
          final count = item['count'] ?? 0;
          genres[genreName] = count;
        }
      }
    } else if (genresData is Map<String, dynamic>) {
      genres = genresData;
    } else {
      return Container();
    }
    
    if (genres.isEmpty) {
      return Container();
    }
    
    final genreEntries = genres.entries.toList();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Кітаптар бойынша жанрлар',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color.fromARGB(255, 0, 0, 0),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2D3250),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: genreEntries.map((entry) {
              final color = _genreColors[entry.key] ?? _genreColors['Баска']!;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    Text(
                      '${entry.value} кітап',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}