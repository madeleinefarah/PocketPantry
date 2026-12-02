/// The exam's three rules are calculated from the student's ID.
enum ExtraField { price, storageLocation, quantityAndUnit }

enum ExpiryStatus { expired, soon, ok }

/// My student ID (Madeleine Farah).
const studentId = '202300724';

class PantryRules {
  final int soonThreshold;
  final bool sortByExpiry;
  final ExtraField extraField;

  const PantryRules({
    required this.soonThreshold,
    required this.sortByExpiry,
    required this.extraField,
  });

  /// My rules for ID 202300724:
  /// A. last digit 4 -> Soon threshold 6 days
  /// B. second-to-last digit 2 (even) -> sort by expiry date
  /// C. digit sum 20, 20 % 3 = 2 -> Quantity and unit
  static final PantryRules mine = PantryRules.fromStudentId(studentId);

  factory PantryRules.fromStudentId(String studentId) {
    if (!RegExp(r'^\d{2,}$').hasMatch(studentId)) {
      throw const FormatException('Enter a valid numeric student ID.');
    }
    final digits = studentId.split('').map(int.parse).toList();
    final sum = digits.fold(0, (total, digit) => total + digit);
    return PantryRules(
      soonThreshold: 2 + digits.last % 5,
      sortByExpiry: digits[digits.length - 2].isEven,
      extraField: ExtraField.values[sum % 3],
    );
  }
}

// Use UTC calendar dates to avoid a 23- or 25-hour daylight-saving day.
int daysLeft(DateTime expiry, DateTime today) {
  final expiryDay = DateTime.utc(expiry.year, expiry.month, expiry.day);
  final currentDay = DateTime.utc(today.year, today.month, today.day);
  return expiryDay.difference(currentDay).inDays;
}

ExpiryStatus expiryStatus(int days, int threshold) {
  if (days < 0) return ExpiryStatus.expired;
  if (days <= threshold) return ExpiryStatus.soon;
  return ExpiryStatus.ok;
}

String remainingDaysText(int days) {
  if (days == 0) return 'today';
  final unit = days.abs() == 1 ? 'day' : 'days';
  return days < 0 ? '${days.abs()} $unit ago' : 'in $days $unit';
}
