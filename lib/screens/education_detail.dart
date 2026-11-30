import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Halaman detail untuk menampilkan seluruh atribut entri [Education],
/// dilengkapi fitur star, edit (PATCH), dan hapus (DELETE) terautentikasi.
class EducationDetailPage extends StatefulWidget {
  /// Membuat instance [EducationDetailPage].
  const EducationDetailPage({super.key, required this.education});

  /// Entri edukasi yang akan ditampilkan detailnya.
  final Education education;

  @override
  State<EducationDetailPage> createState() => _EducationDetailPageState();
}

class _EducationDetailPageState extends State<EducationDetailPage> {
  late Education _education;
  bool _hasChanges = false;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _education = widget.education;
  }

  Future<void> _handleUnauthorized() async {
    context.read<AuthState>().clearSession();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text(
            'Sesi berakhir atau token tidak valid. Silakan login kembali.',
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    await ensureLoggedIn(context);
  }

  Future<void> _toggleStar() async {
    final isLoggedIn = await ensureLoggedIn(context);
    if (!isLoggedIn || !mounted || _education.id == null) return;

    final token = context.read<AuthState>().token!;
    final apiClient = context.read<ApiClient>();

    setState(() {
      _isProcessing = true;
    });

    try {
      final updated = await apiClient.toggleEducationStar(
        id: _education.id!,
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _education = updated;
        _hasChanges = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              updated.isStarred ? 'Berhasil memberi star!' : 'Star dibatalkan.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _handleUnauthorized();
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(e.message),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _showEditDialog() async {
    final isLoggedIn = await ensureLoggedIn(context);
    if (!isLoggedIn || !mounted || _education.id == null) return;

    final schoolController = TextEditingController(text: _education.school);
    final degreeController = TextEditingController(text: _education.degree);
    final fieldController = TextEditingController(
      text: _education.fieldOfStudy,
    );
    final formKey = GlobalKey<FormState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Edukasi'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: schoolController,
                  decoration: const InputDecoration(labelText: 'Institusi'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: degreeController,
                  decoration: const InputDecoration(labelText: 'Jenjang/Gelar'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
                ),
                const SizedBox(height: 8.0),
                TextFormField(
                  controller: fieldController,
                  decoration: const InputDecoration(labelText: 'Bidang Studi'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(dialogContext, true);
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) {
      schoolController.dispose();
      degreeController.dispose();
      fieldController.dispose();
      return;
    }

    final token = context.read<AuthState>().token!;
    final apiClient = context.read<ApiClient>();

    setState(() {
      _isProcessing = true;
    });

    try {
      final updated = await apiClient.updateEducation(
        id: _education.id!,
        data: {
          'school': schoolController.text.trim(),
          'degree': degreeController.text.trim(),
          'field_of_study': fieldController.text.trim(),
        },
        token: token,
      );
      if (!mounted) return;
      setState(() {
        _education = updated;
        _hasChanges = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Edukasi berhasil diperbarui!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _handleUnauthorized();
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(e.message),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } finally {
      schoolController.dispose();
      degreeController.dispose();
      fieldController.dispose();
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  Future<void> _deleteEducation() async {
    final isLoggedIn = await ensureLoggedIn(context);
    if (!isLoggedIn || !mounted || _education.id == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Edukasi?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus ${_education.school}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    final token = context.read<AuthState>().token!;
    final apiClient = context.read<ApiClient>();

    setState(() {
      _isProcessing = true;
    });

    try {
      await apiClient.deleteEducation(id: _education.id!, token: token);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Edukasi berhasil dihapus!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        await _handleUnauthorized();
      } else {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(e.message),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();
    final canEdit = authState.isSuperuser || authState.isEditor;
    final canDelete = authState.isSuperuser;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          Navigator.pop(context, _hasChanges);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Detail Edukasi',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: Theme.of(context).colorScheme.primary,
          foregroundColor: Colors.white,
          actions: [
            if (canEdit)
              IconButton(
                icon: const Icon(Icons.edit),
                tooltip: 'Edit Edukasi',
                onPressed: _isProcessing ? null : _showEditDialog,
              ),
            if (canDelete)
              IconButton(
                icon: const Icon(Icons.delete),
                tooltip: 'Hapus Edukasi',
                onPressed: _isProcessing ? null : _deleteEducation,
              ),
          ],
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
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26.0,
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        child: const Icon(Icons.school, size: 28.0),
                      ),
                      const SizedBox(width: 14.0),
                      Expanded(
                        child: Text(
                          _education.school,
                          style: const TextStyle(
                            fontSize: 20.0,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 28.0),
                  _buildDetailItem(
                    Icons.workspace_premium_outlined,
                    'Jenjang / Gelar',
                    _education.degree,
                  ),
                  _buildDetailItem(
                    Icons.menu_book_outlined,
                    'Bidang Studi',
                    _education.fieldOfStudy,
                  ),
                  _buildDetailItem(
                    Icons.calendar_today_outlined,
                    'Tahun Mulai',
                    _education.startYear?.toString() ?? '-',
                  ),
                  _buildDetailItem(
                    Icons.event_available_outlined,
                    'Tahun Selesai',
                    _education.endYear?.toString() ?? 'Masih Berlangsung',
                  ),
                  _buildDetailItem(
                    Icons.star_outline,
                    'Jumlah Star',
                    '${_education.starCount}',
                  ),
                  _buildDetailItem(
                    Icons.people_outline,
                    'Diberi Star Oleh',
                    _education.starredByNames.isEmpty
                        ? 'Belum ada'
                        : _education.starredByNames,
                  ),
                  const SizedBox(height: 20.0),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _education.isStarred
                            ? Colors.amber[700]
                            : Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                      ),
                      onPressed: _isProcessing ? null : _toggleStar,
                      icon: Icon(
                        _education.isStarred ? Icons.star : Icons.star_border,
                      ),
                      label: Text(
                        _education.isStarred
                            ? 'Batalkan Star (${_education.starCount})'
                            : 'Beri Star (${_education.starCount})',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20.0, color: Colors.indigo),
          const SizedBox(width: 12.0),
          Expanded(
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
                  value,
                  style: const TextStyle(
                    fontSize: 15.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
