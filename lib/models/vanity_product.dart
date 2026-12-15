const productTypes = [
  'Face Mist',
  'Cleanser',
  'Toner',
  'Essence',
  'Serum',
  'Moisturizer',
  'Treatment',
  'Sunscreen',
  'Micellar Water',
  'Cleansing Oil',
  'Cleansing Milk',
  'Cleansing Balm',
  'Other',
];

class VanityProduct {
  const VanityProduct({
    this.id = '',
    required this.name,
    required this.type,
    required this.opened,
    required this.paoMonths,
    this.printedExpiry,
    this.isDeleted = false,
  });

  factory VanityProduct.fromFirestore(String id, Map<String, dynamic> data) {
    return VanityProduct(
      id: id,
      name: data['name'] as String,
      type: data['type'] as String,
      opened: DateTime.parse(data['opened'] as String),
      paoMonths: data['paoMonths'] as int,
      printedExpiry: switch (data['printedExpiry']) {
        final String value => DateTime.parse(value),
        _ => null,
      },
      isDeleted: data['isDeleted'] == true,
    );
  }

  static const warningDays = 3;

  final String id;
  final String name;
  final String type;
  final DateTime opened;
  final int paoMonths;
  final DateTime? printedExpiry;
  final bool isDeleted;

  DateTime get expiry {
    final month = DateTime(opened.year, opened.month + paoMonths);
    final lastDay = DateTime(month.year, month.month + 1, 0).day;
    final day = opened.day > lastDay ? lastDay : opened.day;
    final paoExpiry = DateTime(month.year, month.month, day);
    final printed = printedExpiry;
    return printed != null && printed.isBefore(paoExpiry) ? printed : paoExpiry;
  }

  int daysLeft(DateTime today) {
    final end = expiry;
    return DateTime.utc(
      end.year,
      end.month,
      end.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
  }

  String status(DateTime today) => switch (daysLeft(today)) {
    < 0 => 'Expired',
    0 => 'Expires today',
    1 => '1 day left',
    final days => '$days days left',
  };

  Map<String, Object?> toFirestore() => {
    'name': name,
    'type': type,
    'opened': opened.toIso8601String().split('T').first,
    'paoMonths': paoMonths,
    'printedExpiry': printedExpiry?.toIso8601String().split('T').first,
    'isDeleted': isDeleted,
  };
}
