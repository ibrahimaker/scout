class PlayerSkills {
  final int pace;
  final int shooting;
  final int passing;
  final int dribbling;
  final int defending;
  final int physical;
  final int goalkeeping;
  final int vision;
  final int crossing;
  final int heading;
  final int stamina;
  final int aggression;
  final int composure;
  final int positioning;
  final int freeKick;

  PlayerSkills({
    required this.pace,
    required this.shooting,
    required this.passing,
    required this.dribbling,
    required this.defending,
    required this.physical,
    required this.goalkeeping,
    required this.vision,
    required this.crossing,
    required this.heading,
    required this.stamina,
    required this.aggression,
    required this.composure,
    required this.positioning,
    required this.freeKick,
  });

  int get overall {
    return ((pace + shooting + passing + dribbling + defending + physical +
                vision + crossing + heading + stamina + composure + positioning) /
            12)
        .round();
  }

  Map<String, int> toMap() => {
        'Pace': pace,
        'Shooting': shooting,
        'Passing': passing,
        'Dribbling': dribbling,
        'Defending': defending,
        'Physical': physical,
        'Goalkeeping': goalkeeping,
        'Vision': vision,
        'Crossing': crossing,
        'Heading': heading,
        'Stamina': stamina,
        'Aggression': aggression,
        'Composure': composure,
        'Positioning': positioning,
        'Free Kick': freeKick,
      };

  Map<String, dynamic> toJson() => {
        'pace': pace,
        'shooting': shooting,
        'passing': passing,
        'dribbling': dribbling,
        'defending': defending,
        'physical': physical,
        'goalkeeping': goalkeeping,
        'vision': vision,
        'crossing': crossing,
        'heading': heading,
        'stamina': stamina,
        'aggression': aggression,
        'composure': composure,
        'positioning': positioning,
        'freeKick': freeKick,
      };

  factory PlayerSkills.fromJson(Map<String, dynamic> json) => PlayerSkills(
        pace: json['pace'],
        shooting: json['shooting'],
        passing: json['passing'],
        dribbling: json['dribbling'],
        defending: json['defending'],
        physical: json['physical'],
        goalkeeping: json['goalkeeping'],
        vision: json['vision'],
        crossing: json['crossing'],
        heading: json['heading'],
        stamina: json['stamina'],
        aggression: json['aggression'],
        composure: json['composure'],
        positioning: json['positioning'],
        freeKick: json['freeKick'],
      );
}

enum Position { GK, CB, LB, RB, CDM, CM, CAM, LW, RW, ST, CF }

class Player {
  final String id;
  final String name;
  final int age;
  final String nationality;
  final String clubId;
  final Position position;
  final PlayerSkills skills;
  final double marketValue;
  int motivation;
  int potential;
  bool isDiscovered;
  bool isSignedToScout;
  String? scoutCompanyId;

  Player({
    required this.id,
    required this.name,
    required this.age,
    required this.nationality,
    required this.clubId,
    required this.position,
    required this.skills,
    required this.marketValue,
    this.motivation = 70,
    required this.potential,
    this.isDiscovered = false,
    this.isSignedToScout = false,
    this.scoutCompanyId,
  });

  String get positionString {
    switch (position) {
      case Position.GK:
        return 'GK';
      case Position.CB:
        return 'CB';
      case Position.LB:
        return 'LB';
      case Position.RB:
        return 'RB';
      case Position.CDM:
        return 'CDM';
      case Position.CM:
        return 'CM';
      case Position.CAM:
        return 'CAM';
      case Position.LW:
        return 'LW';
      case Position.RW:
        return 'RW';
      case Position.ST:
        return 'ST';
      case Position.CF:
        return 'CF';
    }
  }

  String get marketValueFormatted {
    if (marketValue >= 1000000) {
      return '€${(marketValue / 1000000).toStringAsFixed(1)}M';
    } else if (marketValue >= 1000) {
      return '€${(marketValue / 1000).toStringAsFixed(0)}K';
    }
    return '€${marketValue.toStringAsFixed(0)}';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'nationality': nationality,
        'clubId': clubId,
        'position': position.index,
        'skills': skills.toJson(),
        'marketValue': marketValue,
        'motivation': motivation,
        'potential': potential,
        'isDiscovered': isDiscovered,
        'isSignedToScout': isSignedToScout,
        'scoutCompanyId': scoutCompanyId,
      };

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        id: json['id'],
        name: json['name'],
        age: json['age'],
        nationality: json['nationality'],
        clubId: json['clubId'],
        position: Position.values[json['position']],
        skills: PlayerSkills.fromJson(json['skills']),
        marketValue: (json['marketValue'] as num).toDouble(),
        motivation: json['motivation'] ?? 70,
        potential: json['potential'],
        isDiscovered: json['isDiscovered'] ?? false,
        isSignedToScout: json['isSignedToScout'] ?? false,
        scoutCompanyId: json['scoutCompanyId'],
      );
}
