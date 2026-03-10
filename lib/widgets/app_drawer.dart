import 'package:flutter/material.dart';
import '../pages/main_page.dart';
import '../pages/view_menu.dart';
import '../pages/test_supabase_page.dart';

class AppDrawer extends StatelessWidget {
  final VoidCallback onShowInfo;

  const AppDrawer({
    super.key,
    required this.onShowInfo,
  });

  void _comingSoon(BuildContext context, String label) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label (coming soon)')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: const Color(0xFF1E293B),
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 10),
              child: Text(
                "Menu",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
            const Divider(height: 1, color: Color(0xFF334155)),

            ListTile(
              leading: const Icon(Icons.home_outlined, color: Color(0xFFCBD5E1)),
              title: const Text("Home", style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MainPage()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.people_outline, color: Color(0xFFCBD5E1)),
              title: const Text("View patients", style: TextStyle(color: Colors.white)),
              onTap: () => _comingSoon(context, "View patients"),
            ),

            ListTile(
              leading: const Icon(Icons.restaurant_menu, color: Color(0xFFCBD5E1)),
              title: const Text("View food menu", style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ViewMenuPage()),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.settings_outlined, color: Color(0xFFCBD5E1)),
              title: const Text("Settings", style: TextStyle(color: Colors.white)),
              onTap: () => _comingSoon(context, "Settings"),
            ),

            const Divider(height: 16, color: Color(0xFF334155)),

            ListTile(
              leading: const Icon(Icons.science_outlined, color: Color(0xFFCBD5E1)),
              title: const Text("Test Supabase", style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TestSupabasePage()),
                );
              },
            ),

            const Divider(height: 16, color: Color(0xFF334155)),

            ListTile(
              leading: const Icon(Icons.info_outline, color: Color(0xFFCBD5E1)),
              title: const Text("About / Help", style: TextStyle(color: Colors.white)),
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