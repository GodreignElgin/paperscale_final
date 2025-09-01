import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart'; // Import flutter_svg package
import 'package:paperscale_final/constants/app_styles.dart';
import 'package:paperscale_final/pages/calculator_page.dart';
import 'package:paperscale_final/pages/company_list.dart';
import 'package:paperscale_final/pages/settings_page.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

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
      backgroundColor: const Color(0xFFFAF9F6),
      surfaceTintColor: Colors.transparent,
      elevation: 2,
      toolbarHeight: 70, // Increased height
      title: Row(
        children: [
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


          const Spacer(), // Pushes everything before it to the left
          Padding(
            padding: const EdgeInsets.only(right: 8.0), // Right padding
            child: IconButton(
              icon: SvgPicture.asset('assets/icons/storage.svg',
                  width: 30, height: 30),
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const CompanyListPage()),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(70);
}
