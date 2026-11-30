import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/screens/login.dart';
import 'package:provider/provider.dart';

/// State autentikasi berbasis DRF Token yang dibagikan ke seluruh widget tree.
class AuthState extends ChangeNotifier {
  String? _token;
  String? _username;
  bool _isSuperuser = false;
  bool _isEditor = false;

  /// Token DRF pengguna saat ini (null jika belum login).
  String? get token => _token;

  /// Username pengguna yang sedang login.
  String? get username => _username;

  /// Mengembalikan true apabila pengguna memiliki token aktif.
  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  /// Apakah pengguna berhak penuh sebagai pemilik portofolio.
  bool get isSuperuser => _isSuperuser;

  /// Apakah pengguna termasuk grup Editor.
  bool get isEditor => _isEditor;

  /// Menyimpan sesi autentikasi baru setelah login/register berhasil.
  void setSession({
    required String token,
    required String username,
    bool isSuperuser = false,
    bool isEditor = false,
  }) {
    _token = token;
    _username = username;
    _isSuperuser = isSuperuser;
    _isEditor = isEditor;
    notifyListeners();
  }

  /// Menghapus sesi autentikasi saat logout atau saat token ditolak (HTTP 401).
  void clearSession() {
    _token = null;
    _username = null;
    _isSuperuser = false;
    _isEditor = false;
    notifyListeners();
  }
}

/// Memastikan pengguna sudah login sebelum mengakses fitur terproteksi.
/// Jika belum login, mengarahkan ke [LoginPage] dan mengembalikan status hasil login.
Future<bool> ensureLoggedIn(BuildContext context) async {
  final authState = context.read<AuthState>();
  if (authState.isLoggedIn) {
    return true;
  }
  final result = await Navigator.push<bool>(
    context,
    MaterialPageRoute<bool>(builder: (_) => const LoginPage()),
  );
  if (!context.mounted) return false;
  return result == true || context.read<AuthState>().isLoggedIn;
}
