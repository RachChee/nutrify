import 'package:flutter/material.dart';
import '../pages/main_page.dart';
import '../pages/view_menu.dart';
import '../pages/test_supabase_page.dart'; // Add this import

class AppDrawer extends StatelessWidget {
  final VoidCallback onShowInfo;

  const AppDrawer({
    super.key,
    required this.onShowInfo,
  });

  //Snackbar (temp solution for now, where not all pages are done yet.)
  void _comingSoon(BuildContext context, String label) {
    Navigator.pop(context); // close drawer
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label (coming soon)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Text(
                "Menu",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
            const Divider(height: 1),

            // Home Page (Rachel's)
            ListTile(
              leading: const Icon(Icons.home_outlined),
              title: const Text("Home"),
              onTap: () {
                Navigator.pop(context); // close drawer first

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const MainPage(),
                  ),
                );
              },
            ),

            // View patients
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: const Text("View patients"),
              onTap: () => _comingSoon(context, "View patients"),
            ),

            // View food menu
            ListTile(
              leading: const Icon(Icons.restaurant_menu),
              title: const Text("View food menu"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ViewMenuPage()),
                );
              },
            ),

            // Settings
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text("Settings"),
              onTap: () => _comingSoon(context, "Settings"),
            ),

            const Divider(height: 16),

            // Test Supabase Connection - NEW!
            ListTile(
              leading: const Icon(Icons.science_outlined),
              title: const Text("Test Supabase"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TestSupabasePage()),
                );
              },
            ),

            const Divider(height: 16),

            // About / Help (your existing one)
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text("About / Help"),
              onTap: () {
                Navigator.pop(context);
                onShowInfo();
              },
            ),
          ],
        ),
      ),
    );
  }
}