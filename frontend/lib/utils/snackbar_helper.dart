import 'package:flutter/material.dart';

void showCustomSnackBar(
    BuildContext context,
    String message, {
      Color? backgroundColor,
    }) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: const TextStyle(
          fontFamily: 'Glacial',
          fontWeight: FontWeight.bold,
          fontSize: 15,
          color: Colors.white,
        ),
      ),
      backgroundColor: backgroundColor ?? const Color(0xFF00687A),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      duration: const Duration(seconds: 3),
      elevation: 8,
    ),
  );
}
