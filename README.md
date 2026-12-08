# Catatin

<img src="assets/brand/catatin_logo.svg" width="96" alt="Logo Catatin" />

**Catatin** adalah aplikasi Android (Flutter) untuk membantu mahasiswa mengatur kegiatan kuliah dari satu tempat:

- **Tugas**: catat tugas beserta tenggat dan mata kuliahnya, tandai selesai, dan lihat ringkasannya. Ketuk tugas untuk mengubah atau menghapusnya.
- **Mata kuliah & absensi**: atur jadwal mata kuliah (dosen, ruang, hari, jam), tambah mata kuliah baru langsung dari dropdown form, serta catat jumlah ketidakhadiran (*tidak masuk*) beserta batas maksimalnya.
- **Kalender & jadwal kuliah**: lihat agenda harian bersama tenggat tugas.
- **Flashcard**: buat kartu tanya-jawab per mata kuliah, ketuk kartu untuk mengubahnya, pilih banyak kartu sekaligus (*multiselect*) untuk hapus massal, lalu belajar lewat mode *study* dengan animasi flip kartu 3D.
- **Pengulangan berjarak (*spaced repetition*)**: mode belajar hanya menampilkan kartu yang jatuh tempo. Setelah dibalik, kartu dinilai **Lupa / Ragu / Ingat**, dan jadwal ulang berikutnya dihitung otomatis (versi sederhana SM-2). Kartu yang dinilai Lupa diulang lagi di akhir sesi. Bila tidak ada yang jatuh tempo, tersedia mode latihan semua kartu tanpa mengubah jadwal.
- **Catatan**: tulis catatan dan kaitkan dengan mata kuliah.
- **Profil**: ubah nama dan foto profil, lalu keluar.
- **Notifikasi**: pengingat sebelum deadline tugas dan pengingat mingguan sebelum kelas dimulai. Waktu pengingat bisa diatur, ada saklar per jenis, dan tersedia notifikasi uji. Notifikasi yang diketuk membuka tab terkait.
- **Ganti bahasa**: Bahasa Indonesia atau English (Profil → Bahasa). Semua teks, format tanggal, dialog bawaan, dan isi notifikasi ikut berganti.
- **Ringkasan belajar**: streak hari aktif, kartu yang dipelajari, menit, dan sesi belajar 7 hari terakhir (diagram per hari), progres tugas, serta progres per mata kuliah termasuk absensi.
- **Pencarian & filter cepat**: cari di tugas, mata kuliah, flashcard, dan catatan sekaligus, dengan filter jenis dan mata kuliah. Daftar tugas punya chip filter status (belum selesai, hari ini, terlambat, selesai) dan mata kuliah, dan catatan bisa difilter per mata kuliah.
- **Ekspor/impor JSON**: cadangkan semua data (termasuk foto profil dan pengaturan) ke satu file `.json`, lalu pulihkan di HP lain.

Aplikasi berjalan **sepenuhnya offline**: tidak ada server, tidak ada akun, dan tidak meminta izin internet. Tombol "Mulai" langsung membuat sesi di perangkat sebagai "Pengguna Catatin" (nama bisa diubah di Profil). Semua data disimpan sebagai file JSON di perangkat.

## Teknologi

