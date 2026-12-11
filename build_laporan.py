from copy import copy
from pathlib import Path
from shutil import copy2

from docx import Document
from docx.enum.text import WD_COLOR_INDEX
from docx.shared import RGBColor

TEMPLATE = Path(r"E:\TUGAS\SEMESTER 5\GEN AI\FINAL PROJECT\Template Laporan Workshop Kecerdasan Buatan Generatif untuk Game.docx")
OUTPUT = Path(r"E:\Game DEV\nusantara-fish\Laporan_Arus_Nusantara_draf.docx")
MARKER = "[ISI SENDIRI: "


def set_paragraph(paragraph, text, needs_user=False):
    """Replace text while preserving the paragraph's baseline formatting."""
    base = copy(paragraph.runs[0]._r.rPr) if paragraph.runs and paragraph.runs[0]._r.rPr is not None else None
    for run in paragraph.runs:
        run._element.getparent().remove(run._element)
    run = paragraph.add_run(text)
    if base is not None:
        run._r.insert(0, base)
    if needs_user:
        run.font.color.rgb = RGBColor(192, 0, 0)
        run.font.highlight_color = WD_COLOR_INDEX.YELLOW
        run.bold = True


def user(text):
    return f"{MARKER}{text}]"


def cell(doc, table_index, row, col, text, needs_user=False):
    p = doc.tables[table_index].cell(row, col).paragraphs[0]
    set_paragraph(p, text, needs_user)


def one_cell(doc, table_index, text, needs_user=False):
    cell(doc, table_index, 0, 0, text, needs_user)


copy2(TEMPLATE, OUTPUT)
doc = Document(OUTPUT)

# Cover page
set_paragraph(doc.paragraphs[4], "ARUS NUSANTARA")
set_paragraph(doc.paragraphs[5], user("Nama lengkap atau nama tim"), True)
set_paragraph(doc.paragraphs[6], user("NRP dan kelas, misalnya 3 D4 GT A"), True)
set_paragraph(doc.paragraphs[7], "2026/2027")

# Identity
identity = [
    "Arus Nusantara",
    user("Nama lengkap / nama tim"),
    user("NRP / kelas"),
    "2D Hunting Adventure / Spearfishing",
    "2D side-view",
    "Godot 4.7.2",
    "PC (Windows)",
    user("Tool AI yang benar-benar digunakan selama proyek"),
]
for i, value in enumerate(identity, start=1):
    cell(doc, 0, i, 1, value, value.startswith(MARKER))

# Chapter I
one_cell(doc, 1, "Arus Nusantara adalah game petualangan berburu ikan (spearfishing) 2D side-view untuk PC. Pemain berperan sebagai penyelam di perairan Indonesia yang mengamati pola gerak ikan, membidik dengan mouse, dan menembakkan tombak untuk menyelesaikan objective level sebelum waktu habis.")
one_cell(doc, 2, "Target pemain adalah pemain PC yang menyukai permainan kasual berbasis ketepatan dan timing. Pengalaman yang dituju adalah suasana eksplorasi bawah laut yang tenang, tetapi tetap menantang saat pemain harus membaca arah gerak ikan dan memilih waktu tembak yang tepat.")
one_cell(doc, 3, "Pemain bergerak bebas di arena bawah laut menggunakan WASD, mengarahkan tombak dengan mouse, menembak dengan klik kiri, lalu menekan R untuk menarik kembali tombak sebelum dapat menembak lagi. Pemain perlu menangkap ikan sesuai target misi dan timer level.")
one_cell(doc, 4, user("Masukkan diagram atau screenshot Core Loop Game"), True)
one_cell(doc, 5, "Alur inti game dimulai dari memilih level, menjelajahi area bawah laut, mengamati gerakan ikan, membidik, menembakkan tombak, menarik tombak kembali, memperoleh skor saat ikan tertangkap, lalu menyelesaikan objective sebelum timer habis. Jika target terpenuhi pemain menang; jika timer habis pemain kalah dan dapat mencoba ulang.")
for row, values in {
    1: ("Character", "Penyelam sebagai karakter pemain yang dapat bergerak empat arah, membidik, menembak, dan menarik kembali tombak."),
    2: ("Environment", "Satu area terumbu karang tropis dengan latar laut, pasir, coral, bebatuan, rumput laut, dan gelembung."),
    3: ("Gameplay Object", "Tombak sebagai projectile utama; ikan Baronang, Kakap, Barakuda, dan Sarden sebagai target tangkapan."),
}.items():
    cell(doc, 6, row, 0, values[0]); cell(doc, 6, row, 1, values[1])
