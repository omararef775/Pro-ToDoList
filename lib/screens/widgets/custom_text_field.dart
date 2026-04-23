// custom_text_feild.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pro_todolist_app/providers/settings_provider.dart';

class CustomTextField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData prefixIcon;
  final bool isPassword;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.prefixIcon,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.validator,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true; // متغير للتحكم في إخفاء/إظهار الباسورد

  @override
  Widget build(BuildContext context) {
    // 📻 الاستماع لغرفة التحكم لمعرفة المظهر الحالي
    final isDarkMode = Provider.of<SettingsProvider>(context).isDarkMode;
    
    // 🎨 تحديد الألوان بناءً على المظهر
    final Color textColor = isDarkMode ? Colors.white : const Color(0xFF1E293B);
    final Color hintColor = isDarkMode ? Colors.white54 : Colors.grey.shade600;
    final Color fillColor = isDarkMode ? const Color(0xFF1E293B) : Colors.white;
    final Color borderColor = isDarkMode ? const Color(0xFF334155) : Colors.grey.shade300;

    return TextFormField(
      controller: widget.controller,
      // تفعيل الإخفاء فقط إذا كان حقل باسورد، وبناءً على حالة العين
      obscureText: widget.isPassword ? _obscureText : false,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      style: TextStyle(color: textColor), // لون النص المكتوب
      
      decoration: InputDecoration(
        labelText: widget.label,
        labelStyle: TextStyle(color: hintColor),
        filled: true,
        fillColor: fillColor, // لون خلفية الحقل
        prefixIcon: Icon(widget.prefixIcon, color: Theme.of(context).primaryColor),
        
        // 👁️ زر إظهار/إخفاء الباسورد (يظهر فقط إذا كان الحقل من نوع باسورد)
        suffixIcon: widget.isPassword
            ? IconButton(
                icon: Icon(
                  _obscureText ? Icons.visibility_off : Icons.visibility,
                  color: hintColor,
                ),
                onPressed: () {
                  setState(() {
                    _obscureText = !_obscureText; // عكس الحالة عند الضغط
                  });
                },
              )
            : null,
            
        // 🛡️ حالات الحدود الأربع للحقل
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Theme.of(context).primaryColor, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
    );
  }
}