| Bagian | Teknologi |
|---|---|
| Bahasa & framework | Dart `^3.14`, Flutter (stable), target Android |
| UI | `material_ui`, font Plus Jakarta Sans (OFL, dibundel), `flutter_svg` |
| State management | `flutter_riverpod` 3 (`AsyncNotifier` per fitur) |
| Navigasi | `go_router` (`StatefulShellRoute` untuk tab bawah + redirect login) |
| Penyimpanan | File JSON lokal lewat `path_provider` (`LocalStore`) |
| Lokalisasi | Kelas `S` sendiri (`lib/core/l10n/strings.dart`) + `GlobalMaterialLocalizations`, bahasa `id`/`en` |
| Notifikasi | `flutter_local_notifications`, `timezone`, `flutter_timezone` (alarm *inexact*, tanpa izin alarm tepat waktu) |
| Lainnya | `intl` (format tanggal `id_ID`/`en_US`), `image_picker` (foto profil), `file_picker` (simpan/pilih file cadangan) |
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
    l10n/              teks dua bahasa (S, SDelegate) → dipakai lewat context.s
    format.dart, validation.dart, riverpod.dart
  features/
    auth/ courses/ tasks/ calendar/ flashcards/ notes/ profile/
    settings/          bahasa & preferensi notifikasi (settings.json)
    notifications/     rencana pengingat (murni) + penjadwal perangkat
    progress/          sesi belajar flashcard + ringkasan belajar
    search/            pencarian global
    backup/            ekspor/impor JSON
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
| `/tasks`, `/tasks/new`, `/tasks/:id` | Daftar tugas, tambah tugas, ubah tugas |
| `/courses`, `/courses/new`, `/courses/:id` | Daftar mata kuliah & catatan absensi, form mata kuliah |
| `/calendar` | Kalender agenda harian & tenggat tugas |
| `/flashcards`, `/flashcards/new`, `/flashcards/:id`, `/flashcards/study?course=` | Daftar kartu (mendukung pilih banyak untuk hapus massal), tambah kartu, ubah kartu, mode belajar |
| `/notes`, `/notes/new`, `/notes/:id` | Daftar catatan, editor |
| `/profile` | Profil (ringkasan belajar, bahasa, notifikasi, ekspor/impor, keluar) |
| `/profile/notifications` | Pengaturan notifikasi |
| `/progress` | Ringkasan belajar |
| `/search`, `/search?type=notes` | Pencarian global & filter cepat |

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
| `study_sessions.json` | riwayat sesi belajar flashcard (untuk ringkasan belajar) |
| `settings.json` | bahasa dan preferensi notifikasi |
| `meta.json` | versi skema data (`schema_version`) |
| `files/avatar_*.jpg` | foto profil |

Tidak ada sinkronisasi ke server.

### Versi skema dan migrasi

Bentuk data diberi nomor versi (`schemaVersion` di `lib/core/storage/schema.dart`, saat ini **2**) dan disimpan di `meta.json`. Saat aplikasi mulai, `migrateStore` membawa data lama ke versi terbaru sebelum ada yang membacanya. Data tanpa `meta.json` dianggap versi 1.

| Versi | Perubahan |
|---|---|
| 1 | Versi awal |
| 2 | Flashcard mendapat kolom jadwal ulang: `due_at`, `interval_days`, `ease`, `reps`, `lapses`, `reviewed_at` |

Saat mengubah bentuk data: naikkan `schemaVersion`, lalu tambahkan migrasi di `_migrations`. Migrasi harus **idempoten** (aman dijalankan ulang) dan tidak memakai model aplikasi. Koleksi ditulis lebih dulu dan penanda versi paling akhir, jadi migrasi yang terputus cukup diulang. Data dari versi aplikasi yang lebih baru dibiarkan apa adanya.

### Cadangan JSON (pindah HP)

Profil → **Ekspor data (JSON)** menyimpan satu file `catatin-backup-YYYYMMDD-HHmm.json` lewat dialog simpan Android (bisa ke Download, Google Drive, dan sebagainya). Di HP baru, buka Profil → **Impor data (JSON)** lalu pilih file itu. Isi file:

```json
{
  "format": "catatin-backup",
  "version": 2,
  "exported_at": "…",
  "data": { "tasks": [], "courses": [], "flashcards": [], "notes": [], "study_sessions": [] },
  "profile": { "full_name": "…", "avatar_base64": "…" },
  "settings": { "language": "id", "notifications_enabled": true }
}
```

Versi file cadangan sama dengan versi skema data; cadangan lama dimigrasikan dulu, lalu setiap baris divalidasi lewat model aplikasi sebelum data diganti. File asing, rusak, ber-id ganda, atau dibuat oleh versi aplikasi yang lebih baru ditolak tanpa mengubah apa pun. Impor **mengganti** seluruh data di perangkat, dan aplikasi meminta konfirmasi lebih dulu dengan menampilkan jumlah data di file.

### Notifikasi

