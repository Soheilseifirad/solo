import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

class CustomSelectionMenu extends StatelessWidget {
  final ValueListenable<String> selectedTextListenable;
  final ValueListenable<String> surroundingParagraphListenable;
  final void Function(String text) onOption1Pressed;
  final void Function(String text) onOption2Pressed;
  final void Function(String text) onOption3Pressed;

  const CustomSelectionMenu({
    Key? key,
    required this.selectedTextListenable,
    required this.surroundingParagraphListenable,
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
                ValueListenableBuilder<String>(
                  valueListenable: selectedTextListenable,
                  builder: (context, selectedText, _) {
                    return Text(
                      selectedText,
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    );
                  },
                ),
              ],
            ),
          ),
          // Surrounding paragraph display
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
                  'Surrounding Paragraph:',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                ValueListenableBuilder<String>(
                  valueListenable: surroundingParagraphListenable,
                  builder: (context, surroundingParagraph, _) {
                    return Text(
                      surroundingParagraph,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                        height: 1.4,
                      ),
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    );
                  },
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
            () => onOption1Pressed(selectedTextListenable.value),
          ),
          _buildOptionButton(
            context,
            'Option 2',
            Icons.favorite,
            Colors.red,
            () => onOption2Pressed(selectedTextListenable.value),
          ),
          _buildOptionButton(
            context,
            'Option 3',
            Icons.bookmark,
            Colors.green,
            () => onOption3Pressed(selectedTextListenable.value),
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
