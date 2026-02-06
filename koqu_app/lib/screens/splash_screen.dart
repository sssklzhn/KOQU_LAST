// import 'dart:async';
// import 'dart:developer';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/auth_provider.dart';
// import '../services/api_service.dart';
// import 'dart:convert';

// class SplashScreen extends StatefulWidget {
//   const SplashScreen({super.key});

//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   bool _checkingServer = true;
//   String _statusMessage = 'Серверге қосылу...';
//   bool _serverAvailable = false;

//   @override
//   void initState() {
//     super.initState();
//     log('🚀 SplashScreen запущен');
//     _checkServerAndAuth();
//   }

//   Future<void> _checkServerAndAuth() async {
//     log('🔍 Проверка сервера и аутентификации...');
    
//     try {
//       // Сначала проверяем сервер
//       final apiService = ApiService();
//       log('📡 Проверяем сервер...');
      
//       setState(() {
//         _statusMessage = 'Серверді тексеру...';
//       });
      
//       final response = await apiService.checkHealth().timeout(
//         const Duration(seconds: 10),
//         onTimeout: () {
//           log('⏰ Таймаут проверки сервера');
//           throw TimeoutException('Серверге қосылу уақыты аяқталды');
//         },
//       );
      
//       log('📡 Ответ сервера: ${response.statusCode}');
      
//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         log('✅ Сервер доступен: $data');
        
//         setState(() {
//           _checkingServer = false;
//           _serverAvailable = true;
//           _statusMessage = 'Сервер қосылды';
//         });
        
//         // Даем время для показа сообщения
//         await Future.delayed(const Duration(seconds: 1));
        
//         // Проверяем авторизацию
//         await _checkAuth();
//       } else {
//         log('❌ Сервер недоступен: ${response.statusCode}');
//         _showServerError('Сервер жауап бермеді: ${response.statusCode}');
//       }
//     } on TimeoutException catch (e) {
//       log('⏰ Таймаут: $e');
//       _showServerError('Серверге қосылу уақыты аяқталды');
//     } catch (e) {
//       log('❌ Ошибка проверки сервера: $e');
//       _showServerError('Серверге қосылу мүмкін емес: $e');
//     }
//   }

//   Future<void> _checkAuth() async {
//     log('🔐 Проверка аутентификации...');
    
//     try {
//       final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
//       setState(() {
//         _statusMessage = 'Аутентификацияны тексеру...';
//       });
      
//       final isAuthenticated = await authProvider.checkAuth().timeout(
//         const Duration(seconds: 5),
//         onTimeout: () {
//           log('⏰ Таймаут проверки аутентификации');
//           return false;
//         },
//       );
      
//       log('🔐 Результат аутентификации: $isAuthenticated');
//       log('👤 Пользователь: ${authProvider.user?.name}');
//       log('🎭 Роль: ${authProvider.user?.role}');
      
//       // Даем время для показа результата
//       await Future.delayed(const Duration(milliseconds: 500));
      
//       if (isAuthenticated) {
//         log('✅ Пользователь авторизован');
//         _navigateBasedOnRole(authProvider);
//       } else {
//         log('⭕ Пользователь не авторизован');
//         _navigateToLogin();
//       }
//     } catch (e) {
//       log('❌ Ошибка проверки аутентификации: $e');
//       _navigateToLogin();
//     }
//   }

//   void _navigateBasedOnRole(AuthProvider authProvider) {
//     if (authProvider.isAdmin) {
//       log('🔄 Переход на админ-панель');
//       Navigator.pushReplacementNamed(context, '/admin-home');
//     } else {
//       log('🔄 Переход на домашний экран');
//       Navigator.pushReplacementNamed(context, '/home');
//     }
//   }

//   void _navigateToLogin() {
//     log('🔄 Переход на экран логина');
//     Navigator.pushReplacementNamed(context, '/login');
//   }