Rencana pengingat dihitung ulang setiap kali tugas, mata kuliah, bahasa, atau pengaturan berubah, lalu seluruh jadwal di perangkat diganti. Pengingat tugas dibatasi 60 deadline terdekat. Aplikasi memakai alarm *inexact* (`inexactAllowWhileIdle`), sehingga tidak perlu izin `SCHEDULE_EXACT_ALARM`, tetapi pengingat bisa mundur beberapa menit saat HP hemat daya. Di Android 13+, izin notifikasi diminta saat pertama masuk. Data ikut **Auto Backup Android** (`allowBackup` aktif secara default): bila pengguna mengaktifkan cadangan di perangkatnya, data aplikasi dicadangkan ke akun Google mereka dan dipulihkan saat aplikasi dipasang ulang. Menghapus aplikasi atau memilih "Hapus data" di pengaturan Android menghapus data di perangkat.

## Desain

- Warna hanya didefinisikan di `lib/core/ui/theme/` (ungu `#6C52E7`), `courseColors`, dan `taskMarkerColor`. Layar dan widget memakai token lewat `context.cc`. Aturan ini dijaga oleh `test/core/no_raw_colors_test.dart`.
- Mockup Figma: https://www.figma.com/design/S5stJThIlKpGsAjwiymsBp?node-id=28-45
- Prototype: https://www.figma.com/design/S5stJThIlKpGsAjwiymsBp?node-id=28-46

## Cara menjalankan

Prasyarat: Flutter SDK (channel stable, Dart `^3.14`), Android SDK dengan platform **API 37** (dibutuhkan `flutter_local_notifications` untuk kompilasi; `minSdk`/`targetSdk` tetap bawaan Flutter), dan emulator atau perangkat Android dengan USB debugging aktif.

```bash
flutter pub get          # pasang dependency
flutter devices          # pastikan emulator/perangkat terdeteksi
flutter run              # jalankan dalam mode debug
```

Tidak perlu `env.json`, akun, atau konfigurasi server.

ID aplikasi Android (package): **`app.project.barubangunbobo`**. Nama package Dart di `pubspec.yaml` tetap `catatin_app` (hanya dipakai untuk import internal).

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
- **Test penyimpanan** untuk `LocalStore` dan repository lokal (di folder sementara), plus test alur aplikasi utuh (`test/core/local_app_test.dart` dan `test/core/new_features_app_test.dart` untuk ganti bahasa, notifikasi, serta ekspor→impor).
- **Ubah data, jadwal ulang, dan migrasi**: algoritma pengulangan berjarak (`test/features/flashcards/srs_test.dart`), mode belajar dengan penilaian (`study_review_test.dart`), form ubah tugas & kartu (`task_edit_test.dart`, `flashcard_edit_test.dart`), serta migrasi skema dan cadangan lama (`test/core/storage/schema_test.dart`).
- **Fitur baru**: rencana pengingat (`test/features/notifications`), ringkasan belajar (`test/features/progress`), pencarian (`test/features/search`), validasi cadangan (`test/features/backup`), filter tugas, dan teks dua bahasa (`test/core/strings_test.dart`).
## Fitur tambahan (v3)

- **Widget agenda (Android)**: widget layar utama berisi tanggal hari ini, tombol "+" tambah tugas, dan daftar kelas + tugas per hari yang bisa digulir. Ketuk acara untuk membuka tugas/matkulnya. Warna aksen mengikuti tema aplikasi. Kode: `lib/features/widget/` dan `android/.../CatatinWidget*.kt`.
- **Lampiran catatan**: selain ketikan, catatan bisa diberi foto (galeri/kamera) dan berkas apa pun (PDF, Word, PPT, Excel, CSV, dll). Maks 10 lampiran per catatan, 25 MB per berkas. Foto tampil sebagai thumbnail (ketuk untuk layar penuh), berkas lain dibuka dengan aplikasi lain di HP. Lampiran tidak ikut Auto Backup Android.
- **Peringatan jadwal bentrok**: saat menyimpan mata kuliah yang jamnya beririsan dengan matkul lain di hari yang sama, muncul dialog konfirmasi ("Simpan tetap" / "Ubah jadwal"). Tidak diblokir; jam yang hanya bersambung tidak dianggap bentrok.

Setelah mengambil versi ini jalankan `flutter pub get` (ada paket baru: `open_filex`, `home_widget`).
