import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'provider/subscription_provider.dart';
import 'provider/vanity_shelf_provider.dart';
import 'screens/signup_screen.dart';
import 'screens/pro_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/vanity_shelf_screen.dart';
import 'provider/skin_analysis_provider.dart';
import 'screens/skin_quiz_screen.dart';
import 'screens/skin_result_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'services/user_profile_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const GlowHabitApp());
}

// The Firebase session is the single source of truth for navigation.
// A new Navigator + a new provider scope are created when accounts change.
class GlowHabitApp extends StatefulWidget {
  const GlowHabitApp({super.key});

  @override
  State<GlowHabitApp> createState() => _GlowHabitAppState();
}

class _GlowHabitAppState extends State<GlowHabitApp> {
  late Stream<User?> _authStream = FirebaseAuth.instance.authStateChanges();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _authStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildApp(
            key: const ValueKey('auth-error'),
            home: SplashScreen(
              message: 'Unable to check your session.',
              onRetry: () => setState(() {
                _authStream = FirebaseAuth.instance.authStateChanges();
              }),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildApp(
            key: const ValueKey('auth-loading'),
            home: const SplashScreen(),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return _buildApp(
            key: const ValueKey('signed-out'),
            home: const SignupScreen(),
          );
        }

        // Disposing this scope at logout prevents the next account from
        // inheriting the previous account's in-memory state.
        return MultiProvider(
          key: ValueKey('account-${user.uid}'),
          providers: [
            ChangeNotifierProvider(create: (_) => SubscriptionProvider()),
            ChangeNotifierProvider(create: (_) => VanityShelfProvider()),
            ChangeNotifierProvider(create: (_) => SkinAnalysisProvider()),
          ],
          child: _buildApp(
            key: ValueKey('navigator-${user.uid}'),
            home: _AuthenticatedHome(key: ValueKey(user.uid)),
          ),
        );
      },
    );
  }

  Widget _buildApp({required Key key, required Widget home}) {
    return MaterialApp(
      key: key,
      debugShowCheckedModeBanner: false,
      title: 'GlowHabit',
      theme: ThemeData(
        fontFamily: 'Roboto',
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B2465),
          brightness: Brightness.light,
        ),
      ),
      home: home,
    );
  }
}

// Prepare the Firestore user document once per signed-in session.
// Existing profiles are not overwritten.
class _AuthenticatedHome extends StatefulWidget {
  const _AuthenticatedHome({super.key});

  @override
  State<_AuthenticatedHome> createState() => _AuthenticatedHomeState();
}

class _AuthenticatedHomeState extends State<_AuthenticatedHome> {
  late Future<void> _profileFuture;
  bool _isSigningOut = false;

  @override
  void initState() {
    super.initState();
    _profileFuture = UserProfileService().createOrUpdateUserProfile();
  }

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);
    try {
      await AuthService().signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to log out. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _isSigningOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _profileFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SplashScreen(message: 'Getting your glow ready…');
        }
        if (snapshot.hasError) {
          return SplashScreen(
            message: 'Unable to load your profile. Check your connection.',
            onRetry: _isSigningOut
                ? null
                : () => setState(() {
                      _profileFuture =
                          UserProfileService().createOrUpdateUserProfile();
                    }),
            onLogout: _isSigningOut ? null : _signOut,
            isBusy: _isSigningOut,
          );
        }
        return const JourneyHubScreen(initialIndex: 0);
      },
    );
  }
}

// ==========================================
// 01. SPLASH SCREEN (session/profile loading)
// ==========================================
class SplashScreen extends StatelessWidget {
  const SplashScreen({
    super.key,
    this.message = 'Checking your session…',
    this.onRetry,
    this.onLogout,
    this.isBusy = false,
  });

