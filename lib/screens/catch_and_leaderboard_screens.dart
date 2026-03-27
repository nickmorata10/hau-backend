import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:torch_light/torch_light.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/responsive_body.dart';
import '../services/api_service.dart';
import '../models/models.dart';

// ─── CATCH MONSTERS SCREEN ────────────────────────────────────────────────────
class CatchMonstersScreen extends StatefulWidget {
  const CatchMonstersScreen({super.key});

  @override
  State<CatchMonstersScreen> createState() => _CatchMonstersScreenState();
}

class _CatchMonstersScreenState extends State<CatchMonstersScreen> {
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  Position? _currentPos;
  List<Map<String, dynamic>> _nearbyMonsters = [];
  bool _detecting = false;
  String? _statusMsg;
  GoogleMapController? _mapCtrl;
  Set<Marker> _markers = {};
  Set<Circle> _circles = {};
  Timer? _flashTimer;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _currentPos = pos;
        _latCtrl.text = pos.latitude.toStringAsFixed(7);
        _lngCtrl.text = pos.longitude.toStringAsFixed(7);
      });
      _updateMap(pos.latitude, pos.longitude);
    } catch (e) {
      // Permission denied or error - user can type manually
    }
  }

  void _updateMap(double lat, double lng) {
    setState(() {
      _markers = {
        Marker(
          markerId: const MarkerId('player'),
          position: LatLng(lat, lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(title: 'You are here'),
        ),
        ..._nearbyMonsters.map((m) => Marker(
              markerId: MarkerId('monster_${m['monster_id']}'),
              position: LatLng(
                  double.tryParse('${m['spawn_latitude']}') ?? 0,
                  double.tryParse('${m['spawn_longitude']}') ?? 0),
              icon: BitmapDescriptor.defaultMarkerWithHue(
                  BitmapDescriptor.hueRed),
              infoWindow: InfoWindow(title: m['monster_name']),
            )),
      };
      _circles = {
        Circle(
          circleId: const CircleId('scan'),
          center: LatLng(lat, lng),
          radius: 500,
          fillColor: AppTheme.accentBlue.withOpacity(0.1),
          strokeColor: AppTheme.accentBlue.withOpacity(0.4),
          strokeWidth: 2,
        ),
      };
    });
    _mapCtrl?.animateCamera(CameraUpdate.newLatLng(LatLng(lat, lng)));
  }

  Future<void> _triggerDetectionAlert() async {
    SystemSound.play(SystemSoundType.alert);
    if (kIsWeb) return;
    final platform = defaultTargetPlatform;
    final isMobile =
        platform == TargetPlatform.android || platform == TargetPlatform.iOS;
    if (!isMobile) return;
    try {
      await TorchLight.enableTorch();
      _flashTimer?.cancel();
      _flashTimer = Timer(const Duration(seconds: 5), () async {
        try {
          await TorchLight.disableTorch();
        } catch (_) {}
      });
    } catch (_) {}
  }

  Future<void> _detectMonsters() async {
    final lat = double.tryParse(_latCtrl.text);
    final lng = double.tryParse(_lngCtrl.text);
    if (lat == null || lng == null) {
      setState(() => _statusMsg = 'Enter valid coordinates');
      return;
    }
    setState(() { _detecting = true; _statusMsg = null; _nearbyMonsters = []; });
    try {
      final res = await ApiService().detectMonsters(lat, lng);
      final monsters =
          (res['monsters'] as List?)?.cast<Map<String, dynamic>>() ?? [];
      setState(() {
        _nearbyMonsters = monsters;
        _statusMsg = monsters.isEmpty
            ? 'No monsters nearby'
            : 'Monster detected near you!';
      });
      _updateMap(lat, lng);

      // Trigger alarm + flashlight if monster detected
      if (monsters.isNotEmpty) {
        await _triggerDetectionAlert();
      }
    } catch (e) {
      setState(() => _statusMsg = 'Detection failed. Check VPN.');
    } finally {
      if (mounted) setState(() => _detecting = false);
    }
  }

  Future<void> _catchMonster(Map<String, dynamic> m) async {
    final lat = double.tryParse(_latCtrl.text) ?? 0;
    final lng = double.tryParse(_lngCtrl.text) ?? 0;
    try {
      final res = await ApiService()
          .catchMonster(m['monster_id'], m['location_id'] ?? 1, lat, lng);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res['success'] == true
                  ? '🎉 Caught ${m['monster_name']}!'
                  : res['message'] ?? 'Failed to catch',
              style: GoogleFonts.exo2(),
            ),
            backgroundColor: res['success'] == true
                ? AppTheme.accentGreen
                : AppTheme.accentRed,
          ),
        );
        if (res['success'] == true) _detectMonsters();
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _flashTimer?.cancel();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('HAUPokémon',
            style: GoogleFonts.pressStart2p(fontSize: 13)),
      ),
      drawer: const AppDrawer(username: 'player', playerName: 'Player'),
      body: ResponsiveBody(
        maxWidth: 760,
        child: SingleChildScrollView(
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Catch Monsters',
                style: GoogleFonts.pressStart2p(
                    fontSize: 18, color: AppTheme.textPrimary)),
            const SizedBox(height: 24),

            // Lat field
            TextField(
              controller: _latCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: GoogleFonts.exo2(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                labelText: 'Your Latitude',
                prefixIcon: const Icon(Icons.gps_fixed,
                    color: AppTheme.accentBlueBright, size: 18),
              ),
            ),

            const SizedBox(height: 14),

            // Lng field
            TextField(
              controller: _lngCtrl,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              style: GoogleFonts.exo2(color: AppTheme.textPrimary),
              decoration: InputDecoration(
                labelText: 'Your Longitude',
                prefixIcon: const Icon(Icons.gps_fixed,
                    color: AppTheme.accentGreen, size: 18),
              ),
            ),

            const SizedBox(height: 20),

            // Status box
            if (_statusMsg != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _nearbyMonsters.isNotEmpty
                      ? const Color(0xFF1A3A2A)
                      : AppTheme.bgCard,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _nearbyMonsters.isNotEmpty
                        ? AppTheme.accentGreen.withOpacity(0.4)
                        : AppTheme.borderColor,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _statusMsg!,
                      style: GoogleFonts.exo2(
                        color: _nearbyMonsters.isNotEmpty
                            ? AppTheme.accentGreen
                            : AppTheme.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    ..._nearbyMonsters.map((m) => Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${m['monster_name']}(${m['monster_type']}) '
                                  '${(m['distance_meters'] as num?)?.toStringAsFixed(2) ?? '?'}m away',
                                  style: GoogleFonts.exo2(
                                      color: AppTheme.textSecondary,
                                      fontSize: 12),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: () => _catchMonster(m),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentBlue,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text('CATCH',
                                      style: GoogleFonts.pressStart2p(
                                          fontSize: 8,
                                          color: Colors.white)),
                                ),
                              )
                            ],
                          ),
                        )),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Map
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                height: 220,
                child: kIsWeb
                    ? Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          border: Border.all(color: AppTheme.borderColor),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Map preview unavailable on web (Google Maps key not set). '
                            'Detection still works using coordinates.',
                            style: GoogleFonts.exo2(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      )
                    : GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: _currentPos != null
                              ? LatLng(_currentPos!.latitude,
                                  _currentPos!.longitude)
                              : const LatLng(15.1636, 120.5860),
                          zoom: 15,
                        ),
                        markers: _markers,
                        circles: _circles,
                        onMapCreated: (c) => _mapCtrl = c,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                      ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _detecting ? null : _detectMonsters,
                icon: _detecting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.radar, size: 18),
                label: Text(
                  _detecting ? 'Scanning...' : 'Detect Monsters',
                  style:
                      GoogleFonts.pressStart2p(fontSize: 10, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
          ),
        ),
      ),
    );
  }
}

