# MyPortfolio Mobile

[![MyPortfolio Mobile CI/CD](https://github.com/adindamddya/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/adindamddya/myportofolio_mobile/actions/workflows/main.yaml)

Aplikasi portofolio mobile berbasis Flutter untuk mata kuliah Pemrograman Berbasis Platform (CSGE602022), Fakultas Ilmu Komputer, Universitas Indonesia, Semester Gasal 2026/2027.

**Nama**: Adinda Madya Aliyah  
**NPM**: 2506656362  
**Kelas**: PBP C  
**Repositori Backend Django**: [https://github.com/adindamddya/myportofolio](https://github.com/adindamddya/myportofolio)  
**URL API Production (PWS)**: [https://adinda-madya-myportofolio.pws.cs.ui.ac.id](https://adinda-madya-myportofolio.pws.cs.ui.ac.id)  

---

## 📱 Tentang Proyek

Aplikasi **MyPortfolio Mobile** adalah versi aplikasi mobile dari website portofolio pribadi yang sebelumnya dibangun menggunakan Django. Aplikasi ini dibangun dengan framework **Flutter** dan bahasa pemrograman **Dart**, menerapkan arsitektur *clean code*, modularitas berkas, Material Design 3, navigasi multi-halaman (*routing stack*), serta formulir interaktif dengan validasi data yang ketat.

### 🌟 Fitur Utama
- **Halaman Utama (Home)**: Menampilkan kartu profil identitas pemilik (`InfoCard`) dan kisi tombol aksi portofolio (`ItemCard`) dengan warna tema unik.
- **Navigasi Drawer Global (`LeftDrawer`)**: Akses cepat ke halaman utama dan formulir-formulir portofolio dari layar mana pun.
- **Formulir Edukasi (`EducationFormPage`)**: Input data riwayat pendidikan (Institusi, Gelar/Jenjang, Bidang Studi, Tahun Mulai, Tahun Selesai) lengkap dengan validasi komprehensif, tombol *Reset*, dan *AlertDialog* ringkasan isian.
- **Formulir Proyek (`ProjectFormPage`)**: Input data proyek portofolio (Judul, Deskripsi, Tech Stack, URL) dengan validasi dan konfirmasi ringkasan data.

---

## 📁 Struktur Direktori Proyek

Proyek ini menerapkan pemisahan logika dan tampilan secara modular (*separation of concerns*) sesuai standar kurikulum PBP:

```text
myportofolio_mobile/
├── lib/
│   ├── main.dart               # Titik masuk utama aplikasi & konfigurasi ThemeData global
│   ├── screens/                # Layar / Halaman aplikasi
│   │   ├── menu.dart           # Layar beranda (MyHomePage)
│   │   ├── education_form.dart # Layar formulir Tambah Edukasi (Tugas 8)
│   │   └── project_form.dart   # Layar formulir Tambah Proyek (Tutorial 09)
│   └── widgets/                # Komponen widget reusable (dapat digunakan kembali)
│       ├── info_card.dart      # Kartu informasi profil ringkas (NPM, Nama, Kelas)
│       ├── item_card.dart      # Kartu aksi tombol menu berikon & interaktif
│       └── left_drawer.dart    # Komponen navigasi samping (Drawer)
├── test/
│   └── widget_test.dart        # Pengujian smoke test widget otomatis
├── pubspec.yaml                # Manifes dependensi & konfigurasi proyek
└── README.md                   # Dokumentasi proyek & refleksi tugas
```

---

## 📅 Progres Mingguan Pengembangan (Weekly Progress)

- **Minggu 7 (Individual Assignment 7)**:
  - Inisialisasi dasar Flutter project `myportofolio_mobile`.
  - Mengonfigurasi tema global Material 3 (`ColorScheme.fromSeed(seedColor: Colors.indigo, secondary: Colors.amber[700])`).
  - Menerapkan arsitektur `StatelessWidget` pada halaman beranda `MyHomePage`.
  - Membuat kartu profil pemilik (`InfoCard`) dan kisi tombol navigasi (`ItemCard`) dengan diferensiasi warna latar.
- **Minggu 8 (Individual Assignment 8)**:
  - Melakukan *refactoring* arsitektur kode secara modular ke dalam direktori `lib/screens/` dan `lib/widgets/`.
  - Membangun menu navigasi samping (`LeftDrawer`) global terintegrasi pada seluruh layar.
  - Membangun formulir `EducationFormPage` berbasis `StatefulWidget`, `Form`, dan `GlobalKey<FormState>`.
  - Menerapkan validasi input teks multi-kolom yang ketat (anti-spasi kosong, limit karakter, dan komparasi rentang tahun 1900–2100).
  - Mengintegrasikan modal `AlertDialog` ringkasan data, tombol *Reset*, dan *SnackBar* umpan balik visual interaktif.
  - Memastikan *zero warnings/errors* pada `flutter analyze` dan kelulusan 100% pada *widget smoke tests*.
- **Minggu 9 (Individual Assignment 9)**:
  - Mengimplementasikan model JSON `@JsonSerializable(fieldRename: FieldRename.snake)` untuk `Education` dan `Project` dengan *code generation* `build_runner`.
  - Membangun `ApiClient` terpusat dengan `ApiException` dan `AuthState` berbasis DRF Token yang disediakan melalui `MultiProvider`.
  - Mengintegrasikan endpoint publik `GET` dan endpoint terautentikasi `POST`, `PATCH`, `DELETE`, serta toggle `star` dengan penanganan HTTP 401 otomatis.
  - Membangun `EducationListPage` (`FutureBuilder` + `RefreshIndicator` + state loading/error/empty), `EducationDetailPage`, `LoginPage`, dan `RegisterPage`.
  - Menambahkan unit test `MockClient` untuk `ApiClient` dan menyiapkan pipeline CI/CD GitHub Actions (`.github/workflows/main.yaml`) menggunakan `very_good_workflows` + unggah artefak `app-release-apk`.

---

## 🚀 Panduan Menjalankan Aplikasi

### Prasyarat
- Flutter SDK (versi 3.13 ke atas)
- Google Chrome atau Android Studio (Emulator)
- Server Backend Django (`myportofolio`) yang aktif

### Langkah Menjalankan
1. *Clone* repositori ini:
   ```bash
   git clone https://github.com/adindamddya/myportofolio_mobile.git
   cd myportofolio_mobile
   ```
2. Pasang seluruh dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan *code generation* untuk menghasilkan berkas `*.g.dart`:
   ```bash
   dart run build_runner build --delete-conflicting-outputs
   ```
4. Jalankan aplikasi dengan konfigurasi `API_BASE_URL`:
   - Untuk **Google Chrome** terhubung ke server Django lokal:
     ```bash
     flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
     ```
   - Untuk **Android Emulator** terhubung ke server Django lokal:
     ```bash
     flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000
     ```
   - Untuk terhubung ke server **Production (PWS)**:
     ```bash
     flutter run -d chrome --dart-define=API_BASE_URL=https://adinda-madya-myportofolio.pws.cs.ui.ac.id
     ```
5. Jalankan analisis kode statis, pengecekan format, dan pengujian unit/widget:
   ```bash
   dart format --output=none --set-exit-if-changed .
   flutter analyze
   flutter test
   ```

---

## 📝 Jawaban Pertanyaan Reflektif

### Tugas 7

1. **Jelaskan apa itu *stateless widget* dan *stateful widget*, serta jelaskan perbedaan dari keduanya!**
   - **StatelessWidget**: Widget yang bersifat statis dan tidak memiliki keadaan (*state*) internal yang dapat berubah selama masa hidupnya. Seluruh konfigurasi dan propertinya bersifat final/tetap setelah diinisialisasi. Widget ini cocok digunakan untuk elemen antarmuka yang tampilannya hanya bergantung pada informasi konfigurasi awal atau data dari widget induknya, seperti teks statis, ikon, dan kartu informasi pemilik (`InfoCard`).
   - **StatefulWidget**: Widget yang bersifat dinamis dan dapat mempertahankan serta mengubah keadaannya (*state*) selama aplikasi berjalan. Widget ini memiliki objek `State` pendamping yang dapat diperbarui kapan saja melalui pemanggilan fungsi `setState()`. Ketika `setState()` dipanggil, Flutter akan menjadwalkan pembangunan ulang (*rebuild*) pada antarmuka widget untuk mencerminkan nilai data terbaru. Widget ini cocok untuk formulir input interaktif, penghitung, atau komponen dengan animasi.
   - **Perbedaan Utama**: `StatelessWidget` tidak memiliki objek `State` dan method `build()`-nya dijalankan satu kali saat widget dibuat, sedangkan `StatefulWidget` mengelola objek `State` yang dapat memutasi data dan memicu `build()` berulang kali sesuai perubahan interaksi pengguna.

2. **Sebutkan widget apa saja yang kamu gunakan pada proyek ini dan jelaskan fungsinya!**
   - `MaterialApp`: Widget root aplikasi yang membungkus keseluruhan antarmuka Material Design, menyediakan tema global, routing, dan judul aplikasi.
   - `Scaffold`: Struktur dasar visual tata letak halaman Material, menyediakan slot untuk `appBar`, `drawer`, `body`, dan mekanisme notifikasi `SnackBar`.
   - `AppBar`: Bar bagian atas halaman yang menampilkan judul aplikasi serta tombol drawer / navigasi kembali.
   - `Padding`: Memberikan ruang jarak di sekeliling widget anaknya agar tampilan tidak menempel ke tepi layar.
   - `Column`: Menyusun widget-widget anaknya secara vertikal dari atas ke bawah.
   - `Row`: Menyusun widget-widget anaknya secara horizontal dari kiri ke kanan.
   - `Center`: Memosisikan widget anaknya tepat di tengah ruang yang tersedia.
   - `Text`: Menampilkan teks string dengan gaya tipografi tertentu.
   - `Card`: Menampilkan container dengan efek elevasi visual (bayangan) untuk kartu informasi.
   - `Container`: Widget pembungkus serbaguna untuk mengatur lebar, padding, dan dekorasi.
   - `GridView.count`: Menampilkan daftar widget anak dalam bentuk kisi/grid dengan jumlah kolom tetap (3 kolom).
   - `Material`: Menyediakan kanvas Material untuk warna latar kartu dan efek visual.
   - `InkWell`: Memberikan respons interaktif berupa animasi riak (*ripple effect*) ketika kartu ditekan oleh pengguna.
   - `Icon`: Menampilkan simbol grafis berbasis font icon bawaan Material Icons.
   - `SnackBar`: Notifikasi bar sementara yang muncul di bagian bawah layar untuk memberi umpan balik interaksi kepada pengguna.

3. **Apa fungsi dari `setState()`? Jelaskan variabel apa saja yang dapat terdampak oleh fungsi tersebut!**
   - Fungsi `setState()` memberi tahu framework Flutter bahwa telah terjadi perubahan pada keadaan internal objek `State`. Panggilan ini menyebabkan Flutter menjadwalkan eksekusi ulang pada method `build()` dari widget tersebut sehingga UI diperbarui sesuai dengan nilai variabel yang baru.
   - Variabel yang terdampak adalah seluruh variabel instans yang dideklarasikan di dalam kelas `State` terkait dan digunakan untuk merender tampilan antarmuka (misalnya variabel penampung input teks `_school`, `_degree`, status loading, atau nilai counter). Variabel lokal di dalam fungsi atau variabel final pada widget tidak terpengaruh oleh `setState()`.

4. **Jelaskan perbedaan antara `const` dan `final` keyword pada Dart!**
   - **`final`**: Menandakan bahwa nilai variabel hanya dapat diinisialisasi satu kali dan nilainya tidak dapat diubah lagi setelah ditetapkan. Nilai `final` dapat diketahui saat *runtime* (misalnya hasil fungsi, waktu sekarang, atau input pengguna).
   - **`const`**: Bersifat lebih ketat daripada `final`, di mana nilai variabel harus sudah dapat diketahui secara pasti pada saat kompilasi (*compile-time constant*). Widget atau objek yang dideklarasikan dengan `const` akan dialokasikan ke memori kanonikal tunggal (*canonical instance*), sehingga Flutter tidak perlu mengalokasikan ulang objek yang sama berulang kali saat pembangunan UI, yang membantu meningkatkan performa aplikasi.

---

### Tugas 8

1. **Jelaskan perbedaan antara `Navigator.push()`, `Navigator.pushReplacement()`, dan `Navigator.pop()`. Metode apa yang digunakan untuk membuka formulir dari kartu aksi? Jelaskan juga bagaimana opsi Home di drawer membawa pengguna kembali ke halaman utama.**
   - **`Navigator.push()`**: Menambahkan (*push*) sebuah route/halaman baru ke atas tumpukan navigasi (*navigation stack*). Halaman sebelumnya tetap tersimpan di dalam stack di bawah halaman baru, sehingga pengguna dapat kembali ke halaman sebelumnya menggunakan tombol kembali (*Back button*) pada AppBar atau gestur perangkat.
   - **`Navigator.pushReplacement()`**: Mengganti (*replace*) halaman yang sedang aktif di puncak stack dengan halaman baru. Halaman lama dibuang dari stack dan posisinya digantikan oleh halaman baru, sehingga pengguna tidak dapat kembali ke halaman lama dengan tombol back biasa.
   - **`Navigator.pop()`**: Menghapus (*pop*) halaman yang berada di puncak stack saat ini, sehingga pengguna kembali ke halaman yang berada tepat di bawahnya dalam stack navigasi. Method ini juga digunakan untuk menutup dialog (`AlertDialog`) atau drawer.
   - **Membuka formulir dari kartu aksi**: Menggunakan **`Navigator.push()`** agar halaman utama tetap berada di dalam stack navigasi. Dengan demikian, ketika formulir terbuka, tombol kembali bawaan pada `AppBar` secara otomatis muncul dan pengguna dapat dengan mudah kembali ke halaman utama.
   - **Opsi Home di Drawer**: Menggunakan **`Navigator.pushReplacement()`** menuju `MyHomePage()`. Penggunaan `pushReplacement()` memastikan halaman formulir lama digantikan oleh `MyHomePage()`, sehingga stack navigasi tidak menumpuk halaman berulang kali saat pengguna berpindah-pindah antar menu drawer.

2. **Bagaimana susunan `Scaffold`, `AppBar`, dan `Drawer` membantu menjaga struktur halaman tetap konsisten? Berikan satu contoh penggunaan warna tema portofolio di lebih dari satu halaman.**
   - Susunan `Scaffold`, `AppBar`, dan `Drawer` menerapkan prinsip arsitektur Material Design yang konsisten:
     - `Scaffold` menyediakan kerangka kerja kanonikal (tata letak standar) untuk setiap layar aplikasi, memastikan posisi bar atas, area isi (*body*), dan menu samping (*drawer*) berada di koordinat yang seragam.
     - `AppBar` menampilkan identitas visual terpadu di setiap halaman dengan teks judul tebal putih dan tombol akses navigasi (menu drawer atau tombol kembali).
     - `Drawer` (`LeftDrawer`) bertindak sebagai komponen navigasi global yang dapat digunakan kembali (*reusable widget*) di berbagai halaman (`MyHomePage`, `EducationFormPage`, dan `ProjectFormPage`), sehingga pengguna selalu menemukan menu navigasi yang sama di mana pun mereka berada.
   - **Contoh konsistensi warna tema**: Warna primer portofolio didefinisikan satu kali di `lib/main.dart` melalui `ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo, secondary: Colors.amber[700]))`. Di setiap halaman (`menu.dart`, `education_form.dart`, `project_form.dart`, dan `left_drawer.dart`), warna tersebut diakses secara dinamis menggunakan `Theme.of(context).colorScheme.primary` untuk latar belakang `AppBar` dan `DrawerHeader`, serta tombol "Simpan". Jika warna dasar aplikasi diubah di `main.dart`, seluruh halaman akan otomatis beradaptasi tanpa perlu mengubah kode satu per satu.

3. **Mengapa tata letak tersebut dipilih untuk formulir? Jelaskan peran widget pengatur jarak dan widget penggulir ketika ruang layar terbatas.**
   - Formulir disusun menggunakan kombinasi `SingleChildScrollView`, `Column`, dan `Padding` karena formulir terdiri dari serangkaian field input vertikal yang membutuhkan ruang visual memadai serta fleksibilitas terhadap ukuran layar yang beragam (misalnya ponsel layar kecil atau orientasi landscape).
   - **Peran widget penggulir (`SingleChildScrollView`)**: Mencegah terjadinya galat *bottom overflow* (*render overflow*) ketika papan ketik virtual (*soft keyboard*) muncul di layar. Saat keyboard aktif, tinggi area tampilan menyusut secara drastis. Dengan `SingleChildScrollView`, seluruh isi formulir dan tombol "Simpan" tetap dapat digulir ke atas sehingga pengguna dapat mengisi setiap field dan menekan tombol tanpa terhalang keyboard.
   - **Peran widget pengatur jarak (`Padding`)**: Memberikan ruang bernapas (*whitespace*) di sekeliling setiap `TextFormField` dan tombol aksi. Hal ini mencegah elemen input saling menempel ke tepi layar atau satu sama lain, membuat antarmuka lebih nyaman dibaca (*legible*), serta mempermudah jari pengguna untuk menyentuh area input (*touch target*).

4. **Apa peran `GlobalKey<FormState>`, `validator`, dan `validate()` saat tombol Simpan ditekan? Berikan satu contoh nilai yang ditolak oleh validasi dan jelaskan mengapa memilih jenis input atau papan ketik saja belum cukup.**
   - **`GlobalKey<FormState>`**: Kunci unik global yang memberikan akses ke objek `FormState` internal dari widget `Form`. Kunci ini memungkinkan kode di luar form (misalnya pada callback `onPressed` tombol Simpan) untuk mengidentifikasi dan memicu operasi pada seluruh form.
   - **`validator`**: Fungsi logika yang dipasang pada masing-masing `TextFormField` untuk memeriksa keabsahan nilai input. Fungsi ini mengembalikan string pesan kesalahan jika input tidak valid, atau `null` jika lolos validasi.
   - **`validate()`**: Method pada `FormState` yang dipanggil melalui `_formKey.currentState!.validate()`. Saat dieksekusi, method ini menjalankan seluruh fungsi `validator` dari semua field di dalam form secara serentak. Jika ada minimal satu field yang mengembalikan string error, form ditandai tidak valid, pesan kesalahan ditampilkan di bawah masing-masing kolom, dan proses penyimpanan dihentikan.
   - **Contoh nilai yang ditolak**: Nilai string yang hanya berisi spasi kosong (misalnya `"   "`) pada kolom nama institusi, atau nilai angka tahun seperti `"1850"` atau teks `"abc"` pada kolom tahun mulai.
   - **Mengapa jenis input / papan ketik saja belum cukup**: Mengatur `keyboardType: TextInputType.number` hanyalah saran antarmuka (*UI hint*) kepada sistem operasi untuk menampilkan papan ketik angka, bukan mekanisme validasi data. Pengguna masih dapat menempelkan teks huruf melalui *clipboard*, memasukkan tanda baca negatif/titik, mengosongkan isian, atau memasukkan angka yang tidak masuk akal (misalnya tahun 99999). Oleh karena itu, validasi logika di sisi kode menggunakan `validator` mutlak diperlukan untuk menjamin keutuhan dan kebenaran data sebelum diproses lebih lanjut.

---

### Assignment 9

1. **Mengapa kita menggunakan `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)` alih-alih mengirim objek `Map<String, dynamic>` mentah langsung dari widget? Jelaskan satu *bug* yang dicegah atau dapat dicegah oleh pendekatan ini pada model bagianmu.**
   - **Konvensi Penamaan Silang (*Cross-Language Convention*)**: Backend Django REST Framework menggunakan konvensi `snake_case` (seperti `field_of_study`, `start_year`, `end_year`, `star_count`, `is_starred`), sedangkan konvensi standar Dart/Flutter menggunakan `lowerCamelCase` (`fieldOfStudy`, `startYear`, `endYear`, `starCount`, `isStarred`). Dengan `@JsonSerializable(fieldRename: FieldRename.snake)`, `json_serializable` secara otomatis memetakan penamaan kedua bahasa saat kompilasi melalui berkas `*.g.dart` tanpa perlu menulis kunci string secara manual yang rawan salah ketik (*typo*).
   - **`@JsonKey(includeToJson: false)`**: Menjamin bahwa atribut yang hanya dihasilkan oleh server (*server-assigned / read-only*), seperti `id`, `star_count`, `is_starred`, dan `starred_by_names`, hanya dibaca saat deserialisasi (`fromJson`) tetapi tidak pernah ikut dikirimkan dalam payload `toJson()` saat request `POST`.
   - ***Type Safety* vs `Map<String, dynamic>` Mentah**: Mengirim `Map<String, dynamic>` mentah dari widget tidak memiliki pemeriksaan tipe data saat kompilasi (*compile-time type checking*).
   - **Contoh *Bug* yang Dicegah**: Pada model `Education`, salah satu potensi *bug* yang dicegah adalah pengiriman `fieldOfStudy` dengan key salah ketik seperti `'fieldOfStudy'` (camelCase) atau `'field_study'` yang akan menyebabkan DRF menolak request (HTTP 400 Bad Request karena `field_of_study` wajib diisi) atau mengabaikannya secara diam-diam. Selain itu, jika `id: null` atau `star_count: 0` ikut terkirim di `POST` karena `Map` mentah, server bisa mengalami konflik validasi atau penimpaan field *read-only*. `json_serializable` memastikan key, tipe data (`int?` untuk `startYear`/`endYear`, `String` untuk `school`), dan pengecualian field `includeToJson: false` selalu akurat.

2. **Mengapa `Future` yang diteruskan ke `FutureBuilder` harus diinisialisasi di dalam `initState()` alih-alih langsung di dalam `build()`, dan mengapa `ApiClient` sebaiknya melempar `ApiException` daripada mengembalikan `null` pada respons HTTP non-2xx?**
   - **Mengapa `Future` Diinisialisasi di `initState()`**: Di Flutter, method `build()` dapat dipanggil berkali-kali oleh framework (misalnya saat keyboard muncul, animasi berjalan, orientasi layar berubah, atau `setState()` dipanggil). Jika pemanggilan HTTP (`apiClient.fetchEducations()`) diletakkan langsung di dalam `build()`, setiap *rebuild* akan memicu request jaringan baru berulang-ulang, menyebabkan aplikasi berkedip kembali ke indikator loading, pemborosan kuota/beban server, hingga potensi *infinite rebuild loop*. Dengan menyimpannya dalam variabel state (`late Future<List<Education>> _educationsFuture;`) di dalam `initState()`, request hanya dijalankan sekali saat halaman dibuat dan hanya diperbarui secara eksplisit saat pengguna melakukan *pull-to-refresh* atau menekan tombol *Retry*.
   - **Mengapa `ApiClient` Melempar `ApiException` daripada Mengembalikan `null`**: Mengembalikan `null` menyamarkan penyebab kegagalan yang sebenarnya—pemanggil tidak dapat membedakan apakah data memang kosong, server mengalami galat 500, input ditolak (400), atau token sudah tidak valid (401 Unauthorized). Dengan melempar `ApiException(statusCode, message)`, lapisan UI dapat membedakan jenis kesalahan secara presisi: misalnya pada `FutureBuilder` menampilkan pesan error spesifik beserta tombol *Retry*, dan pada formulir jika `statusCode == 401`, aplikasi langsung membersihkan sesi (`authState.clearSession()`) dan mengarahkan pengguna untuk login ulang.

3. **Bandingkan `SessionAuthentication` milik Django (dari Tutorial 04/07) dengan `TokenAuthentication` milik DRF (dari Tutorial 10). Mengapa `myportofolio_mobile` menggunakan `TokenAuthentication` sementara `SessionAuthentication` tetap diaktifkan pada *backend* Django?**
   - **`SessionAuthentication`**: Mengandalkan *session cookie* (`sessionid`) yang disimpan di browser dan dikirim otomatis pada setiap request ke domain yang sama, serta mewajibkan token **CSRF** (`X-CSRFToken`) pada method non-safe (`POST`, `PATCH`, `DELETE`) untuk mencegah serangan Cross-Site Request Forgery. Cocok untuk aplikasi web browser pada origin yang sama.
   - **`TokenAuthentication`**: Bersifat *stateless* tanpa cookie maupun CSRF. Klien mengirimkan token unik milik pengguna secara eksplisit melalui header HTTP `Authorization: Token <key>` pada setiap request terproteksi.
   - **Mengapa Keduanya Aktif Bersamaan**: Aplikasi mobile native (`myportofolio_mobile`) tidak menggunakan browser cookie jar secara otomatis dan berkomunikasi lintas-origin/perangkat, sehingga `TokenAuthentication` jauh lebih bersih, ringan, dan portabel untuk API mobile. Di sisi lain, halaman web portofolio Django (yang memakai AJAX `fetch()` dari browser di Tutorial 07 / Assignment 6) tetap membutuhkan `SessionAuthentication` dan mekanisme session login web yang sudah ada. DRF mendukung daftar multi-autentikasi (`[SessionAuthentication, TokenAuthentication]`) sehingga satu backend yang sama dapat melayani klien web dan klien mobile secara bersamaan tanpa merusak fitur masing-masing.

4. **Jelaskan peran job `build` (`very_good_workflows`) dan `build_apk` dalam pipeline `.github/workflows/main.yaml` milikmu (termasuk pemeriksaan apa saja yang dijalankan `very_good_workflows` di balik layar). Mengapa berkas `*.g.dart` dimasukkan ke `.gitignore` meskipun CI membutuhkannya untuk menganalisis dan membangun aplikasi?**
   - **Peran Job `build` (`VeryGoodOpenSource/very_good_workflows`)**: Merupakan *reusable workflow* standar industri untuk menjamin kualitas kode secara otomatis sebelum aplikasi dikemas. Di balik layar, job ini menjalankan serangkaian pemeriksaan ketat: mengunduh dependensi (`flutter pub get`), menjalankan langkah `setup` (`dart run build_runner build`), memeriksa format kode (`dart format --output=none --set-exit-if-changed .`), melakukan analisis statis (`flutter analyze`), serta menjalankan seluruh unit dan widget test (`flutter test`) termasuk pengecekan cakupan pengujian.
   - **Peran Job `build_apk`**: Bergantung pada keberhasilan job `build` (`needs: build`). Job ini men-checkout kode, menyiapkan Flutter SDK versi stabil, menjalankan `build_runner` untuk menghasilkan berkas `*.g.dart`, mengompilasi aplikasi menjadi berkas rilis Android (`flutter build apk --release --dart-define=API_BASE_URL=...`), lalu mengunggah hasilnya sebagai artefak GitHub Actions bernama `app-release-apk` yang dapat diunduh langsung.
   - **Mengapa `*.g.dart` Tetap Diabaikan di `.gitignore`**: Berkas `*.g.dart` adalah artefak turunan (*generated code*) hasil kompilasi `build_runner`, bukan kode sumber yang ditulis manusia. Menyimpannya di Git akan mengotori riwayat *diff* pada setiap perubahan kecil di model, berisiko memicu *merge conflict* saat kolaborasi, dan berpotensi membuat kode tidak sinkron jika pengembang lupa memperbaruinya. Karena dapat direproduksi secara deterministik kapan saja dari berkas sumber model melalui `dart run build_runner build`, praktik terbaik adalah mengecualikannya dari Git (`.gitignore`) dan membiarkan pipeline CI/CD men-generate ulang secara otomatis sebelum tahap analisis dan build.

---

## 🤖 Analisis Kritis & Keterangan Penggunaan AI (AI Disclosure)

Dalam pengerjaan Individual Assignment 8 ini, saya memanfaatkan alat bantu kecerdasan buatan (*AI Assistant* Google Antigravity / Gemini) secara etis dan bertanggung jawab sebagai sarana konsultasi teknis, akselerasi pengembangan, dan reviu kode.

### Rincian Pemanfaatan AI:
1. **Alat yang Digunakan**: Google Antigravity (berbasis model Gemini).
2. **Strategi Prompting**: Memberikan instruksi bertahap (*step-by-step contextual prompting*) yang menyertakan spesifikasi tugas, berkas model Django terdahulu, aturan rubrik penilaian, serta kriteria *linter* Flutter.
3. **Bagian yang Dibantu AI**:
   - Membantu menyusun kerangka awal `EducationFormPage` menggunakan `StatefulWidget` dan `GlobalKey<FormState>`.
   - Memberikan referensi implementasi navigasi `Navigator.push()` pada kartu beranda dan `Navigator.pushReplacement()` pada `LeftDrawer`.
   - Membantu menyusun draf awal penjelasan konsep teknis untuk keempat pertanyaan reflektif.

### Log Prompting & Contoh Interaksi AI:
Berikut adalah kutipan log prompting nyata yang digunakan selama proses pengembangan:

> **Prompt Pengguna**:
> *"Pada Tutorial 09, kita sudah membuat formulir Tambah Proyek. Pada tugas ini, buat formulir baru untuk Edukasi (Education) sesuai model Django portofolio saya (school, degree, field_of_study, start_year, end_year). Gunakan StatefulWidget, Form, dan GlobalKey<FormState>. Validasi wajib diisi, tidak boleh spasi, dan tampilkan ringkasan AlertDialog setelah tombol Simpan ditekan. Hubungkan dengan LeftDrawer dan kartu aksi di halaman utama."*
>
> **Respons AI Awal**:
> AI menghasilkan kode `EducationFormPage` dan menggabungkan widget kartu ke dalam satu berkas `menu.dart`. Pada bagian validasi, AI hanya memeriksa `value.isEmpty` tanpa memeriksa `trim().isEmpty` dan tidak melakukan validasi rentang tahun.
>
> **Perbaikan Kritis yang Dilakukan Pengembang**:
> 1. Memisahkan widget `ItemCard` dan `InfoCard` ke direktori `lib/widgets/` secara modular sesuai rubrik arsitektur kode.
> 2. Mengganti validasi menjadi `value.trim().isEmpty` untuk mencegah input hanya spasi.
> 3. Menambahkan validasi `int.tryParse()` untuk rentang tahun realistis (1900–2100) dan komparasi kronologis `endYear >= startYear`.
> 4. Menambahkan tombol *Reset*, animasi *SnackBar* hijau, dan ikon pada setiap baris *AlertDialog*.

### Analisis Kritis Keterbatasan AI & Perbaikan Manual yang Dilakukan (Tugas 8 & 9):
Meskipun AI sangat membantu dalam mempercepat penyusunan sintaks dasar, saya menemukan beberapa kelemahan dan keterbatasan AI yang memerlukan perbaikan manual secara mandiri:
- **Kecenderungan Mengabaikan Modularitas**: AI awalnya menempatkan widget `ItemCard` dan `InfoCard` bercampur di dalam `lib/screens/menu.dart`. Saya melakukan *refactoring* manual dengan memisahkan kedua widget tersebut ke dalam berkas tersendiri di `lib/widgets/item_card.dart` dan `lib/widgets/info_card.dart` agar memenuhi kriteria nilai tertinggi pada rubrik struktur kode PBP.
- **Ketergantungan Plugin Native pada Windows (`shared_preferences`)**: Saran awal AI menyertakan `shared_preferences` yang memicu kegagalan *symlink* pada Windows tanpa Developer Mode. Saya mengevaluasi ulang kebutuhan dan menghapus plugin tersebut sehingga `AuthState` tetap murni berbasis memori (*lightweight*) tanpa mengorbankan fungsionalitas.
- **Integrasi `build_runner` pada `very_good_workflows` CI**: AI sempat melewatkan fakta bahwa berkas `*.g.dart` diabaikan oleh `.gitignore` sehingga pipeline `very_good_workflows` akan gagal jika langsung menganalisis tanpa code generation. Saya menambahkan parameter `setup: dart run build_runner build --delete-conflicting-outputs` dan `coverage_excludes: '**/*.g.dart'` secara eksplisit di `.github/workflows/main.yaml`.
- **Validasi Angka dan Relasi Waktu yang Kurang Ketat**: Kode generator AI awal hanya memeriksa `isEmpty` pada kolom tahun. Saya menambahkan validasi manual menggunakan `int.tryParse()` dengan batas rentang realistis (1900–2100) serta logika komparasi `parsedEnd < parsedStart`.
- **Pengujian Otomatis dengan `MockClient`**: Untuk memastikan `ApiClient` andal dalam menangani respons 2xx dan error 401 tanpa bergantung pada server aktif saat CI berjalan, saya menulis unit test independen di `test/api_client_test.dart` menggunakan `MockClient`.
