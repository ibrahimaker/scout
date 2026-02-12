class Club {
  final String id;
  final String name;
  final String country;
  final String continent;
  final String league;
  final int reputation;
  final double budget;

  Club({
    required this.id,
    required this.name,
    required this.country,
    required this.continent,
    required this.league,
    required this.reputation,
    required this.budget,
  });

  String get budgetFormatted {
    if (budget >= 1000000) {
      return '€${(budget / 1000000).toStringAsFixed(1)}M';
    } else if (budget >= 1000) {
      return '€${(budget / 1000).toStringAsFixed(0)}K';
    }
    return '€${budget.toStringAsFixed(0)}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'country': country,
        'continent': continent,
        'league': league,
        'reputation': reputation,
        'budget': budget,
      };

  factory Club.fromJson(Map<String, dynamic> json) => Club(
        id: json['id'],
        name: json['name'],
        country: json['country'],
        continent: json['continent'],
        league: json['league'],
        reputation: json['reputation'],
        budget: (json['budget'] as num).toDouble(),
      );
}
