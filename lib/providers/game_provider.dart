import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/player.dart';
import '../models/club.dart';
import '../models/scout_company.dart';
import '../models/message.dart';
import '../data/game_data.dart';

class GameProvider extends ChangeNotifier {
  ScoutCompany? _company;
  List<Club> _clubs = [];
  List<Player> _players = [];
  List<GameMessage> _messages = [];
  final Random _random = Random();
  bool _isInitialized = false;

  ScoutCompany? get company => _company;
  List<Club> get clubs => _clubs;
  List<Player> get players => _players;
  List<GameMessage> get messages => _messages;
  bool get isInitialized => _isInitialized;

  List<GameMessage> get unreadMessages =>
      _messages.where((m) => !m.isRead).toList();

  List<Player> get myPlayers =>
      _players.where((p) => p.isSignedToScout).toList();

  void startNewGame(String companyName, int level) {
    double startBudget;
    int startReputation;

    switch (level) {
      case 1: // Easy
        startBudget = 5000000;
        startReputation = 30;
        break;
      case 2: // Medium
        startBudget = 2000000;
        startReputation = 15;
        break;
      case 3: // Hard
        startBudget = 500000;
        startReputation = 5;
        break;
      default:
        startBudget = 2000000;
        startReputation = 15;
    }

    _company = ScoutCompany(
      name: companyName,
      budget: startBudget,
      reputation: startReputation,
      level: level,
    );

    final gameData = GameData();
    _clubs = gameData.generateClubs();
    _players = gameData.generatePlayers();
    _messages = [];

    _addWelcomeMessage();
    _isInitialized = true;
    notifyListeners();
  }

  void _addWelcomeMessage() {
    _messages.add(GameMessage(
      id: 'msg_welcome',
      from: 'Scout Association',
      subject: 'Welcome to the scouting world!',
      body:
          'Congratulations on founding ${_company!.name}! You are now an official football scout agency. '
          'Start by exploring clubs around the world and discovering young talents. '
          'Sign promising players to your agency and sell them to bigger clubs for profit. '
          'Your current budget is ${_company!.budgetFormatted}. Good luck!\n\n'
          'Tips:\n'
          '- Browse clubs to find young talents\n'
          '- Sign players with high potential\n'
          '- Wait for offers from clubs or make your own deals\n'
          '- Build your reputation to attract better deals',
      type: MessageType.info,
      weekReceived: 1,
    ));
  }

  void advanceWeek() {
    if (_company == null) return;
    _company!.weekNumber++;
    _generateRandomEvents();
    notifyListeners();
  }

  void _generateRandomEvents() {
    // Random clubs sending offers for signed players
    for (var player in myPlayers) {
      if (_random.nextDouble() < 0.3) {
        _generateOfferForPlayer(player);
      }
    }

    // Random scouting tips
    if (_random.nextDouble() < 0.2) {
      _generateScoutingTip();
    }

    // Motivation changes
    for (var player in myPlayers) {
      int change = _random.nextInt(11) - 5;
      player.motivation = (player.motivation + change).clamp(10, 100);
    }
  }

  void _generateOfferForPlayer(Player player) {
    final interestedClubs =
        _clubs.where((c) => c.id != player.clubId && c.budget > player.marketValue * 0.5).toList();
    if (interestedClubs.isEmpty) return;

    final club = interestedClubs[_random.nextInt(interestedClubs.length)];
    double offerMultiplier = 0.6 + _random.nextDouble() * 0.8;
    double offerAmount = player.marketValue * offerMultiplier;

    // Better reputation = better offers
    offerAmount *= (1 + (_company!.reputation / 200));

    _messages.add(GameMessage(
      id: 'msg_${_company!.weekNumber}_${_random.nextInt(99999)}',
      from: club.name,
      subject: 'Transfer Offer for ${player.name}',
      body:
          '${club.name} is interested in signing ${player.name} from your agency.\n\n'
          'Offered amount: €${_formatMoney(offerAmount)}\n'
          'Player market value: ${player.marketValueFormatted}\n\n'
          'Would you like to accept this offer?',
      type: MessageType.offer,
      weekReceived: _company!.weekNumber,
      relatedPlayerId: player.id,
      relatedClubId: club.id,
      offerAmount: offerAmount,
      requiresAction: true,
    ));
  }

