// login_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:pro_todolist_app/providers/settings_provider.dart';
import 'package:pro_todolist_app/screens/home_screen.dart';
import 'package:pro_todolist_app/screens/signup_screen.dart';
import 'package:pro_todolist_app/screens/forgot_password_screen.dart';
import 'package:pro_todolist_app/screens/widgets/custom_text_field.dart';
import 'package:pro_todolist_app/screens/widgets/custom_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message, bool isArabic, bool isDarkMode) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.rightSlide,
      dialogBackgroundColor: Theme.of(context).cardColor,
      titleTextStyle: TextStyle(
        color: isDarkMode ? Colors.white : Colors.black, 
        fontSize: 20, 
        fontWeight: FontWeight.bold
      ),
      descTextStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87),
      title: isArabic ? 'تنبيه' : 'Error',
      desc: message,
      btnOkOnPress: () {},
      btnOkText: isArabic ? 'حسناً' : 'OK',
      btnOkColor: Colors.redAccent,
    ).show();
  }

 Future<void> _login() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final isArabic = settings.isArabic;
    final isDarkMode = settings.isDarkMode;

    if (!_formKey.currentState!.validate()) return;

    setState(() { _isLoading = true; });

    try {
      final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (!mounted) return; 

      // 🌟 جدار الحماية: التحقق مما إذا كان الإيميل مفعلاً
      if (userCredential.user != null && !userCredential.user!.emailVerified) {
        // إذا لم يكن مفعلاً، نقوم بتسجيل خروجه فوراً
        await FirebaseAuth.instance.signOut();
        
        // 🌟 خط الحماية الذي يمنع تحذير الـ context وانهيار التطبيق
        if (!mounted) return; 
        
        // ونظهر له رسالة تنبيه
        AwesomeDialog(
          context: context,
          dialogType: DialogType.warning,
          animType: AnimType.rightSlide,
          dialogBackgroundColor: Theme.of(context).cardColor,
          titleTextStyle: TextStyle(color: isDarkMode ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
          descTextStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87),
          title: isArabic ? 'الحساب غير مفعل' : 'Account Not Verified',
          desc: isArabic 
              ? 'يرجى التحقق من بريدك الإلكتروني والضغط على رابط التفعيل لتتمكن من الدخول.' 
              : 'Please check your email and click the verification link to log in.',
          btnOkText: isArabic ? 'حسناً' : 'OK',
          btnOkColor: Colors.orangeAccent,
          btnOkOnPress: () {},
        ).show();
        
        setState(() { _isLoading = false; });
        return; // نوقف تنفيذ الكود لكي لا ينتقل للشاشة الرئيسية
      }

      // إذا كان الإيميل مفعلاً، نمرره بسلام للشاشة الرئيسية
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );

    } on FirebaseAuthException catch (e) {
      String errorMessage = isArabic ? "حدث خطأ ما" : "Something went wrong";
      
      if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
        errorMessage = isArabic ? "البريد الإلكتروني أو كلمة المرور غير صحيحة" : "Invalid email or password";
      } else if (e.code == 'network-request-failed') {
        errorMessage = isArabic ? "تأكد من اتصالك بالإنترنت" : "Check your internet connection";
      }

      if (!mounted) return;
      _showErrorDialog(errorMessage, isArabic, isDarkMode);

    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  Future<void> _signInWithGoogle() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final isArabic = settings.isArabic;
    final isDarkMode = settings.isDarkMode;
    
    setState(() { _isLoading = true; });

    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        setState(() { _isLoading = false; });
        return;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await FirebaseAuth.instance.signInWithCredential(credential);

      if (userCredential.user != null && mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(isArabic ? 'فشل تسجيل الدخول بواسطة جوجل' : 'Google sign-in failed', isArabic, isDarkMode);
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isArabic = settings.isArabic;
    final isDarkMode = settings.isDarkMode;
    
    final textColor = isDarkMode ? Colors.white : const Color(0xFF1E293B);
    final hintColor = isDarkMode ? Colors.white54 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // 🌟 التعديل هنا: إضافة GestureDetector لفك التعليق
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: isDarkMode ? [] : [
                         BoxShadow(color: Theme.of(context).primaryColor.withValues(alpha: 0.2), blurRadius: 20, offset: const Offset(0, 10))
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: Image.asset(
                          'assets/images/logo1.png',
                          width: 100,
                          height: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Icon(Icons.code, size: 80, color: Theme.of(context).primaryColor),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Pro ToDo',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: textColor, letterSpacing: 1.5),
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    isArabic ? 'مرحباً بك في تطبيقك الذكي' : 'Welcome to your smart app',
                    style: TextStyle(fontSize: 14, color: Theme.of(context).primaryColor, fontWeight: FontWeight.w600),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  Text(
                    isArabic ? 'تسجيل الدخول' : 'Login',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: textColor),
                    textAlign: isArabic ? TextAlign.right : TextAlign.left,
                  ),
                  const SizedBox(height: 20),

                  CustomTextField(
                    controller: emailController,
                    label: isArabic ? 'البريد الإلكتروني' : 'Email',
                    prefixIcon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) return isArabic ? 'يرجى إدخال البريد الإلكتروني' : 'Please enter your email';
                      if (!value.contains('@') || !value.contains('.')) return isArabic ? 'صيغة البريد غير صحيحة' : 'Invalid email format';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  CustomTextField(
                    controller: passwordController,
                    label: isArabic ? 'كلمة المرور' : 'Password',
                    prefixIcon: Icons.lock_outline,
                    isPassword: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) return isArabic ? 'يرجى إدخال كلمة المرور' : 'Please enter your password';
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),

                  Align(
                    alignment: isArabic ? Alignment.centerLeft : Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) => const ForgotPasswordScreen()));
                      },
                      style: TextButton.styleFrom(foregroundColor: Theme.of(context).primaryColor),
                      child: Text(isArabic ? 'نسيت كلمة المرور؟' : 'Forgot Password?', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 16),

                  CustomButton(
                    text: isArabic ? 'دخول' : 'Sign In',
                    onPressed: _login,
                    isLoading: _isLoading,
                  ),
                  
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(child: Divider(thickness: 1, color: isDarkMode ? const Color(0xFF334155) : Colors.grey.shade300)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          isArabic ? 'أو' : 'OR',
                          style: TextStyle(color: hintColor, fontWeight: FontWeight.bold),
                        ),
                      ),
                      Expanded(child: Divider(thickness: 1, color: isDarkMode ? const Color(0xFF334155) : Colors.grey.shade300)),
                    ],
                  ),
                  
                  const SizedBox(height: 24),

                  OutlinedButton.icon(
                    onPressed: _isLoading ? null : _signInWithGoogle,
                    icon: Image.network(
                      'https://upload.wikimedia.org/wikipedia/commons/archive/c/c1/20230822192910%21Google_%22G%22_logo.svg', 
                      height: 24,
                      errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata, size: 30, color: Colors.red),
                    ), 
                    label: Text(
                      isArabic ? 'المتابعة باستخدام Google' : 'Continue with Google',
                      style: TextStyle(fontSize: 16, color: textColor, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: isDarkMode ? const Color(0xFF334155) : Colors.grey.shade300),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                      elevation: isDarkMode ? 0 : 2,
                    ),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(isArabic ? 'ليس لديك حساب؟' : 'Don\'t have an account?', style: TextStyle(color: hintColor)),
                      TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (context) => const SignupScreen()));
                        },
                        style: TextButton.styleFrom(foregroundColor: Theme.of(context).primaryColor),
                        child: Text(
                          isArabic ? 'إنشاء حساب جديد' : 'Create new account',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 20),
                  Text(
                    'Omar Codes ©',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: hintColor, fontSize: 12, letterSpacing: 1.2),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}