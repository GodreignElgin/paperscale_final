import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Import flutter_svg package
import 'package:paperscale_final/utils/calculation_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../widgets/custom_input.dart';
import '../widgets/custom_button_1.dart';
import '../widgets/dropdown_selector.dart';
import '../widgets/success_toast.dart';
import '../utils/storage_helper.dart';
import '../pages/custom_appbar.dart';

class EditCalculationPage extends StatefulWidget {
  final int index;
  final Map<String, dynamic> calculationData;

  const EditCalculationPage({
    super.key,
    required this.index,
    required this.calculationData,
  });

  @override
  EditCalculationPageState createState() => EditCalculationPageState();
}

class EditCalculationPageState extends State<EditCalculationPage> {
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _breadthController = TextEditingController();
  final TextEditingController _gazetteController = TextEditingController();
  final TextEditingController _clientNameController = TextEditingController();
  String? _totalLength;
  String? _totalBreadth;
  String? _totalWeight;
  String _selectedPaperType = '';
  final bool _showResults = true;
  List<String> _paperTypes = ['Box', 'Loop'];

  Map<String, bool> _errors = {
    'length': false,
    'breadth': false,
    'gazette': false,
    'paperType': false,
  };

  @override
  void initState() {
    super.initState();
    _loadPaperTypes();
    _initializeData();

    _lengthController.addListener(() {
      setState(() {
        _errors['length'] = _lengthController.text.isEmpty;
      });
    });

    _breadthController.addListener(() {
      setState(() {
        _errors['breadth'] = _breadthController.text.isEmpty;
      });
    });

    _gazetteController.addListener(() {
      setState(() {
        _errors['gazette'] = _gazetteController.text.isEmpty;
      });
    });
  }

  Future<void> _loadPaperTypes() async {
    final prefs = await SharedPreferences.getInstance();

    // If you want to force update to your new list:
    // Uncomment these lines and run once, then comment them again
    // List<String> newPaperTypes = ['Box', 'Loop']; // Your two new paper types
    // await prefs.setStringList('paper_types', newPaperTypes);

    final paperTypes = prefs.getStringList('paper_types');
    if (paperTypes != null && paperTypes.isNotEmpty) {
      setState(() {
        _paperTypes = paperTypes;
      });
    }
  }

  void _initializeData() {
    setState(() {
      _clientNameController.text = widget.calculationData['clientName'] ?? '';
      _selectedPaperType = widget.calculationData['paperType'] ?? '';

      // Ensure values are safely assigned. If empty, set them to "0" (or any default value)
      _lengthController.text = (widget.calculationData['length']?.toString().trim().isEmpty ?? true) ? '0' : widget.calculationData['length'].toString();
      _breadthController.text = (widget.calculationData['breadth']?.toString().trim().isEmpty ?? true) ? '0' : widget.calculationData['breadth'].toString();
      _gazetteController.text = (widget.calculationData['gazette']?.toString().trim().isEmpty ?? true) ? '0' : widget.calculationData['gazette'].toString();

      _totalLength = widget.calculationData['totalLength'] ?? 0.0;
      _totalBreadth = widget.calculationData['totalBreadth'] ?? 0.0;
      _totalWeight = widget.calculationData['totalWeight'] ?? 0.0;

      if (_selectedPaperType == "Loop") {
        _gazetteController.text = "0";
      }
    });
  }



  final ScrollController _scrollController = ScrollController();

