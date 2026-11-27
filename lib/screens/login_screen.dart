import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLogin = true; //Giriş ekranı
  bool isLoading = false; //Şu an işlem var mı
  bool obscurePassword = true; //Şifre gizli mi

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE8E8),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: Color(0xFFE85C5C),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF102A43),
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            message,
            style: const TextStyle(
              fontSize: 15,
              color: Color(0xFF718096),
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Tamam',
                style: TextStyle(
                  color: Color(0xFF28A88A),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> submit() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    // E-posta boş mu?
    if (email.isEmpty) {
      _showErrorDialog('E-posta gerekli', 'Lütfen e-posta adresini gir.');
      return;
    }

    // E-posta formatı doğru mu?
    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      _showErrorDialog(
        'Geçersiz e-posta',
        'Lütfen geçerli bir e-posta adresi gir.',
      );
      return;
    }

    // Şifre yeterince uzun mu?
    if (password.length < 6) {
      _showErrorDialog('Şifre çok kısa', 'Şifren en az 6 karakter olmalı.');
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      if (isLogin) {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      if (e.code == 'invalid-credential' ||
          e.code == 'wrong-password' ||
          e.code == 'user-not-found') {
        _showErrorDialog('Giriş başarısız', 'E-posta veya şifre hatalı.');
      } else {
        _showErrorDialog(
          'Bir hata oluştu',
          e.message ?? 'Beklenmeyen bir hata oluştu.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  //kaynak temizlenir
  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1FAF7),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 35),

                // ÜST BÖLÜM
                SizedBox(
                  height: 210,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // BAŞLIK + AÇIKLAMA
                      Positioned(
                        left: 0,
                        top: 20,
                        child: SizedBox(
                          width: 220,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              RichText(
                                text: const TextSpan(
                                  style: TextStyle(
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Harcama',
                                      style: TextStyle(
                                        color: Color(0xFF102A43),
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Takip',
                                      style: TextStyle(
                                        color: Color(0xFF28A88A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 8),

                              Text(
                                isLogin
                                    ? 'Bütçeni yönet,\nhedeflerine ulaş.'
                                    : 'Kendi hesabını oluştur ve\nharcamalarını takip etmeye başla.',
                                style: const TextStyle(
                                  fontSize: 16,
                                  height: 1.35,
                                  color: Color(0xFF718096),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // SAĞA YASLANMIŞ İLLÜSTRASYON
                      Positioned(
                        right: -45,
                        top: 0,
                        child: Image.asset(
                          'assets/images/finance_illustration.png',
                          width: 245,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ],
                  ),
                ),

                // GİRİŞ KARTI
                const SizedBox(height: 5),

                // GİRİŞ KARTI
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 25,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isLogin ? 'Giriş Yap' : 'Kayıt Ol',
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF102A43),
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        isLogin
                            ? 'Harcamalarını yönetmeye devam et.'
                            : 'Birkaç saniyede hesabını oluştur.',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Color(0xFF718096),
                        ),
                      ),

                      const SizedBox(height: 28),

                      // E-POSTA
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'E-posta adresin',
                          prefixIcon: const Icon(
                            Icons.mail_outline_rounded,
                            color: Color(0xFF718096),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF7F9FC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ŞİFRE
                      TextField(
                        controller: passwordController,
                        obscureText: obscurePassword,
                        decoration: InputDecoration(
                          hintText: 'Şifren',
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: Color(0xFF718096),
                          ),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                obscurePassword = !obscurePassword;
                              });
                            },
                            icon: Icon(
                              obscurePassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: const Color(0xFF718096),
                            ),
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF7F9FC),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),

                      const SizedBox(height: 26),

                      // ANA BUTON
                      SizedBox(
                        width: double.infinity,
                        height: 58,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF28A88A),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isLogin ? 'Giriş Yap  →' : 'Kayıt Ol  →',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      const SizedBox(height: 22),

                      // AYIRICI
                      Row(
                        children: [
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 14),
                            child: Text(
                              'ya da',
                              style: TextStyle(color: Color(0xFF718096)),
                            ),
                          ),
                          Expanded(child: Divider(color: Colors.grey.shade300)),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // KAYIT / GİRİŞ DEĞİŞTİRME
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              isLogin = !isLogin;
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF28A88A),
                            side: const BorderSide(
                              color: Color(0xFF28A88A),
                              width: 1.5,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: Text(
                            isLogin ? 'Kayıt Ol' : 'Giriş Yap',
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      Center(
                        child: Text(
                          isLogin
                              ? 'Hesabın yok mu? Kayıt ol ve hemen başla.'
                              : 'Zaten hesabın var mı? Giriş yap.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Color(0xFF718096),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 35),

                // ALT ÖZELLİKLER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _featureItem(
                      Icons.bar_chart_rounded,
                      'Harcamalarını',
                      'Takip Et',
                      const Color(0xFFDDF4EC),
                    ),
                    _featureItem(
                      Icons.pie_chart_rounded,
                      'Bütçeni',
                      'Planla',
                      const Color(0xFFE1EDFF),
                    ),
                    _featureItem(
                      Icons.track_changes_rounded,
                      'Hedeflerine',
                      'Ulaş',
                      const Color(0xFFFFE9DC),
                    ),
                  ],
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _featureItem(
    IconData icon,
    String firstText,
    String secondText,
    Color backgroundColor,
  ) {
    return Column(
      children: [
        Container(
          width: 58,
          height: 58,
          decoration: BoxDecoration(
            color: backgroundColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xFF28A88A), size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          firstText,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF285E61),
          ),
        ),
        Text(
          secondText,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF285E61),
          ),
        ),
      ],
    );
  }
}