  final String message;
  final VoidCallback? onRetry;
  final VoidCallback? onLogout;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF1E1236),
              Color(0xFF321A5E),
              Color(0xFF1A0B2E),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3F2668).withValues(alpha: 0.8),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFD700).withValues(alpha: 0.2),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      size: 64,
                      color: Color(0xFFFFD700),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'GlowHabit',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Skincare Tracker\n& Analysis Hub',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFFD0C4E8),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 38),
                  if (onRetry == null || isBusy)
                    const SizedBox(
                      height: 26,
                      width: 26,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Color(0xFFFFD700),
                      ),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFD0C4E8)),
                  ),
                  if (onRetry != null) ...[
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: onRetry,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFD700),
                        foregroundColor: const Color(0xFF1E1236),
                      ),
                      child: const Text('Try again'),
                    ),
                  ],
                  if (onLogout != null)
                    TextButton(
                      onPressed: onLogout,
                      child: const Text(
                        'Log out',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// ALL 9 JOURNEY SCREENS HUB (CSC661 GROUP PROJECT)
// ==========================================
class JourneyHubScreen extends StatefulWidget {
  final int initialIndex;
  const JourneyHubScreen({super.key, this.initialIndex = 0});

  @override
  State<JourneyHubScreen> createState() => _JourneyHubScreenState();
}

class _JourneyHubScreenState extends State<JourneyHubScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  late final List<Widget> _screens = [
  HomeDashboardScreen(
    onViewShelf: () => setState(() => _currentIndex = 1),
  ),

  const VanityShelfScreen(),

  const DailyDiaryScreen(),

  SkinQuizScreen(
    onViewResult: () {
      setState(() => _currentIndex = 5);
    },
  ),

  const ProScreen(),

  SkinResultScreen(
    onRetakeQuiz: () {
      setState(() => _currentIndex = 3);
    },
  ),

  ProfileScreen(
    onLogout: _handleLogout,
  ),
];

  // A legacy callback used by Profile/Settings. The root auth listener
  // handles routing, so there is no push to the sign-up screen.
  Future<void> _handleLogout() async {
    if (FirebaseAuth.instance.currentUser == null) return;
    try {
      await AuthService().signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to log out. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1236),
        foregroundColor: Colors.white,

        title: _currentIndex == 6
            ? const Text(
                'My Profile',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              )
            : null,

        actions: [],
      ),

      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex >= _screens.length ? 0 : _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF1E1236),
        selectedItemColor: const Color(0xFFFFD700),
        unselectedItemColor: const Color(0xFF9A85C4),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.shelves), label: 'Shelf'),
          BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Diary'),
          BottomNavigationBarItem(icon: Icon(Icons.analytics), label: 'Analysis'),
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Pro'),
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Result'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

// TEMPORARY -------------------------------
class DiagnosticResultPlaceholder extends StatelessWidget {
  const DiagnosticResultPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF170D28),
      body: Center(
        child: Text(
          'Diagnostic Result',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}


// ==========================================
// 05. DAILY SKIN DIARY SCREEN
// ==========================================
class DailyDiaryScreen extends StatelessWidget {
  const DailyDiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF170D28),
      padding: const EdgeInsets.all(16.0),
      child: ListView(
        children: [
          const Text("How's your skin today?", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 20),
          const Text('💧 Hydration (7/10)', style: TextStyle(color: Color(0xFFD0C4E8), fontSize: 15)),
          Slider(value: 0.7, onChanged: (v) {}, activeColor: Colors.blueAccent),
          const SizedBox(height: 10),
          const Text('🔥 Irritation (3/10)', style: TextStyle(color: Color(0xFFD0C4E8), fontSize: 15)),
          Slider(value: 0.3, onChanged: (v) {}, activeColor: Colors.orangeAccent),
          const SizedBox(height: 20),
          const Text('Tag chips', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildChip('Glowing', true),
              _buildChip('Dry Patches', false),
              _buildChip('T-Zone Oily', true),
              _buildChip('Redness', false),
            ],
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B4FA1),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Save Entry to Firestore', style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String label, bool selected) {
    return Chip(
      label: Text(label),
      backgroundColor: selected ? const Color(0xFF6B4FA1) : const Color(0xFF23143E),
      labelStyle: TextStyle(color: selected ? Colors.white : const Color(0xFFB1A0D8)),
    );
  }
}

// ==========================================
// 06. SMART ANALYSIS (QUIZ) SCREEN
// ==========================================
class SmartQuizScreen extends StatelessWidget {
  const SmartQuizScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF170D28),
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Question 1 of 5', style: TextStyle(color: Color(0xFFFFD700), fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text(
            'How does your face feel 30 minutes after washing?',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 20),
          _buildOptionCard('A. Tight, flaky or dry (+1 Dry)'),
          _buildOptionCard('B. Shiny and oily all over (+1 Oily)'),
          _buildOptionCard('C. Oily on T-zone only (+1 Combo)'),
          _buildOptionCard('D. Comfortable and balanced (+1 Normal)'),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B4FA1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Next Question →', style: TextStyle(fontSize: 16, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF23143E),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 14)),
    );
  }
}

// ==========================================
// 07. GLOWHABIT PRO (PAYWALL) SCREEN
// ==========================================
// class ProPaywallScreen extends StatelessWidget {
//   const ProPaywallScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: const Color(0xFF170D28),
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(24),
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xFF3F2B1D), Color(0xFF1F150D)],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(color: const Color(0xFFFFD700), width: 1.5),
//             ),
//             child: Column(
//               children: [
//                 const Icon(Icons.star, color: Color(0xFFFFD700), size: 48),
//                 const SizedBox(height: 12),
//                 const Text(
//                   'Upgrade to GlowHabit Pro\n(RM6.90/mo)',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFFFFD700)),
//                 ),
//                 const SizedBox(height: 20),
//                 _buildFeatureRow('✨ Smart Skin Analysis Kit'),
//                 _buildFeatureRow('📝 Custom Ingredients & Avoid List'),
//                 _buildFeatureRow('🖨️ Print PDF Summary'),
//               ],
//             ),
//           ),
//           const SizedBox(height: 30),
//           SizedBox(
//             width: double.infinity,
//             height: 50,
//             child: ElevatedButton(
//               onPressed: () {},
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFFFFD700),
//                 foregroundColor: const Color(0xFF170D28),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               ),
//               child: const Text('Subscribe & Unlock 🔒', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildFeatureRow(String text) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           const Icon(Icons.check, color: Color(0xFFFFD700), size: 18),
//           const SizedBox(width: 10),
//           Text(text, style: const TextStyle(color: Colors.white, fontSize: 14)),
//         ],
//       ),
//     );
//   }
// }

