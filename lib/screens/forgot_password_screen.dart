// forgot_password.dart
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:pro_todolist_app/providers/settings_provider.dart';
import 'package:pro_todolist_app/screens/widgets/custom_text_field.dart';
import 'package:pro_todolist_app/screens/widgets/custom_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    emailController.dispose(); 
    super.dispose();
  }

  // 🛡️ ترقية الدالة الذكية لتدعم المظهر الليلي (تغيير ألوان الخلفية والنصوص)
  void _showCustomDialog(String title, String message, DialogType type, bool isArabic, bool isDarkMode, {VoidCallback? onOk}) {
    AwesomeDialog(
      context: context,
      dialogType: type,
      animType: AnimType.rightSlide,
      dialogBackgroundColor: Theme.of(context).cardColor, // دعم المظهر الليلي
      titleTextStyle: TextStyle(
        color: isDarkMode ? Colors.white : Colors.black, 
        fontSize: 20, 
        fontWeight: FontWeight.bold
      ),
      descTextStyle: TextStyle(color: isDarkMode ? Colors.white70 : Colors.black87),
      title: title,
      desc: message,
      btnOkOnPress: onOk ?? () {}, 
      btnOkText: isArabic ? 'حسناً' : 'OK',
      btnOkColor: type == DialogType.error ? Colors.redAccent : Colors.greenAccent.shade700,
    ).show();
  }

  Future<void> _resetPassword() async {
    final settings = Provider.of<SettingsProvider>(context, listen: false);
    final isArabic = settings.isArabic;
    final isDarkMode = settings.isDarkMode;

    if (!_formKey.currentState!.validate()) return;

    setState(() { _isLoading = true; });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: emailController.text.trim());
      if (!mounted) return;

      // عرض صندوق النجاح والعودة
      _showCustomDialog(
        isArabic ? 'نجاح' : 'Success',
        isArabic ? 'تم إرسال رابط الاستعادة إلى بريدك الإلكتروني' : 'Password reset link sent to your email',
        DialogType.success,
        isArabic,
        isDarkMode,
        onOk: () => Navigator.pop(context), 
      );

    } on FirebaseAuthException catch (e) {
      String errorMessage = isArabic ? "حدث خطأ ما" : "Something went wrong";
      
      if (e.code == 'user-not-found') {
        errorMessage = isArabic ? "لا يوجد حساب مرتبط بهذا البريد" : "No user found for this email";
      } else if (e.code == 'invalid-email') {
        errorMessage = isArabic ? "صيغة البريد الإلكتروني غير صحيحة" : "Invalid email format";
      } else if (e.code == 'network-request-failed') {
        errorMessage = isArabic ? "تأكد من اتصالك بالإنترنت" : "Check your internet connection";
      }

      if (!mounted) return;
      
      // عرض صندوق الخطأ
      _showCustomDialog(isArabic ? 'تنبيه' : 'Error', errorMessage, DialogType.error, isArabic, isDarkMode);
      
    } finally {
      if (mounted) setState(() { _isLoading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final isArabic = settings.isArabic;
    final isDarkMode = settings.isDarkMode;

    // متغيرات الألوان المتجاوبة
    final textColor = isDarkMode ? Colors.white : const Color(0xFF1E293B);
    final hintColor = isDarkMode ? Colors.white54 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor, // خلفية متجاوبة
      appBar: AppBar(
        title: Text(
          isArabic ? 'استعادة كلمة المرور' : 'Reset Password',
          style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 22),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: textColor),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🌟 أيقونة عصرية متجاوبة مع لون التطبيق
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.lock_reset, size: 70, color: Theme.of(context).primaryColor),
                ),
                const SizedBox(height: 24),
                
                Text(
                  isArabic 
                      ? 'أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة تعيين كلمة المرور' 
                      : 'Enter your email and we will send you a password reset link',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: hintColor, height: 1.5),
                ),
                const SizedBox(height: 32),
                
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
                const SizedBox(height: 32),
                
                CustomButton(
                  text: isArabic ? 'إرسال الرابط' : 'Send Reset Link',
                  onPressed: _resetPassword,
                  isLoading: _isLoading,
                ),
                
                // مسافة إضافية لرفع العناصر قليلاً عن لوحة المفاتيح
                const SizedBox(height: 40), 
              ],
            ),
          ),
        ),
      ),
    );
  }
}