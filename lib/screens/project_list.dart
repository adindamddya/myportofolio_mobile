import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/screens/project_detail.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Halaman daftar proyek portofolio dari API DRF Django.
class ProjectListPage extends StatefulWidget {
  /// Membuat instance [ProjectListPage].
  const ProjectListPage({super.key});

  @override
  State<ProjectListPage> createState() => _ProjectListPageState();
}

class _ProjectListPageState extends State<ProjectListPage> {
  late Future<List<Project>> _projectsFuture;

  @override
  void initState() {
    super.initState();
    _projectsFuture = _fetchProjects();
  }

  Future<List<Project>> _fetchProjects() {
    final apiClient = context.read<ApiClient>();
    final token = context.read<AuthState>().token;
    return apiClient.fetchProjects(token: token);
  }

  Future<void> _refreshProjects() async {
    final future = _fetchProjects();
    setState(() {
      _projectsFuture = future;
    });
    await future;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Proyek',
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
            MaterialPageRoute<bool>(builder: (_) => const ProjectFormPage()),
          );
          if (created == true && mounted) {
            await _refreshProjects();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Proyek'),
      ),
      body: RefreshIndicator(
        onRefresh: _refreshProjects,
        child: FutureBuilder<List<Project>>(
          future: _projectsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              final errorMessage = snapshot.error is ApiException
                  ? (snapshot.error! as ApiException).message
                  : 'Gagal memuat data proyek dari server.';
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
                  Text(errorMessage, textAlign: TextAlign.center),
                  const SizedBox(height: 20.0),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: _refreshProjects,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ),
                ],
              );
            }

            final projects = snapshot.data ?? [];
            if (projects.isEmpty) {
              return ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                children: const [
                  SizedBox(height: 80.0),
                  Icon(Icons.folder_open, size: 64.0, color: Colors.grey),
                  SizedBox(height: 16.0),
                  Text(
                    'Belum ada proyek yang tersedia.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16.0, color: Colors.black54),
                  ),
                ],
              );
            }

            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12.0),
              itemCount: projects.length,
              itemBuilder: (context, index) {
                final project = projects[index];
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
                      backgroundColor: Colors.amber[700],
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.folder_special),
                    ),
                    title: Text(
                      project.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16.0,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (project.techStack.isNotEmpty) ...[
                          const SizedBox(height: 4.0),
                          Text(
                            project.techStack,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              color: Colors.indigo,
                            ),
                          ),
                        ],
                        if (project.description.isNotEmpty) ...[
                          const SizedBox(height: 4.0),
                          Text(
                            project.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          project.isStarred ? Icons.star : Icons.star_border,
                          color: Colors.amber[700],
                          size: 20.0,
                        ),
                        const SizedBox(width: 4.0),
                        Text('${project.starCount}'),
                      ],
                    ),
                    onTap: () {
                      Navigator.push<void>(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => ProjectDetailPage(project: project),
                        ),
                      );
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
