# Catatin

<img src="assets/brand/catatin_logo.svg" width="96" alt="Logo Catatin" />

**Catatin** adalah aplikasi Android (Flutter) untuk membantu mahasiswa mengatur kegiatan kuliah dari satu tempat:

- **Tugas**: catat tugas beserta tenggat dan mata kuliahnya, tandai selesai, dan lihat ringkasannya.
- **Mata kuliah & absensi**: atur jadwal mata kuliah (dosen, ruang, hari, jam), tambah mata kuliah baru langsung dari dropdown form, serta catat jumlah ketidakhadiran (*tidak masuk*) beserta batas maksimalnya.
- **Kalender & jadwal kuliah**: lihat agenda harian bersama tenggat tugas.
- **Flashcard**: buat kartu tanya-jawab per mata kuliah, pilih banyak kartu sekaligus (*multiselect*) untuk hapus massal, lalu belajar lewat mode *study* dengan animasi flip kartu 3D.
- **Catatan**: tulis catatan dan kaitkan dengan mata kuliah.
- **Profil**: ubah nama dan foto profil, lalu keluar.

Aplikasi berjalan **sepenuhnya offline**: tidak ada server, tidak ada akun, dan tidak meminta izin internet. Tombol "Mulai" langsung membuat sesi di perangkat sebagai "Pengguna Catatin" (nama bisa diubah di Profil). Semua data disimpan sebagai file JSON di perangkat.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Bahasa & framework | Dart `^3.14`, Flutter (stable), target Android |
| UI | `material_ui`, font Plus Jakarta Sans (OFL, dibundel), `flutter_svg` |
| State management | `flutter_riverpod` 3 (`AsyncNotifier` per fitur) |
| Navigasi | `go_router` (`StatefulShellRoute` untuk tab bawah + redirect login) |
| Penyimpanan | File JSON lokal lewat `path_provider` (`LocalStore`) |
| Lainnya | `intl` (format tanggal `id_ID`), `image_picker` (foto profil) |
| Test | `flutter_test` (unit & widget test), `flutter_lints` |

## Struktur proyek

```
lib/
  main.dart            titik masuk: siapkan LocalStore, auth lokal, locale id_ID
  app.dart             MaterialApp.router + tema
  core/
    router/            definisi rute go_router (tab + layar penuh)
    storage/           LocalStore: satu file JSON per koleksi, tulis atomik
    ui/                widget bersama (kartu, tombol, top bar, nav, dialog, state kosong/gagal)
    ui/theme/          token desain (CatatinColors, buildTheme) → dipakai lewat context.cc
    format.dart, validation.dart, riverpod.dart
  features/
    auth/ courses/ tasks/ calendar/ flashcards/ notes/ profile/
      domain/          model + repository abstrak + provider
      data/            implementasi repository berbasis LocalStore
      ui/              layar, widget, dan controller (AsyncNotifier)
assets/
  brand/               logo aplikasi (SVG)
  fonts/               Plus Jakarta Sans + lisensi OFL
android/               proyek Android (ikon launcher, manifest, Gradle)
test/
  core/                router, storage, tema, widget bersama, penjaga warna mentah
  features/            test per fitur (model, controller, layar)
  fakes/               repository in-memory untuk widget test
  helpers/             pumpApp dan picker palsu
```

## Alur kerja aplikasi

### Alur pengguna

1. **Mulai**: saat belum masuk, router mengarahkan ke `/login`. Tombol "Mulai" langsung membuat sesi lokal.
2. **Beranda**: setelah masuk, pengguna tiba di tab **Tugas** (`/tasks`). Navigasi bawah berisi 5 tab: Tugas, Kalender, Flashcard, Catatan, Profil.
3. **Form & editor** (tambah tugas, mata kuliah, flashcard, catatan, mode belajar) dibuka sebagai layar penuh di atas tab. Mata kuliah baru juga bisa ditambahkan langsung lewat dropdown mata kuliah di form.
4. **Keluar** dari Profil menghapus sesi (data tetap ada di perangkat), dan router otomatis kembali ke `/login`.

| Rute | Layar |
|---|---|
| `/login` | Layar pembuka (tombol Mulai) |
| `/tasks`, `/tasks/new` | Daftar tugas, tambah tugas |
| `/courses`, `/courses/new`, `/courses/:id` | Daftar mata kuliah & catatan absensi, form mata kuliah |
| `/calendar` | Kalender agenda harian & tenggat tugas |
| `/flashcards`, `/flashcards/new`, `/flashcards/study?course=` | Daftar kartu (mendukung pilih banyak untuk hapus massal), tambah kartu, mode belajar |
| `/notes`, `/notes/new`, `/notes/:id` | Daftar catatan, editor |
| `/profile` | Profil |