// ─── LEADERBOARD SCREEN ───────────────────────────────────────────────────────
class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  List<LeaderboardEntry> _entries = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _entries = (await ApiService().getLeaderboard()).take(10).toList();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Color _rankColor(int rank) {
    if (rank == 1) return const Color(0xFFFFD700);
    if (rank == 2) return const Color(0xFFC0C0C0);
    if (rank == 3) return const Color(0xFFCD7F32);
    return AppTheme.textSecondary;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('HAUPokémon',
            style: GoogleFonts.pressStart2p(fontSize: 13)),
      ),
      drawer: const AppDrawer(username: 'player', playerName: 'Player'),
      body: ResponsiveBody(
        maxWidth: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('Top Monster Hunters',
                style: GoogleFonts.pressStart2p(
                    fontSize: 16, color: AppTheme.textPrimary),
                textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text('Top 10 Hunters',
                style: GoogleFonts.exo2(
                    color: AppTheme.textSecondary, fontSize: 12)),
            const SizedBox(height: 24),
            if (_loading)
              const Center(
                  child: CircularProgressIndicator(
                      color: AppTheme.accentBlue))
            else
              Expanded(
                child: RefreshIndicator(
                  onRefresh: _load,
                  color: AppTheme.accentBlue,
                  child: ListView.separated(
                    itemCount: _entries.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: 10),
                    itemBuilder: (ctx, i) {
                      final e = _entries[i];
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          color: AppTheme.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppTheme.borderColor, width: 0.5),
                        ),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 28,
                              child: Text(
                                '${e.rank}',
                                style: GoogleFonts.pressStart2p(
                                  fontSize: 12,
                                  color: _rankColor(e.rank),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                e.username,
                                style: GoogleFonts.exo2(
                                  color: AppTheme.textPrimary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '${e.catchCount}',
                              style: GoogleFonts.pressStart2p(
                                fontSize: 13,
                                color: AppTheme.accentBlueBright,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
