class Employee {
  const Employee({
    required this.id,
    required this.name,
    required this.email,
    required this.department,
    required this.designation,
    required this.joinedAt,
    required this.isActive,
    required this.yearsOfService,
    required this.isHighlighted,
  });

  final int id;
  final String name;
  final String email;
  final String department;
  final String designation;
  final DateTime joinedAt;
  final bool isActive;
  final double yearsOfService;
  final bool isHighlighted;

  /// Returns true iff [isActive] is true AND [joinedAt] is strictly more
  /// than 5 calendar years before [asOf] (defaults to today).
  static bool computeIsHighlighted(
    DateTime joinedAt,
    bool isActive, {
    DateTime? asOf,
  }) {
    if (!isActive) return false;

    final now = asOf ?? DateTime.now();
    final referenceDate = DateTime(now.year, now.month, now.day);
    final joinDate = DateTime(joinedAt.year, joinedAt.month, joinedAt.day);
    final fiveYearAnniversary = DateTime(
      joinDate.year + 5,
      joinDate.month,
      joinDate.day,
    );

    return fiveYearAnniversary.isBefore(referenceDate);
  }

  /// Computes elapsed years of service rounded to 1 decimal place.
  static double computeYearsOfService(DateTime joinedAt, {DateTime? asOf}) {
    final now = asOf ?? DateTime.now();
    final referenceDate = DateTime(now.year, now.month, now.day);
    final joinDate = DateTime(joinedAt.year, joinedAt.month, joinedAt.day);

    if (joinDate.isAfter(referenceDate)) return 0.0;

    final days = referenceDate.difference(joinDate).inDays;
    return double.parse((days / 365.25).toStringAsFixed(1));
  }

  factory Employee.fromJson(Map<String, dynamic> json) {
    final joinedAt = DateTime.parse(json['joined_at'] as String);
    final isActive = json['is_active'] as bool;

    return Employee(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      department: json['department'] as String,
      designation: json['designation'] as String,
      joinedAt: joinedAt,
      isActive: isActive,
      yearsOfService: json['years_of_service'] != null
          ? (json['years_of_service'] as num).toDouble()
          : computeYearsOfService(joinedAt),
      isHighlighted: json['is_highlighted'] != null
          ? json['is_highlighted'] as bool
          : computeIsHighlighted(joinedAt, isActive),
    );
  }

  String get formattedJoinDate {
    final y = joinedAt.year.toString().padLeft(4, '0');
    final m = joinedAt.month.toString().padLeft(2, '0');
    final d = joinedAt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
