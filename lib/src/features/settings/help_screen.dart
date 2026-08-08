import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Help and feedback menu. External links are placeholders until the GitHub
/// Pages site and repository exist.
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Help and Feedback')),
      body: ListView(
        children: [
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.menu_book_outlined),
            title: const Text('Bookshelf Documentation'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.lightbulb_outline),
            title: const Text('Request a Feature'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.bug_report_outlined),
            title: const Text('Report a Bug'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Changelog'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/changelog'),
          ),
          ListTile(
            leading: const Icon(Icons.code),
            title: const Text('Open-Source libraries'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showLicensePage(
              context: context,
              applicationName: 'Bookshelf',
            ),
          ),
        ],
      ),
    );
  }
}
