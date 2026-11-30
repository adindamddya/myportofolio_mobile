import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/screens/menu.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Drawer navigasi global yang digunakan secara konsisten di seluruh halaman.
class LeftDrawer extends StatelessWidget {
  /// Membuat instance [LeftDrawer].
  const LeftDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();

    return Drawer(
      child: ListView(
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'MyPortfolio Mobile',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const Padding(padding: EdgeInsets.all(6)),
                Text(
                  authState.isLoggedIn
                      ? 'Login sebagai: ${authState.username}'
                      : 'Kelola portofolio Anda di sini!',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 14, color: Colors.white),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: const Text('Halaman Utama'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(builder: (_) => MyHomePage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.folder_outlined),
            title: const Text('Daftar Proyek'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ProjectListPage(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle_outline),
            title: const Text('Tambah Proyek'),
            onTap: () async {
              Navigator.pop(context);
              final isLoggedIn = await ensureLoggedIn(context);
              if (!isLoggedIn || !context.mounted) return;
              await Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const ProjectFormPage(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.school_outlined),
            title: const Text('Daftar Edukasi'),
            onTap: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const EducationListPage(),
                ),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.post_add),
            title: const Text('Tambah Edukasi'),
            onTap: () async {
              Navigator.pop(context);
              final isLoggedIn = await ensureLoggedIn(context);
              if (!isLoggedIn || !context.mounted) return;
              await Navigator.push<void>(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const EducationFormPage(),
                ),
              );
            },
          ),
          const Divider(),
          if (authState.isLoggedIn)
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout', style: TextStyle(color: Colors.red)),
              onTap: () async {
                final apiClient = context.read<ApiClient>();
                final token = authState.token;
                Navigator.pop(context);
                if (token != null) {
                  try {
                    await apiClient.logout(token: token);
                  } catch (_) {}
                }
                authState.clearSession();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context)
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text('Anda telah logout.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              },
            )
          else
            ListTile(
              leading: const Icon(Icons.login),
              title: const Text('Login'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const LoginPage()),
                );
              },
            ),
        ],
      ),
    );
  }
}
