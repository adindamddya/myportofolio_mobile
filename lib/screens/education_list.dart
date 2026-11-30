import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/education_detail.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Halaman daftar riwayat edukasi yang diambil dari API DRF Django.
/// Mendukung pull-to-refresh, kondisi loading, error (Retry), dan empty.
class EducationListPage extends StatefulWidget {
  /// Membuat instance [EducationListPage].
  const EducationListPage({super.key});

  @override
  State<EducationListPage> createState() => _EducationListPageState();
}

class _EducationListPageState extends State<EducationListPage> {
  late Future<List<Education>> _educationsFuture;

  @override
  void initState() {
    super.initState();
    _educationsFuture = _fetchEducations();
  }

  Future<List<Education>> _fetchEducations() {
    final apiClient = context.read<ApiClient>();
    final token = context.read<AuthState>().token;
    return apiClient.fetchEducations(token: token);
  }

  Future<void> _refreshEducations() async {
    final future = _fetchEducations();
    setState(() {
      _educationsFuture = future;
    });
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Edukasi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final isLoggedIn = await ensureLoggedIn(context);
          if (!isLoggedIn || !context.mounted) return;
          final created = await Navigator.push<bool>(
            context,
            MaterialPageRoute<bool>(builder: (_) => const EducationFormPage()),
          );
          if (created == true && mounted) {
            await _refreshEducations();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Edukasi'),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshEducations,
        child: FutureBuilder<List<Education>>(
          future: _educationsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              final errorMessage = snapshot.error is ApiException
                  ? (snapshot.error! as ApiException).message
                  : 'Gagal memuat data edukasi dari server.';
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                children: [
                  const SizedBox(height: 60.0),
                  const Icon(
                    Icons.error_outline,
                    size: 64.0,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 16.0),
                  Text(
                    errorMessage,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16.0),
                  ),
                  const SizedBox(height: 20.0),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _refreshEducations,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ),
                ],
              );
            }

            final educations = snapshot.data ?? [];
            if (educations.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                children: const [
                  SizedBox(height: 80.0),
                  Icon(Icons.school_outlined, size: 64.0, color: Colors.grey),
                  SizedBox(height: 16.0),
                  Text(
                    'Belum ada data edukasi yang tersedia.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16.0, color: Colors.black54),
                  ),
                ],
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12.0),
              itemCount: educations.length,
              itemBuilder: (context, index) {
                final edu = educations[index];
                final period = edu.startYear != null
                    ? '${edu.startYear} - ${edu.endYear ?? 'Present'}'
                    : '-';
                return Card(
                  elevation: 2.0,
                  margin: const EdgeInsets.symmetric(
                    vertical: 6.0,
                    horizontal: 4.0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16.0),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.school),
                    ),
                    title: Text(
                      edu.school,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.0,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4.0),
                        Text('${edu.degree} — ${edu.fieldOfStudy}'),
                        const SizedBox(height: 4.0),
                        Text(
                          period,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          edu.isStarred ? Icons.star : Icons.star_border,
                          color: Colors.amber[700],
                          size: 20.0,
                        ),
                        const SizedBox(width: 4.0),
                        Text('${edu.starCount}'),
                      ],
                    ),
                    onTap: () async {
                      final changed = await Navigator.push<bool>(
                        context,
                        MaterialPageRoute<bool>(
                          builder: (_) => EducationDetailPage(education: edu),
                        ),
                      );
                      if (changed == true && mounted) {
                        await _refreshEducations();
                      }
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
