import 'package:json_annotation/json_annotation.dart';

part 'education.g.dart';

/// Model data untuk entri riwayat pendidikan (Education) dari API DRF.
@JsonSerializable(fieldRename: FieldRename.snake)
class Education {
  /// Membuat instance [Education].
  const Education({
    this.id,
    required this.school,
    required this.degree,
    required this.fieldOfStudy,
    this.startYear,
    this.endYear,
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  /// Mengonversi JSON dari server menjadi objek [Education].
  factory Education.fromJson(Map<String, dynamic> json) =>
      _$EducationFromJson(json);

  /// ID unik entri yang ditetapkan oleh server.
  @JsonKey(includeToJson: false)
  final int? id;

  /// Nama institusi atau sekolah.
  final String school;

  /// Gelar atau jenjang pendidikan.
  final String degree;

  /// Bidang studi atau jurusan.
  final String fieldOfStudy;

  /// Tahun mulai pendidikan.
  final int? startYear;

  /// Tahun selesai pendidikan (opsional jika masih berlangsung).
  final int? endYear;

  /// Jumlah bintang/star pada entri ini (read-only dari server).
  @JsonKey(defaultValue: 0, includeToJson: false)
  final int starCount;

  /// Apakah pengguna saat ini sudah memberi star pada entri ini.
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isStarred;

  /// Daftar username pengguna yang memberi star.
  @JsonKey(defaultValue: '', includeToJson: false)
  final String starredByNames;

  /// Mengonversi objek [Education] menjadi JSON untuk dikirim ke server.
  Map<String, dynamic> toJson() => _$EducationToJson(this);
}
