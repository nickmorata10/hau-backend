import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/responsive_body.dart';
import '../services/api_service.dart';
import '../models/models.dart';

class AddMonsterScreen extends StatefulWidget {
  final Monster? existingMonster;

  const AddMonsterScreen({super.key, this.existingMonster});

  @override
  State<AddMonsterScreen> createState() => _AddMonsterScreenState();
}

class _AddMonsterScreenState extends State<AddMonsterScreen> {
  final _nameCtrl = TextEditingController();
  final _typeCtrl = TextEditingController();
  final _radiusCtrl = TextEditingController(text: '100');

  GoogleMapController? _mapCtrl;

  LatLng _spawnPoint = const LatLng(15.1636563, 120.5860201);
  String? _imageUrl;

  bool _loading = false;

  bool get isEditing => widget.existingMonster != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final m = widget.existingMonster!;
      _nameCtrl.text = m.monsterName;
      _typeCtrl.text = m.monsterType;
      _radiusCtrl.text = m.spawnRadiusMeters.toString();
      _spawnPoint = LatLng(m.spawnLatitude, m.spawnLongitude);
      _imageUrl = m.pictureUrl;
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _typeCtrl.dispose();
    _radiusCtrl.dispose();
    _mapCtrl?.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 70);

    if (picked != null) {
      setState(() {
        _imageUrl = picked.path; // replace with upload later
      });
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _typeCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final monster = Monster(
        monsterId: widget.existingMonster?.monsterId,
        monsterName: _nameCtrl.text.trim(),
        monsterType: _typeCtrl.text.trim(),
        spawnLatitude: _spawnPoint.latitude,
        spawnLongitude: _spawnPoint.longitude,
        spawnRadiusMeters:
            double.tryParse(_radiusCtrl.text) ?? 100.0,
        pictureUrl: _imageUrl,
      );

      Map<String, dynamic> res;

      if (isEditing) {
        if (monster.monsterId == null) {
          throw Exception("Monster ID is null");
        }
        res = await ApiService()
            .updateMonster(monster.monsterId!, monster.toJson());
      } else {
        res = await ApiService().createMonster(monster);
      }

      if (!mounted) return;

      if (res['success'] == true || res['monster_id'] != null) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEditing ? 'Monster updated!' : 'Monster added!',
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(res['message'] ?? 'Error')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Set<Marker> get _markers => {
        Marker(
          markerId: const MarkerId('spawn'),
          position: _spawnPoint,
        ),
      };

  Set<Circle> get _circles => {
        Circle(
          circleId: const CircleId('radius'),
          center: _spawnPoint,
          radius: double.tryParse(_radiusCtrl.text) ?? 100,
          fillColor: AppTheme.accentBlue.withOpacity(0.2),
          strokeColor: AppTheme.accentBlue,
          strokeWidth: 2,
        ),
      };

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
            Text(
              isEditing ? 'Edit Monster' : 'Add Monster',
              style: GoogleFonts.pressStart2p(
                  fontSize: 16, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 20),

            _label('Monster Name'),
            TextField(controller: _nameCtrl),

            const SizedBox(height: 16),

            _label('Monster Type'),
            TextField(controller: _typeCtrl),

            const SizedBox(height: 16),

            _label('Spawn Radius'),
            TextField(
              controller: _radiusCtrl,
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 200,
              child: kIsWeb
                  ? Container(
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderColor),
                      ),
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Map preview unavailable on web (no Google Maps API key).',
                            style: GoogleFonts.exo2(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Lat: ${_spawnPoint.latitude.toStringAsFixed(6)}',
                            style: GoogleFonts.exo2(color: AppTheme.textPrimary),
                          ),
                          Text(
                            'Lng: ${_spawnPoint.longitude.toStringAsFixed(6)}',
                            style: GoogleFonts.exo2(color: AppTheme.textPrimary),
                          ),
                        ],
                      ),
                    )
                  : GoogleMap(
                      initialCameraPosition:
                          CameraPosition(target: _spawnPoint, zoom: 15),
                      markers: _markers,
                      circles: _circles,
                      onTap: (pos) => setState(() => _spawnPoint = pos),
                      onMapCreated: (c) => _mapCtrl = c,
                    ),
            ),

            const SizedBox(height: 20),

            if (!isEditing)
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _pickImage(ImageSource.camera),
                      child: const Text('Camera'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => _pickImage(ImageSource.gallery),
                      child: const Text('Gallery'),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const CircularProgressIndicator()
                  : Text(isEditing ? 'Update' : 'Save'),
            ),
          ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: GoogleFonts.exo2(color: AppTheme.textSecondary),
      );
}