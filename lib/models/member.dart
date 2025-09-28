
class Member {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String? photoUrl;
  final DateTime joinDate;
  final String planName;
  final double feeAmount;
  final DateTime dueDate;
  final String? address;
  final DateTime? dateOfBirth;
  final String? emergencyContact;
  final String? gender;
  final String? bloodGroup;

  Member({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.photoUrl,
    required this.joinDate,
    required this.planName,
    required this.feeAmount,
    required this.dueDate,
    this.address,
    this.dateOfBirth,
    this.emergencyContact,
    this.gender,
    this.bloodGroup,
  });

  // Helper method to get initials for avatar
  String get initials => name.isNotEmpty
      ? name.trim().split(' ').map((l) => l[0]).take(2).join().toUpperCase()
      : '';

  // Helper method to format date
  String formattedDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Helper method to format currency
  String formattedCurrency(double amount) {
    return '₹${amount.toStringAsFixed(2)}';
  }

  // Helper method to check if membership is expired
  bool get isExpired => dueDate.isBefore(DateTime.now());

  // Helper method to get days remaining
  int get daysRemaining => dueDate.difference(DateTime.now()).inDays;
}
