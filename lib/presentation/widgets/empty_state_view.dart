import 'package:flutter/material.dart';

class EmptyStateView extends StatelessWidget {
  final String category;

  const EmptyStateView({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.image_not_supported_rounded,
                  size: 56, color: Colors.grey[400]),
            ),
            const SizedBox(height: 20),
            Text(
              'No screenshots in "$category"',
              style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              'Pull down on the Home screen to scan for new screenshots.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }
}