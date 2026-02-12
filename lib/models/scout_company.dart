class ScoutCompany {
  String name;
  double budget;
  int reputation;
  int level;
  List<String> signedPlayerIds;
  int weekNumber;

  ScoutCompany({
    required this.name,
    required this.budget,
    this.reputation = 10,
    required this.level,
    List<String>? signedPlayerIds,
    this.weekNumber = 1,
  }) : signedPlayerIds = signedPlayerIds ?? [];

  String get budgetFormatted {
    if (budget >= 1000000) {
      return '€${(budget / 1000000).toStringAsFixed(2)}M';
    } else if (budget >= 1000) {
      return '€${(budget / 1000).toStringAsFixed(0)}K';
    }
    return '€${budget.toStringAsFixed(0)}';
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'budget': budget,
        'reputation': reputation,
        'level': level,
        'signedPlayerIds': signedPlayerIds,
        'weekNumber': weekNumber,
      };

  factory ScoutCompany.fromJson(Map<String, dynamic> json) => ScoutCompany(
        name: json['name'],
        budget: (json['budget'] as num).toDouble(),
        reputation: json['reputation'] ?? 10,
        level: json['level'],
        signedPlayerIds: List<String>.from(json['signedPlayerIds'] ?? []),
        weekNumber: json['weekNumber'] ?? 1,
      );
}
