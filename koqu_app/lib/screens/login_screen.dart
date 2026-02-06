// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/auth_provider.dart';
// import 'register_screen.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _emailController = TextEditingController();
//   final _passwordController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     final authProvider = Provider.of<AuthProvider>(context);

//     return Scaffold(
//       backgroundColor: const Color(0xFFF6F5F2),
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.all(20),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 60),
//                 const Text(
//                   'Кіру',
//                   style: TextStyle(
//                     fontSize: 36,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF2D3250),
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 const Text(
//                   'KOqu қазақ кітаптарына қош келдіңіз',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Color(0xFF7077A1),
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 TextFormField(
//                   controller: _emailController,
//                   decoration: InputDecoration(
//                     labelText: 'Email',
//                     prefixIcon: const Icon(Icons.email),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Email енгізіңіз';
//                     }
//                     if (!value.contains('@')) {
//                       return 'Жарамды email енгізіңіз';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 20),
//                 TextFormField(
//                   controller: _passwordController,
//                   obscureText: true,
//                   decoration: InputDecoration(
//                     labelText: 'Пароль',
//                     prefixIcon: const Icon(Icons.lock),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                   validator: (value) {
//                     if (value == null || value.isEmpty) {
//                       return 'Пароль енгізіңіз';
//                     }
//                     if (value.length < 6) {
//                       return 'Пароль 6 таңбадан кем болмауы керек';
//                     }
//                     return null;
//                   },
//                 ),
//                 const SizedBox(height: 20),
//                 if (authProvider.error.isNotEmpty)
//                   Text(
//                     authProvider.error,
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 const SizedBox(height: 20),
//                 SizedBox(
//                   width: double.infinity,
//                   height: 50,
//                   child: ElevatedButton(
//                    // В методе onPressed кнопки "Кіру" замените:
// onPressed: authProvider.isLoading
//     ? null
//     : () async {
//         if (_formKey.currentState!.validate()) {
//           final success = await authProvider.login(
//             _emailController.text.trim(),
//             _passwordController.text,
//           );
//           if (success) {
//             if (authProvider.isAdmin) {
//               Navigator.pushReplacementNamed(context, '/admin-home');
//             } else {
//               Navigator.pushReplacementNamed(context, '/home');
//             }
//           }
//         }
//       },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF2D3250),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(10),
//                       ),
//                     ),
//                     child: authProvider.isLoading
//                         ? const CircularProgressIndicator(color: Colors.white)
//                         : const Text(
//                             'Кіру',
//                             style: TextStyle(fontSize: 18),
//                           ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text('Аккаунтыңыз жоқ па? '),
//                     TextButton(
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => const RegisterScreen(),
//                           ),
//                         );
//                       },
//                       child: const Text(
//                         'Тіркелу',
//                         style: TextStyle(color: Color(0xFF2D3250)),
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _emailController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
// }
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Container(
            height: size.height,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                // Верхний графический элемент
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF667eea).withOpacity(0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white,
                          size: 50,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'OquApp',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1a1a2e),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Оқу - бұл сән',
                        style: TextStyle(
                          fontSize: 16,
                          color: const Color(0xFF6c757d).withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Форма входа
                Expanded(
                  flex: 3,
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Қош келдіңіз',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1a1a2e),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Кітап әлеміне қайта оралыңыз',
                          style: TextStyle(
                            fontSize: 16,
                            color: const Color(0xFF6c757d).withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: 32),
                        
                        // Email поле
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: _emailController,
                            decoration: InputDecoration(
                              hintText: 'Электрондық пошта',
                              hintStyle: TextStyle(
                                color: const Color(0xFF6c757d).withOpacity(0.6),
                              ),
                              border: InputBorder.none,
                              prefixIcon: Container(
                                margin: const EdgeInsets.only(left: 12, right: 8),
                                child: Icon(
                                  Icons.email_rounded,
                                  color: const Color(0xFF6c757d).withOpacity(0.6),
                                ),
                              ),
                            ),
                            style: const TextStyle(
                              color: Color(0xFF1a1a2e),
                              fontSize: 15,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Электрондық поштаны енгізіңіз';
                              }
                              if (!value.contains('@') || !value.contains('.')) {
                                return 'Жарамды email енгізіңіз';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(height: 20),
                        
                        // Пароль поле
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            decoration: InputDecoration(
                              hintText: 'Құпия сөз',
                              hintStyle: TextStyle(
                                color: const Color(0xFF6c757d).withOpacity(0.6),
                              ),
                              border: InputBorder.none,
                              prefixIcon: Container(
                                margin: const EdgeInsets.only(left: 12, right: 8),
                                child: Icon(
                                  Icons.lock_rounded,
                                  color: const Color(0xFF6c757d).withOpacity(0.6),
                                ),
                              ),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword 
                                    ? Icons.visibility_off_rounded 
                                    : Icons.visibility_rounded,
                                  color: const Color(0xFF6c757d).withOpacity(0.6),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                            ),
                            style: const TextStyle(
                              color: Color(0xFF1a1a2e),
                              fontSize: 15,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Құпия сөзді енгізіңіз';
                              }
                              if (value.length < 6) {
                                return 'Құпия сөз 6 таңбадан кем болмауы керек';
                              }
                              return null;
                            },
                          ),
                        ),
                        
                        // Забыли пароль
                        const SizedBox(height: 16),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: () {
                              // Восстановление пароля
                            },
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF667eea),
                            ),
                            child: const Text('Құпия сөзді ұмыттыңыз ба?'),
                          ),
                        ),
                        
                        // Ошибки
                        if (authProvider.error.isNotEmpty)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFe63946).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: const Color(0xFFe63946).withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.error_outline_rounded,
                                  color: const Color(0xFFe63946),
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    authProvider.error,
                                    style: TextStyle(
                                      color: const Color(0xFFe63946),
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        
                        // Кнопка входа
                        const SizedBox(height: 24),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF667eea).withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: ElevatedButton(
                            onPressed: authProvider.isLoading
                                ? null
                                : () async {
                                    if (_formKey.currentState!.validate()) {
                                      final success = await authProvider.login(
                                        _emailController.text.trim(),
                                        _passwordController.text,
                                      );
                                      if (success) {
                                        if (authProvider.isAdmin) {
                                          Navigator.pushReplacementNamed(context, '/admin-home');
                                        } else {
                                          Navigator.pushReplacementNamed(context, '/home');
                                        }
                                      }
                                    }
                                  },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF667eea),
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 0,
                            ),
                            child: authProvider.isLoading
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.login_rounded, size: 20),
                                      SizedBox(width: 10),
                                      Text(
                                        'Кіру',
                                        style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        
                        // Разделитель
                        const SizedBox(height: 32),
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: const Color(0xFF6c757d).withOpacity(0.3),
                                thickness: 1,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              child: Text(
                                'немесе',
                                style: TextStyle(
                                  color: const Color(0xFF6c757d).withOpacity(0.6),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Divider(
                                color: const Color(0xFF6c757d).withOpacity(0.3),
                                thickness: 1,
                              ),
                            ),
                          ],
                        ),
                        
                        // Регистрация
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Аккаунтыңыз жоқ па? ',
                              style: TextStyle(
                                color: const Color(0xFF6c757d),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const RegisterScreen(),
                                  ),
                                );
                              },
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF667eea),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                              ),
                              child: const Text(
                                'Тіркелу',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        // Гостевой вход
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () {
                            Navigator.pushReplacementNamed(context, '/home');
                          },
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF6c757d),
                          ),
                          child: const Text('Қонақ ретінде жалғастыру'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}