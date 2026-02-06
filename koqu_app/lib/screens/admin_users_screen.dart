// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import '../services/api_service.dart';

// class AdminUsersScreen extends StatefulWidget {
//   const AdminUsersScreen({Key? key}) : super(key: key);

//   @override
//   _AdminUsersScreenState createState() => _AdminUsersScreenState();
// }

// class _AdminUsersScreenState extends State<AdminUsersScreen> {
//   final ApiService _apiService = ApiService();
//   List<dynamic> _users = [];
//   bool _isLoading = true;
//   String _error = '';
//   String _searchQuery = '';

//   @override
//   void initState() {
//     super.initState();
//     _loadUsers();
//   }

//   Future<void> _loadUsers() async {
//     try {
//       setState(() {
//         _isLoading = true;
//         _error = '';
//       });

//       final response = await _apiService.getUsers();
      
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         if (data['success'] == true) {
//           setState(() {
//             _users = data['users'] ?? [];
//             _isLoading = false;
//           });
//         } else {
//           setState(() {
//             _error = data['error'] ?? 'Пайдаланушыларды алу мүмкін емес';
//             _isLoading = false;
//           });
//         }
//       } else {
//         setState(() {
//           _error = 'Сервер қатесі: ${response.statusCode}';
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       setState(() {
//         _error = 'Қосылым қатесі: $e';
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _deleteUser(String userId, String userName) async {
//     final confirmed = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Өшіруді растаңыз'),
//         content: Text('"$userName" өшіруді растаңыз? Бұл әрекетті қайтару мүмкін емес.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: const Text('Болдырмау'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: TextButton.styleFrom(
//               foregroundColor: Colors.red,
//             ),
//             child: const Text('Өшіру'),
//           ),
//         ],
//       ),
//     );

//     if (confirmed != true) return;

//     try {
//       final response = await _apiService.deleteUser(userId);
//       final data = json.decode(response.body);
      
//       if (data['success'] == true) {
//         // Обновляем список
//         _loadUsers();
        
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(data['message'] ?? 'Пайдаланушы сәтті өшірілді'),
//             backgroundColor: Colors.green,
//             duration: const Duration(seconds: 2),
//           ),
//         );
//       } else {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(data['error'] ?? 'Өшіру сәтсіз'),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Қате: $e'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   List<dynamic> get _filteredUsers {
//     if (_searchQuery.isEmpty) return _users;
    
//     return _users.where((user) {
//       final name = user['name']?.toString().toLowerCase() ?? '';
//       final email = user['email']?.toString().toLowerCase() ?? '';
//       final query = _searchQuery.toLowerCase();
      
//       return name.contains(query) || email.contains(query);
//     }).toList();
//   }

//   Widget _buildUserCard(Map<String, dynamic> user) {
//     final dateFormat = DateFormat('dd.MM.yyyy');
//     final createdAt = DateTime.tryParse(user['createdAt'] ?? '');
    
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       elevation: 2,
//       child: ListTile(
//         leading: CircleAvatar(
//           backgroundColor: user['role'] == 'admin' 
//               ? const Color(0xFF2D3250) 
//               : const Color(0xFF424769),
//           child: Text(
//             user['name']?[0]?.toUpperCase() ?? 'U',
//             style: const TextStyle(color: Colors.white),
//           ),
//         ),
//         title: Row(
//           children: [
//             Expanded(
//               child: Text(
//                 user['name'] ?? 'Аты жоқ',
//                 style: TextStyle(
//                   fontWeight: user['role'] == 'admin' 
//                       ? FontWeight.bold 
//                       : FontWeight.normal,
//                 ),
//               ),
//             ),
//             if (user['role'] == 'admin')
//               Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF2D3250).withOpacity(0.1),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(color: const Color(0xFF2D3250)),
//                 ),
//                 child: Text(
//                   'Админ',
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: const Color(0xFF2D3250),
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//               ),
//           ],
//         ),
//         subtitle: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(user['email'] ?? ''),
//             if (createdAt != null)
//               Text(
//                 'Тіркелген: ${dateFormat.format(createdAt)}',
//                 style: const TextStyle(fontSize: 12, color: Colors.grey),
//               ),
//             if (user['readingProgress'] != null)
//               Text(
//                 'Кітаптар: ${(user['readingProgress'] as List).length}',
//                 style: const TextStyle(fontSize: 12, color: Colors.grey),
//               ),
//           ],
//         ),
//         trailing: user['role'] != 'admin'
//             ? IconButton(
//                 icon: const Icon(Icons.delete, color: Colors.red),
//                 tooltip: 'Өшіру',
//                 onPressed: () => _deleteUser(
//                   user['_id'] ?? user['id'],
//                   user['name'] ?? 'Пайдаланушы',
//                 ),
//               )
//             : null,
//       ),
//     );
//   }

//   Widget _buildStatistics() {
//     final totalUsers = _users.length;
//     final admins = _users.where((u) => u['role'] == 'admin').length;
//     final regularUsers = totalUsers - admins;
    
//     return Container(
//       margin: const EdgeInsets.all(16),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF6F5F2),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: const Color(0xFF424769).withOpacity(0.2)),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceAround,
//         children: [
//           Column(
//             children: [
//               Text(
//                 totalUsers.toString(),
//                 style: const TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF2D3250),
//                 ),
//               ),
//               const Text(
//                 'Барлығы',
//                 style: TextStyle(
//                   color: Color(0xFF424769),
//                 ),
//               ),
//             ],
//           ),
//           Column(
//             children: [
//               Text(
//                 admins.toString(),
//                 style: const TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF2D3250),
//                 ),
//               ),
//               const Text(
//                 'Админдер',
//                 style: TextStyle(
//                   color: Color(0xFF424769),
//                 ),
//               ),
//             ],
//           ),
//           Column(
//             children: [
//               Text(
//                 regularUsers.toString(),
//                 style: const TextStyle(
//                   fontSize: 28,
//                   fontWeight: FontWeight.bold,
//                   color: Color(0xFF2D3250),
//                 ),
//               ),
//               const Text(
//                 'Қарапайым',
//                 style: TextStyle(
//                   color: Color(0xFF424769),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color(0xFF2D3250),
//         title: const Text('Пайдаланушыларды басқару'),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.refresh),
//             onPressed: _loadUsers,
//             tooltip: 'Жаңарту',
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           // Поиск
//           Padding(
//             padding: const EdgeInsets.all(16),
//             child: TextField(
//               decoration: InputDecoration(
//                 hintText: 'Пайдаланушы іздеу...',
//                 prefixIcon: const Icon(Icons.search),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 filled: true,
//                 fillColor: Colors.white,
//               ),
//               onChanged: (value) {
//                 setState(() {
//                   _searchQuery = value;
//                 });
//               },
//             ),
//           ),
          
//           // Статистика
//           _buildStatistics(),
          
//           // Список пользователей
//           Expanded(
//             child: _isLoading
//                 ? const Center(child: CircularProgressIndicator())
//                 : _error.isNotEmpty
//                     ? Center(
//                         child: Padding(
//                           padding: const EdgeInsets.all(20),
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               const Icon(
//                                 Icons.error_outline,
//                                 size: 64,
//                                 color: Colors.red,
//                               ),
//                               const SizedBox(height: 16),
//                               Text(
//                                 _error,
//                                 textAlign: TextAlign.center,
//                                 style: const TextStyle(
//                                   color: Colors.red,
//                                   fontSize: 16,
//                                 ),
//                               ),
//                               const SizedBox(height: 16),
//                               ElevatedButton(
//                                 onPressed: _loadUsers,
//                                 child: const Text('Қайталап көру'),
//                               ),
//                             ],
//                           ),
//                         ),
//                       )
//                     : _filteredUsers.isEmpty
//                         ? Center(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 const Icon(
//                                   Icons.people_outline,
//                                   size: 64,
//                                   color: Color(0xFF7077A1),
//                                 ),
//                                 const SizedBox(height: 16),
//                                 Text(
//                                   _searchQuery.isEmpty
//                                       ? 'Пайдаланушылар жоқ'
//                                       : 'Іздеу нәтижесі жоқ',
//                                   style: const TextStyle(
//                                     color: Color(0xFF7077A1),
//                                     fontSize: 18,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           )
//                         : RefreshIndicator(
//                             onRefresh: _loadUsers,
//                             child: ListView.builder(
//                               itemCount: _filteredUsers.length,
//                               itemBuilder: (context, index) {
//                                 return _buildUserCard(
//                                   _filteredUsers[index] as Map<String, dynamic>,
//                                 );
//                               },
//                             ),
//                           ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({Key? key}) : super(key: key);

  @override
  _AdminUsersScreenState createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final ApiService _apiService = ApiService();
  List<dynamic> _users = [];
  bool _isLoading = true;
  String _error = '';
  String _searchQuery = '';
  bool _showOnlyAdmins = false;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      setState(() {
        _isLoading = true;
        _error = '';
      });

      final response = await _apiService.getUsers();
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          setState(() {
            _users = data['users'] ?? [];
            _isLoading = false;
          });
        } else {
          setState(() {
            _error = data['error'] ?? 'Пайдаланушыларды алу мүмкін емес';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _error = 'Сервер қатесі: ${response.statusCode}';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Қосылым қатесі: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteUser(String userId, String userName) async {
    final confirmed = await showDialog<bool>(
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
                  Icons.warning_rounded,
                  color: Color(0xFFEF4444),
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Өшіруді растаңыз',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '"$userName" өшіруді растаңыз? Бұл әрекетті қайтару мүмкін емес.',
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
                      onPressed: () => Navigator.pop(context, false),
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
                      onPressed: () => Navigator.pop(context, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Өшіру'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    if (confirmed != true) return;

    try {
      final response = await _apiService.deleteUser(userId);
      final data = json.decode(response.body);
      
      if (data['success'] == true) {
        // Обновляем список
        _loadUsers();
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(data['message'] ?? 'Пайдаланушы сәтті өшірілді')),
              ],
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Expanded(child: Text(data['error'] ?? 'Өшіру сәтсіз')),
              ],
            ),
            backgroundColor: const Color(0xFFEF4444),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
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
        ),
      );
    }
  }

  List<dynamic> get _filteredUsers {
    List<dynamic> filtered = _users;
    
    if (_showOnlyAdmins) {
      filtered = filtered.where((user) => user['role'] == 'admin').toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((user) {
        final name = user['name']?.toString().toLowerCase() ?? '';
        final email = user['email']?.toString().toLowerCase() ?? '';
        final query = _searchQuery.toLowerCase();
        
        return name.contains(query) || email.contains(query);
      }).toList();
    }
    
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final totalUsers = _users.length;
    final admins = _users.where((u) => u['role'] == 'admin').length;
    final regularUsers = totalUsers - admins;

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
        child: CustomScrollView(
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
                        Icons.people_alt_rounded,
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
                          'Пайдаланушылар',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Пайдаланушыларды басқару',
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
                IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: _loadUsers,
                  tooltip: 'Жаңарту',
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Поиск и фильтр
                    _buildSearchAndFilter(),
                    const SizedBox(height: 24),
                    
                    // Статистика
                    _buildStatistics(totalUsers, admins, regularUsers),
                    const SizedBox(height: 24),
                    
                    // Заголовок списка
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Пайдаланушылар (${_filteredUsers.length})',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Барлығы: $totalUsers',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
            // Список пользователей
            if (_isLoading)
              SliverFillRemaining(
                child: Center(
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
                          'Пайдаланушылар жүктелуде...',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (_error.isNotEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D3250),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFEF4444).withOpacity(0.3),
                      ),
                    ),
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
                            Icons.error_outline_rounded,
                            color: Color(0xFFEF4444),
                            size: 32,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          icon: const Icon(Icons.refresh_rounded, size: 18),
                          label: const Text('Қайталап көру'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF6C63FF),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _loadUsers,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (_filteredUsers.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF3A3F5C).withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _searchQuery.isEmpty || _showOnlyAdmins
                                ? Icons.people_outline_rounded
                                : Icons.search_off_rounded,
                            size: 48,
                            color: const Color(0xFF6C63FF),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _searchQuery.isEmpty && !_showOnlyAdmins
                              ? 'Пайдаланушылар жоқ'
                              : _showOnlyAdmins && _searchQuery.isNotEmpty
                                  ? 'Сәйкес админдер табылмады'
                                  : _showOnlyAdmins
                                      ? 'Админдер жоқ'
                                      : 'Іздеу нәтижесі жоқ',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _searchQuery.isEmpty && !_showOnlyAdmins
                              ? 'Әлі ешкім тіркелген жоқ'
                              : 'Басқа сұраныс теріңіз',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.6),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final user = _filteredUsers[index] as Map<String, dynamic>;
                    return _buildUserCard(user);
                  },
                  childCount: _filteredUsers.length,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Column(
      children: [
        // Поиск
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF2D3250),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Пайдаланушы іздеу...',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: const Color(0xFF6C63FF),
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
            ),
            style: const TextStyle(color: Colors.white),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
        ),
        const SizedBox(height: 12),
        // Фильтр
        Row(
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _showOnlyAdmins = !_showOnlyAdmins;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: _showOnlyAdmins
                      ? const Color(0xFF6C63FF).withOpacity(0.2)
                      : const Color(0xFF2D3250),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _showOnlyAdmins
                        ? const Color(0xFF6C63FF)
                        : const Color(0xFF3A3F5C),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _showOnlyAdmins
                          ? Icons.admin_panel_settings_rounded
                          : Icons.people_rounded,
                      color: _showOnlyAdmins
                          ? const Color(0xFF6C63FF)
                          : Colors.white.withOpacity(0.7),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Тек админдер',
                      style: TextStyle(
                        color: _showOnlyAdmins
                            ? const Color(0xFF6C63FF)
                            : Colors.white.withOpacity(0.7),
                        fontSize: 13,
                        fontWeight: _showOnlyAdmins
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Text(
              'Табылды: ${_filteredUsers.length}',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 13,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatistics(int total, int admins, int regular) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2D3250),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3A3F5C)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            value: total.toString(),
            label: 'Барлығы',
            color: const Color(0xFF6C63FF),
            icon: Icons.people_alt_rounded,
          ),
          Container(
            height: 40,
            width: 1,
            color: const Color(0xFF3A3F5C),
          ),
          _buildStatItem(
            value: admins.toString(),
            label: 'Админдер',
            color: const Color(0xFF4ECDC4),
            icon: Icons.admin_panel_settings_rounded,
          ),
          Container(
            height: 40,
            width: 1,
            color: const Color(0xFF3A3F5C),
          ),
          _buildStatItem(
            value: regular.toString(),
            label: 'Қарапайым',
            color: const Color(0xFFFECA57),
            icon: Icons.person_rounded,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String value,
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    final dateFormat = DateFormat('dd.MM.yyyy');
    final createdAt = DateTime.tryParse(user['createdAt'] ?? '');
    final isAdmin = user['role'] == 'admin';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF2D3250),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF3A3F5C),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            // Можно добавить детальный просмотр пользователя
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Аватар
                Stack(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: isAdmin
                            ? const Color(0xFF4ECDC4)
                            : const Color(0xFF6C63FF),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          user['name']?[0]?.toUpperCase() ?? 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (isAdmin)
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2D3250),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF4ECDC4),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.verified_rounded,
                            size: 12,
                            color: Color(0xFF4ECDC4),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 16),
                
                // Информация
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              user['name'] ?? 'Аты жоқ',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isAdmin)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF4ECDC4).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: const Color(0xFF4ECDC4).withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                'Админ',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: const Color(0xFF4ECDC4),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user['email'] ?? '',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                      if (createdAt != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today_rounded,
                                size: 12,
                                color: Colors.white.withOpacity(0.5),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'Тіркелген: ${dateFormat.format(createdAt)}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.white.withOpacity(0.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                
                // Действия
                if (!isAdmin)
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.delete_rounded,
                        color: const Color(0xFFEF4444),
                        size: 20,
                      ),
                    ),
                    tooltip: 'Өшіру',
                    onPressed: () => _deleteUser(
                      user['_id'] ?? user['id'],
                      user['name'] ?? 'Пайдаланушы',
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}