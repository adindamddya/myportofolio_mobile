import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

/// Model data untuk item menu tombol pada halaman utama.
class ItemHomepage {
  /// Membuat instance [ItemHomepage].
  ItemHomepage(this.name, this.icon, this.color);

  /// Nama label tombol.
  final String name;

  /// Ikon Material untuk tombol.
  final IconData icon;

  /// Warna latar tombol.
  final Color color;
}

/// Widget kartu aksi berikon dengan efek sentuh Material InkWell.
class ItemCard extends StatelessWidget {
  /// Membuat instance [ItemCard].
  const ItemCard(this.item, {super.key});

  /// Item menu yang direpresentasikan kartu ini.
  final ItemHomepage item;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: item.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          if (item.name == 'Lihat Edukasi') {
            await Navigator.push<void>(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const EducationListPage(),
              ),
            );
          } else if (item.name == 'Lihat Proyek') {
            await Navigator.push<void>(
              context,
              MaterialPageRoute<void>(builder: (_) => const ProjectListPage()),
            );
          } else if (item.name == 'Tambah Edukasi') {
            final isLoggedIn = await ensureLoggedIn(context);
            if (!isLoggedIn || !context.mounted) return;
            await Navigator.push<void>(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const EducationFormPage(),
              ),
            );
          } else if (item.name == 'Tambah Proyek') {
            final isLoggedIn = await ensureLoggedIn(context);
            if (!isLoggedIn || !context.mounted) return;
            await Navigator.push<void>(
              context,
              MaterialPageRoute<void>(builder: (_) => const ProjectFormPage()),
            );
          } else {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('Kamu telah menekan tombol ${item.name}!'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
          }
        },
        child: Container(
          padding: const EdgeInsets.all(8),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.icon, color: Colors.white, size: 32.0),
                const SizedBox(height: 6.0),
                Text(
                  item.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.0,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
