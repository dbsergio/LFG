class MatchModel {
  final String? id;
  final String creatorId;
  final String game;
  final String description;
  final List<String> tags;
  final int currentPlayers;
  final int maxPlayers;
  final bool active;

  MatchModel({
    this.id,
    required this.creatorId,
    required this.game,
    required this.description,
    required this.tags,
    required this.currentPlayers,
    required this.maxPlayers,
    required this.active,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id: json['id'],
      creatorId: json['creatorId'] ?? '',
      game: json['game'] ?? '',
      description: json['description'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      currentPlayers: json['currentPlayers'] ?? 0,
      maxPlayers: json['maxPlayers'] ?? 0,
      active: json['active'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'creatorId': creatorId,
      'game': game,
      'description': description,
      'tags': tags,
      'currentPlayers': currentPlayers,
      'maxPlayers': maxPlayers,
      'active': active,
    };
  }
}
