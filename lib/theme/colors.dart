import 'package:flutter/material.dart';

class AppColors {
  // Cores principais
  static const primary = Color(0xFFFF4B7B);     // Rosa mais suave
  static const secondary = Color(0xFFFF97B7);   // Rosa claro
  static const background = Color(0xFFFAFAFA);  // Quase branco
  static const surface = Color(0xFFFFFFFF);     // Branco puro
  static const text = Color(0xFF2C2C2C);        // Quase preto
  static const textLight = Color(0xFF757575);   // Cinza texto
  
  // Gradientes sutis
  static const gradientLight = [
    Color(0xFFFF4B7B),
    Color(0xFFFF97B7),
  ];
  
  // Cores de status
  static const success = Color(0xFF4CAF50);     // Verde suave
  static const error = Color(0xFFE57373);       // Vermelho suave
  
  // Cores de overlay
  static const overlay = Color(0x1AFF4B7B);     // Rosa 10%
  static const overlayStrong = Color(0x33FF4B7B); // Rosa 20%
} 