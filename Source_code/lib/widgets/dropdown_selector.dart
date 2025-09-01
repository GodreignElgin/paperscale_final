import 'package:flutter/material.dart';

class DropdownSelector extends StatefulWidget {
  final String value;
  final ValueChanged<String?> onChanged;
  final List<String> options;
  final Widget? prefixIcon;
  final String? errorText; // Error message

  const DropdownSelector({
    super.key,
    required this.value,
    required this.onChanged,
    this.options = const ['Box', 'Handle', 'Flat'],
    this.prefixIcon,
    this.errorText, // Accept error message
  });

  @override
  State<DropdownSelector> createState() => _DropdownSelectorState();
}

class _DropdownSelectorState extends State<DropdownSelector> {
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isOpen = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _isOpen) {
        _removeOverlay();
      }
    });
  }

  @override
  void dispose() {
    _removeOverlay();
    _focusNode.dispose();
    super.dispose();
  }

  void _toggleDropdown() {
    if (_isOpen) {
      _removeOverlay();
    } else {
      _createOverlay();
    }
  }

  void _createOverlay() {
    _removeOverlay();
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
    _focusNode.requestFocus();

    setState(() {
      _isOpen = true;
    });
  }

  void _removeOverlay() {
    if (_overlayEntry != null) {
      _overlayEntry?.remove();
      _overlayEntry = null;

      setState(() {
        _isOpen = false;
      });
    }
  }

  OverlayEntry _createOverlayEntry() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height),
          child: Material(
            elevation: 4,
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            child: Column(
              children: widget.options.map((option) {
                return InkWell(
                  onTap: () {
                    widget.onChanged(option);
                    _removeOverlay();
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 16.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7F7F7),
                      border: Border(
                        bottom: BorderSide(
                          color: option == widget.options.last ? Colors.transparent : Colors.grey.shade300,
                          width: 1,
                        ),
                      ),
                    ),
                    child: Text(
                      option,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool hasError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CompositedTransformTarget(
          link: _layerLink,
          child: Focus(
            focusNode: _focusNode,
            child: GestureDetector(
              onTap: _toggleDropdown,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 8.0),
                height: 56,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: hasError ? Colors.red : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 0),
                child: Row(
                  children: [
                    if (widget.prefixIcon != null)
                      Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: widget.prefixIcon,
                      ),
                    Expanded(
                      child: Text(
                        widget.value.isEmpty ? 'Paper Type' : widget.value,
                        style: TextStyle(
                          fontSize: 16,
                          color: widget.value.isEmpty ? Colors.grey : Colors.black,
                        ),
                      ),
                    ),
                    if (hasError)
                      const Padding(
                        padding: EdgeInsets.only(right: 8.0), // Keeps it inside the field
                        child: Icon(Icons.error, color: Colors.red, size: 20),
                      ),
                    Icon(
                      _isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (hasError)
          Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 4.0),
            child: Text(
              widget.errorText!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}
