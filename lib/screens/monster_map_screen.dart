import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/responsive_body.dart';

class MonsterMapScreen extends StatefulWidget {
  const MonsterMapScreen({super.key});

  @override
  State<MonsterMapScreen> createState() => _MonsterMapScreenState();
}

class _MonsterMapScreenState extends State<MonsterMapScreen> {
  List<Monster> _monsters = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _monsters = await ApiService().getMonsters();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Set<Marker> get _markers => _monsters
      .map(
        (m) => Marker(
          markerId: MarkerId('monster_${m.monsterId ?? m.monsterName}'),
          position: LatLng(m.spawnLatitude, m.spawnLongitude),
          infoWindow: InfoWindow(title: m.monsterName, snippet: m.monsterType),
        ),
      )
      .toSet();

  LatLng get _initialTarget {
    if (_monsters.isNotEmpty) {
      return LatLng(_monsters.first.spawnLatitude, _monsters.first.spawnLongitude);
    }
    return const LatLng(15.1636, 120.5860);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('HAUPokémon',
            style: GoogleFonts.pressStart2p(fontSize: 13, color: Colors.white)),
      ),
      drawer: const AppDrawer(username: 'player', playerName: 'Player'),
      body: ResponsiveBody(
        maxWidth: 760,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monster Map',
              style: GoogleFonts.pressStart2p(
                fontSize: 16,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 20),
            if (_loading)
              const Expanded(
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.accentBlue),
                ),
              )
            else
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: kIsWeb
                      ? Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.bgCard,
                            border: Border.all(color: AppTheme.borderColor),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _monsters.isEmpty
                                ? 'No monsters to display yet.'
                                : 'Map preview unavailable on web (Google Maps key not set).\n'
                                    'Loaded monsters: ${_monsters.length}',
                            style: GoogleFonts.exo2(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        )
                      : GoogleMap(
                          initialCameraPosition:
                              CameraPosition(target: _initialTarget, zoom: 12),
                          markers: _markers,
                          zoomControlsEnabled: false,
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
