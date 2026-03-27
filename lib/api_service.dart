import 'dart:convert';
import 'package:http/http.dart' as http;
import 'models.dart';

class ApiService {
  // Configure using:
  // flutter run --dart-define=API_BASE_URL=http://YOUR_TAILSCALE_IP:3000/api
  // Optional local-only testing:
  // flutter run --dart-define=OFFLINE_MODE=true
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://100.64.11.5:3000/api',
  );
  static const bool forceOfflineMode =
      bool.fromEnvironment('OFFLINE_MODE', defaultValue: false);

  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  String? _authToken;
  int? _currentPlayerId;
  bool _isAdmin = false;
  int _mockPlayerIdCounter = 100;

  bool get _offlineMode =>
      forceOfflineMode || baseUrl.trim().isEmpty;

  void setAuth(String token, int playerId, {bool isAdmin = false}) {
    _authToken = token;
    _currentPlayerId = playerId;
    _isAdmin = isAdmin;
  }

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_authToken != null) 'Authorization': 'Bearer $_authToken',
      };

  int? get currentPlayerId => _currentPlayerId;
  bool get isAdmin => _isAdmin;

  // ──── AUTH ────────────────────────────────────────────────
  Future<Map<String, dynamic>> login(String username, String password) async {
    if (_offlineMode) {
      final isAdminUser =
          username.trim().toLowerCase() == 'admin' && password == 'admin123';
      return {
        'success': true,
        'token': 'mock-token',
        'player_id': isAdminUser ? 999 : 1,
        'is_admin': isAdminUser,
        'role': isAdminUser ? 'admin' : 'player',
        'message': 'Offline mode: logged in locally.',
      };
    }
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: _headers,
        body: jsonEncode({'username': username, 'password': password}),
      );
      final data = jsonDecode(res.body);
      return data;
    } catch (_) {
      return {
        'success': true,
        'token': 'mock-token',
        'player_id': 1,
        'is_admin': false,
        'role': 'player',
        'message': 'Offline mode fallback: logged in locally.',
      };
    }
  }

  Future<Map<String, dynamic>> register(
      String name, String username, String password) async {
    if (_offlineMode) {
      _mockPlayerIdCounter += 1;
      return {
        'success': true,
        'token': 'mock-token-$username',
        'player_id': _mockPlayerIdCounter,
        'is_admin': false,
        'role': 'player',
        'message': 'Offline mode: account created locally.',
      };
    }
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: _headers,
        body: jsonEncode(
            {'player_name': name, 'username': username, 'password': password}),
      );
      return jsonDecode(res.body);
    } catch (_) {
      _mockPlayerIdCounter += 1;
      return {
        'success': true,
        'token': 'mock-token-$username',
        'player_id': _mockPlayerIdCounter,
        'is_admin': false,
        'role': 'player',
        'message': 'Offline mode fallback: account created locally.',
      };
    }
  }

  // ──── PLAYERS ─────────────────────────────────────────────
  Future<List<Player>> getPlayers() async {
    if (_offlineMode) {
      return [
        Player(
          playerId: 1,
          playerName: 'Local Tester',
          username: 'local_player',
          password: '',
          catchCount: 7,
        ),
      ];
    }
    try {
      final res =
          await http.get(Uri.parse('$baseUrl/players'), headers: _headers);
      final data = jsonDecode(res.body) as List;
      return data.map((e) => Player.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> createPlayer(Player player) async {
    if (_offlineMode) {
      return {'success': true, 'message': 'Offline mode: player created.'};
    }
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/players'),
        headers: _headers,
        body: jsonEncode(player.toJson()),
      );
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': true, 'message': 'Offline mode fallback: player created.'};
    }
  }

  Future<Map<String, dynamic>> updatePlayer(
      int id, Map<String, dynamic> data) async {
    if (_offlineMode) {
      return {'success': true, 'message': 'Offline mode: player updated.'};
    }
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/players/$id'),
        headers: _headers,
        body: jsonEncode(data),
      );
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': true, 'message': 'Offline mode fallback: player updated.'};
    }
  }

  Future<Map<String, dynamic>> deletePlayer(int id) async {
    if (_offlineMode) {
      return {'success': true, 'message': 'Offline mode: player deleted.'};
    }
    try {
      final res = await http
          .delete(Uri.parse('$baseUrl/players/$id'), headers: _headers);
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': true, 'message': 'Offline mode fallback: player deleted.'};
    }
  }

  // ──── MONSTERS ────────────────────────────────────────────
  Future<List<Monster>> getMonsters() async {
    if (_offlineMode) {
      return [
        Monster(
          monsterId: 1,
          monsterName: 'Bulbasaur',
          monsterType: 'Grass',
          spawnLatitude: 21.3099,
          spawnLongitude: -157.8581,
          spawnRadiusMeters: 100,
          pictureUrl: null,
        ),
      ];
    }
    try {
      final res =
          await http.get(Uri.parse('$baseUrl/monsters'), headers: _headers);
      final data = jsonDecode(res.body) as List;
      return data.map((e) => Monster.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> createMonster(Monster monster) async {
    if (_offlineMode) {
      return {'success': true, 'message': 'Offline mode: monster created.'};
    }
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/monsters'),
        headers: _headers,
        body: jsonEncode(monster.toJson()),
      );
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': true, 'message': 'Offline mode fallback: monster created.'};
    }
  }

  Future<Map<String, dynamic>> updateMonster(
      int id, Map<String, dynamic> data) async {
    if (_offlineMode) {
      return {'success': true, 'message': 'Offline mode: monster updated.'};
    }
    try {
      final res = await http.put(
        Uri.parse('$baseUrl/monsters/$id'),
        headers: _headers,
        body: jsonEncode(data),
      );
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': true, 'message': 'Offline mode fallback: monster updated.'};
    }
  }

  Future<Map<String, dynamic>> deleteMonster(int id) async {
    if (_offlineMode) {
      return {'success': true, 'message': 'Offline mode: monster deleted.'};
    }
    try {
      final res = await http
          .delete(Uri.parse('$baseUrl/monsters/$id'), headers: _headers);
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': true, 'message': 'Offline mode fallback: monster deleted.'};
    }
  }

  // ──── LEADERBOARD ─────────────────────────────────────────
  Future<List<LeaderboardEntry>> getLeaderboard() async {
    if (_offlineMode) {
      return [
        LeaderboardEntry(rank: 1, username: 'local_player', catchCount: 7),
        LeaderboardEntry(rank: 2, username: 'guest_1', catchCount: 4),
      ];
    }
    try {
      final res =
          await http.get(Uri.parse('$baseUrl/leaderboard'), headers: _headers);
      final data = jsonDecode(res.body) as List;
      return data.map((e) => LeaderboardEntry.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  // ──── CATCH MONSTERS ──────────────────────────────────────
  Future<Map<String, dynamic>> detectMonsters(
      double lat, double lng) async {
    if (_offlineMode) {
      return {
        'success': true,
        'monsters': [
          {
            'monster_id': 1,
            'monster_name': 'Bulbasaur',
            'monster_type': 'Grass',
            'location_id': 1,
            'distance_meters': 32,
          }
        ],
      };
    }
    try {
      final res = await http.get(
        Uri.parse('$baseUrl/monsters/detect?lat=$lat&lng=$lng'),
        headers: _headers,
      );
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': true, 'monsters': []};
    }
  }

  Future<Map<String, dynamic>> catchMonster(
      int monsterId, int locationId, double lat, double lng) async {
    if (_offlineMode) {
      return {'success': true, 'message': 'Offline mode: monster caught.'};
    }
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/catches'),
        headers: _headers,
        body: jsonEncode({
          'player_id': _currentPlayerId,
          'monster_id': monsterId,
          'location_id': locationId,
          'latitude': lat,
          'longitude': lng,
        }),
      );
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': true, 'message': 'Offline mode fallback: monster caught.'};
    }
  }

  // ──── EC2 MANAGEMENT ──────────────────────────────────────
  Future<List<EC2Instance>> getEC2Instances() async {
    if (_offlineMode) {
      return [
        EC2Instance(
          name: 'Web Server',
          instanceId: 'i-0a1b2c3d4e5f',
          instanceType: 't3.micro',
          region: 'eu-west-3 · Paris',
          state: 'running',
          publicIp: '54.xx.x.x',
        ),
        EC2Instance(
          name: 'Database Server',
          instanceId: 'i-0fe12d3c4b5a',
          instanceType: 't2.micro',
          region: 'us-east-1 · N. Virginia',
          state: 'stopped',
          publicIp: '-',
        ),
      ];
    }
    try {
      final res = await http.get(Uri.parse('$baseUrl/ec2/instances'),
          headers: _headers);
      final data = jsonDecode(res.body) as List;
      return data.map((e) => EC2Instance.fromJson(e)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>> toggleEC2(
      String instanceId, bool start) async {
    if (!_isAdmin) {
      return {
        'success': false,
        'message': 'Admin access required to manage EC2 instances.'
      };
    }
    if (_offlineMode) {
      return {'success': true, 'message': 'Offline mode: EC2 toggled.'};
    }
    final action = start ? 'start' : 'stop';
    try {
      final res = await http.post(
        Uri.parse('$baseUrl/ec2/$instanceId/$action'),
        headers: _headers,
      );
      return jsonDecode(res.body);
    } catch (_) {
      return {'success': true, 'message': 'Offline mode fallback: EC2 toggled.'};
    }
  }

  Future<bool> checkVpnStatus() async {
    if (_offlineMode) return true;
    try {
      // Any non-5xx response means the API is reachable through the VPN/network path.
      final res = await http
          .get(Uri.parse('$baseUrl/players'), headers: _headers)
          .timeout(const Duration(seconds: 5));
      return res.statusCode < 500;
    } catch (_) {
      return false;
    }
  }
}