one_cell(doc, 7, user("Masukkan screenshot karakter dan lingkungan game"), True)

# Chapter II: retain honest gaps rather than inventing AI usage.
ai_rows = [
    ("Game Design", user("Tool/model AI yang digunakan untuk game design"), user("Kegunaan spesifik dalam proses desain")),
    ("Visual / 2D / 3D", user("Tool/model AI yang digunakan untuk aset visual"), user("Kegunaan spesifik dalam proses aset visual")),
    ("Programming", user("Tool/model AI yang digunakan untuk pemrograman"), user("Kegunaan spesifik dalam pemrograman")),
    ("Audio", user("Tool/model AI yang digunakan untuk audio, atau tulis Tidak digunakan"), user("Kegunaan spesifik untuk audio")),
    ("Debugging / Testing", user("Tool/model AI yang digunakan untuk debugging/testing"), user("Kegunaan spesifik untuk debugging/testing")),
]
for r, values in enumerate(ai_rows, start=1):
    for c, value in enumerate(values): cell(doc, 8, r, c, value, c > 0)
prompt_rows = [
    ("1", user("Kebutuhan atau masalah"), user("Prompt asli yang digunakan"), user("Dipakai / Direvisi / Ditolak")),
    ("2", user("Kebutuhan atau masalah"), user("Prompt asli yang digunakan"), user("Dipakai / Direvisi / Ditolak")),
    ("3", user("Kebutuhan atau masalah"), user("Prompt asli yang digunakan"), user("Dipakai / Direvisi / Ditolak")),
]
for r, values in enumerate(prompt_rows, start=1):
    for c, value in enumerate(values): cell(doc, 9, r, c, value, c > 0)
one_cell(doc, 10, user("Masukkan contoh output Generative AI yang benar-benar digunakan"), True)
one_cell(doc, 11, user("Jelaskan keputusan, revisi, atau kurasi yang Anda lakukan terhadap output AI"), True)

# Chapter III
one_cell(doc, 12, user("Masukkan diagram arsitektur AI Model → AI Agent → MCP/Tools → Project → Game Engine sesuai workflow yang benar-benar digunakan"), True)
one_cell(doc, 13, user("Jelaskan hubungan komponen berdasarkan workflow AI yang digunakan"), True)
for r, label in enumerate(["Agent / Tool", "Model", "Fungsi Agent", "Input", "Output"], start=1):
    cell(doc, 14, r, 0, label)
    cell(doc, 14, r, 1, user(f"Isi {label.lower()} yang benar-benar digunakan"), True)
one_cell(doc, 15, user("Tulis Project tidak menggunakan MCP, atau jelaskan MCP server/tool yang digunakan dan fungsinya"), True)
one_cell(doc, 16, "Game dibuat dengan Godot 4.7.2. Struktur proyek memisahkan scene main menu, gameplay, player, spear, dan fish; script menangani menu, gameplay, objective, skor, pemain, tombak, ikan, dan game state. " + user("Tambahkan cara AI/agent membantu mengubah file dan cara hasilnya diuji di Godot"), True)

# Chapter IV
one_cell(doc, 17, "Fitur utama mencakup movement empat arah dengan WASD, aim menggunakan mouse, tembak tombak dengan klik kiri, recall tombak dengan R, collision tombak dengan ikan, sistem skor, objective level, timer, serta kondisi menang dan kalah. Baronang bergerak stabil, Kakap menghindar saat pemain dekat, Barakuda bergerak cepat, dan Sarden disiapkan untuk perilaku berkelompok.")
one_cell(doc, 18, user("Masukkan screenshot gameplay yang menunjukkan HUD, pemain, ikan, dan tombak"), True)
asset_rows = [
    ("Character", "2D", "Visual placeholder pada prototype", "Penyelam pemain; perlu penggantian/polish visual."),
    ("Environment", "2D", "Latar bawah laut proyek", "Terumbu karang tropis dengan shader animasi."),
    ("Prop", "2D", "Aset proyek", "Tombak, ikan, coral, bebatuan, rumput laut, dan gelembung."),
    ("Audio", user("Format audio atau Tidak digunakan"), user("Sumber/tool audio"), "Audio gameplay belum menjadi fokus implementasi."),
]
for r, values in enumerate(asset_rows, start=1):
    for c, value in enumerate(values): cell(doc, 19, r, c, value, value.startswith(MARKER))
