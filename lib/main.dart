import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/add_monster_screen.dart';
import 'screens/monster_crud_screens.dart';
import 'screens/catch_and_leaderboard_screens.dart';
import 'screens/players_and_ec2_screens.dart';
import 'screens/monster_map_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const HAUPokemonApp());
}

class HAUPokemonApp extends StatelessWidget {
  const HAUPokemonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HAUPokémon',
      theme: AppTheme.theme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/splash',
      routes: {
        '/splash': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/dashboard': (_) => const DashboardScreen(),
        '/add-monster': (_) => const AddMonsterScreen(),
        '/edit-monsters': (_) => const EditMonstersScreen(),
        '/delete-monsters': (_) => const DeleteMonstersScreen(),
        '/catch': (_) => const CatchMonstersScreen(),
        '/leaderboard': (_) => const LeaderboardScreen(),
        '/monster-map': (_) => const MonsterMapScreen(),
        '/players': (_) => const PlayersScreen(),
        '/ec2': (_) => const EC2ManagementScreen(),
      },
    );
  }
}
