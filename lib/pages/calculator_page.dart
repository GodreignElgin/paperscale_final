import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';  // Import flutter_svg package
import 'package:paperscale_final/constants/app_styles.dart';
import 'package:paperscale_final/pages/company_list.dart';
import 'package:paperscale_final/pages/custom_appbar.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/custom_input.dart';
import '../widgets/custom_button_1.dart';
import '../widgets/dropdown_selector.dart';
import '../widgets/client_name_dialog.dart';
import '../widgets/success_toast.dart';
import '../utils/calculation_helper.dart';
import '../utils/storage_helper.dart';

class CalculatorPage extends StatefulWidget {
  const CalculatorPage({super.key});

  @override
  CalculatorPageState createState() => CalculatorPageState();
}

class CalculatorPageState extends State<CalculatorPage> {
  final TextEditingController _lengthController = TextEditingController();
  final TextEditingController _breadthController = TextEditingController();
  final TextEditingController _gazetteController = TextEditingController();
  String? _totalLength;
  String? _totalBreadth;
  String? _totalWeight;
  String _selectedPaperType = '';
  bool _showResults = false;
  List<String> _paperTypes = ['Box', 'Loop'];

  Map<String, bool> _errors = {
    'length': false,
    'breadth': false,
    'gazette': false,
    'paperType': false,
  };

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPaperTypes();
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
    // List<String> newPaperTypes = ['Box', 'Loop']; // Your two new paper types
    // await prefs.setStringList('paper_types', newPaperTypes);
    final prefs = await SharedPreferences.getInstance();
    final paperTypes = prefs.getStringList('paper_types');
    if (paperTypes != null && paperTypes.isNotEmpty) {
      setState(() {
        _paperTypes = paperTypes;
      });
    } else {
      // Initialize with default values if none exist
      await prefs.setStringList('paper_types', _paperTypes);
    }
  }

  void _calculate() {
    // First, dismiss the keyboard
    FocusScope.of(context).unfocus();

    setState(() {
      _errors = {
        'length': _lengthController.text.isEmpty,
        'breadth': _breadthController.text.isEmpty,
        'gazette': _gazetteController.text.isEmpty,
        'paperType': _selectedPaperType.isEmpty, // The first input field
      };
    });

    // Check if any field is empty
    if (_errors.containsValue(true)) {
      return; // Stop execution if errors exist
    }

    // If "Loop" is selected, override gazette to zero
    String gazetteValue = _selectedPaperType == "Loop" ? "0" : _gazetteController.text;

    // Proceed with calculations
    final result = CalculationHelper.calculate(
      _lengthController.text,
      _breadthController.text,
      gazetteValue,
      _selectedPaperType, // Pass paperType to helper function
    );

    setState(() {
      _totalLength = result.totalLength;
      _totalBreadth = result.totalBreadth;
      _totalWeight = result.totalWeight;
      _showResults = true;
    });

    // Scroll to bottom after state has been updated
    Future.delayed(Duration(milliseconds: 100), () {
      _scrollToBottom();
    });
  }

// Add this method to your class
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

  void _showClientNameDialog() {
    setState(() {
      _errors['gazette'] = false;
      _errors['length'] = false;
      _errors['breadth'] = false;
    });
    showDialog(
      context: context,
      builder: (context) => ClientNameDialog(
        onSave: (clientName) {
          Navigator.of(context).pop();
          _saveCalculation(clientName);
        },
      ),
    );
  }

  Future<void> _saveCalculation(String clientName) async {
    await StorageHelper.saveCalculation(
      clientName,
      _selectedPaperType,
      _lengthController.text,
      _breadthController.text,
      _gazetteController.text,
      _totalLength,
      _totalBreadth,
      _totalWeight,
    );

    print("Length: ${_lengthController.text}");
    print("Breadth: ${_breadthController.text}");
    print("Gazette: ${_gazetteController.text}");


    _showSuccessToast();

    // Reset form after saving
    setState(() {
      _showResults = false;
      _selectedPaperType = '';
      _lengthController.clear();
      _breadthController.clear();
      _gazetteController.clear();
      _totalLength = null;
      _totalBreadth = null;
      _totalWeight = null;
    });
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

    // Auto-dismiss after 1 second
    Future.delayed(const Duration(seconds: 1), () {
      Navigator.of(context).pop();
    });
  }

  void _navigateToSavedPage() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CompanyListPage()),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    // Dispose of other controllers...
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(),
      body: Column(
        children: [
          Expanded(
            child: Container(
              color: AppColors.backgroundColor,
              child: SingleChildScrollView(
                controller: _scrollController, // Add the controller here
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      // Calculator inputs container with light gray background
                      Container(
                        padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 8.0),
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
                      // Results section - only show when results are available
                      if (_showResults) ...[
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
                                controller: TextEditingController(text: _totalBreadth),
                                label: 'Total Breadth',
                                suffix: 'inch',
                                prefixIcon: SvgPicture.asset(
                                    'assets/icons/Width.svg',
                                    width: 24, height: 24,
                                    color: Colors.grey.shade600,
                                    fit: BoxFit.scaleDown),
                                isFixed: true,
                              ),
                              CustomInput(
                                controller: TextEditingController(text: _totalLength),
                                label: 'Total Length',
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
                                isFixed: true,
                              ),
                              CustomInput(
                                controller: TextEditingController(text: _totalWeight),
                                label: 'Total Weight',
                                suffix: 'grams',
                                prefixIcon: SvgPicture.asset(
                                    'assets/icons/Weight-scale.svg',
                                    width: 24, height: 24,
                                    color: Colors.grey.shade600,
                                    fit: BoxFit.scaleDown),
                                isFixed: true,
                              ),
                              const SizedBox(height: 16),
                              CustomButton(
                                label: 'Save',
                                onPressed: _showClientNameDialog,
                              ),
                            ],
                          ),
                        ),
                      ],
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