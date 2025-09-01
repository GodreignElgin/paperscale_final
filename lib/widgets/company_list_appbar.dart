import 'package:flutter/material.dart';
import 'package:paperscale_final/pages/company_list.dart';
import '../pages/calculator_page.dart'; // Make sure this file exists

class CompanyListAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Function? onBackPressed;

  const CompanyListAppBar({
    super.key,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0.5,
      toolbarHeight: 70,
      automaticallyImplyLeading: false, // Disable default back button
      title: Row(
        children: [
          // Back button
          GestureDetector(
            onTap: () {
              if (onBackPressed != null) {
                onBackPressed!();
              } else {
                Navigator.pop(context);
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.black,
                size: 20,
              ),
            ),
          ),
          const Spacer(),
          // Calculator icon
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const CalculatorPage()),
              );
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/icons/pslogo.png',
                height: 40,
              ),
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: PopupMenuButton<String>(
            icon: const CircleAvatar(
              backgroundImage: AssetImage('assets/icons/pravesha.png'),
              radius: 20,
            ),
            color: const Color.fromRGBO(246, 246, 246, 1.0),
            onSelected: (String choice) {
              if (choice == 'Saved') {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const CompanyListPage()));
              } else if (choice == 'Settings') {
                // Navigate to Settings
              } else if (choice == 'Support') {
                // Navigate to Support
              } else if (choice == 'Logout') {
                // Handle logout
              }
            },
            itemBuilder: (BuildContext context) {
              return [
                _buildMenuItem('Saved'),
                _buildMenuItem('Settings'),
                _buildMenuItem('Support'),
                _buildMenuItem('Logout', isLogout: true),
              ];
            },
            constraints: const BoxConstraints.tightFor(width: 200),
          ),
        ),
      ],
    );
  }

  PopupMenuItem<String> _buildMenuItem(String title, {bool isLogout = false}) {
    return PopupMenuItem<String>(
      value: title,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isLogout ? Colors.orange : Colors.white,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isLogout ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(70);
}
