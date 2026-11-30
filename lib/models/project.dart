import 'package:json_annotation/json_annotation.dart';

part 'project.g.dart';

/// Model data untuk entri proyek portofolio (Project) dari API DRF.
@JsonSerializable(fieldRename: FieldRename.snake)
class Project {
  /// Membuat instance [Project].
  const Project({
    this.id,
    required this.title,
    this.description = '',
    this.techStack = '',
    this.projectUrl = '',
    this.projectImageUrl = '',
    this.starCount = 0,
    this.isStarred = false,
    this.starredByNames = '',
  });

  /// Mengonversi JSON dari server menjadi objek [Project].
  factory Project.fromJson(Map<String, dynamic> json) =>
      _$ProjectFromJson(json);

  /// UUID proyek yang ditetapkan oleh server.
  @JsonKey(includeToJson: false)
  final String? id;

  /// Judul proyek.
  final String title;

  /// Deskripsi proyek.
  @JsonKey(defaultValue: '')
  final String description;

  /// Teknologi yang digunakan pada proyek.
  @JsonKey(defaultValue: '')
  final String techStack;

  /// Tautan URL proyek.
  @JsonKey(defaultValue: '')
  final String projectUrl;

  /// Tautan gambar proyek.
  @JsonKey(defaultValue: '')
  final String projectImageUrl;

  /// Jumlah star pada proyek (read-only dari server).
  @JsonKey(defaultValue: 0, includeToJson: false)
  final int starCount;

  /// Apakah pengguna saat ini memberi star pada proyek ini.
  @JsonKey(defaultValue: false, includeToJson: false)
  final bool isStarred;

  /// Daftar username pemberi star.
  @JsonKey(defaultValue: '', includeToJson: false)
  final String starredByNames;

  /// Mengonversi objek [Project] menjadi JSON untuk dikirim ke server.
  Map<String, dynamic> toJson() => _$ProjectToJson(this);
}
