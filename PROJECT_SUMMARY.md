# Arus Nusantara — Ringkasan Proyek

## Gambaran Umum

**Arus Nusantara** adalah game petualangan berburu ikan (*spearfishing*) 2D side-view untuk PC. Pemain berperan sebagai penyelam di perairan Indonesia, mengamati gerakan ikan, membidik dengan mouse, lalu menembakkan tombak untuk menyelesaikan objective.

- Genre: 2D Hunting Adventure / Spearfishing
- Platform: PC (Windows)
- Mode: Single-player
- Engine: Godot 4.7.2
- Resolusi dasar: 1280 × 720
- Target sesi menurut GDD: 5–10 menit; timer level prototype lebih singkat

## Visi Pengalaman

Pengalaman utama adalah mengamati ikan dan pola geraknya, mengatur posisi penyelam, membidik dengan tepat, lalu menerima umpan balik yang jelas ketika tombak berhasil mengenai target. Jenis ikan memiliki tingkat tantangan berbeda melalui kecepatan, gerakan menghindar, atau gerak kelompok.

## Core Gameplay Loop

1. Buka Main Menu.
2. Pilih Play dan pilih level.
3. Bergerak menjelajahi area bawah laut.
4. Amati ikan dan arah geraknya.
5. Bidik dengan mouse dan tembak menggunakan tombak.
6. Tekan R untuk menarik tombak kembali sebelum menembak lagi.
7. Dapatkan poin dan penuhi objective sebelum timer habis.
8. Menang jika target selesai; kalah jika waktu habis lebih dahulu.

## Kontrol

| Input | Fungsi |
| --- | --- |
| W | Bergerak ke atas |
| A | Bergerak ke kiri |
| S | Bergerak ke bawah |
| D | Bergerak ke kanan |
| Mouse | Mengarahkan bidikan tombak |
| Klik kiri | Menembakkan tombak |
| R | Menarik/mengambil kembali tombak |

Pemain bergerak empat arah dengan batas arena. Tombak adalah satu-satunya senjata. Tombak yang sedang lepas atau tertancap harus ditarik kembali sebelum dapat digunakan lagi.

## Ikan

| Jenis | Karakteristik gameplay | Poin |
| --- | --- | ---: |
| Baronang | Bergerak normal dan stabil; perubahan arah sederhana | 10 |
| Kakap | Menghindar ketika pemain berada dekat | 20 |
| Barakuda | Bergerak cepat dan membutuhkan timing bidik | 30 |
| Sarden | Tipe ikan untuk gerak berkelompok; nilai dihitung per ekor | 5 |

Setiap ikan yang terkena tombak berhenti, masuk status tertangkap, memberikan feedback, dan tidak dapat dihitung lebih dari satu kali. Sarden sudah tersedia sebagai tipe ikan; perilaku kawanan terkoordinasi masih dapat dikembangkan.

## Level, Objective, dan Timer

| Level | Target | Batas waktu |
| --- | --- | ---: |
| 1 | Tangkap 3 Baronang | 15 detik |
| 2 | Tangkap 3 Kakap dan 2 Baronang | 25 detik |
| 3 | Tangkap 2 Kakap dan 2 Barakuda | 30 detik |

- Win terjadi segera setelah semua target level tercapai selama timer masih berjalan.
- Lose terjadi ketika timer mencapai nol sementara objective belum selesai.
- Try Again memulai ulang level yang sama.
- Pada kekalahan, skor dari percobaan level tersebut dikembalikan ke checkpoint sebelum level dimulai.
- Penyelesaian Level 3 merupakan kemenangan akhir.

## Sistem Skor

| Kejadian | Perubahan skor |
| --- | ---: |
| Menangkap Baronang | +10 |
| Menangkap Kakap | +20 |
| Menangkap Barakuda | +30 |
| Menangkap Sarden | +5 per ekor |
| Tembakan meleset | 0 |

Skor diperbarui ketika ikan tertangkap dan ditampilkan pada HUD.

## Halaman UI