  void _generateScoutingTip() {
    final undiscoveredPlayers =
        _players.where((p) => !p.isDiscovered && p.potential >= 80).toList();
    if (undiscoveredPlayers.isEmpty) return;

    final player =
        undiscoveredPlayers[_random.nextInt(undiscoveredPlayers.length)];
    final club = _clubs.firstWhere((c) => c.id == player.clubId);

    _messages.add(GameMessage(
      id: 'msg_tip_${_company!.weekNumber}_${_random.nextInt(99999)}',
      from: 'Scout Network',
      subject: 'Talent Spotted: ${player.nationality} wonderkid',
      body:
          'Our network has spotted a promising young player at ${club.name} in ${club.country}.\n\n'
          'Position: ${player.positionString}\n'
          'Age: ${player.age}\n'
          'The player shows exceptional potential. Consider scouting ${club.name}\'s squad.',
      type: MessageType.info,
      weekReceived: _company!.weekNumber,
      relatedClubId: club.id,
    ));
  }

  bool signPlayer(Player player) {
    if (_company == null) return false;

    double signingCost = player.marketValue * 0.1;
    if (_company!.budget < signingCost) return false;

    player.isSignedToScout = true;
    player.isDiscovered = true;
    player.scoutCompanyId = _company!.name;
    _company!.budget -= signingCost;
    _company!.signedPlayerIds.add(player.id);

    _messages.add(GameMessage(
      id: 'msg_sign_${_company!.weekNumber}_${player.id}',
      from: 'Contract Department',
      subject: '${player.name} signed!',
      body:
          '${player.name} has been signed to ${_company!.name}.\n'
          'Signing cost: €${_formatMoney(signingCost)}\n'
          'Remaining budget: ${_company!.budgetFormatted}',
      type: MessageType.info,
      weekReceived: _company!.weekNumber,
      relatedPlayerId: player.id,
    ));

    notifyListeners();
    return true;
  }

  void discoverPlayer(Player player) {
    player.isDiscovered = true;
    notifyListeners();
  }

  bool acceptOffer(GameMessage message) {
    if (message.relatedPlayerId == null || message.offerAmount == null) {
      return false;
    }

    final player = _players.firstWhere((p) => p.id == message.relatedPlayerId);

    // Commission: agency gets a percentage
    double commission = message.offerAmount! * 0.15;
    _company!.budget += commission;
    _company!.reputation = (_company!.reputation + 2).clamp(0, 100);

    player.isSignedToScout = false;
    player.scoutCompanyId = null;
    _company!.signedPlayerIds.remove(player.id);
    player.clubId; // Player transfers

    message.requiresAction = false;
    message.isRead = true;

    _messages.add(GameMessage(
      id: 'msg_sold_${_company!.weekNumber}_${player.id}',
      from: 'Finance Department',
      subject: 'Transfer Complete: ${player.name}',
      body:
          '${player.name} has been transferred to ${message.from}.\n\n'
          'Transfer fee: €${_formatMoney(message.offerAmount!)}\n'
          'Your commission (15%): €${_formatMoney(commission)}\n'
          'New budget: ${_company!.budgetFormatted}\n\n'
          'Your reputation has increased!',
      type: MessageType.acceptance,
      weekReceived: _company!.weekNumber,
      relatedPlayerId: player.id,
    ));

    notifyListeners();
    return true;
  }

