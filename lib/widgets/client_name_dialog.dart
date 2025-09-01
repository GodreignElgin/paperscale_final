import 'package:flutter/material.dart';
import 'package:paperscale_final/constants/app_styles.dart';
import 'custom_button_1.dart';

class ClientNameDialog extends StatefulWidget {
  final Function(String) onSave;

  const ClientNameDialog({
    super.key,
    required this.onSave,
  });

  @override
  State<ClientNameDialog> createState() => _ClientNameDialogState();
}

class _ClientNameDialogState extends State<ClientNameDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.backgroundColor,
      title: const Text('Save client', style: TextStyle(fontSize: 18)),
      titlePadding: const EdgeInsets.only(left: 20, top: 20, bottom: 10),
      contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      // Add this line to reduce the default padding
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      content: SizedBox(
        width: double.maxFinite, // This makes it use maximum available width
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(bottom: 16.0),
              child: TextField(
                controller: _controller,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.person_outline),
                  hintText: 'Enter Client name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: CustomButton(
                    label: 'Save',
                    onPressed: () {
                      if (_controller.text.isNotEmpty) {
                        widget.onSave(_controller.text);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: CustomButton(
                    label: 'Cancel',
                    color: Colors.grey[400]!,
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