// ==========================================
// 08. DIAGNOSTIC RESULT SCREEN
// ==========================================
// class DiagnosticResultScreen extends StatelessWidget {
//   const DiagnosticResultScreen({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: const Color(0xFF170D28),
//       padding: const EdgeInsets.all(16.0),
//       child: ListView(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration: BoxDecoration(
//               color: const Color(0xFF23143E),
//               borderRadius: BorderRadius.circular(16),
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     const Text('GlowHabit', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//                       decoration: BoxDecoration(color: const Color(0xFFFFD700), borderRadius: BorderRadius.circular(6)),
//                       child: const Text('PRO', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF170D28))),
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 const Text('YOUR SKIN TYPE:', style: TextStyle(color: Color(0xFFB1A0D8), fontSize: 12)),
//                 const SizedBox(height: 4),
//                 const Text('Combination (Dehydrated)', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
//                 const Divider(color: Color(0xFF3F2B6B), height: 24),
//                 const Text('Recommended:', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 4),
//                 const Text('Hyaluronic Acid, Niacinamide', style: TextStyle(color: Colors.white)),
//                 const SizedBox(height: 16),
//                 const Text('Avoid:', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
//                 const SizedBox(height: 4),
//                 const Text('Harsh sulfates, drying alcohol', style: TextStyle(color: Colors.white)),
//               ],
//             ),
//           ),
//           const SizedBox(height: 24),
//           ElevatedButton.icon(
//             onPressed: () {},
//             icon: const Icon(Icons.picture_as_pdf),
//             label: const Text('Generate & Export PDF Summary'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF6B4FA1),
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(vertical: 14),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// ==========================================
// 09. PROFILE PAGE SCREEN
// ==========================================
// class ProfileScreen extends StatefulWidget {
//   const ProfileScreen({super.key});
//
//   @override
//   State<ProfileScreen> createState() => _ProfileScreenState();
// }
//
// class _ProfileScreenState extends State<ProfileScreen> {
//   bool _proStatus = true;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: const Color(0xFF170D28),
//       padding: const EdgeInsets.all(16.0),
//       child: Column(
//         children: [
//           const CircleAvatar(
//             radius: 40,
//             backgroundColor: Color(0xFF6B4FA1),
//             child: Icon(Icons.person, size: 50, color: Colors.white),
//           ),
//           const SizedBox(height: 12),
//           const Text('NUR JAMILA KHAYRIN', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
//           const SizedBox(height: 4),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//             decoration: BoxDecoration(
//               color: const Color(0xFFFFD700).withOpacity(0.2),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: const Color(0xFFFFD700)),
//             ),
//             child: const Text('GLOWHABIT PRO MEMBER', style: TextStyle(color: Color(0xFFFFD700), fontSize: 11, fontWeight: FontWeight.bold)),
//           ),
//           const SizedBox(height: 24),
//           SwitchListTile(
//             title: const Text('Pro Status', style: TextStyle(color: Colors.white)),
//             value: _proStatus,
//             activeColor: const Color(0xFFFFD700),
//             onChanged: (val) => setState(() => _proStatus = val),
//           ),
//           _buildMenuItem(Icons.edit, 'Edit Profile', () {}),
//           _buildMenuItem(Icons.history, 'View Diagnostic History', () {}),
//           _buildMenuItem(Icons.settings, 'Settings', () {}),
//           _buildMenuItem(Icons.logout, 'Log Out', () {
//             Navigator.pushReplacement(
//               context,
//               MaterialPageRoute(builder: (context) => const SplashScreen()),
//             );
//           }, isRed: true),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap, {bool isRed = false}) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       decoration: BoxDecoration(
//         color: const Color(0xFF23143E),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: ListTile(
//         leading: Icon(icon, color: isRed ? Colors.redAccent : const Color(0xFFB1A0D8)),
//         title: Text(title, style: TextStyle(color: isRed ? Colors.redAccent : Colors.white)),
//         trailing: const Icon(Icons.chevron_right, color: Colors.grey),
//         onTap: onTap,
//       ),
//     );
//   }
// }
