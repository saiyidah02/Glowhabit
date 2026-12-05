
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    this.onLogout,
  });

  final VoidCallback? onLogout;

  static const Color background = Color(0xFF170D28);
  static const Color purple = Color(0xFF321A5E);
  static const Color cardColor = Color(0xFF23143E);
  static const Color accent = Color(0xFFB1A0D8);


  @override
  Widget build(BuildContext context) {

    final User? user = FirebaseAuth.instance.currentUser;

    final String email =
        user?.email ?? 'No email available';

    final String provider = user?.providerData.isNotEmpty == true
        ? user!.providerData.first.providerId
        : 'Unknown';


    return Scaffold(

      backgroundColor: background,

      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: purple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SafeArea(

        child: ListView(

          padding: const EdgeInsets.all(20),

          children: [

            const Text(
              'Application Settings',

              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            const Text(
              'Manage your account and application information.',

              style: TextStyle(
                color: Colors.white60,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 28),

            _buildSectionTitle('ACCOUNT INFORMATION'),

            const SizedBox(height: 12),

            _buildSettingsTile(
              icon: Icons.email_outlined,
              title: 'Email Address',
              subtitle: email,
            ),

            _buildSettingsTile(
              icon: Icons.verified_user_outlined,
              title: 'Authentication',
              subtitle: _providerName(provider),
            ),

            const SizedBox(height: 25),

            _buildSectionTitle('APPLICATION INFORMATION'),

            const SizedBox(height: 12),

            _buildSettingsTile(
              icon: Icons.spa_outlined,
              title: 'About GlowHabit',
              subtitle: 'Skincare Tracker & Analysis Hub',
              onTap: () {
                _showInformationDialog(
                  context,
                  'About GlowHabit',
                  'GlowHabit is a skincare tracking and analysis application designed to help users understand their skin condition, manage skincare routines and monitor their skincare journey.',
                );
              },
            ),

            _buildSettingsTile(
              icon: Icons.lock_outline,
              title: 'Privacy Information',
              subtitle: 'Learn about account information',
              onTap: () {
                _showInformationDialog(
                  context,
                  'Privacy Information',
                  'GlowHabit uses Firebase Authentication '
                  'to manage user sign-in information. '
                  'Your application data should only be '
                  'accessed according to the project '
                  'privacy policy and Firebase security rules.',
                );
              },
            ),

            const SizedBox(height: 25),

            _buildSectionTitle('ACCOUNT ACCESS'),

            const SizedBox(height: 12),

            // logout button
            Container(

              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(14),
              ),

              child: ListTile(

                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 5,
                ),

                leading: const Icon(
                  Icons.logout,
                  color: Colors.redAccent,
                ),

                title: const Text(
                  'Log Out',

                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                subtitle: const Text(
                  'Sign out from your GlowHabit account',

                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),

                trailing: const Icon(
                  Icons.chevron_right,
                  color: Colors.white54,
                ),

                onTap: () {
                  _confirmLogout(context);
                },
              ),
            ),


            const SizedBox(height: 35),

          ],
        ),
      ),
    );
  }


  static Widget _buildSectionTitle(String title) {

    return Text(
      title,

      style: const TextStyle(
        color: accent,
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.3,
      ),
    );
  }

  static Widget _buildSettingsTile({

    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,

  }) {

    return Container(

      margin: const EdgeInsets.only(bottom: 11),

      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),

      child: ListTile(

        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 5,
        ),

        leading: Icon(
          icon,
          color: accent,
          size: 24,
        ),

        title: Text(
          title,

          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),

        subtitle: Text(
          subtitle,

          style: const TextStyle(
            color: Colors.white54,
            fontSize: 11,
          ),
        ),

        // Display arrow only for clickable settings.
        trailing: onTap != null
            ? const Icon(
                Icons.chevron_right,
                color: Colors.white54,
              )
            : null,

        onTap: onTap,
      ),
    );
  }

  static String _providerName(String provider) {

    switch (provider) {

      case 'google.com':
        return 'Google Sign-In';

      case 'password':
        return 'Email and Password';

      case 'phone':
        return 'Phone Authentication';

      default:
        return provider;
    }
  }

  
static void _showInformationDialog(
  BuildContext context,
  String title,
  String description,
) {

  showDialog(
    context: context,
    builder: (dialogContext) {

      return AlertDialog(

        title: Text(
          title,
          // textAlign: TextAlign.center,
        ),

        // justify paragraph
        content: Text(
          description,
          textAlign: TextAlign.justify,

          style: const TextStyle(
            fontSize: 14,
            height: 1.5, // line spacing hereee
          ),
        ),

        actions: [

          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
            },
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}

  // logout
  Future<void> _confirmLogout(BuildContext context) async {

    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {

        return AlertDialog(
          title: const Text('Log Out?'),

          content: const Text(
            'Are you sure you want to log out of GlowHabit?',
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {

      await FirebaseAuth.instance.signOut();

      if (!context.mounted) return;

      if (onLogout != null) {

        onLogout!();

      } else {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Login navigation is not connected. Check Profile and main.dart.',
            ),
          ),
        );
      }

    } on FirebaseAuthException catch (error) {

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.message ?? 'Unable to log out.',
          ),
        ),
      );
    }
  }
}