### Alur data

```
UI (layar/widget)
  → Controller (AsyncNotifier, Riverpod)
    → Repository abstrak (domain/)
      → Repository lokal (data/)
        → LocalStore → file JSON di perangkat
```

- Layar membaca state dari controller. Aksi pengguna (tambah, centang, hapus) memanggil method controller.
- Controller memanggil repository, lalu memperbarui state, baik secara optimistis maupun dengan memuat ulang.
- Repository hanya didefinisikan sebagai antarmuka di `domain/`, sehingga test bisa menggantinya dengan *fake* in-memory.
- `LocalStore` menulis setiap koleksi secara berurutan dan atomik (file sementara + rename), jadi file tidak pernah setengah tertulis.

### Penyimpanan data

Semua data ada di folder dokumen aplikasi, subfolder `catatin/`:

| File | Isi |
|---|---|
| `session.json` | status masuk |
| `profile.json` | nama dan path foto profil |
| `courses.json`, `tasks.json`, `flashcards.json`, `notes.json` | data per fitur |
| `files/avatar_*.jpg` | foto profil |

Tidak ada sinkronisasi ke server. Data ikut **Auto Backup Android** (`allowBackup` aktif secara default): bila pengguna mengaktifkan cadangan di perangkatnya, data aplikasi dicadangkan ke akun Google mereka dan dipulihkan saat aplikasi dipasang ulang. Menghapus aplikasi atau memilih "Hapus data" di pengaturan Android menghapus data di perangkat.

## Desain

- Warna hanya didefinisikan di `lib/core/ui/theme/` (ungu `#6C52E7`), `courseColors`, dan `taskMarkerColor`. Layar dan widget memakai token lewat `context.cc`. Aturan ini dijaga oleh `test/core/no_raw_colors_test.dart`.
- Mockup Figma: https://www.figma.com/design/S5stJThIlKpGsAjwiymsBp?node-id=28-45
- Prototype: https://www.figma.com/design/S5stJThIlKpGsAjwiymsBp?node-id=28-46

## Cara menjalankan

Prasyarat: Flutter SDK (channel stable, Dart `^3.14`), Android SDK, dan emulator atau perangkat Android dengan USB debugging aktif.

```bash
flutter pub get          # pasang dependency
flutter devices          # pastikan emulator/perangkat terdeteksi
flutter run              # jalankan dalam mode debug
```

Tidak perlu `env.json`, akun, atau konfigurasi server.

## Build untuk Play Store

Play Store hanya menerima **Android App Bundle (`.aab`)** yang ditandatangani dengan kunci upload milikmu.

1. **Buat kunci upload** (sekali saja, simpan file `.jks` dan password-nya baik-baik; jika hilang kamu tidak bisa memperbarui aplikasi tanpa proses reset kunci di Play Console):

   ```bash
   keytool -genkey -v -keystore ~/keys/catatin-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```

2. **Salin** `android/key.properties.example` menjadi `android/key.properties`, lalu isi password, alias, dan path `.jks`. File `key.properties` dan `*.jks` sudah di-ignore git.

3. **Naikkan versi** di `pubspec.yaml` setiap unggahan baru (angka setelah `+` wajib naik), misalnya `1.0.1+2`.

4. **Build**:

   ```bash
   flutter build appbundle --release
   # hasil: build/app/outputs/bundle/release/app-release.aab
   ```

Tanpa `android/key.properties`, build release memakai kunci debug: tetap bisa dijalankan di perangkat, tetapi **ditolak Play Console**.

## Test

```bash
flutter analyze                                  # cek lint & analisis statis
flutter test                                     # jalankan semua test
flutter test test/features/tasks                 # test satu fitur
flutter test test/features/auth/login_screen_test.dart   # satu file
```

- **Unit test** untuk model, validasi, format, pengelompokan tugas, dan entri kalender.
- **Widget test** untuk setiap layar, memakai repository *fake* di `test/fakes/`.
- **Test penyimpanan** untuk `LocalStore` dan repository lokal (di folder sementara), plus satu test alur aplikasi utuh (`test/core/local_app_test.dart`).