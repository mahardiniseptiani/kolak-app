import 'package:flutter/material.dart';

import '../models/user.dart';
import '../services/auth_service.dart';
import 'beranda_tab.dart';
import 'favorit_tab.dart';
import 'jual_tab.dart';
import 'profil_tab.dart';
import 'login_screen.dart';
import '../widgets/kolak_title.dart';

class HomeScreen extends StatefulWidget {
  final User user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
    int _index = 0;
  late User _user = widget.user;

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tabs = <Widget>[
          BerandaTab(user: _user),
            const FavoritTab(),
            const JualTab(),
            ProfilTab(
        user: _user,
        onUserChanged: (u) => setState(() => _user = u),
        onLogout: _logout,
      ),
    ];

    return Scaffold(
            appBar: AppBar(title: const KolakTitle()),
      body: tabs[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorit',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Jual',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}