
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/subscription_provider.dart';
import 'pro_screen.dart';
import 'edit_profile_screen.dart';
import 'diagnostic_history_screen.dart';
import 'settings_screen.dart';


class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    this.onLogout,
  });

  // login screen after logout.
  final VoidCallback? onLogout;

  static const Color background = Color(0xFF170D28);
  static const Color cardColor = Color(0xFF23143E);
  static const Color purple = Color(0xFF321A5E);
  static const Color accent = Color(0xFFB1A0D8);
  static const Color gold = Color(0xFFFFD700);


  @override
  Widget build(BuildContext context) {

    final User? user = FirebaseAuth.instance.currentUser;

    final subscription =
        context.watch<SubscriptionProvider>();


    // user's name.
    // default name if google name is unavailable
    final String userName =
        user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!
            : 'GlowHabit User';


    // user's email.
    final String userEmail =
        user?.email ?? 'No email available';


    // user has pro membership or not
    final bool isPro = subscription.isPro;


    return Scaffold(

      backgroundColor: background,

      body: SafeArea(

        child: ListView(

          padding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 22,
          ),

          children: [

            const Text(
              'My Profile',

              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),


            const SizedBox(height: 28),

            // profile pic (default if dont have)
            Center(

              child: CircleAvatar(

                radius: 48,

                backgroundColor: const Color(0xFF6B4FA1),

                backgroundImage:
                    user?.photoURL != null
                        ? NetworkImage(user!.photoURL!)
                        : null,

                child: user?.photoURL == null
                    ? const Icon(
                        Icons.person,
                        color: Colors.white,
                        size: 50,
                      )
                    : null,
              ),
            ),


            const SizedBox(height: 15),


            // username
            Center(

              child: Text(
                userName,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),


            const SizedBox(height: 6),


            // email
            Center(

              child: Text(
                userEmail,

                textAlign: TextAlign.center,

                style: const TextStyle(
                  color: Colors.white60,
                  fontSize: 13,
                ),
              ),
            ),


            const SizedBox(height: 18),


            // membership status
            Center(

              child: Container(

                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 9,
                ),

                decoration: BoxDecoration(

                  color: isPro
                      ? gold.withValues(alpha: 0.15)
                      : Colors.white10,

                  borderRadius: BorderRadius.circular(25),

                  border: Border.all(
                    color: isPro
                        ? gold
                        : Colors.white30,
                  ),
                ),

                child: Row(

                  mainAxisSize: MainAxisSize.min,

                  children: [

                    Icon(
                      isPro
                          ? Icons.workspace_premium
                          : Icons.person_outline,

                      color: isPro
                          ? gold
                          : Colors.white70,

                      size: 17,
                    ),

                    const SizedBox(width: 8),

                    Text(
                      isPro
                          ? 'GLOWHABIT PRO MEMBER'
                          : 'FREE MEMBER',

                      style: TextStyle(
                        color: isPro
                            ? gold
                            : Colors.white70,

                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),


            const SizedBox(height: 30),


            // menu
            const Text(
              'ACCOUNT',

              style: TextStyle(
                color: accent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),


            const SizedBox(height: 12),


            // pro status menu
            _buildMenuTile(

              icon: Icons.workspace_premium_outlined,

              title: 'Pro Status',

              subtitle: isPro
                  ? 'Your Pro membership is active'
                  : 'Upgrade to GlowHabit Pro',

              onTap: () {

                // nav to pro screen
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ProScreen(),
                  ),
                );
              },
            ),


            // edit profile
            _buildMenuTile(

              icon: Icons.edit_outlined,

              title: 'Edit Profile',

              subtitle: 'Update your personal information',

              onTap: () {
                
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const EditProfileScreen(),
                  ),
                );
              },
            ),

            // diagnostic history
            _buildMenuTile(

              icon: Icons.history,

              title: 'Diagnostic History',

              subtitle: 'View your previous skin analysis',

              onTap: () {

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DiagnosticHistoryScreen(),
                  ),
                );
              },
            ),


            // settings
            _buildMenuTile(

              icon: Icons.settings_outlined,

              title: 'Settings',

              subtitle: 'Manage your application settings',

              onTap: () {

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const SettingsScreen(),
                  ),
                );
              },
            ),


            const SizedBox(height: 20),


            // logout button
            const Text(
              'ACCOUNT ACCESS',

              style: TextStyle(
                color: accent,
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),


            const SizedBox(height: 12),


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
                  'Sign out from your account',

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


            const SizedBox(height: 25),

            const Center(

              child: Text(
                'GlowHabit | Skincare Tracker & Analysis Hub',

                textAlign: TextAlign.center,

                style: TextStyle(
                  color: Colors.white38,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildMenuTile({

    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,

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
          size: 25,
        ),

        title: Text(
          title,

          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),

        subtitle: Text(
          subtitle,

          style: const TextStyle(
            color: Colors.white54,
            fontSize: 11,
          ),
        ),

        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.white54,
        ),

        onTap: onTap,
      ),
    );
  }

  // static void _openPlaceholder(
  //   BuildContext context,
  //   String title,
  //   String description,
  // ) {

  //   Navigator.push(

  //     context,

  //     MaterialPageRoute(

  //       builder: (_) => Scaffold(

  //         backgroundColor: background,

  //         appBar: AppBar(
  //           title: Text(title),
  //           backgroundColor: purple,
  //           foregroundColor: Colors.white,
  //         ),

  //         body: Center(

  //           child: Padding(

  //             padding: const EdgeInsets.all(25),

  //             child: Text(
  //               description,

  //               textAlign: TextAlign.center,

  //               style: const TextStyle(
  //                 color: Colors.white70,
  //                 fontSize: 15,
  //               ),
  //             ),
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Future<void> _confirmLogout(
    BuildContext context,
  ) async {

    final bool? confirm = await showDialog<bool>(

      context: context,

      builder: (dialogContext) => AlertDialog(

        title: const Text('Log Out?'),

        content: const Text(
          'Are you sure you want to log out of GlowHabit?',
        ),

        actions: [

          // CANCEL LOGOUT
          TextButton(

            onPressed: () {
              Navigator.pop(dialogContext, false);
            },

            child: const Text('Cancel'),
          ),


          // CONFIRM LOGOUT
          ElevatedButton(

            onPressed: () {
              Navigator.pop(dialogContext, true);
            },

            child: const Text('Log Out'),
          ),
        ],
      ),
    );


    if (confirm != true) return;


    try {

      // sign out from Firebase Authentication
      await FirebaseAuth.instance.signOut();


      // check whether the widget is still active
      if (!context.mounted) return;


      if (onLogout != null) {

        onLogout!();

      } else {

        Navigator.of(context).popUntil(
          (route) => route.isFirst,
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
