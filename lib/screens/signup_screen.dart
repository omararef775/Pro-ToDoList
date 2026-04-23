// signup_screen.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:pro_todolist_app/providers/settings_provider.dart';
import 'package:pro_todolist_app/screens/home_screen.dart';
import 'package:pro_todolist_app/screens/widgets/custom_text_field.dart';
import 'package:pro_todolist_app/screens/widgets/custom_button.dart';
import 'package:pro_todolist_app/screens/login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final TextEditingController nameController = TextEditingController(); 
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    nameController.dispose(); 
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _showErrorDialog(String message, bool isArabic, bool isDarkMode) {
    AwesomeDialog(
      context: context,
      dialogType: DialogType.error,
      animType: AnimType.rightSlide,
      dialogBackgroundColor: Theme.of(context).cardColor,
      titleTextStyle: TextStyle(color: isDarkMode ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
      descTextStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87),
      title: isArabic ? 'تنبيه' : 'Error',
      desc: message,
      btnOkOnPress: () {},
      btnOkText: isArabic ? 'حسناً' : 'OK',
      btnOkColor: Colors.redAccent,
    ).show();
  }

 Future<void> _signUpWithEmailAndPassword() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final isArabic = settings.isArabic;
    final isDarkMode = settings.isDarkMode;

    if (!_formKey.currentState!.validate()) return;

    setState(() { _isLoading = true; });

    try {
      final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      if (userCredential.user != null) {
        await userCredential.user!.updateDisplayName(nameController.text.trim());
        
        // 🌟 السحر هنا: إرسال رابط التفعيل إلى الإيميل فور إنشاء الحساب
        await userCredential.user!.sendEmailVerification();
      }

      if (!mounted) return;

      // 🌟 التعديل هنا: إظهار رسالة نجاح تطلب من المستخدم تفعيل بريده، ثم توجيهه لصفحة الدخول
      AwesomeDialog(
        context: context,
        dialogType: DialogType.infoReverse, // أيقونة معلومات
        animType: AnimType.rightSlide,
        dialogBackgroundColor: Theme.of(context).cardColor,
        titleTextStyle: TextStyle(color: isDarkMode ? Colors.white : Colors.black, fontSize: 20, fontWeight: FontWeight.bold),
        descTextStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87),
        title: isArabic ? 'تم إنشاء الحساب' : 'Account Created',
        desc: isArabic 
            ? 'لقد أرسلنا رابط التفعيل إلى بريدك الإلكتروني. يرجى التحقق من صندوق الوارد (أو البريد المهمل) وتفعيل حسابك لتتمكن من تسجيل الدخول.' 
            : 'We have sent a verification link to your email. Please check your inbox and verify your account to log in.',
        btnOkText: isArabic ? 'الذهاب لتسجيل الدخول' : 'Go to Login',
        btnOkColor: Theme.of(context).primaryColor,
        dismissOnTouchOutside: false, // منع إغلاق النافذة باللمس خارجها
        btnOkOnPress: () {
          // تسجيل الخروج فوراً لكي لا يدخل التطبيق بدون تفعيل
          FirebaseAuth.instance.signOut();
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => const LoginScreen()),
            (Route<dynamic> route) => false, 
          );
        },
      ).show();

    } on FirebaseAuthException catch (e) {
      // ... (بقية كود التقاط الأخطاء يبقى كما هو تماماً بدون تغيير) ...
      String errorMessage = isArabic ? "حدث خطأ ما" : "Something went wrong";
      if (e.code == 'weak-password') {
        errorMessage = isArabic ? "كلمة المرور ضعيفة جداً" : "The password provided is too weak.";
      } else if (e.code == 'email-already-in-use') {
        errorMessage = isArabic ? "هذا البريد الإلكتروني مسجل مسبقاً" : "The account already exists for that email.";
      } else if (e.code == 'invalid-email') {
         errorMessage = isArabic ? "صيغة البريد الإلكتروني غير صحيحة" : "Invalid email format.";
      } else if (e.code == 'network-request-failed') {
         errorMessage = isArabic ? "تأكد من اتصالك بالإنترنت" : "Network error, please check your connection.";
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
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      _showErrorDialog(isArabic ? 'فشل التسجيل بواسطة جوجل' : 'Google sign-up failed', isArabic, isDarkMode);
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
      appBar: AppBar(
        title: Text(
          isArabic ? 'إنشاء حساب جديد' : 'Create New Account',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 22),
        ), 
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor), 
      ),
      // 🌟 التعديل هنا: إضافة GestureDetector لفك التعليق
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: SingleChildScrollView( 
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.person_add_alt_1, size: 70, color: Theme.of(context).primaryColor),
                    ),
                    const SizedBox(height: 30),

                    CustomTextField(
                      controller: nameController,
                      label: isArabic ? 'اسم المستخدم' : 'Full Name',
                      prefixIcon: Icons.person_outline,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return isArabic ? 'يرجى إدخال اسمك' : 'Please enter your name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: emailController,
                      label: isArabic ? 'البريد الإلكتروني' : 'Email',
                      prefixIcon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                      validator: (value) {
                        if (value == null || value.isEmpty) return isArabic ? 'يرجى إدخال البريد الإلكتروني' : 'Please enter your email';
                        if (!value.contains('@')) return isArabic ? 'صيغة البريد غير صحيحة' : 'Invalid email format';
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
                        if (value.length < 6) return isArabic ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل' : 'Password must be at least 6 characters';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    CustomTextField(
                      controller: confirmPasswordController,
                      label: isArabic ? 'تأكيد كلمة المرور' : 'Confirm Password',
                      prefixIcon: Icons.lock_reset,
                      isPassword: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) return isArabic ? 'يرجى تأكيد كلمة المرور' : 'Please confirm password';
                        if (value != passwordController.text) return isArabic ? 'كلمات المرور غير متطابقة' : 'Passwords do not match';
                        return null;
                      },
                    ),
                    const SizedBox(height: 30),

                    CustomButton(
                      text: isArabic ? 'إنشاء الحساب' : 'Sign Up',
                      onPressed: _signUpWithEmailAndPassword,
                      isLoading: _isLoading,
                    ),
                    
                    const SizedBox(height: 24),
                    
                    Row(
                      children: [
                        Expanded(child: Divider(thickness: 1, color: isDarkMode ? const Color(0xFF334155) : Colors.grey.shade300)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16), 
                          child: Text(isArabic ? 'أو' : 'OR', style: TextStyle(color: hintColor, fontWeight: FontWeight.bold))
                        ),
                        Expanded(child: Divider(thickness: 1, color: isDarkMode ? const Color(0xFF334155) : Colors.grey.shade300)),
                      ],
                    ),
                    
                    const SizedBox(height: 24),

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _isLoading ? null : _signInWithGoogle,
                        icon: Image.network(
                          'https://upload.wikimedia.org/wikipedia/commons/archive/c/c1/20230822192910%21Google_%22G%22_logo.svg', 
                          height: 24,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.g_mobiledata, size: 30, color: Colors.red),
                        ), 
                        label: Text(
                          isArabic ? 'التسجيل باستخدام Google' : 'Sign up with Google', 
                          style: TextStyle(fontSize: 16, color: textColor, fontWeight: FontWeight.bold)
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14), 
                          side: BorderSide(color: isDarkMode ? const Color(0xFF334155) : Colors.grey.shade300), 
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), 
                          backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                          elevation: isDarkMode ? 0 : 2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}