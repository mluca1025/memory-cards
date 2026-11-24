import 'package:flutter/material.dart';

// Light background + vivid border for each tag
class TagStyle {
  final Color background;
  final Color border;

  const TagStyle(this.background, this.border);
}

const Map<String, TagStyle> _tagStyles = {
  'Travel': TagStyle(Color(0xFFBBDEFB), Color(0xFF42A5F5)), // sky blue
  'Food': TagStyle(Color(0xFFFFE0B2), Color(0xFFFFA726)), // orange
  'Erasmus': TagStyle(Color(0xFFE1BEE7), Color(0xFFAB47BC)), // lilac
  'Ideas': TagStyle(Color(0xFFC8E6C9), Color(0xFF66BB6A)), // mint green
  'Culture': TagStyle(Color(0xFFFFF59D), Color(0xFFFDD835)), // lemon yellow
  'Other': TagStyle(Color(0xFFB2EBF2), Color(0xFF26C6DA)), // aqua
};

const TagStyle _fallbackStyle =
TagStyle(Color(0xFFE0E0E0), Color(0xFF9E9E9E)); // grey

TagStyle tagStyle(String tag) => _tagStyles[tag] ?? _fallbackStyle;