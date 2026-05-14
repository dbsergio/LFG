class MatchModel {
  final String? id;
  final String creatorId;
  final String game;
  final String description;
  final List<String> tags;
  final List<String> participantIds;
  final int maxPlayers;
  final bool active;
  final String status;
  final List<String> votedBy;

  MatchModel({
    this.id,
    required this.creatorId,
    required this.game,
    required this.description,
    required this.tags,
    required this.participantIds,
    required this.maxPlayers,
    required this.active,
    this.status = 'OPEN',
    this.votedBy = const [],
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id: json['id'],
      creatorId: json['creatorId'] ?? '',
      game: json['game'] ?? '',
      description: json['description'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      participantIds: List<String>.from(json['participantIds'] ?? []),
      maxPlayers: json['maxPlayers'] ?? 0,
      active: json['active'] ?? false,
      status: json['status'] ?? 'OPEN',
      votedBy: List<String>.from(json['votedBy'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creatorId': creatorId,
      'game': game,
      'description': description,
      'tags': tags,
      'participantIds': participantIds,
      'maxPlayers': maxPlayers,
      'active': active,
      'status': status,
      'votedBy': votedBy,
    };
  }

  int get currentPlayers => participantIds.length;
}
