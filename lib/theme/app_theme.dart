import 'package:flutter/material.dart';

const readerInk = Color(0xFF19265A);
const readerPurple = Color(0xFF6E4CE6);
const readerSky = Color(0xFFEAF8FF);
const readerMint = Color(0xFFE7FAED);
const readerGold = Color(0xFFFFC84D);

ThemeData buildReaderTheme() => ThemeData(
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFFF8F9FE),
  colorScheme: ColorScheme.fromSeed(seedColor: readerPurple),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFFF8F9FE),
    foregroundColor: readerInk,
    elevation: 0,
  ),
);
