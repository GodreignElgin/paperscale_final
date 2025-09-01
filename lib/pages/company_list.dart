import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';  // Import flutter_svg package
import 'package:paperscale_final/constants/app_styles.dart';
import 'package:paperscale_final/pages/edit_calculation_page.dart';
import 'package:paperscale_final/pages/settings_page.dart';
import 'package:dotted_border/dotted_border.dart';
import 'dart:convert';
import 'calculator_page.dart';
import '../utils/storage_helper.dart';
import '../widgets/custom_button_1.dart';

class CompanyListPage extends StatefulWidget {
  const CompanyListPage({super.key});

  @override
  State<CompanyListPage> createState() => _CompanyListPageState();
}

class _CompanyListPageState extends State<CompanyListPage> {
  String _selectedFilter = 'All';
  List<Map<String, dynamic>> _savedCalculations = [];
  List<Map<String, dynamic>> _filteredCalculations = [];
  String _searchQuery = '';

  // Paper types for filter buttons - in production this would come from an API or database
  final List<String> _paperTypes = ['Box', 'Loop'];

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();  // Dispose of controller to avoid memory leaks
    super.dispose();
  }


  @override
  void initState() {
    super.initState();
    _loadSavedCalculations();
  }

  Future<void> _loadSavedCalculations() async {
    final calculations = await StorageHelper.loadSavedItems();
    setState(() {
      _savedCalculations = calculations;
      _applyFilters();
    });
  }

  void _applyFilters() {
    if (_searchQuery.isEmpty && _selectedFilter == 'All') {
      _filteredCalculations = List.from(_savedCalculations);
    } else {
      _filteredCalculations = _savedCalculations.where((calculation) {
        bool matchesFilter = _selectedFilter == 'All' ||
            calculation['paperType'] == _selectedFilter;

        bool matchesSearch = _searchQuery.isEmpty ||
            calculation['clientName']
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());

        return matchesFilter && matchesSearch;
      }).toList();
    }
  }

  void _showEditDialog(int index, Map<String, dynamic> calculation) {
    final TextEditingController controller =
    TextEditingController(text: calculation['clientName']);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          title: const Text('Edit client', style: TextStyle(fontSize: 18)),
          titlePadding: const EdgeInsets.only(left: 20, top: 20, bottom: 10),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          insetPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(bottom: 16.0),
                  child: TextField(
                    controller: controller,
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
                        label: 'Update',
                        onPressed: () {
                          if (controller.text.isNotEmpty) {
                            _updateClientName(
                                index, controller.text, calculation);
                            Navigator.of(context).pop();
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
      },
    );
  }

  void _updateClientName(
      int index, String newName, Map<String, dynamic> calculation) async {
    await StorageHelper.updateCalculation(
      index,
      newName,
      calculation['paperType'],
      calculation['length'],
      calculation['breadth'],
      calculation['gazette'],
      calculation['totalLength'],
      calculation['totalBreadth'],
      calculation['totalWeight'],
    );
    _loadSavedCalculations();
  }

  void _showDeleteDialog(int index) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.backgroundColor,
          title:
          const Text('Delete Confirmation', style: TextStyle(fontSize: 18)),
          titlePadding: const EdgeInsets.only(left: 20, top: 20, bottom: 10),
          contentPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          insetPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          content: SizedBox(
            width: double.maxFinite,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Are you sure you want to delete this calculation?',
                  style: TextStyle(fontSize: 16),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: CustomButton(
                        label: 'Delete',
                        color: Colors.redAccent,
                        onPressed: () {
                          _deleteCalculation(index);
                          Navigator.of(context).pop();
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
      },
    );
  }

  void _deleteCalculation(int index) async {
    await StorageHelper.deleteSavedItem(index);
    _loadSavedCalculations();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: const CompanyListAppBar(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Search bar
            SizedBox(
              height: 60, // Set the height for a smaller search bar
              child: Center( // Centers the content vertically
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10), // Adjust horizontal padding
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: Colors.grey.shade300),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: TextField(
                    textAlignVertical: TextAlignVertical.center, // Ensures text aligns vertically
                    decoration: const InputDecoration(
                      hintText: 'Search Names',
                      prefixIcon: Icon(Icons.search, color: Colors.grey, size: 20), // Adjust icon size
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 10), // Adjust padding
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                        _applyFilters();
                      });
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Filter options
            Padding(
              padding: const EdgeInsets.only(left: 10), // Adjust the value as needed
              child: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFilterButton('All'),
                      ..._paperTypes.map((type) => _buildFilterButton(type)),
                    ],
                  ),
                ),
              ),
            ),




            const SizedBox(height: 15),
            Divider(color: Colors.grey.shade300, thickness: 2),
            const SizedBox(height: 15),
            // Company list
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: Scrollbar(
                  controller: _scrollController,  // Define a ScrollController
                  thumbVisibility: true,  // Ensure the scrollbar is visible when scrolling
                  thickness: 3.0,  // Thin scrollbar
                  radius: const Radius.circular(8),  // Rounded corners
                  scrollbarOrientation: ScrollbarOrientation.right,
                  child: _filteredCalculations.isEmpty
                      ? const Center(
                    child: Text('No calculations found',
                        style: TextStyle(fontSize: 16)),
                  )
                      : ListView.builder(
                    itemCount: _filteredCalculations.length,
                    itemBuilder: (context, index) {
                      final calculation = _filteredCalculations[index];
                      final originalIndex =
                      _savedCalculations.indexOf(calculation);

                      return Container(
                        margin: const EdgeInsets.only(bottom: 15),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: ListTile(
                          title: Text(
                            calculation['clientName'] ?? 'Unnamed Client',
                            style: const TextStyle(
                                fontWeight: FontWeight.w500, fontSize: 15),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Replace the Icon with IconButton using an Image
                              IconButton(
                                icon: SvgPicture.asset(
                                    'assets/icons/calculator.svg',
                                    width: 24,
                                    height: 24),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          EditCalculationPage(
                                            index: originalIndex,
                                            calculationData: calculation,
                                          ),
                                    ),
                                  ).then((_) {
                                    // Refresh the list when returning from edit page
                                    _loadSavedCalculations();
                                  });
                                },
                              ),
                              PopupMenuButton<String>(
                                color: AppColors.backgroundColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                padding: const EdgeInsets.all(8.0),
                                offset: const Offset(0, 10),
                                icon: const Icon(Icons.more_horiz),
                                onSelected: (value) {
                                  if (value == 'Edit') {
                                    _showEditDialog(originalIndex, calculation);
                                  } else if (value == 'Delete') {
                                    _showDeleteDialog(originalIndex);
                                  }
                                },
                                itemBuilder: (context) => [
                                  PopupMenuItem<String>(
                                    value: 'Edit',
                                    padding: const EdgeInsets.fromLTRB(8.0, 0.0, 8.0, 8.0),
                                    height: 40,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(minWidth: 140), // Set the min width of the popup
                                      child: Material(
                                        color: const Color(0xFFE5E5E5),
                                        borderRadius: BorderRadius.circular(8),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(8),
                                          onTap: () => Navigator.pop(context, 'Edit'),
                                          child: Container(
                                            height: 40,
                                            alignment: Alignment.center,
                                            child: const Text(
                                              'Edit',
                                              style: TextStyle(
                                                color: Colors.black,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  PopupMenuItem<String>(
                                    value: 'Delete',
                                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                    height: 40,
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(minWidth: 140), // Match width of background popup
                                      child: Material(
                                        color: Colors.red,
                                        borderRadius: BorderRadius.circular(8),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(8),
                                          onTap: () => Navigator.pop(context, 'Delete'),
                                          child: Container(
                                            height: 40,
                                            alignment: Alignment.center,
                                            child: const Text(
                                              'Delete',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              )

                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              )
            ),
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
      ),
    );
  }

  Widget _buildFilterButton(String filter) {
    final isSelected = _selectedFilter == filter;

    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filter;
            _applyFilters();
          });
        },
        child: isSelected
            ? Container(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              filter,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.left,
            ),
          ),
        )
            : DottedBorder(
          color: Colors.grey.shade500,
          strokeWidth: 1,
          dashPattern: [4, 5], // Adjust dash length as needed
          borderType: BorderType.RRect,
          radius: const Radius.circular(20),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                filter,
                style: TextStyle(
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.normal,
                ),
                textAlign: TextAlign.left,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// AppBar Component
class CompanyListAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CompanyListAppBar({super.key});

  void _navigateToCalculator(BuildContext context) {
    // Get the current route name
    final currentRoute = ModalRoute.of(context)?.settings.name;

    // If already on CalculatorPage, do nothing
    if (currentRoute == '/calculator') return;

    // Check if Navigator has history
    if (Navigator.of(context).canPop()) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => const CalculatorPage(),
        ),
      );
    } else {
      // If no back history, use push instead of pushReplacement
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const CalculatorPage(),
        ),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.backgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0.5,
      toolbarHeight: 70,
      automaticallyImplyLeading: false,
      title: Row(
        children: [
          // Back button
          Row(
            children: [
              GestureDetector(
                onTap: () => _navigateToCalculator(context),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: SvgPicture.asset(
                    'assets/icons/pslogo.svg',
                    height: 30,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: () => _navigateToCalculator(context),
                child: const Text(
                  'Calculator',
                  style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          const Spacer(),
          // Calculator icon
          IconButton(
            icon: SvgPicture.asset('assets/icons/calculator.svg',
                width: 30, height: 30),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CalculatorPage()),
              );
            },
          ),
          IconButton(
            icon: SvgPicture.asset('assets/icons/storage.svg',
                width: 30, height: 30),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const CompanyListPage()),
              );
            },
          ),
        ],
      ),
    );
  }


  @override
  Size get preferredSize => const Size.fromHeight(70);
}