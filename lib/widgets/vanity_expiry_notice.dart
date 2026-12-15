import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../provider/vanity_shelf_provider.dart';

class VanityExpiryNotice extends StatelessWidget {
  const VanityExpiryNotice({super.key, required this.onViewShelf});

  final VoidCallback onViewShelf;

  @override
  Widget build(BuildContext context) {
    final alerts = context.watch<VanityShelfProvider>().expiryAlerts;
    if (alerts.isEmpty) return const SizedBox.shrink();
    final first = alerts.first;
    final now = DateTime.now();
    final others = alerts.length - 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        tileColor: const Color(0xFFFFECCC),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        leading: const Icon(Icons.warning_amber_rounded),
        title: Text(
          first.daysLeft(now) < 0 ? 'Product expired' : 'Expiring soon',
        ),
        subtitle: Text(
          '${first.name} · ${first.status(now)}${others > 0 ? ' • +$others more' : ''}',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onViewShelf,
      ),
    );
  }
}