  void _calculate() {
    FocusScope.of(context).unfocus();
    setState(() {
      _errors = {
        'length': _lengthController.text.isEmpty,
        'breadth': _breadthController.text.isEmpty,
        'gazette': _gazetteController.text.isEmpty,
        'paperType': _selectedPaperType.isEmpty,
      };
    });

    // Check if any field is empty
    if (_errors.containsValue(true)) {
      return; // Stop execution if errors exist
    }

    String gazetteValue = _selectedPaperType == "Loop" ? "0" : _gazetteController.text;

    // Proceed with calculations
    final result = CalculationHelper.calculate(
      _lengthController.text,
      _breadthController.text,
      gazetteValue,
      _selectedPaperType,
    );

    setState(() {
      _totalLength = result.totalLength;
      _totalBreadth = result.totalBreadth;
      _totalWeight = result.totalWeight;
    });

    Future.delayed(Duration(milliseconds: 100), () {
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    // You'll need a ScrollController for this
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _updateCalculation() async {
    await StorageHelper.updateCalculation(
      widget.index,
      _clientNameController.text,
      _selectedPaperType,
      _lengthController.text,
      _breadthController.text,
      _gazetteController.text,
      _totalLength,
      _totalBreadth,
      _totalWeight,
    );

    _showSuccessToast();
  }

  void _showSuccessToast() {
    showDialog(
      context: context,
      barrierColor: Colors.black26,
      barrierDismissible: false,
      builder: (context) => const Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: SuccessToast(),
      ),
    );

    // Auto-dismiss after 1 second and return to previous screen
    Future.delayed(const Duration(seconds: 1), () {
      Navigator.of(context).pop(); // Close the toast
      Navigator.of(context).pop(); // Return to the company list page
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.grey[50],
              child: SingleChildScrollView(
                controller: _scrollController,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // Client Name Input
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F4F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            CustomInput(
                              controller: _clientNameController,
                              label: 'Client Name',
                              prefixIcon: const Icon(Icons.person, size: 24),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Calculator inputs container with light gray background
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F4F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            DropdownSelector(
                              value: _selectedPaperType,
                              options: _paperTypes,
                              onChanged: (value) {
                                setState(() {
                                  _selectedPaperType = value ?? "";
                                  _errors['paperType'] = false;

                                  // Set gazette to zero dynamically when "Loop" is selected
                                  if (_selectedPaperType == "Loop") {
                                    _gazetteController.text = "0";
                                  }
                                });
                              },
                              prefixIcon: SvgPicture.asset(
                                'assets/icons/cells.svg',
                                width: 24,
                                height: 24,
                                color: Colors.grey.shade600,
                              ),
                              errorText: _errors['paperType']! ? "Paper type is required" : null,
                            ),
                            CustomInput(
                              controller: _breadthController,
                              label: 'Breadth',
                              suffix: 'inch',
                              prefixIcon: SvgPicture.asset(
                                  'assets/icons/Width.svg',
                                  width: 24, height: 24,
                                  color: Colors.grey.shade600,
                                  fit: BoxFit.scaleDown),
                              errorText: _errors['breadth']! ? "Breadth is required" : null,
                            ),
                            CustomInput(
                              controller: _lengthController,
                              label: 'Length',
                              suffix: 'inch',
                              prefixIcon: Transform.rotate(
                                angle: -90 * 3.1415926535 / 180,
                                child: SvgPicture.asset(
                                  'assets/icons/Length.svg',
                                  width: 24,
                                  height: 24,
                                  color: Colors.grey.shade600,
                                  fit: BoxFit.scaleDown,
                                ),
                              ),
                              errorText: _errors['length']! ? "Length is required" : null,
                            ),
                            CustomInput(
                              controller: _gazetteController,
                              label: 'Gazette',
                              suffix: 'inch',
                              prefixIcon: SvgPicture.asset(
                                  'assets/icons/Surface.svg',
                                  width: 24, height: 24,
                                  color: Colors.grey.shade600,
                                  fit: BoxFit.scaleDown),
                              errorText: _errors['gazette']! ? "Gazette is required" : null,
                              readOnly: _selectedPaperType == "Loop", // Use readOnly instead of enabled
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      CustomButton(
                        label: 'Calculate',
                        onPressed: _calculate,
                      ),

                      // Results section - always show since _showResults is true
                      const SizedBox(height: 24),

                      // Results title
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Result',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Results container with light gray background
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F4F4),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            CustomInput(
                              controller:
                              TextEditingController(text: _totalBreadth),
                              label: 'Total Breadth',
                              suffix: 'inch',
                              prefixIcon: SvgPicture.asset(
                                  'assets/icons/Width.svg',
                                  width: 24, height: 24,
                                  color: Colors.black,
                                  fit: BoxFit.scaleDown),
                              isFixed: true,
                            ),
                            CustomInput(
                              controller:
                              TextEditingController(text: _totalLength),
                              label: 'Total Length',
                              suffix: 'inch',
                              prefixIcon: Transform.rotate(
                                angle: -90 * 3.1415926535 / 180, // Convert degrees to radians
                                child: SvgPicture.asset(
                                  'assets/icons/Length.svg',
                                  width: 24, // Maintain the width
                                  height: 24, // Maintain the height
                                  color: Colors.black,
                                  fit: BoxFit.scaleDown, // Ensure the SVG scales down
                                ),
                              ),
                              isFixed: true,
                            ),
                            CustomInput(
                              controller:
                              TextEditingController(text: _totalWeight),
                              label: 'Total Weight',
                              suffix: 'grams',
                              prefixIcon: SvgPicture.asset(
                                  'assets/icons/Weight-scale.svg',
                                  width: 24, height: 24,
                                  color: Colors.black,
                                  fit: BoxFit.scaleDown),
                              isFixed: true,
                            ),
                            const SizedBox(height: 16),
                            CustomButton(
                              label: 'Update',
                              onPressed: _updateCalculation,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Powered by Webocrats section - fixed at the bottom
          Container(
            color: const Color(0xFFFAF9F6),
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'powered by ',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
                SvgPicture.asset(
                  'assets/icons/webocrats.svg',
                  width: 90,
                  height: 14,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}