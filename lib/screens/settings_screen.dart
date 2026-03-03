import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/medicine_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Profile section
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.1),
                            child: const Icon(
                              Icons.person,
                              size: 50,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Consumer<AuthProvider>(
                            builder: (context, auth, _) {
                              return Column(
                                children: [
                                  Text(
                                    auth.userName,
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    auth.currentUser?.email ?? '',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Settings options - only required items
                    _buildSettingsTile(
                      context,
                      icon: Icons.privacy_tip_outlined,
                      title: 'Privacy Policy',
                      onTap: () => _showContentScreen(context, 'privacy'),
                    ),
                    _buildSettingsTile(
                      context,
                      icon: Icons.description_outlined,
                      title: 'Terms of Service',
                      onTap: () => _showContentScreen(context, 'terms'),
                    ),
                    _buildSettingsTile(
                      context,
                      icon: Icons.help_outline,
                      title: 'Help & Support',
                      onTap: () => _showContentScreen(context, 'help'),
                    ),

                    const SizedBox(height: 40),

                    // Logout button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          final authProvider = context.read<AuthProvider>();
                          final medicineProvider = context.read<MedicineProvider>();
                          
                          await medicineProvider.logout();
                          await authProvider.logout();
                          
                          if (context.mounted) {
                            context.go('/');
                          }
                        },
                        icon: const Icon(Icons.logout, color: Colors.red),
                        label: const Text('Logout'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.withValues(alpha: 0.1),
                          foregroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // App version
                    Center(
                      child: Text(
                        'CARETRACK+ V2.4.0',
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  void _showContentScreen(BuildContext context, String type) {
    String title = '';
    String content = '';
    IconData icon = Icons.info;

    switch (type) {
      case 'privacy':
        title = 'Privacy Policy';
        icon = Icons.privacy_tip;
        content = '''CareTrack+ respects your privacy.

We collect:
• Email address for authentication
• Medicine schedule data
• Health stability score
• Usage data for performance improvement

We do NOT:
• Sell your data
• Share health data with third parties

All data is stored securely using Firebase.

Users can request deletion of their account at any time.''';
        break;
      case 'terms':
        title = 'Terms of Service';
        icon = Icons.description;
        content = '''CareTrack+ is a reminder system and not a medical diagnostic tool.

Users are responsible for:
• Entering correct medicine information
• Following prescribed medical advice

CareTrack+ does not replace professional healthcare consultation.

The app provides reminders and tracking support only.''';
        break;
      case 'help':
        title = 'Help & Support';
        icon = Icons.help;
        content = '''1. How to add medicine
→ Tap Add Medicine, set time, save.

2. How score works
→ Score starts at 100.
→ Each missed dose reduces 2%.

3. Alarm not ringing?
→ Ensure exact alarm permission enabled.
→ Disable battery optimization.

4. Reinstall & data restore
→ Login with same email to restore schedule.

---
Support Email: support@caretrack.app''';
        break;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(title),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 48, color: AppTheme.primaryColor),
                const SizedBox(height: 16),
                Text(
                  content,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppTheme.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppTheme.primaryColor),
      ),
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).bottomNavigationBarTheme.backgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: 2,
        onTap: (index) {
          if (index == 0) {
            context.go('/home');
          } else if (index == 1) {
            context.go('/breathing');
          } else if (index == 2) {
            // Already here
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.air),
            label: 'Breath',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