| Halaman | Isi dan fungsi |
| --- | --- |
| Main Menu | Judul game dan tombol Play, Settings, Quit |
| Pilih Level | Tombol Level 1, Level 2, Level 3, serta navigasi kembali |
| Settings | Slider volume dengan nilai persentase dan navigasi kembali |
| HUD | Skor, timer, target misi, serta petunjuk kontrol WASD, R, dan mouse |
| Win Condition | Ucapan selamat, Next Level bila tersedia, dan Main Menu |
| Lose Condition | Pesan coba lagi, Try Again, dan Main Menu |

## User Flow

```mermaid
flowchart TD
    A[Main Menu] -->|Play| B[Pilih Level]
    A -->|Settings| C[Settings]
    A -->|Quit| Z[Keluar Game]
    C -->|Atur volume| C
    C -->|Kembali| A
    B -->|Pilih Level 1, 2, atau 3| D[Gameplay + HUD]
    B -->|Kembali| A
    D -->|Target lengkap sebelum timer habis| E[Win Condition]
    D -->|Timer habis, target belum lengkap| F[Lose Condition]
    E -->|Next Level jika tersedia| D
    E -->|Main Menu| A
    F -->|Try Again| D
    F -->|Main Menu| A
```

## Lingkungan dan Audio

GDD menetapkan satu lingkungan terumbu karang tropis dengan latar laut, pasir, coral, bebatuan, rumput laut, dan gelembung. Proyek memiliki latar bawah laut dengan shader animasi; karakter dan ikan saat ini masih memakai visual placeholder.

Audio yang direncanakan meliputi ambience bawah laut, gerakan air, tembakan tombak, hit ikan, misi selesai, dan klik UI. Audio gameplay belum menjadi fokus implementasi saat ini.

## Struktur Scene

| File | Tanggung jawab |
| --- | --- |
| `scenes/main_menu.tscn` | Scene awal: menu, pemilihan level, dan Settings |
| `scenes/main.tscn` | Gameplay, spawn ikan, HUD, serta hasil level |
| `scenes/player.tscn` | Penyelam, collider, pivot aim, dan tombak |
| `scenes/spear.tscn` | Projectile tombak dan collision target |
| `scenes/fish.tscn` | Template untuk berbagai tipe ikan |

## Script Utama

| File | Tanggung jawab |
| --- | --- |
| `scripts/main_menu_scene.gd` | Navigasi menu, pemilihan level, pengaturan volume, dan pergantian scene |
| `scripts/main.gd` | Gameplay, spawn ikan, HUD, skor, dan hasil misi |
| `scripts/game_screens.gd` | Membuat halaman UI dan mengatur perpindahan layar |
| `scripts/mission_manager.gd` | Objective, timer, progress, win/lose, dan retry |
| `scripts/score_manager.gd` | Poin ikan dan total skor |
| `scripts/player.gd` | Movement, aim, tembakan, dan pengambilan tombak |
| `scripts/spear.gd` | Gerak projectile, collision, status tertancap, dan recall |
| `scripts/fish.gd` | Gerak ikan dan status tertangkap |
| `scripts/game_state.gd` | Menyimpan pilihan level dan pengaturan lintas scene |

## Batas Scope

Target proyek mencakup satu karakter pemain, satu area bawah laut, satu tombak, empat tipe ikan, tiga level, skor sederhana, dan UI dasar.

Di luar scope: multiplayer, open world, banyak area/biome, upgrade senjata, inventory kompleks, sistem oksigen, cuaca, siang-malam, boss fight, ensiklopedia ikan, ekonomi, toko, dan quest kompleks.

## Status Prototype

Gameplay inti, timer, skor, objective level, retry, dan alur halaman UI telah dibuat. Main Menu berada pada scene terpisah dari gameplay. Visual karakter dan ikan masih placeholder. Pengembangan lanjutan yang mungkin mencakup polishing visual, animasi ikan, perilaku kawanan Sarden, audio, dan pause menu.

## Menjalankan Proyek

1. Buka folder proyek dengan Godot 4.7.2 atau versi kompatibel.
2. Jalankan project; scene awal dikonfigurasi ke `scenes/main_menu.tscn`.
3. Pilih Play, lalu pilih salah satu dari tiga level.
