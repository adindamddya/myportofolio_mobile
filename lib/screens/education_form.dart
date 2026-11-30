import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

/// Halaman formulir untuk menambahkan data riwayat edukasi portofolio ke API DRF.
/// Memerlukan autentikasi token melalui [ensureLoggedIn].
class EducationFormPage extends StatefulWidget {
  /// Membuat instance [EducationFormPage].
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _school = '';
  String _degree = '';
  String _fieldOfStudy = '';
  String _startYear = '';
  String _endYear = '';
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !context.read<AuthState>().isLoggedIn) {
        ensureLoggedIn(context);
      }
    });
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      _school = '';
      _degree = '';
      _fieldOfStudy = '';
      _startYear = '';
      _endYear = '';
    });
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final isLoggedIn = await ensureLoggedIn(context);
    if (!isLoggedIn || !mounted) return;

    final authState = context.read<AuthState>();
    final apiClient = context.read<ApiClient>();
    final token = authState.token;
    if (token == null || token.isEmpty) return;

    setState(() {
      _isSubmitting = true;
    });

    final education = Education(
      school: _school.trim(),
      degree: _degree.trim(),
      fieldOfStudy: _fieldOfStudy.trim(),
      startYear: int.tryParse(_startYear.trim()),
      endYear: _endYear.trim().isEmpty ? null : int.tryParse(_endYear.trim()),
    );

    try {
      final created = await apiClient.createEducation(
        education: education,
        token: token,
      );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8.0),
                Text('Edukasi Tersimpan', style: TextStyle(fontSize: 18.0)),
              ],
            ),
            content: SingleChildScrollView(
              child: ListBody(
                children: [
                  _buildSummaryRow(Icons.school, 'Institusi', created.school),
                  _buildSummaryRow(
                    Icons.workspace_premium,
                    'Jenjang',
                    created.degree,
                  ),
                  _buildSummaryRow(
                    Icons.menu_book,
                    'Bidang Studi',
                    created.fieldOfStudy,
                  ),
                  _buildSummaryRow(
                    Icons.calendar_today,
                    'Tahun Mulai',
                    created.startYear?.toString() ?? '-',
                  ),
                  _buildSummaryRow(
                    Icons.event_available,
                    'Tahun Selesai',
                    created.endYear?.toString() ?? 'Masih Berlangsung',
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text(
                  'OK',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      );
      if (!mounted) return;
      _resetForm();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Data edukasi berhasil disimpan ke server!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      if (Navigator.canPop(context)) {
        Navigator.pop(context, true);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      if (e.statusCode == 401) {
        authState.clearSession();
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text(
                'Sesi tidak valid atau kedaluwarsa (401). Silakan login kembali.',
              ),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
            ),
          );
        await ensureLoggedIn(context);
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
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Gagal mengirim data: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Form Tambah Edukasi',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  'Isi detail riwayat pendidikan Anda di bawah ini:',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.school_outlined),
                    hintText: 'Contoh: Universitas Indonesia',
                    labelText: 'Nama Institusi / Sekolah *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  maxLength: 255,
                  onChanged: (value) {
                    setState(() {
                      _school = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama institusi tidak boleh kosong!';
                    }
                    if (value.trim().length > 255) {
                      return 'Nama institusi maksimal 255 karakter!';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.workspace_premium_outlined),
                    hintText: 'Contoh: Sarjana (S1), Diploma (D3), SMA',
                    labelText: 'Jenjang / Gelar *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _degree = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Jenjang pendidikan tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.menu_book_outlined),
                    hintText: 'Contoh: Sistem Informasi, Ilmu Komputer',
                    labelText: 'Bidang Studi / Program Studi *',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      _fieldOfStudy = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Bidang studi tidak boleh kosong!';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.calendar_today_outlined),
                    hintText: 'Contoh: 2023',
                    labelText: 'Tahun Mulai *',
                    helperText: 'Format 4 digit tahun (1900 - 2100)',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      _startYear = value;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Tahun mulai tidak boleh kosong!';
                    }
                    final parsed = int.tryParse(value.trim());
                    if (parsed == null) {
                      return 'Tahun mulai harus berupa angka bulat!';
                    }
                    if (parsed < 1900 || parsed > 2100) {
                      return 'Tahun mulai harus antara 1900 dan 2100!';
                    }
                    return null;
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.event_available_outlined),
                    hintText: 'Contoh: 2027',
                    labelText: 'Tahun Selesai (Opsional)',
                    helperText: 'Kosongkan jika pendidikan masih berlangsung',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (value) {
                    setState(() {
                      _endYear = value;
                    });
                  },
                  validator: (value) {
                    if (value != null && value.trim().isNotEmpty) {
                      final parsedEnd = int.tryParse(value.trim());
                      if (parsedEnd == null) {
                        return 'Tahun selesai harus berupa angka bulat!';
                      }
                      if (parsedEnd < 1900 || parsedEnd > 2100) {
                        return 'Tahun selesai harus antara 1900 dan 2100!';
                      }
                      final parsedStart = int.tryParse(_startYear.trim());
                      if (parsedStart != null && parsedEnd < parsedStart) {
                        return 'Tahun selesai tidak boleh mendahului tahun mulai!';
                      }
                    }
                    return null;
                  },
                ),
              ),
              const SizedBox(height: 16.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reset'),
                    onPressed: _isSubmitting ? null : _resetForm,
                  ),
                  const SizedBox(width: 12.0),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 12.0,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    icon: _isSubmitting
                        ? const SizedBox(
                            height: 18.0,
                            width: 18.0,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.0,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save),
                    label: Text(
                      _isSubmitting ? 'Menyimpan...' : 'Simpan',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onPressed: _isSubmitting ? null : _submitForm,
                  ),
                ],
              ),
              const SizedBox(height: 24.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18.0, color: Colors.indigo),
          const SizedBox(width: 8.0),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(color: Colors.black87, fontSize: 13.5),
                children: [
                  TextSpan(
                    text: '$label: ',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  TextSpan(text: value),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
