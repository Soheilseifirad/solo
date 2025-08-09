import 'package:flutter/material.dart';

class CustomSelectionMenu extends StatelessWidget {
  final String selectedText;
  final VoidCallback onOption1Pressed;
  final VoidCallback onOption2Pressed;
  final VoidCallback onOption3Pressed;

  const CustomSelectionMenu({
    Key? key,
    required this.selectedText,
    required this.onOption1Pressed,
    required this.onOption2Pressed,
    required this.onOption3Pressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Selected text display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Colors.grey, width: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selected Text:',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  selectedText,
                  style: const TextStyle(fontSize: 14, color: Colors.black87),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Custom options
          _buildOptionButton(
            context,
            'Option 1',
            Icons.star,
            Colors.blue,
            onOption1Pressed,
          ),
          _buildOptionButton(
            context,
            'Option 2',
            Icons.favorite,
            Colors.red,
            onOption2Pressed,
          ),
          _buildOptionButton(
            context,
            'Option 3',
            Icons.bookmark,
            Colors.green,
            onOption3Pressed,
          ),
        ],
      ),
    );
  }

  Widget _buildOptionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return InkWell(
      onTap: onPressed,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
