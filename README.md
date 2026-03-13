# Newtronic Super League (NSL)

Aplikasi manajemen turnamen sepak bola (fixture) berbasis Flutter luring (*offline-first*) yang efisien. Aplikasi ini mendukung pembuatan berbagai skenario turnamen, termasuk format Liga (kompetisi poin) maupun format Piala (*Cup*/sistem gugur).

## Fitur Utama ⚽
*   **Offline-First & SQLite:** Menyimpan data turnamen secara lokal, aman, dan tanpa kebutuhan server eksternal, dengan relasi basis data kompleks (ON DELETE CASCADE, Foreign Keys).
*   **Rotasi "Round-Robin" (Liga):** Menghasilkan jadwal pertandingan (*League*) otomatis berdasarkan daftar tim terdaftar, lengkap menggunakan logaritma yang mendukung pengaturan *Home & Away* (2 Leg).
*   **Sistem Gugur otomatis (Cup):** Membuat *Bracket* perputaran fase penentuan, ditambah kalkulasi langsung ke BYE *Advancement* untuk format peserta ganjil.
*   **Skor Pertandingan Khusus:** Aturan tiebreakers, perbedaan selisih poin khusus, skor agregat (*Aggregate Match Rules*) dan kemenangan paksa (Forced Winner).
*   **Manajemen Profil Tim:** Kemudahan mengunggah/mengganti direktori foto tim dan logo klub tanpa repot.
*   **Ekspor Transparan:** Fitur pencadangan seluruh tabel SQLite ke dalam paket file `.json` bersih untuk pemindahan perangkat, *backup*, dan restorasi manual (*Feature Backup & Restore JSON*).

## Teknologi & Arsitektur Pendukung 🛠️
Aplikasi ini dikembangkan modern menggunakan standard praktik terbaik:
*   **Flutter & Dart** (UI / Core Business Logic)
*   **Riverpod** (State Management tingkat lanjut)
*   **Freezed & Json_Serializable** (Immutable State Models & Mapping)
*   **Sqflite & Path_Provider** (Operasi Databse Lokal berkecepatan tinggi)

## Menjalankan Proyek Secara Lokal 💻
1. Kloning repositori ini: `git clone https://github.com/RenaldiRamadhan/NSL.git`
2. Buka folder proyek di IDE (Android Studio / VS Code).
3. Unduh seluruh pustaka dependen proyek: `flutter pub get`
4. Jalankan perintah kompilasi (model generation) pertama kali: `flutter pub run build_runner build -d`
5. Jalankan aplikasi padar emulator atau HP tersambung: `flutter run`

--
Dibuat berdasarkan spesifikasi *Newtronic Super League PRD v2.0*. 
