import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/responsive_body.dart';
import '../services/api_service.dart';
import '../models/models.dart';
import 'add_monster_screen.dart';

// ─── EDIT MONSTERS LIST ───────────────────────────────────────────────────────
class EditMonstersScreen extends StatefulWidget {
  const EditMonstersScreen({super.key});

  @override
  State<EditMonstersScreen> createState() => _EditMonstersScreenState();
}

class _EditMonstersScreenState extends State<EditMonstersScreen> {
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Monsters',
                style: GoogleFonts.pressStart2p(
                    fontSize: 16, color: AppTheme.textPrimary)),
            const SizedBox(height: 20),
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
                    itemCount: _monsters.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final m = _monsters[i];
                      return _MonsterTile(
                        monster: m,
                        trailing: IconButton(
                          icon: const Icon(Icons.edit,
                              color: AppTheme.accentBlueBright, size: 20),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AddMonsterScreen(existingMonster: m),
                              ),
                            );
                            if (result == true) _load();
                          },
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

// ─── DELETE MONSTERS LIST ─────────────────────────────────────────────────────
class DeleteMonstersScreen extends StatefulWidget {
  const DeleteMonstersScreen({super.key});

  @override
  State<DeleteMonstersScreen> createState() => _DeleteMonstersScreenState();
}

class _DeleteMonstersScreenState extends State<DeleteMonstersScreen> {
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

  Future<void> _confirmDelete(Monster m) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => _DeleteDialog(monsterName: m.monsterName),
    );
    if (confirmed == true && m.monsterId != null) {
      await ApiService().deleteMonster(m.monsterId!);
      _load();
    }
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Delete Monster',
                style: GoogleFonts.pressStart2p(
                    fontSize: 16, color: AppTheme.textPrimary)),
            const SizedBox(height: 20),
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
                    itemCount: _monsters.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (ctx, i) {
                      final m = _monsters[i];
                      return _MonsterTile(
                        monster: m,
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: AppTheme.accentBlueBright, size: 20),
                          onPressed: () => _confirmDelete(m),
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

// ─── SHARED MONSTER TILE ──────────────────────────────────────────────────────
class _MonsterTile extends StatelessWidget {
  final Monster monster;
  final Widget trailing;

  const _MonsterTile({required this.monster, required this.trailing});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.bgCardLight,
            ),
            child: monster.pictureUrl != null
                ? ClipOval(
                    child: Image.network(monster.pictureUrl!,
                        fit: BoxFit.cover))
                : const Icon(Icons.catching_pokemon,
                    color: AppTheme.textSecondary, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  monster.monsterName,
                  style: GoogleFonts.exo2(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600),
                ),
                Text(
                  'Type: ${monster.monsterType}',
                  style: GoogleFonts.exo2(
                      color: AppTheme.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          trailing,
        ],
      ),
    );
  }
}

// ─── DELETE CONFIRMATION DIALOG ───────────────────────────────────────────────
class _DeleteDialog extends StatelessWidget {
  final String monsterName;
  const _DeleteDialog({required this.monsterName});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.bgCard,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Delete Monster',
                style: GoogleFonts.pressStart2p(
                    fontSize: 13, color: AppTheme.textPrimary)),
            const SizedBox(height: 12),
            Text(
              'Are you sure you want to delete $monsterName?',
              style: GoogleFonts.exo2(
                  color: AppTheme.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text('Cancel',
                      style: GoogleFonts.exo2(
                          color: AppTheme.textSecondary, fontSize: 13)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentRed,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 10),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  child: Text('Delete',
                      style: GoogleFonts.exo2(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
