// custom button.dart
import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        // إيقاف الزر أثناء التحميل لمنع التكرار
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          // 👈 قراءة اللون الأساسي من الثيم (Theme) بدلاً من لون ثابت
          backgroundColor: Theme.of(context).primaryColor,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), // حواف أنعم
          elevation: 2,
        ),
        child: isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3),
              )
            : Text(
                text, 
                style: const TextStyle(fontSize: 18, color: Colors.white, fontWeight: FontWeight.bold)
              ),
      ),
    );
  }
}