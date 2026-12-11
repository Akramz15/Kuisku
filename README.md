# KuisKu — Kuis dan Flashcard

**KuisKu** adalah aplikasi belajar mandiri berbasis **Flutter & Dart** (Proyek Akhir Mata Kuliah **Pengembangan Aplikasi Mobile / TIN6145**, Judul #9) dengan desain antarmuka modern dan bersih bergaya **Apple HIG** (mendukung Light Mode & Dark Mode).

Aplikasi ini membantu pengguna menyusun kartu belajar pribadi (*flashcards*), berlatih menghafal dengan kartu bolak-balik 3D, mengerjakan kuis pilihan ganda dari set kartu sendiri maupun dari **Bank Soal Trivia Publik (REST API)**, serta memantau **riwayat hasil belajar** dan tren perkembangan skor secara realtime. Seluruh data tersimpan aman di **Cloud Firestore** dan di-cache secara lokal menggunakan **SQLite (`sqflite`)** agar tetap dapat diakses saat offline.

---

## Cara Menjalankan Project

### Prasyarat
- Flutter SDK (versi stabil dengan Dart null safety)
- Android Emulator / perangkat Android (atau iOS Simulator pada macOS)
- Koneksi internet (untuk autentikasi Firebase, sinkronisasi Firestore, dan Bank Soal Trivia)

### Langkah Menjalankan
1. Masuk ke folder proyek Flutter:
   ```bash
   cd kuisku
   ```
2. Unduh seluruh dependensi:
   ```bash
   flutter pub get
   ```
3. Jalankan di emulator atau perangkat yang terhubung:
   ```bash
   flutter run
   ```
   *(Jika ingin memilih perangkat tertentu, cek ID perangkat lewat `flutter devices`, lalu jalankan `flutter run -d <device_id>`).*
4. *(Opsional)* Menjalankan pengujian otomatis (unit & widget test):
   ```bash
   flutter test
   ```
5. *(Opsional)* Jika ingin memasok kunci API opsional untuk The Trivia API v2:
   ```bash
   flutter run --dart-define=TRIVIA_API_KEY=your_optional_key
   ```
6. Sebelum mengemas proyek ke dalam ZIP pengumpulan, bersihkan folder build sementara:
   ```bash
   flutter clean
   ```

---

## Alur Aplikasi

### 1. Alur Pengguna (*User Flow*)
1. **Autentikasi (`AuthGate` → `Login` / `Register`)**:
   - Saat aplikasi dibuka, `AuthGateScreen` memeriksa sesi pengguna melalui **Firebase Authentication** serta memuat preferensi lokal (`SharedPreferences`).
   - Pengguna baru dapat mendaftar di halaman **Buat Akun** (dengan validasi form dan persetujuan ketentuan), lalu profil awal otomatis disimpan ke Cloud Firestore (`users/{uid}`).
2. **Beranda (`HomeScreen`)**:
   - Menampilkan ringkasan progres penguasaan kartu, statistik belajar (jumlah set, kartu dikuasai, rata-rata skor), pintasan **Set Baru** & **Kuis Trivia**, serta daftar set kartu terbaru.
3. **Manajemen Set Kartu & Belajar 3D (`DeckList` → `DeckDetail` → `FlashcardStudy`)**:
   - Pengguna dapat mencari, memfilter kategori, mengganti tampilan **Grid / List**, serta melakukan **CRUD** penuh pada Set Kartu (judul, deskripsi, kategori dropdown, level materi, target tanggal belajar, warna aksen, ikon) dan isi Kartu (pertanyaan, jawaban benar, hingga 3 pilihan salah A–D, petunjuk).
   - Mode **Belajar** menampilkan kartu interaktif dengan animasi **3D flip**, fitur petunjuk (*hint*), acak urutan (*shuffle*), dan penanda **Sudah Paham / Perlu Diulang**.
4. **Mode Kuis & Bank Soal Trivia (`TriviaExplore` → `QuizPlay` → `QuizResult`)**:
   - Pengguna dapat mengerjakan kuis dari **Set Kartu pribadi** maupun dari **Bank Soal Trivia Publik** (pilih jumlah soal, tingkat kesulitan, bahasa pertanyaan Indonesia/Inggris, dan kategori trivia).
   - Setelah selesai, halaman **Hasil Kuis** menampilkan skor dalam ring animatif, jumlah benar/salah, durasi, ulasan setiap jawaban, otomatis menyimpan hasil ke **Riwayat Belajar**, serta menyediakan tombol **Simpan Soal ke Set Kartu** khusus mode trivia.
5. **Riwayat & Pengaturan (`HistoryScreen` & `ProfileSettingsScreen`)**:
   - Tab **Riwayat** menampilkan total sesi, rata-rata skor, skor tertinggi, grafik batang interaktif **Tren 7 Sesi Terakhir**, serta daftar riwayat yang dapat difilter dan dihapus.
   - Halaman **Profil & Pengaturan** (akses lewat ikon Avatar di Beranda) memungkinkan ubah nama tampilan, mode tema (Sistem/Terang/Gelap), preferensi kuis & terjemahan, sinkronisasi manual ke Firestore, pembersihan cache kategori trivia, dan keluar akun (*logout*).

### 2. Alur Data (*Offline-First*)
- **Membaca Data**: `DeckProvider` dan `HistoryProvider` langsung memuat data dari **SQLite lokal (`sqflite`)** agar tampilan muncul instan meskipun offline, lalu menyinkronkan pembaruan terbaru dari **Cloud Firestore**.
- **Menulis Data (CRUD)**: Setiap perubahan langsung disimpan ke SQLite dan dikirim ke Cloud Firestore. Jika perangkat sedang offline, data tetap aman secara lokal dan otomatis disinkronkan saat koneksi kembali.
- **Pengaturan**: Disimpan secara persisten di **`SharedPreferences`** (tema, jumlah soal default, kesulitan default, bahasa soal trivia, timer, acak otomatis, haptic).

---

## Struktur Folder

```text
Final Project/
├── Docs/                                   # Dokumen instruksi, modul praktikum, & implementation plan
└── kuisku/                                 # Folder utama proyek Flutter
    ├── android/                            # Konfigurasi Android & google-services.json
    ├── ios/                                # Konfigurasi iOS & GoogleService-Info.plist
    ├── assets/
    │   └── images/                         # Logo KuisKu & ilustrasi empty state
    ├── screenshots/                        # 13 tangkapan layar asli aplikasi (Light & Dark Mode)
    ├── test/
    │   └── widget_test.dart                # Unit test & widget smoke test
    ├── lib/
    │   ├── main.dart                       # Entry point, Firebase init, MultiProvider, MaterialApp
    │   ├── firebase_options.dart           # Konfigurasi klien Firebase (Android & iOS)
    │   ├── core/
    │   │   ├── config/
    │   │   │   └── api_config.dart         # Endpoint HTTPS, timeout, & konfigurasi API key
    │   │   ├── constants/
    │   │   │   ├── app_colors.dart         # Palet warna Apple HIG (Light/Dark + 6 swatch deck)
    │   │   │   ├── app_spacing.dart        # Skala jarak 8pt & border radius
    │   │   │   └── app_strings.dart        # Konstanta teks, kategori, level, & path aset
    │   │   ├── routes/
    │   │   │   └── app_routes.dart         # Named routes & argument/result classes
    │   │   ├── theme/
    │   │   │   └── app_theme.dart          # ThemeData Light & Dark Mode
    │   │   └── utils/                      # Fungsi bantu terpisah (Job 2)
    │   │       ├── date_formatter.dart
    │   │       ├── html_decoder.dart
    │   │       ├── id_generator.dart
    │   │       ├── score_helper.dart
    │   │       └── validators.dart
    │   ├── models/                         # Model OOP + fromJson / toMap / toSqlite (Job 3)
    │   │   ├── flashcard_deck.dart
    │   │   ├── flashcard_item.dart
    │   │   ├── quiz_history.dart
    │   │   ├── quiz_question.dart
    │   │   ├── trivia_category.dart
    │   │   └── user_profile.dart
    │   ├── services/                       # Layanan lokal, Firebase, & REST API
    │   │   ├── auth_service.dart           # Firebase Authentication
    │   │   ├── firebase_bootstrap.dart     # Inisialisasi aman Firebase Core
    │   │   ├── firestore_service.dart      # CRUD Cloud Firestore
    │   │   ├── local_db_service.dart       # Database lokal SQLite (sqflite)
    │   │   ├── preferences_service.dart    # Pengaturan SharedPreferences
    │   │   ├── translation_service.dart    # Terjemahan pertanyaan trivia (EN → ID)
    │   │   └── trivia_api_service.dart     # HTTP client OpenTDB + fallback The Trivia API v2
    │   ├── providers/                      # State management ChangeNotifier + Provider (Job 9)
    │   │   ├── auth_provider.dart
    │   │   ├── deck_provider.dart
    │   │   ├── history_provider.dart
    │   │   ├── quiz_provider.dart
    │   │   └── settings_provider.dart
    │   ├── screens/                        # 15 halaman aplikasi
    │   │   ├── splash/auth_gate_screen.dart
    │   │   ├── auth/{login_screen,register_screen}.dart
    │   │   ├── main/main_shell_screen.dart
    │   │   ├── home/home_screen.dart
    │   │   ├── decks/{deck_list,deck_detail,deck_form,card_form}_screen.dart
    │   │   ├── study/flashcard_study_screen.dart
    │   │   ├── trivia/trivia_explore_screen.dart
    │   │   ├── quiz/{quiz_play,quiz_result}_screen.dart
    │   │   ├── history/history_screen.dart
    │   │   └── settings/profile_settings_screen.dart
    │   └── widgets/                        # 9 reusable custom widgets bergaya Apple (Job 6)
    │       ├── apple_card.dart
    │       ├── deck_card.dart
    │       ├── empty_state_view.dart
    │       ├── flashcard_flip_card.dart
    │       ├── primary_button.dart
    │       ├── quiz_option_tile.dart
    │       ├── score_ring_chart.dart
    │       ├── section_header.dart
    │       └── stat_metric_card.dart
    ├── firebase.json                       # Konfigurasi Firebase CLI (Auth & Firestore)
    ├── firestore.rules                     # Cloud Firestore Security Rules (owner-only)
    ├── firestore.indexes.json              # Definisi indeks Cloud Firestore
    ├── pubspec.yaml                        # Dependensi & registrasi aset
    └── README.md                           # Dokumentasi proyek
```

---

## Layanan Cloud & Integrasi REST API

### Cloud Firebase (BaaS — Public Cloud)
- **Project ID**: `kuisku-uny-app`
- **Firebase Authentication**: Provider Email/Password aktif.
- **Cloud Firestore**: Database `(default)` pada region `asia-southeast2` (Jakarta) dengan struktur koleksi:
  - `users/{uid}`
  - `users/{uid}/decks/{deckId}`
  - `users/{uid}/decks/{deckId}/cards/{cardId}`
  - `users/{uid}/quiz_histories/{historyId}`
- **Keamanan**: Aturan keamanan pada `firestore.rules` membatasi akses baca/tulis hanya untuk pemilik akun (`request.auth.uid == uid`) dengan validasi skema ketat. Tidak ada kunci rahasia/service account yang disertakan dalam proyek; hanya konfigurasi klien (`firebase_options.dart`, `google-services.json`, `GoogleService-Info.plist`) agar aplikasi langsung berjalan setelah `flutter pub get`.

### Bank Soal Trivia Publik (REST API HTTPS)
Seluruh konfigurasi endpoint, timeout (`12 detik`), dan kunci opsional terpusat di `lib/core/config/api_config.dart`:
- **Primary API — Open Trivia Database (OpenTDB)**:
  - Kategori: `GET https://opentdb.com/api_category.php`
  - Soal Kuis: `GET https://opentdb.com/api.php?amount={n}&category={id}&difficulty={diff}&type=multiple&encode=url3986`
  - Bersifat publik (lisensi CC BY-SA 4.0) tanpa kunci API wajib.
- **Fallback API — The Trivia API v2**:
  - Soal Kuis: `GET https://the-trivia-api.com/v2/questions`
  - Otomatis dipakai jika OpenTDB sedang sibuk/terkena *rate limit*; mendukung kunci API opsional via `--dart-define=TRIVIA_API_KEY=...`.
- **Terjemahan Pertanyaan (Opsional)**: Menerjemahkan teks pertanyaan ke Bahasa Indonesia via HTTPS (`lib/services/translation_service.dart`) dengan pilihan jawaban tetap natural dan fallback aman ke teks asli.

---

## Anggota Kelompok & Akun Uji

### Anggota Kelompok (Kelompok 4)
| No | Nama | NIM | Peran |
| :-: | :--- | :--- | :--- |
| 1 | Naufal Akramziyad Putra Heriyadi | 24051130085 | Arsitektur, Cloud Firebase (`firestore.rules`), SQLite Offline-First & REST API |
| 2 | Aditya Danu Marizta | 24051130094 | Desain UI/UX Apple HIG, CRUD Set & Flashcard 3D, Form & Validasi (Job 7) |
| 3 | Nadinda Shakila | 24051130096 | Mesin Kuis A–D, Riwayat & Grafik Tren, Pengaturan (`SharedPreferences`), Pengujian & Dokumentasi |

### Akun Uji (Khusus Demo / Pengujian)
Akun berikut adalah akun demo khusus pengujian yang sudah terdaftar di Firebase Authentication (`kuisku-uny-app`) dan berisi 2 set kartu contoh beserta riwayat kuis di Cloud Firestore *(bukan akun maupun kata sandi pribadi)*:

- **Email**: `demo.kuisku@uny.ac.id`
- **Kata Sandi**: `KuisKuDemo2026`

*(Penguji juga dapat langsung mendaftarkan akun baru sendiri melalui halaman **Daftar Sekarang** di aplikasi.)*

---

## Pemetaan Cakupan Modul ke File & Layar

| Modul | File Utama | Layar Bukti |
| :--- | :--- | :--- |
| **Job 1: Pengenalan Flutter** | `lib/main.dart`, `pubspec.yaml`, `README.md` | Seluruh layar |
| **Job 2: Dasar Dart** | `lib/core/utils/validators.dart`, `score_helper.dart`, `date_formatter.dart`, `html_decoder.dart`, `id_generator.dart` | Login, Quiz Result, Trivia |
| **Job 3: OOP & Async Dart** | `lib/models/*.dart`, `lib/services/*.dart` | Set Kartu, Bank Soal, Riwayat |
| **Job 4: Widget Flutter** | `lib/main.dart`, `lib/screens/auth/login_screen.dart`, `lib/widgets/empty_state_view.dart` | Login, Beranda, Detail Set |
| **Job 5: Layout Dasar** | `lib/screens/home/home_screen.dart`, `lib/screens/study/flashcard_study_screen.dart` | Beranda, Belajar Flashcard |
| **Job 6: Layout Responsif & Reusable Widget** | `lib/screens/decks/deck_list_screen.dart`, `lib/widgets/*.dart` | Set Kartu, Bank Soal, Riwayat |
| **Job 7: Form & Validasi** | `lib/screens/auth/register_screen.dart`, `lib/screens/decks/deck_form_screen.dart`, `lib/screens/decks/card_form_screen.dart`, `lib/screens/settings/profile_settings_screen.dart` | Buat Akun (`CheckboxListTile`, `Form`), Form Set (`DropdownButtonFormField`, `RadioGroup`/`RadioListTile`, `showDatePicker`), Pengaturan (`SwitchListTile`, `AlertDialog`, `SnackBar`) |
| **Job 8: Navigasi Multi-Halaman** | `lib/core/routes/app_routes.dart`, `lib/screens/main/main_shell_screen.dart` | Main Shell (`NavigationBar`), Form Set & Kartu (`pushNamed` & `pop` result) |
| **Job 9: State Management** | `lib/providers/*.dart`, `lib/main.dart` | Seluruh layar utama (`MultiProvider` + `ChangeNotifier`) |
| **Job 10: Penyimpanan Data Lokal** | `lib/services/preferences_service.dart`, `lib/services/local_db_service.dart` | Pengaturan (`SharedPreferences`), Set Kartu & Riwayat (`sqflite` offline-first) |
| **Job 11: REST API & JSON** | `lib/core/config/api_config.dart`, `lib/services/trivia_api_service.dart`, `lib/services/translation_service.dart`, `lib/screens/trivia/trivia_explore_screen.dart` | Bank Soal Trivia (`FutureBuilder` loading/error/empty/data + refresh), Kuis Trivia |
| **Job 12: Autentikasi & Firebase** | `lib/firebase_options.dart`, `lib/services/auth_service.dart`, `lib/services/firestore_service.dart`, `firestore.rules` | Login, Buat Akun, Profil & Pengaturan, Sinkronisasi Firestore |

---

## Daftar Sumber Luar & Referensi

- Dokumentasi Resmi Flutter: https://docs.flutter.dev/
- Dokumentasi Provider: https://pub.dev/packages/provider
- Dokumentasi SQLite (`sqflite`): https://pub.dev/packages/sqflite
- Dokumentasi SharedPreferences: https://pub.dev/packages/shared_preferences
- Dokumentasi FlutterFire (Firebase Core, Auth, Firestore): https://firebase.flutter.dev/
- Open Trivia Database API: https://opentdb.com/api_config.php
- The Trivia API v2: https://the-trivia-api.com/docs/v2/
- Layanan Terjemahan Pertanyaan (`TranslationService`): Google Translate Public Endpoint & MyMemory Translation API (https://mymemory.translated.net/doc/spec.php)
