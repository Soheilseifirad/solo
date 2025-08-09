import 'package:flutter/material.dart';
import '../home_constants.dart';

class BookCard extends StatelessWidget {
  final String title;

  const BookCard({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 0), // Placeholder for spacing
          Container(
            width: 100,
            height: 140, // Fixed square size for cover
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.cardBorder),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Center(
              child: Icon(Icons.book, size: 48, color: Colors.grey),
            ),
          ),
          const SizedBox(height: 8),
          const SizedBox(height: 0), // Placeholder for spacing
          Container(
            width: 140,
            child: Text(
              title,
              style: AppTextStyles.bookTitle,
              textAlign: TextAlign.center,
              softWrap: true,
            ),
          ),
        ],
      ),
    );
  }
}
