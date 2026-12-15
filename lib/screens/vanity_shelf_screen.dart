import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/vanity_product.dart';
import '../provider/vanity_shelf_provider.dart';

const _plum = Color(0xFF3B2465);
const _background = Color(0xFFF6F1FA);

class VanityShelfScreen extends StatelessWidget {
  const VanityShelfScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final shelf = context.watch<VanityShelfProvider>();
    final products = shelf.active;
    return ColoredBox(
      color: _background,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'My Vanity (${products.length})',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                FilledButton.icon(
                  onPressed:
                      shelf.canUseShelf && !shelf.loading && shelf.error == null
                      ? () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const _AddProductScreen(),
                          ),
                        )
                      : null,
                  icon: const Icon(Icons.add),
                  label: const Text('Add'),
                ),
              ],
            ),
            TextButton.icon(
              onPressed: shelf.canUseShelf
                  ? () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const _RecentlyDeletedScreen(),
                      ),
                    )
                  : null,
              icon: const Icon(Icons.restore_from_trash_outlined),
              label: const Text('Recently Deleted'),
            ),
            Expanded(
              child: switch ((
                shelf.loading,
                shelf.error,
                shelf.canUseShelf,
                products.isEmpty,
              )) {
                (true, _, _, _) => const Center(
                  child: CircularProgressIndicator(),
                ),
                (_, final String error, _, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(error, textAlign: TextAlign.center),
                      TextButton(
                        onPressed: shelf.retry,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
                (_, _, false, _) => const Center(
                  child: Text('Sign in to use your Vanity Shelf.'),
                ),
                (_, _, _, true) => const Center(
                  child: Text('Add your first skincare product.'),
                ),
                _ => LayoutBuilder(
                  builder: (context, constraints) => GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: constraints.maxWidth < 300 ? 1 : 2,
                      mainAxisExtent:
                          230 +
                          95 *
                              (MediaQuery.textScalerOf(context).scale(1) - 1)
                                  .clamp(0.0, 2.0)
                                  .toDouble(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                    ),
                    itemCount: products.length,
                    itemBuilder: (context, index) =>
                        _ProductCard(product: products[index]),
                  ),
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final VanityProduct product;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = product.daysLeft(now);
    final statusColor = days < 0
        ? Colors.red.shade900
        : days <= VanityProduct.warningDays
        ? Colors.orange.shade900
        : Colors.green.shade900;
    final expiry = MaterialLocalizations.of(context)
        .formatCompactDate(product.expiry);
    return Card(
      color: days < 0 ? const Color(0xFFFFEBEE) : Colors.white,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 10),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: PopupMenuButton(
                tooltip: 'Product options',
                onSelected: (_) => _changeDeletedStatus(context, product, true),
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Move to Recently Deleted'),
                  ),
                ],
              ),
            ),
            _ProductThumbnail(type: product.type),
            const SizedBox(height: 8),
            Text(
              product.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text(product.type, maxLines: 1, overflow: TextOverflow.ellipsis),
            const Spacer(),
            Text('Expires $expiry', textAlign: TextAlign.center),
            Text(
              product.status(now),
              style: TextStyle(color: statusColor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductThumbnail extends StatelessWidget {
  const _ProductThumbnail({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (type) {
      'Serum' || 'Treatment' => (Icons.colorize, Colors.deepOrange.shade800),
      'Toner' ||
      'Essence' ||
      'Micellar Water' => (Icons.water_drop_outlined, Colors.blue.shade800),
      'Face Mist' => (Icons.air, Colors.lightBlue.shade900),
      'Sunscreen' => (Icons.wb_sunny_outlined, Colors.orange.shade900),
      'Moisturizer' ||
      'Cleansing Balm' ||
      'Cleansing Milk' => (Icons.face_retouching_natural, Colors.pink.shade700),
      'Cleanser' ||
      'Cleansing Oil' => (Icons.soap_outlined, Colors.teal.shade800),
      _ => (Icons.spa_outlined, _plum),
    };
    return CircleAvatar(
      radius: 25,
      backgroundColor: color.withValues(alpha: 0.12),
      child: Icon(icon, color: color),
    );
  }
}

class _AddProductScreen extends StatefulWidget {
  const _AddProductScreen();

  @override
  State<_AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<_AddProductScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _pao = TextEditingController();
  String? _type;
  DateTime? _opened;
  DateTime? _printed;
  bool _saving = false;

  VanityProduct? get _draft {
    final type = _type;
    final opened = _opened;
    final months = int.tryParse(_pao.text.trim());
    if (type == null ||
        opened == null ||
        months == null ||
        months < 1 ||
        months > 120)
      return null;
    return VanityProduct(
      name: _name.text.trim(),
      type: type,
      opened: opened,
      paoMonths: months,
      printedExpiry: _printed,
    );
  }

  Future<void> _selectDate({required bool printed}) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final date = await showDatePicker(
      context: context,
      initialDate: (printed ? _printed : _opened) ?? today,
      firstDate: DateTime(1900),
      lastDate: printed ? DateTime(today.year + 20, 12, 31) : today,
    );
    if (date == null || !mounted) return;
    setState(() {
      if (printed) {
        _printed = date;
      } else {
        _opened = date;
      }
    });
  }

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) return;
    final draft = _draft!;
    setState(() => _saving = true);
    try {
      await context.read<VanityShelfProvider>().add(draft);
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save the product. Check your connection or Firestore access.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _pao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft;
    final dates = MaterialLocalizations.of(context);
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(title: const Text('Add product')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                initialValue: _type,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Product Type'),
                items: [
                  for (final type in productTypes)
                    DropdownMenuItem(value: type, child: Text(type)),
                ],
                onChanged: _saving
                    ? null
                    : (type) => setState(() => _type = type),
                validator: (type) =>
                    type == null ? 'Select a product type.' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                enabled: !_saving,
                textCapitalization: TextCapitalization.words,
                maxLength: 120,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  hintText: 'SKIN1004 100ml Ampoule',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter the product name.'
                    : null,
              ),
              FormField<DateTime>(
                validator: (_) =>
                    _opened == null ? 'Select the opening date.' : null,
                builder: (field) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Date Opened'),
                  subtitle: Text(
                    field.errorText ??
                        (_opened == null
                            ? 'Select a date'
                            : dates.formatMediumDate(_opened!)),
                    style: field.hasError
                        ? TextStyle(color: Theme.of(context).colorScheme.error)
                        : null,
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: _saving ? null : () => _selectDate(printed: false),
                ),
              ),
              TextFormField(
                controller: _pao,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'PAO (months)',
                  hintText: '6',
                  helperText: 'Use the number on the open-jar symbol.',
                ),
                validator: (value) {
                  final months = int.tryParse(value?.trim() ?? '');
                  return months == null || months < 1 || months > 120
                      ? 'Enter a whole number from 1 to 120.'
                      : null;
                },
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Printed expiry date (optional)'),
                subtitle: Text(
                  _printed == null
                      ? 'Select a date'
                      : dates.formatMediumDate(_printed!),
                ),
                trailing: _printed == null
                    ? const Icon(Icons.calendar_today)
                    : IconButton(
                        tooltip: 'Clear printed expiry date',
                        onPressed: _saving
                            ? null
                            : () => setState(() => _printed = null),
                        icon: const Icon(Icons.clear),
                      ),
                onTap: _saving ? null : () => _selectDate(printed: true),
              ),
              if (draft != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    'Tracked expiry: ${dates.formatMediumDate(draft.expiry)}',
                    style: const TextStyle(
                      color: _plum,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Save product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentlyDeletedScreen extends StatelessWidget {
  const _RecentlyDeletedScreen();

  @override
  Widget build(BuildContext context) {
    final deleted = context.watch<VanityShelfProvider>().deleted;
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(title: const Text('Recently Deleted')),
      body: deleted.isEmpty
          ? const Center(child: Text('No deleted products.'))
          : ListView.builder(
              itemCount: deleted.length,
              itemBuilder: (context, index) {
                final product = deleted[index];
                return ListTile(
                  leading: _ProductThumbnail(type: product.type),
                  title: Text(product.name),
                  subtitle: Text(product.type),
                  trailing: TextButton(
                    onPressed: () =>
                        _changeDeletedStatus(context, product, false),
                    child: const Text('Restore'),
                  ),
                );
              },
            ),
    );
  }
}

Future<void> _changeDeletedStatus(
  BuildContext context,
  VanityProduct product,
  bool deleted,
) async {
  try {
    await context.read<VanityShelfProvider>().setDeleted(product, deleted);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted ? 'Moved to Recently Deleted.' : 'Restored to your Shelf.',
        ),
      ),
    );
  } catch (_) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not update this product.')),
    );
  }
}
