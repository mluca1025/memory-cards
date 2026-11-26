import 'package:flutter/material.dart';

// Light background + vivid border for each tag
class TagStyle {
  final Color background;
  final Color border;

  const TagStyle(this.background, this.border);
}

const Map<String, TagStyle> _tagStyles = {
  'Travel': TagStyle(Color(0xFF789BB6), Color(0xFF320681)), // sky blue
  'Food': TagStyle(Color(0xFFC8AE88), Color(0xFFA16205)), // orange
  'Erasmus': TagStyle(Color(0xFFAB7CB1), Color(0xFF4F0A5A)), // lilac
  'Ideas': TagStyle(Color(0xFF9DC19E), Color(0xFF018708)), // mint green
  'Culture': TagStyle(Color(0xFFAFA66A), Color(0xFF9E8104)), // lemon yellow
  'Other': TagStyle(Color(0xFF76A6AC), Color(0xFF0590A1)), // aqua
};

const TagStyle _fallbackStyle =
TagStyle(Color(0xFFE0E0E0), Color(0xFF9E9E9E)); // grey

TagStyle tagStyle(String tag) => _tagStyles[tag] ?? _fallbackStyle;