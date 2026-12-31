import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:medicare/core/constants/app_colors.dart';
import 'package:medicare/core/providers/theme_provider.dart';
import 'package:medicare/core/widgets/common_widgets.dart';
import 'package:medicare/features/auth/presentation/providers/auth_provider.dart';

class ProfileSettings extends StatefulWidget {
  const ProfileSettings({super.key});
  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {
  bool notifications = true;

  Future<void> _logout() async {
    final auth = context.read<AuthProvider>();
    final navigator = Navigator.of(context);
    final ok = await confirmDialog(
      context,
      title: 'Log out?',
      message: 'You will return to the login screen.',
      confirmLabel: 'Log out',
    );
    if (!ok) return;
    auth.logout();
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final auth = context.watch<AuthProvider>();
    return ScreenShell(
      title: 'Profile & Settings',
      child: PageBody(
        children: [
          InfoCard(
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 38,
                  backgroundColor: AppColors.softBlue,
                  child: Icon(Icons.person, size: 42, color: AppColors.primary),
                ),
                const SizedBox(height: 12),
                Text(
                  auth.displayName,
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(auth.email.isEmpty ? 'No email added' : auth.email),
                if (auth.phone.isNotEmpty) Text(auth.phone),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, '/edit-profile'),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit Profile'),
                ),
              ],
            ),
          ),
          const SectionTitle('Preferences'),
          InfoCard(
            child: Column(
              children: [
                SwitchListTile(
                  value: notifications,
                  onChanged: (value) {
                    setState(() => notifications = value);
                    showFeedback(
                      context,
                      value
                          ? 'Notifications turned on'
                          : 'Notifications turned off',
                    );
                  },
                  title: const Text('Notifications'),
                  secondary: const Icon(Icons.notifications_active_outlined),
                ),
                SwitchListTile(
                  value: themeProvider.isDarkMode,
                  onChanged: themeProvider.setDarkMode,
                  title: const Text('Dark Mode'),
                  secondary: const Icon(Icons.dark_mode_outlined),
                ),
              ],
            ),
          ),
          const SectionTitle('Account'),
          InfoCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.person_outline),
                  title: const Text('Personal Information'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.pushNamed(context, '/edit-profile'),
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Privacy & Security'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => const AlertDialog(
                      title: Text('Privacy & Security'),
                      content: Text(
                        'Your data is stored only on this device for now. '
                        'Secure cloud sync will be added with Firebase.',
                      ),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: AppColors.danger),
                  title: const Text('Log out'),
                  onTap: _logout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
