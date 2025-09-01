import 'package:flutter/material.dart';

class ResultInput extends StatelessWidget {
  final String label;
  final String? value; // This is correctly defined as nullable
  final String? suffix;
  final IconData? icon;
  final Widget? prefixIcon;

  const ResultInput({
    super.key,
    required this.label,
    this.value,
    this.suffix,
    this.icon,
    this.prefixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          if (prefixIcon != null)
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: prefixIcon,
            )
          else if (icon != null)
            Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Icon(icon, color: Colors.grey),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value ?? '', // Using null-aware operator to provide an empty string if value is null
                  style: const TextStyle(
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          if (suffix != null)
            Text(
              suffix!,
              style: TextStyle(
                color: Colors.grey[600],
              ),
            ),
        ],
      ),
    );
  }
}