one_cell(doc, 20, "Scene awal adalah scenes/main_menu.tscn untuk menu, pemilihan level, dan settings. Gameplay berada di scenes/main.tscn dengan HUD, spawn ikan, dan hasil level. Pemain, tombak, dan ikan dipisahkan ke scene player.tscn, spear.tscn, dan fish.tscn. Script utama mengatur mission, score, player, spear, fish, serta game state lintas scene.")

# Chapter V
testing_rows = [
    ("Movement", "Gerakkan pemain dengan W, A, S, D dan periksa batas arena.", "Fitur telah tersedia pada prototype.", "Pass"),
    ("Interaction", "Bidik dengan mouse, tembak dengan klik kiri, lalu tarik tombak dengan R.", "Fitur telah tersedia pada prototype.", "Pass"),
    ("Gameplay", "Tangkap ikan, periksa penambahan skor dan progress objective.", "Fitur telah tersedia pada prototype.", "Pass"),
    ("Audio", user("Uji audio jika sudah diimplementasikan; saat ini bukan fokus prototype"), user("Hasil pengujian audio"), user("Pass/Fail")),
    ("Completion", "Selesaikan target sebelum timer dan verifikasi layar win; biarkan timer habis untuk verifikasi lose dan retry.", user("Catat hasil uji terbaru Anda"), user("Pass/Fail")),
]
for r, values in enumerate(testing_rows, start=1):
    for c, value in enumerate(values): cell(doc, 21, r, c, value, value.startswith(MARKER))
for r in range(1, 3):
    cell(doc, 22, r, 0, user("Output AI yang dievaluasi"), True)
    cell(doc, 22, r, 1, user("Kelebihan atau masalah yang ditemukan"), True)
    cell(doc, 22, r, 2, user("Dipakai / Direvisi / Ditolak"), True)
one_cell(doc, 23, "Keterbatasan yang terlihat pada prototype adalah visual karakter dan ikan masih placeholder, perilaku kawanan Sarden belum terkoordinasi, serta audio gameplay belum menjadi fokus. " + user("Tambahkan keterbatasan spesifik dari penggunaan AI yang Anda alami"), True)

# Chapter VI
for r, asset in enumerate(["Character", "Environment", "3D Asset", "Audio"], start=1):
    cell(doc, 24, r, 0, asset)
    cell(doc, 24, r, 1, user("Sumber/tool aset"), True)
    cell(doc, 24, r, 2, user("Lisensi atau status penggunaan"), True)
one_cell(doc, 25, user("Jelaskan secara jujur bagian yang dibantu AI dan kontribusi manusia pada tiap bagian"), True)

# Chapter VII
one_cell(doc, 26, "Prototype Arus Nusantara berhasil mengimplementasikan gameplay spearfishing inti: navigasi menu, tiga level, objective berbasis jenis ikan, timer, skor, tembak dan recall tombak, serta kondisi win/lose dan retry. Scope tetap terfokus pada satu area bawah laut, satu karakter pemain, satu tombak, dan empat tipe ikan.")
one_cell(doc, 27, user("Evaluasi manfaat dan keterbatasan penggunaan Generative AI berdasarkan pengalaman Anda"), True)
one_cell(doc, 28, "Pengembangan selanjutnya dapat berfokus pada polishing visual, animasi ikan, perilaku kawanan Sarden, audio, dan pause menu. " + user("Tambahkan prioritas pengembangan pribadi Anda"), True)
one_cell(doc, 29, user("Masukkan dokumentasi Godot, dokumentasi AI tools/model, sumber aset, dan referensi lain yang benar-benar digunakan"), True)

# Appendices
for r in range(1, 4):
    values = (str(r), user("Tahap"), user("Tool / model"), user("Prompt asli"), user("Output"), user("Keputusan"))
    for c, value in enumerate(values): cell(doc, 30, r, c, value, c > 0)
for t, caption in [(31, "proses AI / Agent"), (32, "proses game engine"), (33, "debugging / testing"), (34, "final gameplay")]:
    one_cell(doc, t, user(f"Masukkan screenshot {caption}"), True)
for r, item in enumerate(["Source Project", "Playable Build", "Video Demo"], start=1):
    cell(doc, 35, r, 0, item)
    cell(doc, 35, r, 1, user(f"Link atau lokasi {item}"), True)

doc.save(OUTPUT)
print(OUTPUT)
