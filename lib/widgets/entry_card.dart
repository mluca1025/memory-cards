import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../utils/tag_colors.dart';

class EntryCard extends StatelessWidget {
  final Entry entry;
  final String highlight;

  const EntryCard({super.key, required this.entry, this.highlight = ''});

  // Shows plain text, or text with the search query highlighted
  Widget _buildText(
      String text, {
        required int maxLines,
        required TextStyle style,
      }) {
    final query = highlight.trim().toLowerCase();

    if (query.isEmpty) {
      return Text(
        text,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }

    final lowerText = text.toLowerCase();
    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final index = lowerText.indexOf(query, start);
      if (index == -1) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (index > start) {
        spans.add(TextSpan(text: text.substring(start, index)));
      }
      spans.add(
        TextSpan(
          text: text.substring(index, index + query.length),
          style: const TextStyle(
            backgroundColor: Colors.deepPurple,
            color: Colors.white,
          ),
        ),
      );
      start = index + query.length;
    }

    return RichText(
      maxLines: maxLines,
      overflow: TextOverflow.ellipsis,
      text: TextSpan(style: style, children: spans),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasText = entry.text.trim().isNotEmpty;

    final titleStyle = (Theme.of(context).textTheme.titleMedium ??
        const TextStyle())
        .copyWith(
      fontWeight: FontWeight.bold,
      color: Colors.deepPurple,
      fontSize: 20,
      letterSpacing: 1.5,
    );

    final bodyStyle = TextStyle(
      color: hasText ? Colors.black87 : Colors.grey.shade700,
      fontStyle: hasText ? FontStyle.normal : FontStyle.italic,
    );

    return Card(
      elevation: 8,
      color: const Color(0xF2F1C1FD), // pink card background
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Photo (if any)
            if (entry.imagePath != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(entry.imagePath!),
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  // If the file disappeared, show a placeholder instead of crashing
                  errorBuilder: (context, error, stackTrace) => Container(
                    height: 160,
                    width: double.infinity,
                    color: Colors.grey.shade300,
                    child: const Icon(
                      Icons.broken_image_outlined,
                      size: 40,
                      color: Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
            ],
            // Title (truncated if too long)
            _buildText(entry.title, maxLines: 2, style: titleStyle),
            const SizedBox(height: 4),
            // Date with a small calendar icon (right-aligned)
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.calendar_today,
                    size: 14,
                    color: Colors.grey.shade800,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('dd MMM yyyy').format(entry.date),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Text preview (max 3 lines), or a placeholder
            hasText
                ? _buildText(entry.text, maxLines: 3, style: bodyStyle)
                : Text(
              'No description',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: bodyStyle,
            ),
            // Tags
            if (entry.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: entry.tags.map((tag) {
                  final style = tagStyle(tag);
                  return Chip(
                    label: Text(
                      tag,
                      style: const TextStyle(
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    backgroundColor: style.background,
                    side: BorderSide(color: style.border, width: 1.5),
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}