import 'package:flutter/material.dart';

class AppColors {
  static const Color pastelBlue = Color(0xFFAEC6CF);
  static const Color pastelGreen = Color(0xFF77DD77);
  static const Color pastelRed = Color(0xFFFF6961);
  static const Color pastelYellow = Color(0xFFFDFD96);
  static const Color pastelPurple = Color(0xFFB39EB5);
  static const Color pastelOrange = Color(0xFFFFB347);
  static const Color pastelPink = Color(0xFFFFD1DC);
  static const Color pastelMint = Color(0xFFB2FBA5);

  static const List<Color> allPastels = [
    pastelBlue,
    pastelGreen,
    pastelRed,
    pastelYellow,
    pastelPurple,
    pastelOrange,
    pastelPink,
    pastelMint,
  ];

  static Color getColor(int index) {
    return allPastels[index % allPastels.length];
  }
}