//   void _showServerError(String error) {
//     setState(() {
//       _checkingServer = false;
//       _serverAvailable = false;
//       _statusMessage = error;
//     });
    
//     // Показываем ошибку 3 секунды, затем пытаемся перейти на логин
//     Timer(const Duration(seconds: 3), () {
//       if (mounted) {
//         _navigateToLogin();
//       }
//     });
//   }

//   void _retryCheck() {
//     setState(() {
//       _checkingServer = true;
//       _statusMessage = 'Қайта тексеру...';
//     });
//     _checkServerAndAuth();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFF2D3250),
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Text(
//               'KOqu',
//               style: TextStyle(
//                 fontSize: 48,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 10),
//             const Text(
//               'Қазақ кітаптары',
//               style: TextStyle(
//                 fontSize: 18,
//                 color: Colors.white70,
//               ),
//             ),
//             const SizedBox(height: 40),
            
//             if (_checkingServer)
//               const CircularProgressIndicator(
//                 color: Colors.white,
//               ),
            
//             if (!_checkingServer && _serverAvailable)
//               const Icon(
//                 Icons.check_circle,
//                 color: Colors.green,
//                 size: 40,
//               ),
            
//             if (!_checkingServer && !_serverAvailable)
//               const Icon(
//                 Icons.error_outline,
//                 color: Colors.red,
//                 size: 40,
//               ),
            
//             const SizedBox(height: 20),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 40),
//               child: Text(
//                 _statusMessage,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 16,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//             ),
            
//             if (!_checkingServer && !_serverAvailable)
//               Padding(
//                 padding: const EdgeInsets.only(top: 20),
//                 child: ElevatedButton(
//                   onPressed: _retryCheck,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.white,
//                     foregroundColor: const Color(0xFF2D3250),
//                   ),
//                   child: const Text('Қайта жүктеу'),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'dart:async';
import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import 'dart:convert';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> 
    with SingleTickerProviderStateMixin {
  
  bool _checkingServer = true;
  String _statusMessage = 'Серверге қосылу...';
  bool _serverAvailable = false;
  late AnimationController _animationController;
  late Animation<double> _logoAnimation;
  late Animation<double> _fadeAnimation;
  bool _showRetryButton = false;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _startSplashAnimation();
  }

  void _initAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _logoAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeOutBack,
      ),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  void _startSplashAnimation() async {
    await _animationController.forward();
    log('🚀 SplashScreen ашылды');
    _checkServerAndAuth();
  }

  Future<void> _checkServerAndAuth() async {
    log('🔍 Сервер мен куәлік тексерілуде...');
    
    try {
      // Алдымен серверді тексеру
      final apiService = ApiService();
      log('📡 Сервер тексерілуде...');
      
      setState(() {
        _statusMessage = 'Сервер тексерілуде...';
      });
      
      final response = await apiService.checkHealth().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          log('⏰ Серверді тексеру уақыты бітті');
          throw TimeoutException('Серверге қосылу уақыты аяқталды');
        },
      );
      
      log('📡 Сервер жауабы: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        log('✅ Сервер қолжетімді: $data');
        
        setState(() {
          _checkingServer = false;
          _serverAvailable = true;
          _statusMessage = 'Серверге сәтті қосылды';
        });
        
        // Хабарламаны көрсету үшін уақыт беру
        await Future.delayed(const Duration(milliseconds: 800));
        
        // Куәлік тексеру
        await _checkAuth();
      } else {
        log('❌ Сервер қолжетімсіз: ${response.statusCode}');
        _showServerError('Сервер жауап бермеді: ${response.statusCode}');
      }
    } on TimeoutException catch (e) {
      log('⏰ Уақыт аяқталды: $e');
      _showServerError('Серверге қосылу уақыты аяқталды');
    } catch (e) {
      log('❌ Серверді тексеру қатесі: $e');
      _showServerError('Серверге қосылу мүмкін емес: ${e.toString()}');
    }
  }

  Future<void> _checkAuth() async {
    log('🔐 Куәлік тексерілуде...');
    
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      setState(() {
        _statusMessage = 'Куәлік тексерілуде...';
      });
      
      final isAuthenticated = await authProvider.checkAuth().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          log('⏰ Куәлікті тексеру уақыты бітті');
          return false;
        },
      );
      
      log('🔐 Куәлік нәтижесі: $isAuthenticated');
      log('👤 Пайдаланушы: ${authProvider.user?.name}');
      log('🎭 Рөлі: ${authProvider.user?.role}');
      
      // Нәтижені көрсету үшін уақыт беру
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (isAuthenticated) {
        log('✅ Пайдаланушы куәландырылған');
        _navigateBasedOnRole(authProvider);
      } else {
        log('⭕ Пайдаланушы куәландырылмаған');
        _navigateToLogin();
      }
    } catch (e) {
      log('❌ Куәлікті тексеру қатесі: $e');
      _navigateToLogin();
    }
  }

  void _navigateBasedOnRole(AuthProvider authProvider) {
    if (authProvider.isAdmin) {
      log('🔄 Әкімші панеліне өту');
      Navigator.pushReplacementNamed(context, '/admin-home');
    } else {
      log('🔄 Басты бетке өту');
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  void _navigateToLogin() {
    log('🔄 Кіру бетіне өту');
    Navigator.pushReplacementNamed(context, '/login');
  }

  void _showServerError(String error) {
    setState(() {
      _checkingServer = false;
      _serverAvailable = false;
      _statusMessage = error;
      _showRetryButton = true;
    });
  }

  void _retryCheck() {
    setState(() {
      _checkingServer = true;
      _serverAvailable = false;
      _showRetryButton = false;
      _statusMessage = 'Қайта тексеру...';
    });
    _checkServerAndAuth();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1a1a2e),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0c2461),
              const Color(0xFF1a1a2e),
              const Color(0xFF16213e),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Логотип с анимацией
              ScaleTransition(
                scale: _logoAnimation,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF667eea).withOpacity(0.4),
                        blurRadius: 30,
                        spreadRadius: 5,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
              ),
              
              const SizedBox(height: 30),
              
              // Название приложения
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    const Text(
                      'OquApp',
                      style: TextStyle(
                        fontSize: 42,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Қазақ әдебиетінің әлемі',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.white.withOpacity(0.8),
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 50),
              
              // Статус индикатор
              FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  children: [
                    if (_checkingServer)
                      Container(
                        width: 60,
                        height: 60,
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation(
                            const Color(0xFF667eea).withOpacity(0.8),
                          ),
                        ),
                      ),
                    
                    if (!_checkingServer && _serverAvailable)
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFF43e97b).withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFF43e97b),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          color: Color(0xFF43e97b),
                          size: 32,
                        ),
                      ),
                    
                    if (!_checkingServer && !_serverAvailable)
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFFe63946).withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFe63946),
                            width: 2,
                          ),
                        ),
                        child: const Icon(
                          Icons.error_outline_rounded,
                          color: Color(0xFFe63946),
                          size: 32,
                        ),
                      ),
                    
                    const SizedBox(height: 20),
                    
                    // Статус сообщение
                    Container(
                      constraints: const BoxConstraints(maxWidth: 300),
                      child: Text(
                        _statusMessage,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    
                    // Дополнительная информация
                    const SizedBox(height: 8),
                    Text(
                      _checkingServer ? 'Біраз күте тұрыңыз...' : '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                  ],
                ),
              ),
              
              // Кнопка повторной попытки
              if (_showRetryButton)
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 30),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF667eea).withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _retryCheck,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF667eea),
                          foregroundColor: Colors.white,
                          minimumSize: const Size(180, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh_rounded, size: 20),
                            SizedBox(width: 10),
                            Text(
                              'Қайта жүктеу',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              
              // Версия приложения
              Positioned(
                bottom: 20,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Text(
                    'Нұсқасы 1.0.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}