import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class AppDrawer extends StatelessWidget {
  final String username;
  final String playerName;

  const AppDrawer({
    super.key,
    required this.username,
    required this.playerName,
  });

  @override
  Widget build(BuildContext context) {
    final isAdmin = ApiService().isAdmin;
    final items = [
      _DrawerItem(icon: Icons.dashboard, label: 'Dashboard', route: '/dashboard'),
      null, // divider
      _DrawerItem(icon: Icons.add_circle_outline, label: 'Add Monster', route: '/add-monster'),
      _DrawerItem(icon: Icons.edit_outlined, label: 'Edit Monsters', route: '/edit-monsters'),
      _DrawerItem(icon: Icons.delete_outline, label: 'Delete Monsters', route: '/delete-monsters'),
      _DrawerItem(icon: Icons.visibility_outlined, label: 'View Top Monster Hunters', route: '/leaderboard'),
      _DrawerItem(icon: Icons.catching_pokemon, label: 'Catch Monsters', route: '/catch'),
      _DrawerItem(icon: Icons.map_outlined, label: 'Show Monster Map', route: '/monster-map'),
      if (isAdmin) null,
      if (isAdmin) _DrawerItem(icon: Icons.people_outline, label: 'Players', route: '/players'),
      if (isAdmin) _DrawerItem(icon: Icons.cloud_outlined, label: 'EC2 Management', route: '/ec2'),
    ];

    return Drawer(
      backgroundColor: AppTheme.bgCard,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.bgCardLight,
                      border: Border.all(color: AppTheme.borderColor),
                    ),
                    child: const Icon(Icons.person,
                        color: AppTheme.textSecondary, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          playerName,
                          style: GoogleFonts.exo2(
                            color: AppTheme.textPrimary,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '@$username',
                          style: GoogleFonts.exo2(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        if (isAdmin)
                          Text(
                            'ADMIN',
                            style: GoogleFonts.exo2(
                              color: AppTheme.accentBlueBright,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(color: AppTheme.borderColor, height: 1),
            const SizedBox(height: 8),

            // Manage Monsters label
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Text(
                isAdmin ? 'Manage System' : 'Manage Monsters',
                style: GoogleFonts.exo2(
                  color: AppTheme.textMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1,
                ),
              ),
            ),

            // Navigation items
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.zero,
                itemCount: items.length,
                itemBuilder: (context, i) {
                  final item = items[i];
                  if (item == null) {
                    return const Divider(
                        color: AppTheme.borderColor, height: 1, indent: 20);
                  }
                  final isActive =
                      ModalRoute.of(context)?.settings.name == item.route;
                  return ListTile(
                    leading: Icon(
                      item.icon,
                      color: isActive
                          ? AppTheme.accentBlueBright
                          : AppTheme.textSecondary,
                      size: 20,
                    ),
                    title: Text(
                      item.label,
                      style: GoogleFonts.exo2(
                        color: isActive
                            ? AppTheme.accentBlueBright
                            : AppTheme.textPrimary,
                        fontSize: 13,
                        fontWeight: isActive
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      if (ModalRoute.of(context)?.settings.name != item.route) {
                        Navigator.pushNamed(context, item.route);
                      }
                    },
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  );
                },
              ),
            ),

            const Divider(color: AppTheme.borderColor),

            // Logout
            ListTile(
              leading: const Icon(Icons.logout,
                  color: AppTheme.accentRed, size: 20),
              title: Text('Logout',
                  style: GoogleFonts.exo2(
                      color: AppTheme.accentRed, fontSize: 13)),
              onTap: () {
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/splash', (_) => false);
              },
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem {
  final IconData icon;
  final String label;
  final String route;
  const _DrawerItem(
      {required this.icon, required this.label, required this.route});
}
