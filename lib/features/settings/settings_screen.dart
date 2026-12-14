import 'package:flutter/material.dart';

import '../../app_state.dart';
import '../../core/theme/pinwron_style.dart';
import '../profile/edit_profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  final PinwronAppState app;

  const SettingsScreen({super.key, required this.app});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          const _SectionTitle('Account'),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Edit profile'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => EditProfileScreen(app: app)),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: const Text('Email address'),
            subtitle: Text(app.userEmail.isEmpty ? 'Not added' : app.userEmail),
          ),
          const Divider(height: 28),
          const _SectionTitle('Appearance'),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Theme',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose how PINWRON looks on this device.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  RadioGroup<String>(
                    groupValue: app.themePreference,
                    onChanged: (value) {
                      if (value != null) app.setThemePreference(value);
                    },
                    child: const Column(
                      children: [
                        RadioListTile<String>(
                          value: 'light',
                          title: Text('Light'),
                          secondary: Icon(Icons.light_mode_outlined),
                          dense: true,
                        ),
                        RadioListTile<String>(
                          value: 'dark',
                          title: Text('Dark'),
                          secondary: Icon(Icons.dark_mode_outlined),
                          dense: true,
                        ),
                        RadioListTile<String>(
                          value: 'system',
                          title: Text('System default'),
                          subtitle: Text('Follow your phone appearance'),
                          secondary: Icon(Icons.settings_brightness_outlined),
                          dense: true,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 28),
          const _SectionTitle('Notifications'),
          SwitchListTile(
            value: true,
            onChanged: (_) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Push notifications will be available after Firebase setup.',
                  ),
                ),
              );
            },
            title: const Text('App notifications'),
            subtitle: const Text('Notification preference preview'),
            secondary: const Icon(Icons.notifications_outlined),
          ),
          const Divider(height: 28),
          const _SectionTitle('Support'),
          ListTile(
            leading: const Icon(Icons.help_outline),
            title: const Text('Help and support'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'PINWRON',
              applicationVersion: '1.0.0',
              children: const [Text('Discover. Collect. Create.')],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About PINWRON'),
            subtitle: const Text('Discover. Collect. Create.'),
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'PINWRON',
              applicationVersion: '1.0.0',
              applicationLegalese:
                  'A visual inspiration and image collection app.',
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Color(0xFFFFD5D5)),
              padding: const EdgeInsets.all(14),
            ),
            onPressed: () {
              showDialog<void>(
                context: context,
                builder: (dialogContext) => AlertDialog(
                  title: const Text('Log out?'),
                  content: const Text(
                    'You will need to log in again to access PINWRON.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      child: const Text('Cancel'),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        app.logout();
                      },
                      child: const Text(
                        'Log out',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                  ],
                ),
              );
            },
            icon: const Icon(Icons.logout),
            label: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
    child: Text(
      title,
      style: const TextStyle(color: brand, fontWeight: FontWeight.w800),
    ),
  );
}
