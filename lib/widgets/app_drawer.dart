// change hamburger icon
import 'package:flutter/material.dart';

class AppDrawer extends StatelessWidget {
  final VoidCallback onShowInfo;
  final VoidCallback onChangeDate;

  const AppDrawer({
    super.key,
    required this.onShowInfo,
    required this.onChangeDate,
  });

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

            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text("About / Help"),
              onTap: () {
                Navigator.pop(context); // close drawer
                onShowInfo();
              },
            ),

            ListTile(
              leading: const Icon(Icons.calendar_today_outlined),
              title: const Text("Change date"),
              onTap: () {
                Navigator.pop(context); // close drawer
                onChangeDate();
              },
            ),
          ],
        ),
      ),
    );
  }
}
