import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../provider/subscription_provider.dart';
import '../widgets/vanity_expiry_notice.dart';

class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({super.key, required this.onViewShelf});

  final VoidCallback onViewShelf;

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen> {
  bool isAM = true;

  final List<String> amRoutine = [
    'Gentle Cleanser',
    'Hydrating Toner',
    'Moisturizer',
    'Sunscreen',
  ];

  final List<String> pmRoutine = [
    'Gentle Cleanser',
    'Hydrating Toner',
    'Moisturizer',
  ];

  DocumentReference<Map<String, dynamic>>? _dayRef;

  Stream<DocumentSnapshot<Map<String, dynamic>>>? _routineStream;

  Stream<QuerySnapshot<Map<String, dynamic>>>? _historyStream;

  StreamSubscription<User?>? _authSubscription;

  Timer? _timer;

  String? _activePath;

  // GENERATE TODAY'S DATE
  String get todayDate {
    return formatRoutineDate(DateTime.now());
  }

  @override
  void initState() {
    super.initState();

    loadRoutine();

    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((_) {
      if (mounted) loadRoutine();
    });

    _timer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted) loadRoutine();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }

  // CONNECT FIRESTORE
  void loadRoutine({bool force = false}) {
    final user = FirebaseAuth.instance.currentUser;

    final path = user == null
        ? null
        : 'routine_progress/${user.uid}/days/$todayDate';

    if (!force && _activePath == path) return;

    final reference = path == null
        ? null
        : FirebaseFirestore.instance.doc(path);

    setState(() {
      _activePath = path;
      _dayRef = reference;
      _routineStream = reference?.snapshots(
        includeMetadataChanges: true,
      );
      _historyStream = reference?.parent.snapshots();
    });
  }

  // SAVE CHECKBOX TO FIRESTORE
  Future<void> saveRoutine(String field, bool value) async {
    final reference = _dayRef;
    final user = FirebaseAuth.instance.currentUser;

    if (reference == null || user == null) return;

    final expectedPath = 'routine_progress/${user.uid}/days/$todayDate';

    if (reference.path != expectedPath) {
      loadRoutine();
      return;
    }

    try {
      await reference.set({
        field: value,
        'date': reference.id,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('Routine save error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save routine. Please try again.'),
        ),
      );
    }
  }

  String formatRoutineDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  int calculateGlowStreak(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    final Set<String> completedDays = {};

    for (final doc in docs) {
      final data = doc.data();

      final amComplete = List.generate(
        amRoutine.length,
        (i) => data['am_$i'] == true,
      ).every((item) => item);

      final pmComplete = List.generate(
        pmRoutine.length,
        (i) => data['pm_$i'] == true,
      ).every((item) => item);

      if (amComplete && pmComplete) {
        completedDays.add(doc.id);
      }
    }

    final now = DateTime.now();

    DateTime date = DateTime(
      now.year,
      now.month,
      now.day,
    );

    int streak = 0;

    // Retain yesterday's streak while today's
    // routine is still in progress.
    if (!completedDays.contains(
      formatRoutineDate(date),
    )) {
      date = DateTime(
        date.year,
        date.month,
        date.day - 1,
      );
    }

    while (completedDays.contains(
      formatRoutineDate(date),
    )) {
      streak++;

      date = DateTime(
        date.year,
        date.month,
        date.day - 1,
      );
    }

    return streak;
  }

  static const _background = Color(0xFF170F25);
  static const _surface = Color(0xFF251A38);
  static const _gold = Color(0xFFFFD76B);
  static const _ink = Color(0xFFF9F5FF);
  static const _muted = Color(0xFFC1B3D9);

  Widget buildGlowStreak() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      key: ValueKey(_activePath),
      stream: _historyStream,
      builder: (context, snapshot) {
        final ready = !snapshot.hasError && snapshot.hasData;
        final streak = ready ? calculateGlowStreak(snapshot.data!.docs) : 0;
        final title = snapshot.hasError
            ? 'Streak unavailable'
            : ready
                ? '$streak-day glow streak'
                : 'Loading streak...';

        return Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: _gold.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.local_fire_department_rounded,
                color: _gold,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _membershipBadge() {
    return Consumer<SubscriptionProvider>(
      builder: (context, subscription, child) {
        final isPro = subscription.isPro;
        final label = isPro
            ? (subscription.isTrial ? 'Pro trial' : 'Pro member')
            : 'Free tier';

        return DecoratedBox(
          decoration: BoxDecoration(
            color: _gold.withValues(alpha: 0.10),
            border: Border.all(color: _gold.withValues(alpha: 0.40)),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isPro ? Icons.star_rounded : Icons.auto_awesome_rounded,
                  color: _gold,
                  size: 15,
                ),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: const TextStyle(
                    color: _gold,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _progressHero({
    required double progress,
    required int completed,
    required int total,
    required bool syncing,
    required bool fromCache,
  }) {
    final allDone = completed == total;
    const ringSize = 108.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF513978), Color(0xFF33234F), Color(0xFF251A38)],
        ),
        border: Border.all(color: const Color(0xFF6B5192)),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.24),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Today’s progress',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text.rich(
                      TextSpan(
                        style: const TextStyle(color: _ink),
                        children: [
                          TextSpan(
                            text: '$completed',
                            style: const TextStyle(
                              fontSize: 35,
                              fontWeight: FontWeight.w800,
                              height: 1.0,
                            ),
                          ),
                          TextSpan(
                            text: ' / $total',
                            style: const TextStyle(
                              fontSize: 18,
                              color: _muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Steps completed',
                      style: TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: ringSize,
                width: ringSize,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 450),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: value,
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                            valueColor:
                                const AlwaysStoppedAnimation<Color>(_gold),
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.12),
                          ),
                        ),
                        Text(
                          '${(value * 100).round()}%',
                          style: const TextStyle(
                            color: _gold,
                            fontSize: 25,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          if (allDone) ...[
            const SizedBox(height: 14),
            const Row(
              children: [
                Icon(Icons.check_circle_rounded, color: _gold, size: 17),
                SizedBox(width: 7),
                Expanded(
                  child: Text(
                    'Daily glow goal complete!',
                    style: TextStyle(color: _gold, fontSize: 13),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 18),
          Divider(color: Colors.white.withValues(alpha: 0.12), height: 1),
          const SizedBox(height: 14),
          buildGlowStreak(),
          const SizedBox(height: 9),
          Row(
            children: [
              Icon(
                syncing || fromCache
                    ? Icons.cloud_upload_outlined
                    : Icons.cloud_done_outlined,
                color: syncing || fromCache ? _gold : const Color(0xFF9BE7C5),
                size: 15,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  syncing
                      ? 'Waiting to sync…'
                      : fromCache
                          ? 'Showing cached data'
                          : 'Synced to Firebase',
                  style: TextStyle(
                    color: syncing || fromCache
                        ? _gold
                        : const Color(0xFF9BE7C5),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _routineSegment({
    required bool morning,
    required IconData icon,
    required String title,
  }) {
    final selected = isAM == morning;

    return Expanded(
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? _gold : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          child: InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: () {
              if (isAM != morning) {
                setState(() => isAM = morning);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 12,
                horizontal: 5,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 18,
                    color: selected ? _background : _muted,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      title,
                      style: TextStyle(
                        color: selected ? _background : _ink,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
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

  IconData _routineIcon(String routine) {
    switch (routine) {
      case 'Gentle Cleanser':
        return Icons.water_drop_outlined;
      case 'Hydrating Toner':
        return Icons.opacity;
      case 'Moisturizer':
        return Icons.spa_outlined;
      case 'Sunscreen':
        return Icons.wb_sunny_outlined;
      default:
        return Icons.check_circle_outline;
    }
  }

  Widget _routineList(List<String> routines, List<bool> checked) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (int index = 0; index < routines.length; index++) ...[
            if (index > 0)
              const Divider(
                height: 1,
                thickness: 1,
                indent: 66,
                endIndent: 18,
                color: Color(0xFF3B2D50),
              ),
            CheckboxListTile(
              key: ValueKey('${isAM ? 'am' : 'pm'}_$index'),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 3,
              ),
              value: checked[index],
              activeColor: _gold,
              checkColor: _background,
              checkboxShape: const CircleBorder(),
              side: const BorderSide(color: _muted, width: 1.5),
              controlAffinity: ListTileControlAffinity.trailing,
              secondary: Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: const Color(0xFF3C2D56),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  _routineIcon(routines[index]),
                  size: 21,
                  color: const Color(0xFFE2D3FF),
                ),
              ),
              title: Text(
                routines[index],
                style: TextStyle(
                  color: checked[index] ? _muted : _ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  decoration: checked[index] ? TextDecoration.lineThrough : null,
                  decorationColor: _muted,
                ),
              ),
              onChanged: (value) {
                final field = '${isAM ? 'am' : 'pm'}_$index';
                saveRoutine(field, value ?? false);
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _shelfShortcut() {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: widget.onViewShelf,
        contentPadding: const EdgeInsets.symmetric(horizontal: 17, vertical: 7),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: const Color(0xFF3C2D56),
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.shelves,
            color: Color(0xFFE2D3FF),
            size: 24,
          ),
        ),
        title: const Text(
          'My shelf',
          style: TextStyle(
            color: _ink,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: const Text(
          'Manage your skincare products',
          style: TextStyle(color: _muted, fontSize: 12),
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: _muted),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null || _routineStream == null) {
      return const Material(
        color: _background,
        child: Center(
          child: Text(
            'Please sign in to view your routine.',
            style: TextStyle(color: _ink),
          ),
        ),
      );
    }

    return Material(
      color: _background,
      child: SafeArea(
        bottom: false,
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          key: ValueKey(_activePath),
          stream: _routineStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Unable to load routine.',
                      style: TextStyle(color: _ink),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => loadRoutine(force: true),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: _gold),
              );
            }

            final data = snapshot.data?.data() ?? <String, dynamic>{};
            final syncing = snapshot.data?.metadata.hasPendingWrites ?? false;
            final fromCache = snapshot.data?.metadata.isFromCache ?? false;

            final amChecked = List.generate(
              amRoutine.length,
              (index) => data['am_$index'] == true,
            );
            final pmChecked = List.generate(
              pmRoutine.length,
              (index) => data['pm_$index'] == true,
            );

            final completedTasks =
                amChecked.where((item) => item).length +
                pmChecked.where((item) => item).length;
            final totalTasks = amRoutine.length + pmRoutine.length;
            final progress = completedTasks / totalTasks;

            final displayName = user.displayName?.trim() ?? '';
            final name = displayName.isEmpty
                ? 'there'
                : displayName.split(RegExp(r'\s+')).first;
            final date = MaterialLocalizations.of(context)
                .formatFullDate(DateTime.now());

            final routines = isAM ? amRoutine : pmRoutine;
            final checked = isAM ? amChecked : pmChecked;
            final sessionCompleted = checked.where((item) => item).length;

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            date,
                            style: const TextStyle(color: _muted, fontSize: 12),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Hi, $name!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: _ink,
                              fontSize: 27,
                              letterSpacing: -0.9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _membershipBadge(),
                  ],
                ),
                const SizedBox(height: 20),
                _progressHero(
                  progress: progress,
                  completed: completedTasks,
                  total: totalTasks,
                  syncing: syncing,
                  fromCache: fromCache,
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Your routine',
                        style: TextStyle(
                          color: _ink,
                          fontSize: 22,
                          letterSpacing: -0.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '$sessionCompleted of ${routines.length} done',
                      style: const TextStyle(color: _muted, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(34),
                  ),
                  child: Row(
                    children: [
                      _routineSegment(
                        morning: true,
                        icon: Icons.wb_sunny_outlined,
                        title: 'Morning',
                      ),
                      _routineSegment(
                        morning: false,
                        icon: Icons.nightlight_round,
                        title: 'Night',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                _routineList(routines, checked),
                const SizedBox(height: 25),
                _shelfShortcut(),
                VanityExpiryNotice(onViewShelf: widget.onViewShelf),
              ],
            );
          },
        ),
      ),
    );
  }
}
