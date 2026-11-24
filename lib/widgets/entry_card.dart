import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/entry.dart';
import '../utils/tag_colors.dart';

class EntryCard extends StatelessWidget {
  final Entry entry;

  const EntryCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final hasText = entry.text.trim().isNotEmpty;

    return Card(
      elevation: 8,
      color: const Color(0xFFFFC1E3), // pink card background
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
            Text(
              entry.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.deepPurple,
                fontSize: 20,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            // Date
            Text(
              DateFormat('dd MMM yyyy').format(entry.date),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 8),
            // Text preview (max 3 lines), or a placeholder
            Text(
              hasText ? entry.text : 'No description',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: hasText ? Colors.black87 : Colors.grey.shade700,
                fontStyle: hasText ? FontStyle.normal : FontStyle.italic,
              ),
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