  void rejectOffer(GameMessage message) {
    message.requiresAction = false;
    message.isRead = true;

    _messages.add(GameMessage(
      id: 'msg_reject_${_company!.weekNumber}_${message.relatedPlayerId}',
      from: message.from,
      subject: 'Re: Transfer Offer Rejected',
      body: 'We are disappointed that you have rejected our offer. '
          'We may come back with a better offer in the future.',
      type: MessageType.rejection,
      weekReceived: _company!.weekNumber,
      relatedPlayerId: message.relatedPlayerId,
      relatedClubId: message.relatedClubId,
    ));

    notifyListeners();
  }

  bool negotiateOffer(GameMessage message, double counterOffer) {
    if (message.relatedPlayerId == null) return false;

    final player = _players.firstWhere((p) => p.id == message.relatedPlayerId);

    // Club may accept, reject, or counter based on difference
    double originalOffer = message.offerAmount ?? 0;
    double ratio = counterOffer / originalOffer;

    message.requiresAction = false;
    message.isRead = true;

    if (ratio <= 1.2) {
      // Accept if counter is reasonable
      double commission = counterOffer * 0.15;
      _company!.budget += commission;
      _company!.reputation = (_company!.reputation + 2).clamp(0, 100);

      player.isSignedToScout = false;
      player.scoutCompanyId = null;
      _company!.signedPlayerIds.remove(player.id);

      _messages.add(GameMessage(
        id: 'msg_nego_accept_${_company!.weekNumber}_${player.id}',
        from: message.from,
        subject: 'Negotiation Successful: ${player.name}',
        body:
            '${message.from} has accepted your counter offer of €${_formatMoney(counterOffer)}!\n\n'
            'Your commission (15%): €${_formatMoney(commission)}\n'
            'New budget: ${_company!.budgetFormatted}',
        type: MessageType.acceptance,
        weekReceived: _company!.weekNumber,
        relatedPlayerId: player.id,
      ));
    } else if (ratio <= 1.5) {
      // Counter with middle ground
      double newOffer = (counterOffer + originalOffer) / 2;
      _messages.add(GameMessage(
        id: 'msg_nego_counter_${_company!.weekNumber}_${player.id}',
        from: message.from,
        subject: 'Counter Offer for ${player.name}',
        body:
            '${message.from} has made a counter offer of €${_formatMoney(newOffer)} for ${player.name}.\n\n'
            'Would you like to accept?',
        type: MessageType.offer,
        weekReceived: _company!.weekNumber,
        relatedPlayerId: player.id,
        relatedClubId: message.relatedClubId,
        offerAmount: newOffer,
        requiresAction: true,
      ));
    } else {
      // Reject - too expensive
      _messages.add(GameMessage(
        id: 'msg_nego_reject_${_company!.weekNumber}_${player.id}',
        from: message.from,
        subject: 'Negotiation Failed: ${player.name}',
        body:
            '${message.from} has walked away from negotiations for ${player.name}. '
            'Your asking price was too high.',
        type: MessageType.rejection,
        weekReceived: _company!.weekNumber,
        relatedPlayerId: player.id,
      ));
    }

    notifyListeners();
    return true;
  }

  void makeOfferToClub(Player player, Club targetClub, double offerAmount) {
    if (!player.isSignedToScout) return;

    double acceptChance = 0.5;
    if (offerAmount < player.marketValue * 0.8) acceptChance -= 0.3;
    if (offerAmount >= player.marketValue) acceptChance += 0.2;
    if (offerAmount >= player.marketValue * 1.2) acceptChance += 0.2;
    acceptChance *= (_company!.reputation / 50);
    acceptChance = acceptChance.clamp(0.05, 0.95);

    if (_random.nextDouble() < acceptChance) {
      double commission = offerAmount * 0.15;
      _company!.budget += commission;
      _company!.reputation = (_company!.reputation + 1).clamp(0, 100);

      player.isSignedToScout = false;
      player.scoutCompanyId = null;
      _company!.signedPlayerIds.remove(player.id);

      _messages.add(GameMessage(
        id: 'msg_myoffer_accept_${_company!.weekNumber}_${player.id}',
        from: targetClub.name,
        subject: 'Offer Accepted: ${player.name}',
        body:
            '${targetClub.name} has accepted your offer for ${player.name}!\n\n'
            'Transfer fee: €${_formatMoney(offerAmount)}\n'
            'Your commission (15%): €${_formatMoney(commission)}\n'
            'New budget: ${_company!.budgetFormatted}',
        type: MessageType.acceptance,
        weekReceived: _company!.weekNumber,
        relatedPlayerId: player.id,
        relatedClubId: targetClub.id,
      ));
    } else {
      _messages.add(GameMessage(
        id: 'msg_myoffer_reject_${_company!.weekNumber}_${player.id}',
        from: targetClub.name,
        subject: 'Offer Rejected: ${player.name}',
        body:
            '${targetClub.name} has rejected your offer for ${player.name}.\n'
            'They are not interested at this time.',
        type: MessageType.rejection,
        weekReceived: _company!.weekNumber,
        relatedPlayerId: player.id,
        relatedClubId: targetClub.id,
      ));
    }

    notifyListeners();
  }

