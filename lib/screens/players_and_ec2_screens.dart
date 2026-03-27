import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/responsive_body.dart';
import '../services/api_service.dart';
import '../models/models.dart';

// ─── PLAYERS SCREEN ───────────────────────────────────────────────────────────
class PlayersScreen extends StatefulWidget {
  const PlayersScreen({super.key});

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  List<Player> _players = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      _players = await ApiService().getPlayers();
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  void _showAddEditDialog([Player? player]) {
    showDialog(
      context: context,
      builder: (_) => _PlayerDialog(
        player: player,
        onSave: (name, username, password) async {
          if (player == null) {
            await ApiService()
                .createPlayer(Player(
                    playerName: name,
                    username: username,
                    password: password));
          } else {
            await ApiService().updatePlayer(player.playerId!,
                {'player_name': name, 'username': username});
          }
          _load();
        },
      ),
    );
  }

  void _confirmDelete(Player p) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Player',
            style: GoogleFonts.pressStart2p(
                fontSize: 12, color: AppTheme.textPrimary)),
        content: Text('Delete ${p.playerName}?',
            style: GoogleFonts.exo2(
                color: AppTheme.textSecondary, fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
                style: GoogleFonts.exo2(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ApiService().deletePlayer(p.playerId!);
              _load();
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentRed),
            child: Text('Delete',
                style: GoogleFonts.exo2(color: Colors.white)),
          ),
        ],
      ),
    );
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
            Text('Players',
                style: GoogleFonts.pressStart2p(
                    fontSize: 18, color: AppTheme.textPrimary)),
            const SizedBox(height: 24),
            if (_loading)
              const Center(
                  child:
                      CircularProgressIndicator(color: AppTheme.accentBlue))
            else
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _load,
                        color: AppTheme.accentBlue,
                        child: ListView.separated(
                          itemCount: _players.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (ctx, i) {
                            final p = _players[i];
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: AppTheme.bgCard,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: AppTheme.borderColor,
                                    width: 0.5),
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
                                    child: const Icon(Icons.person,
                                        color: AppTheme.textSecondary,
                                        size: 24),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(p.playerName,
                                            style: GoogleFonts.exo2(
                                                color: AppTheme.textPrimary,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 15)),
                                        Text('@${p.username}',
                                            style: GoogleFonts.exo2(
                                                color:
                                                    AppTheme.textSecondary,
                                                fontSize: 11)),
                                        if (p.catchCount != null)
                                          Text(
                                              '${p.catchCount} catches',
                                              style: GoogleFonts.exo2(
                                                  color:
                                                      AppTheme.textSecondary,
                                                  fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.edit,
                                        color: AppTheme.accentBlueBright,
                                        size: 18),
                                    onPressed: () =>
                                        _showAddEditDialog(p),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        color: AppTheme.accentBlueBright,
                                        size: 18),
                                    onPressed: () => _confirmDelete(p),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _showAddEditDialog(),
                        child: Text('Add Player',
                            style: GoogleFonts.pressStart2p(
                                fontSize: 11, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ─── PLAYER ADD/EDIT DIALOG ───────────────────────────────────────────────────
class _PlayerDialog extends StatefulWidget {
  final Player? player;
  final Future<void> Function(String name, String username, String password)
      onSave;

  const _PlayerDialog({this.player, required this.onSave});

  @override
  State<_PlayerDialog> createState() => _PlayerDialogState();
}

class _PlayerDialogState extends State<_PlayerDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _usernameCtrl;
  final _passwordCtrl = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl =
        TextEditingController(text: widget.player?.playerName ?? '');
    _usernameCtrl =
        TextEditingController(text: widget.player?.username ?? '');
  }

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
            Text(
              widget.player == null ? 'Add Player' : 'Edit Player',
              style: GoogleFonts.pressStart2p(
                  fontSize: 12, color: AppTheme.textPrimary),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _nameCtrl,
              style: GoogleFonts.exo2(color: AppTheme.textPrimary),
              decoration: const InputDecoration(labelText: 'Player Name'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _usernameCtrl,
              style: GoogleFonts.exo2(color: AppTheme.textPrimary),
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            if (widget.player == null) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _passwordCtrl,
                obscureText: true,
                style: GoogleFonts.exo2(color: AppTheme.textPrimary),
                decoration: const InputDecoration(labelText: 'Password'),
              ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Cancel',
                      style: GoogleFonts.exo2(
                          color: AppTheme.textSecondary)),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _saving
                      ? null
                      : () async {
                          setState(() => _saving = true);
                          await widget.onSave(
                            _nameCtrl.text.trim(),
                            _usernameCtrl.text.trim(),
                            _passwordCtrl.text,
                          );
                          if (mounted) Navigator.pop(context);
                        },
                  child: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : Text('Save',
                          style:
                              GoogleFonts.exo2(color: Colors.white)),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

// ─── EC2 MANAGEMENT SCREEN ────────────────────────────────────────────────────
class EC2ManagementScreen extends StatefulWidget {
  const EC2ManagementScreen({super.key});

  @override
  State<EC2ManagementScreen> createState() => _EC2ManagementScreenState();
}

class _EC2ManagementScreenState extends State<EC2ManagementScreen> {
  List<EC2Instance> _instances = [];
  bool _vpnConnected = false;
  bool _loading = true;
  Map<String, bool> _toggling = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiService().getEC2Instances(),
        ApiService().checkVpnStatus(),
      ]);
      _instances = results[0] as List<EC2Instance>;
      _vpnConnected = results[1] as bool;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _toggle(EC2Instance inst) async {
    if (!ApiService().isAdmin) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Admin access required for EC2 ON/OFF control.',
              style: GoogleFonts.exo2(),
            ),
            backgroundColor: AppTheme.accentRed,
          ),
        );
      }
      return;
    }
    setState(() => _toggling[inst.instanceId] = true);
    try {
      await ApiService()
          .toggleEC2(inst.instanceId, !inst.isRunning);
      await _load();
    } catch (_) {}
    if (mounted) setState(() => _toggling.remove(inst.instanceId));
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
            Text('EC2 Management',
                style: GoogleFonts.pressStart2p(
                    fontSize: 16, color: AppTheme.textPrimary)),
            const SizedBox(height: 6),
            Text(
              ApiService().isAdmin
                  ? 'Automation Control (Admin)'
                  : 'Monitoring Only (Read-only)',
              style: GoogleFonts.exo2(
                color: ApiService().isAdmin
                    ? AppTheme.accentBlueBright
                    : AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 20),

            if (_loading)
              const Center(
                  child: CircularProgressIndicator(
                      color: AppTheme.accentBlue))
            else
              Expanded(
                child: ListView(
                  children: [
                    ..._instances.map((inst) => _EC2Card(
                          instance: inst,
                          toggling: _toggling[inst.instanceId] == true,
                          onToggle: () => _toggle(inst),
                          canToggle: ApiService().isAdmin,
                        )),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppTheme.borderColor, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.circle,
                            color: _vpnConnected
                                ? AppTheme.accentGreen
                                : AppTheme.accentRed,
                            size: 10,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'VPN Status',
                            style: GoogleFonts.exo2(
                                color: AppTheme.textSecondary, fontSize: 12),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _vpnConnected
                                  ? 'Tailscale Connected'
                                  : 'Not Connected',
                              style: GoogleFonts.exo2(
                                color: _vpnConnected
                                    ? AppTheme.accentGreen
                                    : AppTheme.accentRed,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EC2Card extends StatelessWidget {
  final EC2Instance instance;
  final bool toggling;
  final VoidCallback onToggle;
  final bool canToggle;

  const _EC2Card({
    required this.instance,
    required this.toggling,
    required this.onToggle,
    required this.canToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  instance.name,
                  style: GoogleFonts.exo2(
                    color: AppTheme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentBlue.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  instance.region,
                  style: GoogleFonts.exo2(
                      color: AppTheme.accentBlueBright, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.circle,
                color: instance.isRunning
                    ? AppTheme.accentGreen
                    : AppTheme.accentRed,
                size: 8,
              ),
              const SizedBox(width: 6),
              Text(
                '${instance.isRunning ? 'Running' : 'Stopped'} · ${instance.instanceType}',
                style: GoogleFonts.exo2(
                    color: AppTheme.textSecondary, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${instance.instanceId} · ${instance.publicIp}',
            style: GoogleFonts.exo2(
              color: AppTheme.textMuted,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Instance State',
                  style: GoogleFonts.exo2(
                      color: AppTheme.textSecondary, fontSize: 12)),
              toggling
                  ? const SizedBox(
                      width: 40,
                      height: 24,
                      child: Center(
                          child: CircularProgressIndicator(
                              color: AppTheme.accentBlue, strokeWidth: 2)))
                  : Switch(
                      value: instance.isRunning,
                      onChanged: canToggle ? (_) => onToggle() : null,
                      activeThumbColor: Colors.white,
                      activeTrackColor: AppTheme.accentBlue,
                      inactiveThumbColor: Colors.white,
                      inactiveTrackColor: AppTheme.borderColor,
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
