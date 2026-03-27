class Player {
  final int? playerId;
  final String playerName;
  final String username;
  final String password;
  final DateTime? createdAt;
  final int? catchCount;

  Player({
    this.playerId,
    required this.playerName,
    required this.username,
    required this.password,
    this.createdAt,
    this.catchCount,
  });

  factory Player.fromJson(Map<String, dynamic> json) => Player(
        playerId: json['player_id'],
        playerName: json['player_name'] ?? '',
        username: json['username'] ?? '',
        password: json['password'] ?? '',
        createdAt: json['created_at'] != null
            ? DateTime.tryParse(json['created_at'])
            : null,
        catchCount: json['catch_count'],
      );

  Map<String, dynamic> toJson() => {
        'player_name': playerName,
        'username': username,
        'password': password,
      };
}

class Monster {
  final int? monsterId;
  final String monsterName;
  final String monsterType;
  final double spawnLatitude;
  final double spawnLongitude;
  final double spawnRadiusMeters;
  final String? pictureUrl;

  Monster({
    this.monsterId,
    required this.monsterName,
    required this.monsterType,
    required this.spawnLatitude,
    required this.spawnLongitude,
    this.spawnRadiusMeters = 100.0,
    this.pictureUrl,
  });

  factory Monster.fromJson(Map<String, dynamic> json) => Monster(
        monsterId: json['monster_id'],
        monsterName: json['monster_name'] ?? '',
        monsterType: json['monster_type'] ?? '',
        spawnLatitude: double.tryParse('${json['spawn_latitude']}') ?? 0.0,
        spawnLongitude: double.tryParse('${json['spawn_longitude']}') ?? 0.0,
        spawnRadiusMeters:
            double.tryParse('${json['spawn_radius_meters']}') ?? 100.0,
        pictureUrl: json['picture_url'],
      );

  Map<String, dynamic> toJson() => {
        'monster_name': monsterName,
        'monster_type': monsterType,
        'spawn_latitude': spawnLatitude,
        'spawn_longitude': spawnLongitude,
        'spawn_radius_meters': spawnRadiusMeters,
        if (pictureUrl != null) 'picture_url': pictureUrl,
      };
}

class LeaderboardEntry {
  final int rank;
  final String username;
  final int catchCount;

  LeaderboardEntry({
    required this.rank,
    required this.username,
    required this.catchCount,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) =>
      LeaderboardEntry(
        rank: json['rank'] ?? 0,
        username: json['username'] ?? '',
        catchCount: json['catch_count'] ?? 0,
      );
}

class EC2Instance {
  final String name;
  final String instanceId;
  final String instanceType;
  final String region;
  final String state; // 'running' | 'stopped'
  final String publicIp;

  EC2Instance({
    required this.name,
    required this.instanceId,
    required this.instanceType,
    required this.region,
    required this.state,
    required this.publicIp,
  });

  factory EC2Instance.fromJson(Map<String, dynamic> json) => EC2Instance(
        name: json['name'] ?? '',
        instanceId: json['instance_id'] ?? '',
        instanceType: json['instance_type'] ?? '',
        region: json['region'] ?? '',
        state: json['state'] ?? 'stopped',
        publicIp: json['public_ip'] ?? '',
      );

  bool get isRunning => state == 'running';
}
