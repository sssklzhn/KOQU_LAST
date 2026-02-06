// import 'dart:convert';
// import 'package:flutter/material.dart';
// import '../services/api_service.dart';

// class AdminStatisticsScreen extends StatefulWidget {
//   const AdminStatisticsScreen({super.key});

//   @override
//   _AdminStatisticsScreenState createState() => _AdminStatisticsScreenState();
// }

// class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
//   final ApiService _apiService = ApiService();
//   Map<String, dynamic> _statistics = {};
//   bool _isLoading = true;

//   @override
//   void initState() {
//     super.initState();
//     _loadStatistics();
//   }

//   Future<void> _loadStatistics() async {
//     try {
//       final response = await _apiService.getStatistics();
//       if (response.statusCode == 200) {
//         setState(() {
//           _statistics = json.decode(response.body);
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Статистиканы жүктеу кезінде қате: $e');
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Widget _buildStatCard(String title, String value, IconData icon, Color color) {
//     return Card(
//       elevation: 2,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           color: color,
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 40, color: Colors.white),
//             const SizedBox(height: 12),
//             Text(
//               value,
//               style: const TextStyle(
//                 fontSize: 28,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               title,
//               style: const TextStyle(
//                 fontSize: 14,
//                 color: Colors.white70,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator())
//           : RefreshIndicator(
//               onRefresh: _loadStatistics,
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const Text(
//                       'Статистика',
//                       style: TextStyle(
//                         fontSize: 24,
//                         fontWeight: FontWeight.bold,
//                         color: Color(0xFF2D3250),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     GridView(
//                       shrinkWrap: true,
//                       physics: const NeverScrollableScrollPhysics(),
//                       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 2,
//                         crossAxisSpacing: 16,
//                         mainAxisSpacing: 16,
//                         childAspectRatio: 1.5,
//                       ),
//                       children: [
//                         _buildStatCard(
//                           'Пайдаланушылар',
//                           _statistics['totalUsers']?.toString() ?? '0',
//                           Icons.people,
//                           const Color(0xFF2D3250),
//                         ),
//                         _buildStatCard(
//                           'Кітаптар',
//                           _statistics['totalBooks']?.toString() ?? '0',
//                           Icons.book,
//                           const Color(0xFF424769),
//                         ),
//                         _buildStatCard(
//                           'Жанрлар',
//                           _statistics['booksByGenre']?.length.toString() ?? '0',
//                           Icons.category,
//                           const Color(0xFF7077A1),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 30),
//                     if (_statistics['booksByGenre'] != null)
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text(
//                             'Кітаптар жанрлар бойынша',
//                             style: TextStyle(
//                               fontSize: 20,
//                               fontWeight: FontWeight.bold,
//                               color: Color(0xFF2D3250),
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           ...(_statistics['booksByGenre'] as List).map((genre) {
//                             return Card(
//                               margin: const EdgeInsets.only(bottom: 8),
//                               child: ListTile(
//                                 title: Text(genre['_id'] ?? 'Белгісіз'),
//                                 trailing: Chip(
//                                   label: Text(
//                                     genre['count'].toString(),
//                                     style: const TextStyle(color: Colors.white),
//                                   ),
//                                   backgroundColor: const Color(0xFF2D3250),
//                                 ),
//                               ),
//                             );
//                           }).toList(),
//                         ],
//                       ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }
















// import 'dart:convert';
// import 'package:flutter/material.dart';
// import '../services/api_service.dart';

// class AdminStatisticsScreen extends StatefulWidget {
//   const AdminStatisticsScreen({super.key});

//   @override
//   _AdminStatisticsScreenState createState() => _AdminStatisticsScreenState();
// }

// class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
//   final ApiService _apiService = ApiService();
//   Map<String, dynamic> _statistics = {};
//   bool _isLoading = true;
//   int _selectedPeriod = 0; // 0: день, 1: неделя, 2: месяц

//   final List<String> _periods = ['Бүгін', 'Соңғы апта', 'Соңғы ай'];

//   @override
//   void initState() {
//     super.initState();
//     _loadStatistics();
//   }

//   Future<void> _loadStatistics() async {
//     try {
//       setState(() {
//         _isLoading = true;
//       });

//       final response = await _apiService.getStatistics();
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         setState(() {
//           _statistics = data['statistics'] ?? data;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Статистиканы жүктеу кезінде қате: $e');
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: _isLoading
//           ? Center(
//               child: Container(
//                 padding: const EdgeInsets.all(24),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF2D3250).withOpacity(0.9),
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
//                       'Статистика жүктелуде...',
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             )
//           : Container(
//               decoration: const BoxDecoration(
//                 gradient: LinearGradient(
//                   begin: Alignment.topCenter,
//                   end: Alignment.bottomCenter,
//                   colors: [
//                     Color(0xFF1A1F38),
//                     Color(0xFF15182E),
//                   ],
//                 ),
//               ),
//               child: CustomScrollView(
//                 slivers: [
//                   SliverAppBar(
//                     expandedHeight: 100,
//                     collapsedHeight: 60,
//                     pinned: true,
//                     floating: true,
//                     backgroundColor: const Color(0xFF1A1F38),
//                     foregroundColor: Colors.white,
//                     elevation: 0,
//                     scrolledUnderElevation: 2,
//                     flexibleSpace: FlexibleSpaceBar(
//                       centerTitle: false,
//                       titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
//                       expandedTitleScale: 1.2,
//                       title: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(8),
//                             decoration: BoxDecoration(
//                               color: const Color(0xFF3A3F5C),
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: const Icon(
//                               Icons.bar_chart_rounded,
//                               color: Color(0xFF6C63FF),
//                               size: 24,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           const Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               Text(
//                                 'Статистика',
//                                 style: TextStyle(
//                                   fontSize: 18,
//                                   fontWeight: FontWeight.w700,
//                                   color: Colors.white,
//                                 ),
//                               ),
//                               Text(
//                                 'Кітапхананың жалпы көрсеткіштері',
//                                 style: TextStyle(
//                                   fontSize: 12,
//                                   fontWeight: FontWeight.w400,
//                                   color: Color(0xFF9CA3AF),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                   SliverPadding(
//                     padding: const EdgeInsets.all(20),
//                     sliver: SliverToBoxAdapter(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           // Период фильтрации
//                           _buildPeriodSelector(),
//                           const SizedBox(height: 24),
                          
//                           // Основные метрики
//                           _buildMetricsSection(),
//                           const SizedBox(height: 32),
                          
//                           // Статистика по жанрам
//                           if (_statistics['booksByGenre'] != null &&
//                               _statistics['booksByGenre'].isNotEmpty)
//                             _buildGenresSection(),
                          
//                           const SizedBox(height: 32),
                          
//                           // Диаграмма активности (если есть данные)
//                           _buildActivityChart(),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//     );
//   }

//   Widget _buildPeriodSelector() {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFF2D3250),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: const Color(0xFF3A3F5C)),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(4),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//           children: List.generate(
//             _periods.length,
//             (index) => GestureDetector(
//               onTap: () {
//                 setState(() {
//                   _selectedPeriod = index;
//                 });
//               },
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 20,
//                   vertical: 10,
//                 ),
//                 decoration: BoxDecoration(
//                   color: _selectedPeriod == index
//                       ? const Color(0xFF6C63FF)
//                       : Colors.transparent,
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Text(
//                   _periods[index],
//                   style: TextStyle(
//                     color: _selectedPeriod == index
//                         ? Colors.white
//                         : Colors.white.withOpacity(0.7),
//                     fontWeight: _selectedPeriod == index
//                         ? FontWeight.w600
//                         : FontWeight.w500,
//                     fontSize: 13,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildMetricsSection() {
//     final metrics = [
//       {
//         'title': 'Жалпы пайдаланушылар',
//         'value': (_statistics['totalUsers'] ?? 0).toString(),
//         'icon': Icons.people_alt_rounded,
//         'color': const Color(0xFF4ECDC4),
//         'change': '+12',
//         'changeColor': const Color(0xFF10B981),
//       },
//       {
//         'title': 'Жалпы кітаптар',
//         'value': (_statistics['totalBooks'] ?? 0).toString(),
//         'icon': Icons.menu_book_rounded,
//         'color': const Color(0xFF6C63FF),
//         'change': '+5',
//         'changeColor': const Color(0xFF10B981),
//       },
//       {
//         'title': 'Жанрлар саны',
//         'value': (_statistics['booksByGenre']?.length ?? 0).toString(),
//         'icon': Icons.category_rounded,
//         'color': const Color(0xFFFF6B6B),
//         'change': '+2',
//         'changeColor': const Color(0xFF10B981),
//       },
//       {
//         'title': 'Белсенді оқырмандар',
//         'value': (_statistics['activeUsers'] ?? '23').toString(),
//         'icon': Icons.trending_up_rounded,
//         'color': const Color(0xFFFECA57),
//         'change': '+8',
//         'changeColor': const Color(0xFF10B981),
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
//               change: metric['change'] as String?,
//               changeColor: metric['changeColor'] as Color?,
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
//     String? change,
//     Color? changeColor,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFF2D3250),
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.2),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Stack(
//         children: [
//           Positioned(
//             right: -20,
//             top: -20,
//             child: Container(
//               width: 80,
//               height: 80,
//               decoration: BoxDecoration(
//                 color: color.withOpacity(0.1),
//                 shape: BoxShape.circle,
//               ),
//             ),
//           ),
//           Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         color: color.withOpacity(0.15),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Icon(
//                         icon,
//                         color: color,
//                         size: 24,
//                       ),
//                     ),
//                     if (change != null && changeColor != null)
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: changeColor.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(8),
//                           border: Border.all(color: changeColor.withOpacity(0.3)),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Icon(
//                               Icons.trending_up_rounded,
//                               size: 12,
//                               color: changeColor,
//                             ),
//                             const SizedBox(width: 4),
//                             Text(
//                               change,
//                               style: TextStyle(
//                                 color: changeColor,
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.w600,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                   ],
//                 ),
//                 const Spacer(),
//                 Text(
//                   value,
//                   style: const TextStyle(
//                     fontSize: 28,
//                     fontWeight: FontWeight.w800,
//                     color: Colors.white,
//                     height: 1,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   title,
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.white.withOpacity(0.7),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildGenresSection() {
//     final genres = _statistics['booksByGenre'] as List<dynamic>;
//     final totalBooks = _statistics['totalBooks'] ?? 1;

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text(
//               'Кітаптар жанрлар бойынша',
//               style: TextStyle(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//             Text(
//               'Барлығы: $totalBooks',
//               style: TextStyle(
//                 fontSize: 12,
//                 color: Colors.white.withOpacity(0.6),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 16),
//         Container(
//           padding: const EdgeInsets.all(20),
//           decoration: BoxDecoration(
//             color: const Color(0xFF2D3250),
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: const Color(0xFF3A3F5C)),
//           ),
//           child: Column(
//             children: genres.asMap().entries.map((entry) {
//               final index = entry.key;
//               final genre = entry.value;
//               final count = genre['count'] ?? 0;
//               final genreName = genre['_id'] ?? 'Белгісіз';
//               final percentage = (count / totalBooks * 100).round();
              
//               final colors = [
//                 const Color(0xFF6C63FF),
//                 const Color(0xFF4ECDC4),
//                 const Color(0xFFFF6B6B),
//                 const Color(0xFFFECA57),
//                 const Color(0xFF45B7D1),
//                 const Color(0xFFC9A1FF),
//               ];
//               final color = colors[index % colors.length];

//               return Padding(
//                 padding: const EdgeInsets.only(bottom: 16),
//                 child: Column(
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Expanded(
//                           child: Text(
//                             genreName,
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 14,
//                               fontWeight: FontWeight.w500,
//                             ),
//                             maxLines: 1,
//                             overflow: TextOverflow.ellipsis,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Text(
//                           '$count кітап',
//                           style: TextStyle(
//                             color: Colors.white.withOpacity(0.8),
//                             fontSize: 13,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                         const SizedBox(width: 8),
//                         Text(
//                           '($percentage%)',
//                           style: TextStyle(
//                             color: Colors.white.withOpacity(0.6),
//                             fontSize: 12,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 8),
//                     Stack(
//                       children: [
//                         Container(
//                           height: 6,
//                           decoration: BoxDecoration(
//                             color: const Color(0xFF3A3F5C),
//                             borderRadius: BorderRadius.circular(3),
//                           ),
//                         ),
//                         AnimatedContainer(
//                           duration: const Duration(milliseconds: 800),
//                           curve: Curves.easeOut,
//                           height: 6,
//                           width: (MediaQuery.of(context).size.width - 80) * (count / totalBooks),
//                           decoration: BoxDecoration(
//                             color: color,
//                             borderRadius: BorderRadius.circular(3),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: color.withOpacity(0.5),
//                                 blurRadius: 4,
//                                 offset: const Offset(0, 1),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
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

//   Widget _buildActivityChart() {
//     // Примерные данные для графика активности
//     final activityData = [
//       {'day': 'Дс', 'value': 120},
//       {'day': 'Сс', 'value': 180},
//       {'day': 'Ср', 'value': 150},
//       {'day': 'Бс', 'value': 220},
//       {'day': 'Жм', 'value': 190},
//       {'day': 'Сб', 'value': 240},
//       {'day': 'Жс', 'value': 210},
//     ];

//     final maxValue = activityData.map((e) => e['value'] as int).reduce((a, b) => a > b ? a : b);

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         const Text(
//           'Апталық белсенділік',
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
//             border: Border.all(color: const Color(0xFF3A3F5C)),
//           ),
//           child: Column(
//             children: [
//               SizedBox(
//                 height: 200,
//                 child: Row(
//                   crossAxisAlignment: CrossAxisAlignment.end,
//                   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                   children: activityData.asMap().entries.map((entry) {
//                     final data = entry.value;
//                     final height = (data['value'] as int) / maxValue * 150;
//                     final isToday = entry.key == activityData.length - 1;
                    
//                     return Column(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         Container(
//                           width: 28,
//                           height: height,
//                           margin: const EdgeInsets.only(bottom: 8),
//                           decoration: BoxDecoration(
//                             color: isToday
//                                 ? const Color(0xFF6C63FF)
//                                 : const Color(0xFF4ECDC4).withOpacity(0.8),
//                             borderRadius: BorderRadius.circular(8),
//                             gradient: LinearGradient(
//                               begin: Alignment.topCenter,
//                               end: Alignment.bottomCenter,
//                               colors: [
//                                 (isToday
//                                     ? const Color(0xFF6C63FF)
//                                     : const Color(0xFF4ECDC4))
//                                     .withOpacity(0.9),
//                                 (isToday
//                                     ? const Color(0xFF6C63FF)
//                                     : const Color(0xFF4ECDC4))
//                                     .withOpacity(0.5),
//                               ],
//                             ),
//                           ),
//                         ),
//                         Text(
//                           data['day'] as String,
//                           style: TextStyle(
//                             color: Colors.white.withOpacity(isToday ? 1 : 0.7),
//                             fontSize: 12,
//                             fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           '${data['value']}',
//                           style: TextStyle(
//                             color: Colors.white.withOpacity(0.6),
//                             fontSize: 10,
//                           ),
//                         ),
//                       ],
//                     );
//                   }).toList(),
//                 ),
//               ),
//               const SizedBox(height: 20),
//               Divider(color: const Color(0xFF3A3F5C).withOpacity(0.5)),
//               const SizedBox(height: 12),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Container(
//                     width: 12,
//                     height: 12,
//                     margin: const EdgeInsets.only(right: 6),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF4ECDC4),
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                   ),
//                   Text(
//                     'Оқу сессиялары',
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.8),
//                       fontSize: 12,
//                     ),
//                   ),
//                   const SizedBox(width: 20),
//                   Container(
//                     width: 12,
//                     height: 12,
//                     margin: const EdgeInsets.only(right: 6),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF6C63FF),
//                       borderRadius: BorderRadius.circular(4),
//                     ),
//                   ),
//                   Text(
//                     'Бүгінгі күн',
//                     style: TextStyle(
//                       color: Colors.white.withOpacity(0.8),
//                       fontSize: 12,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }








import 'dart:convert';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AdminStatisticsScreen extends StatefulWidget {
  const AdminStatisticsScreen({super.key});

  @override
  _AdminStatisticsScreenState createState() => _AdminStatisticsScreenState();
}

class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
  final ApiService _apiService = ApiService();
  Map<String, dynamic> _statistics = {};
  bool _isLoading = true;
  int _selectedPeriod = 0; // 0: день, 1: неделя, 2: месяц

  final List<String> _periods = ['Бүгін', 'Соңғы апта', 'Соңғы ай'];

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final response = await _apiService.getStatistics();
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _statistics = data['statistics'] ?? data;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Статистиканы жүктеу кезінде қате: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final gridHeight = screenHeight * 0.25;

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
                      'Статистика жүктелуде...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return CustomScrollView(
                    slivers: [
                      SliverAppBar(
                        expandedHeight: 100,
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
                                  Icons.bar_chart_rounded,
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
                                    'Статистика',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  Text(
                                    'Кітапхананың жалпы көрсеткіштері',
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
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.all(20),
                        sliver: SliverToBoxAdapter(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Период фильтрации
                              _buildPeriodSelector(),
                              const SizedBox(height: 24),
                              
                              // Основные метрики
                              _buildMetricsGrid(gridHeight),
                              const SizedBox(height: 32),
                              
                              // Статистика по жанрам
                              _buildGenresSection(),
                              
                              const SizedBox(height: 32),
                              
                              // Диаграмма активности
                              _buildActivityChart(),
                              
                              // Добавляем отступ для безопасной области
                              SizedBox(height: MediaQuery.of(context).padding.bottom + 20),
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2D3250),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3A3F5C)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            _periods.length,
            (index) => GestureDetector(
              onTap: () {
                setState(() {
                  _selectedPeriod = index;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _selectedPeriod == index
                      ? const Color(0xFF6C63FF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _periods[index],
                  style: TextStyle(
                    color: _selectedPeriod == index
                        ? Colors.white
                        : Colors.white.withOpacity(0.7),
                    fontWeight: _selectedPeriod == index
                        ? FontWeight.w600
                        : FontWeight.w500,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMetricsGrid(double gridHeight) {
    final metrics = [
      {
        'title': 'Жалпы пайдаланушылар',
        'value': (_statistics['totalUsers'] ?? 0).toString(),
        'icon': Icons.people_alt_rounded,
        'color': const Color(0xFF4ECDC4),
        'change': '+12',
        'changeColor': const Color(0xFF10B981),
      },
      {
        'title': 'Жалпы кітаптар',
        'value': (_statistics['totalBooks'] ?? 0).toString(),
        'icon': Icons.menu_book_rounded,
        'color': const Color(0xFF6C63FF),
        'change': '+5',
        'changeColor': const Color(0xFF10B981),
      },
      {
        'title': 'Жанрлар саны',
        'value': (_statistics['booksByGenre']?.length ?? 0).toString(),
        'icon': Icons.category_rounded,
        'color': const Color(0xFFFF6B6B),
        'change': '+2',
        'changeColor': const Color(0xFF10B981),
      },
      {
        'title': 'Белсенді оқырмандар',
        'value': (_statistics['activeUsers'] ?? '23').toString(),
        'icon': Icons.trending_up_rounded,
        'color': const Color(0xFFFECA57),
        'change': '+8',
        'changeColor': const Color(0xFF10B981),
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
            color: Colors.white,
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
                change: metric['change'] as String?,
                changeColor: metric['changeColor'] as Color?,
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
    String? change,
    Color? changeColor,
  }) {
    return Container(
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
            right: -15,
            top: -15,
            child: Container(
              width: 60,
              height: 60,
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                        size: 20,
                      ),
                    ),
                    if (change != null && changeColor != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: changeColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: changeColor.withOpacity(0.3)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.trending_up_rounded,
                              size: 10,
                              color: changeColor,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              change,
                              style: TextStyle(
                                color: changeColor,
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const Spacer(),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.7),
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGenresSection() {
    final dynamic genresData = _statistics['booksByGenre'];
    
    if (genresData == null) {
      return Container();
    }
    
    List<dynamic> genres;
    
    if (genresData is List) {
      genres = genresData;
    } else if (genresData is Map) {
      genres = (genresData as Map<String, dynamic>).entries.map((entry) {
        return {'_id': entry.key, 'count': entry.value};
      }).toList();
    } else {
      return Container();
    }
    
    if (genres.isEmpty) {
      return Container();
    }
    
    final totalBooks = _statistics['totalBooks'] ?? 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Кітаптар жанрлар бойынша',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            Text(
              'Барлығы: $totalBooks',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(0.6),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2D3250),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF3A3F5C)),
          ),
          child: Column(
            children: genres.asMap().entries.map((entry) {
              final index = entry.key;
              final genre = entry.value as Map<String, dynamic>;
              final count = genre['count'] ?? 0;
              final genreName = genre['_id'] ?? 'Белгісіз';
              final percentage = totalBooks > 0 ? (count / totalBooks * 100).round() : 0;
              
              final colors = [
                const Color(0xFF6C63FF),
                const Color(0xFF4ECDC4),
                const Color(0xFFFF6B6B),
                const Color(0xFFFECA57),
                const Color(0xFF45B7D1),
                const Color(0xFFC9A1FF),
              ];
              final color = colors[index % colors.length];

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            genreName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$count кітап',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '($percentage%)',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Stack(
                      children: [
                        Container(
                          height: 4,
                          decoration: BoxDecoration(
                            color: const Color(0xFF3A3F5C),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 800),
                          curve: Curves.easeOut,
                          height: 4,
                          width: totalBooks > 0 
                              ? (MediaQuery.of(context).size.width - 72) * (count / totalBooks)
                              : 0,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(2),
                            boxShadow: [
                              BoxShadow(
                                color: color.withOpacity(0.5),
                                blurRadius: 3,
                                offset: const Offset(0, 1),
                              ),
                            ],
                          ),
                        ),
                      ],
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

  Widget _buildActivityChart() {
    // Примерные данные для графика активности
    final activityData = [
      {'day': 'Дс', 'value': 120},
      {'day': 'Сс', 'value': 180},
      {'day': 'Ср', 'value': 150},
      {'day': 'Бс', 'value': 220},
      {'day': 'Жм', 'value': 190},
      {'day': 'Сб', 'value': 240},
      {'day': 'Жс', 'value': 210},
    ];

    final maxValue = activityData.map((e) => e['value'] as int).reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Апталық белсенділік',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF2D3250),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFF3A3F5C)),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 180,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: activityData.asMap().entries.map((entry) {
                    final data = entry.value;
                    final height = maxValue > 0 ? ((data['value'] as int) / maxValue * 130).toDouble() : 0.0;
                    final isToday = entry.key == activityData.length - 1;
                    
                    return Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 24,
                          height: height,
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: isToday
                                ? const Color(0xFF6C63FF)
                                : const Color(0xFF4ECDC4).withOpacity(0.8),
                            borderRadius: BorderRadius.circular(6),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                (isToday
                                    ? const Color(0xFF6C63FF)
                                    : const Color(0xFF4ECDC4))
                                    .withOpacity(0.9),
                                (isToday
                                    ? const Color(0xFF6C63FF)
                                    : const Color(0xFF4ECDC4))
                                    .withOpacity(0.5),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          data['day'] as String,
                          style: TextStyle(
                            color: Colors.white.withOpacity(isToday ? 1 : 0.7),
                            fontSize: 11,
                            fontWeight: isToday ? FontWeight.w600 : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${data['value']}',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 9,
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 16),
              Divider(color: const Color(0xFF3A3F5C).withOpacity(0.5)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4ECDC4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Text(
                    'Оқу сессиялары',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsets.only(right: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Text(
                    'Бүгінгі күн',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}