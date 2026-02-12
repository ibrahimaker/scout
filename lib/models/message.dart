enum MessageType { offer, negotiation, info, contractOffer, rejection, acceptance }

class GameMessage {
  final String id;
  final String from;
  final String subject;
  final String body;
  final MessageType type;
  final int weekReceived;
  bool isRead;
  String? relatedPlayerId;
  String? relatedClubId;
  double? offerAmount;
  bool? requiresAction;

  GameMessage({
    required this.id,
    required this.from,
    required this.subject,
    required this.body,
    required this.type,
    required this.weekReceived,
    this.isRead = false,
    this.relatedPlayerId,
    this.relatedClubId,
    this.offerAmount,
    this.requiresAction,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'from': from,
        'subject': subject,
        'body': body,
        'type': type.index,
        'weekReceived': weekReceived,
        'isRead': isRead,
        'relatedPlayerId': relatedPlayerId,
        'relatedClubId': relatedClubId,
        'offerAmount': offerAmount,
        'requiresAction': requiresAction,
      };

  factory GameMessage.fromJson(Map<String, dynamic> json) => GameMessage(
        id: json['id'],
        from: json['from'],
        subject: json['subject'],
        body: json['body'],
        type: MessageType.values[json['type']],
        weekReceived: json['weekReceived'],
        isRead: json['isRead'] ?? false,
        relatedPlayerId: json['relatedPlayerId'],
        relatedClubId: json['relatedClubId'],
        offerAmount: json['offerAmount'] != null
            ? (json['offerAmount'] as num).toDouble()
            : null,
        requiresAction: json['requiresAction'],
      );
}
