import 'package:flutter/material.dart';

class AppColors {
  // Brand Colors
  static const primary = Color(0xFF1DB954);    // Spotify Green
  static const secondary = Color(0xFF535353);  // Dark Gray
  
  // Dark Theme Colors
  static const background = Color(0xFF121212); // Spotify Black
  static const surface = Color(0xFF282828);    // Dark Surface
  static const cardColor = Color(0xFF181818);  // Card Background
  static const overlay = Color(0xFF282828);    // Overlay Color
  static const text = Color(0xFFFFFFFF);       // White
  static const textLight = Color(0xFFB3B3B3);  // Light Gray
  
  // Light Theme Colors
  static const lightBackground = Color(0xFFFAFAFA); // Light Gray Background
  static const lightSurface = Color(0xFFFFFFFF);    // White Surface
  static const lightCardColor = Color(0xFFF5F5F5);  // Light Card Background
  static const lightOverlay = Color(0xFFF0F0F0);    // Light Overlay
  static const lightText = Color(0xFF121212);       // Dark Text
  static const lightTextLight = Color(0xFF666666);  // Medium Gray

  // Streaming Services
  static const spotify = Color(0xFF1DB954);    // Spotify Green
  static const appleMusic = Color(0xFFFC3C44); // Apple Music Red
  static const youtube = Color(0xFFFF0000);    // YouTube Red
  static const tidal = Color(0xFF000000);      // Tidal Black

  // Map Colors
  static const mapBackground = Color(0xFF0A0A0A);  // Darker than background
  static const mapOverlay = Color(0xFF1DB954);     // Spotify Green with transparency
  static const mapMarker = Color(0xFF1DB954);      // Spotify Green
  static const mapMarkerBorder = Color(0xFFFFFFFF); // White
  static const mapMarkerShadow = Color(0xFF000000); // Black with transparency
  static const mapLocationDot = Color(0xFF1DB954);  // Spotify Green
  static const mapLocationRing = Color(0xFF1DB954); // Spotify Green with transparency

  // Gradients
  static const gradientDark = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF000000),
      Color(0x00000000),
    ],
  );

  // Error
  static const error = Color(0xFFFF3B30);      // Red
} 