  void markMessageRead(String messageId) {
    final msg = _messages.firstWhere((m) => m.id == messageId);
    msg.isRead = true;
    notifyListeners();
  }

  List<Club> searchClubs(String query) {
    if (query.isEmpty) return _clubs;
    final lower = query.toLowerCase();
    return _clubs
        .where((c) =>
            c.name.toLowerCase().contains(lower) ||
            c.country.toLowerCase().contains(lower) ||
            c.continent.toLowerCase().contains(lower) ||
            c.league.toLowerCase().contains(lower))
        .toList();
  }

  List<Player> getPlayersForClub(String clubId) {
    return _players.where((p) => p.clubId == clubId).toList();
  }

  List<Player> searchPlayers(String query) {
    if (query.isEmpty) return _players.where((p) => p.isDiscovered).toList();
    final lower = query.toLowerCase();
    return _players
        .where((p) =>
            p.isDiscovered &&
            (p.name.toLowerCase().contains(lower) ||
                p.nationality.toLowerCase().contains(lower) ||
                p.positionString.toLowerCase().contains(lower)))
        .toList();
  }

  List<Player> searchAllPlayers(String query) {
    if (query.isEmpty) return _players.toList();
    final lower = query.toLowerCase();
    return _players
        .where((p) =>
            p.name.toLowerCase().contains(lower) ||
                p.nationality.toLowerCase().contains(lower) ||
                p.positionString.toLowerCase().contains(lower))
        .toList();
  }

  Club getClubById(String id) => _clubs.firstWhere((c) => c.id == id);

  String _formatMoney(double amount) {
    if (amount >= 1000000) {
      return '${(amount / 1000000).toStringAsFixed(2)}M';
    } else if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(0)}K';
    }
    return amount.toStringAsFixed(0);
  }

  // Save/Load
  Map<String, dynamic> toJson() => {
        'company': _company?.toJson(),
        'clubs': _clubs.map((c) => c.toJson()).toList(),
        'players': _players.map((p) => p.toJson()).toList(),
        'messages': _messages.map((m) => m.toJson()).toList(),
        'isInitialized': _isInitialized,
      };

  void loadFromJson(Map<String, dynamic> json) {
    _company = json['company'] != null
        ? ScoutCompany.fromJson(json['company'])
        : null;
    _clubs = (json['clubs'] as List)
        .map((c) => Club.fromJson(c as Map<String, dynamic>))
        .toList();
    _players = (json['players'] as List)
        .map((p) => Player.fromJson(p as Map<String, dynamic>))
        .toList();
    _messages = (json['messages'] as List)
        .map((m) => GameMessage.fromJson(m as Map<String, dynamic>))
        .toList();
    _isInitialized = json['isInitialized'] ?? false;
    notifyListeners();
  }

  String exportSaveData() => jsonEncode(toJson());

  void importSaveData(String data) {
    final json = jsonDecode(data) as Map<String, dynamic>;
    loadFromJson(json);
  }
}
