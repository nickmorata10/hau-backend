import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_drawer.dart';
import '../widgets/responsive_body.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isAdmin = ApiService().isAdmin;
    final actions = [
      _DashAction(
        icon: Icons.add_circle_outline,
        label: 'Add Monster',
        route: '/add-monster',
        color: AppTheme.accentBlue,
      ),
      _DashAction(
        icon: Icons.catching_pokemon,
        label: 'Catch Monsters',
        route: '/catch',
        color: AppTheme.accentBlue,
      ),
      _DashAction(
        icon: Icons.edit_outlined,
        label: 'Edit Monsters',
        route: '/edit-monsters',
        color: AppTheme.accentBlue,
      ),
      _DashAction(
        icon: Icons.delete_outline,
        label: 'Delete Monsters',
        route: '/delete-monsters',
        color: AppTheme.accentBlue,
      ),
      _DashAction(
        icon: Icons.visibility_outlined,
        label: 'View Top\nMonster Hunters',
        route: '/leaderboard',
        color: AppTheme.accentBlue,
      ),
      _DashAction(
        icon: Icons.map_outlined,
        label: 'Show Monster\nMap',
        route: '/monster-map',
        color: AppTheme.accentBlue,
      ),
      if (isAdmin)
        _DashAction(
          icon: Icons.people_outline,
          label: 'Players',
          route: '/players',
          color: AppTheme.accentBlue,
        ),
      if (isAdmin)
        _DashAction(
          icon: Icons.cloud_outlined,
          label: 'EC2\nManagement',
          route: '/ec2',
          color: AppTheme.accentBlue,
        ),
    ];

    return Scaffold(
      backgroundColor: AppTheme.bgDark,
      appBar: AppBar(
        title: Text('HAUPokémon',
            style: GoogleFonts.pressStart2p(fontSize: 13, color: Colors.white)),
        backgroundColor: AppTheme.bgDark,
      ),
      drawer: const AppDrawer(
        username: 'player',
        playerName: 'Player',
      ),
      body: ResponsiveBody(
        maxWidth: 900,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final crossAxisCount = width >= 760 ? 3 : 2;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monster Control Center',
                  style: GoogleFonts.pressStart2p(
                      fontSize: 14, color: AppTheme.textPrimary),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: width >= 760 ? 1.25 : 1.1,
                    ),
                    itemCount: actions.length,
                    itemBuilder: (ctx, i) => _ActionCard(action: actions[i]),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final _DashAction action;
  const _ActionCard({required this.action});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, action.route),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.bgCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderColor, width: 0.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(action.icon, color: action.color, size: 36),
            const SizedBox(height: 12),
            Text(
              action.label,
              style: GoogleFonts.exo2(
                color: AppTheme.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashAction {
  final IconData icon;
  final String label;
  final String route;
  final Color color;
  const _DashAction(
      {required this.icon,
      required this.label,
      required this.route,
      required this.color});
}
