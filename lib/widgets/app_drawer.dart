import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';

class AppDrawer extends StatefulWidget {
  final String currentRoute;
  final Future<void> Function()? onNavigateToFav;

  const AppDrawer({
    super.key,
    required this.currentRoute,
    this.onNavigateToFav,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final AuthService _authService = AuthService();
  String? _username;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await _authService.getCurrentUser();
    if (!mounted) return;
    setState(() {
      _username = user;
    });
  }

  Future<void> _logout() async {
    await _authService.logout();
    if (!mounted) return;
    Navigator.of(context).pop();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(
              _username ?? 'User',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            accountEmail: const Text('Kitsu Anime App'),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Text(
                (_username != null && _username!.isNotEmpty)
                    ? _username![0].toUpperCase()
                    : 'U',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_rounded),
            title: const Text('Home'),
            selected: widget.currentRoute == '/home',
            onTap: () {
              Navigator.of(context).pop();
              if (widget.currentRoute != '/home') {
                context.go('/home');
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite_rounded),
            title: const Text('Favourites'),
            selected: widget.currentRoute == '/fav',
            onTap: () async {
              if (widget.currentRoute != '/fav') {
                if (widget.onNavigateToFav != null) {
                  await widget.onNavigateToFav!();
                } else {
                  Navigator.of(context).pop();
                  await context.push('/fav');
                }
              } else {
                Navigator.of(context).pop();
              }
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            title: const Text('Log out', style: TextStyle(color: Colors.redAccent)),
            onTap: _logout,
          ),
        ],
      ),
    );
  }
}
