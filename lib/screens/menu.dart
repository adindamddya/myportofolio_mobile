import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/info_card.dart';
import 'package:myportofolio_mobile/widgets/item_card.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Halaman utama (menu) portofolio mobile.
/// Menampilkan identitas pemilik dan kisi kartu aksi navigasi.
class MyHomePage extends StatelessWidget {
  /// Membuat instance [MyHomePage].
  MyHomePage({super.key});

  /// NPM pemilik portofolio.
  final String npm = '2506656362';

  /// Nama lengkap pemilik portofolio.
  final String nama = 'Adinda Madya Aliyah';

  /// Kelas PBP pemilik portofolio.
  final String kelas = 'PBP C';

  /// Daftar kartu aksi pada halaman utama.
  final List<ItemHomepage> items = [
    ItemHomepage('Lihat Edukasi', Icons.school, Colors.indigo),
    ItemHomepage('Lihat Proyek', Icons.folder_special, Colors.amber.shade800),
    ItemHomepage('Tambah Edukasi', Icons.post_add, Colors.teal),
  ];

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'MyPortfolio',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: [
          if (authState.isLoggedIn)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout (${authState.username})',
              onPressed: () async {
                final apiClient = context.read<ApiClient>();
                final token = authState.token;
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
                      content: Text('Logout berhasil.'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
              },
            )
          else
            IconButton(
              icon: const Icon(Icons.login),
              tooltip: 'Login',
              onPressed: () {
                Navigator.push<void>(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const LoginPage()),
                );
              },
            ),
        ],
      ),
      drawer: const LeftDrawer(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                InfoCard(title: 'NPM', content: npm),
                InfoCard(title: 'Name', content: nama),
                InfoCard(title: 'Class', content: kelas),
              ],
            ),
            const SizedBox(height: 20.0),
            Center(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0, bottom: 16.0),
                    child: Text(
                      authState.isLoggedIn
                          ? 'Selamat datang, ${authState.username}!'
                          : 'Selamat datang di MyPortfolio Mobile!',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.0,
                      ),
                    ),
                  ),
                  GridView.count(
                    primary: false,
                    padding: const EdgeInsets.all(12),
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: items.map(ItemCard.new).toList(),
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
