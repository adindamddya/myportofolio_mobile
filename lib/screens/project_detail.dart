import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';

/// Halaman detail untuk menampilkan seluruh atribut dari sebuah [Project].
class ProjectDetailPage extends StatelessWidget {
  /// Membuat instance [ProjectDetailPage].
  const ProjectDetailPage({super.key, required this.project});

  /// Proyek yang akan ditampilkan detailnya.
  final Project project;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Detail Proyek',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 3.0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  project.title,
                  style: const TextStyle(
                    fontSize: 22.0,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Divider(height: 24.0),
                _detailRow('Tech Stack', project.techStack),
                _detailRow('Deskripsi', project.description),
                _detailRow('URL Proyek', project.projectUrl),
                _detailRow('Jumlah Star', '${project.starCount}'),
                _detailRow(
                  'Diberi Star Oleh',
                  project.starredByNames.isEmpty
                      ? 'Belum ada'
                      : project.starredByNames,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.0,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2.0),
          Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(fontSize: 15.0, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}
