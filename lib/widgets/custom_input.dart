import 'package:flutter/material.dart';

class CustomInput extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? suffix;
  final IconData? icon;
  final Widget? prefixIcon;
  final bool isFixed;
  final String? errorText;
  final bool readOnly; // Added parameter

  const CustomInput({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.icon,
    this.prefixIcon,
    this.isFixed = false,
    this.errorText,
    this.readOnly = false, // Default to false
  });

  @override
  State<CustomInput> createState() => _CustomInputState();
}

class _CustomInputState extends State<CustomInput> {
  late final FocusNode _focusNode;
  bool _isFocused = false;
  String? _currentErrorText;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChanged);
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void didUpdateWidget(CustomInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.errorText != oldWidget.errorText) {
      setState(() {
        _currentErrorText = widget.errorText;
      });
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onFocusChanged() {
    setState(() {
      _isFocused = _focusNode.hasFocus;
    });
  }

  void _onTextChanged() {
    if (_currentErrorText != null && widget.controller.text.isNotEmpty) {
      setState(() {
        _currentErrorText = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    bool hasError = _currentErrorText != null && _currentErrorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            readOnly: widget.readOnly, // Use readOnly instead of enabled
            style: TextStyle(
              color: widget.isFixed ? Colors.black : null,
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              labelText: widget.label,
              labelStyle: TextStyle(
                color: hasError ? Colors.red : (_isFocused ? Colors.orangeAccent : Colors.grey),
                fontSize: (widget.isFixed || _isFocused || widget.controller.text.isNotEmpty) ? 12 : 16,
              ),
              floatingLabelBehavior: FloatingLabelBehavior.always,
              prefixIcon: widget.prefixIcon ?? (widget.icon != null ? Icon(widget.icon) : null),
              suffixIcon: hasError ? const Icon(Icons.error, color: Colors.red) : null,
              suffixText: widget.suffix,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: hasError ? Colors.red : Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: hasError ? Colors.red : Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: hasError ? Colors.red : Colors.orangeAccent),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
            keyboardType: TextInputType.number,
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 16.0),
            child: Text(
              _currentErrorText!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
