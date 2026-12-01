# 📊 Mikro Basic SPSS — Household Microdata Cleaning, Transformation & Analysis

[![SPSS Syntax](https://img.shields.io/badge/SPSS-Syntax%20Workflow-00549F?style=for-the-badge&logo=ibm&logoColor=white)](#)
[![Dataset](https://img.shields.io/badge/Microdata-25%2C000%20Households-10B981?style=for-the-badge)](#)
[![Status](https://img.shields.io/badge/Status-Active%20Practice-F59E0B?style=for-the-badge)](#)
[![Author](https://img.shields.io/badge/Author-Qorinul%20Huda%20(%40qorinulhuda)-8B5CF6?style=for-the-badge&logo=github&logoColor=white)](https://github.com/qorinulhuda)

> **Ringkasan Proyek:** Repositori latihan kerja end-to-end **IBM SPSS Syntax** untuk mengelola dan menganalisis **25.000 observasi mikrodata rumah tangga/keluarga**—mencakup validasi dan *data cleaning*, transformasi variabel (`COMPUTE`, `RECODE`, `IF`, `RANK`), statistik deskriptif (`DESCRIPTIVES`, `FREQUENCIES`, `MEANS`, `CROSSTABS`), visualisasi data (`GRAPH`, `EXAMINE`, `GGRAPH`), uji hipotesis & regresi linear (`T-TEST`, `ONEWAY`, `CORRELATIONS`, `REGRESSION`), hingga ekspor laporan ke **PDF** dan gambar.

---

## 🗂️ Struktur Direktori Repositori

| Folder / File | Peran dalam Alur Kerja | Isi Utama |
| :--- | :--- | :--- |
| **`01_Raw_Data/`** | Penyimpanan data mentah | Dataset awal / sumber data mentah (`dummy_keluarga_25k.sav` atau berkas input awal) |
| **`02_Syntax/`** | Skrip analisis yang *reproducible* | Kumpulan file `.sps` untuk cleaning, transformasi, deskriptif, visualisasi, dan pemodelan |
| **`03_Processed/`** | Hasil pembersihan & transformasi | File `.sav` bersih (`dummy_keluarga_25k_clean.sav`), hasil transformasi (`.sav`), serta ekspor `.csv` / `.xlsx` |
| **`04_Output/`** | Hasil akhir visual & laporan | Grafik ekspor (`.png`) dan dokumen laporan hasil *run* (`.pdf`) |
| **`README.md`** | Dokumentasi utama proyek | Panduan alur kerja, variabel, modul syntax, dan catatan teknis |

---

## 🧩 Gambaran Variabel Utama

| Variabel | Tipe / Skala | Deskripsi Singkat | Catatan Validasi & Transformasi |
| :--- | :--- | :--- | :--- |
| `id_keluarga` | Numerik / ID | Identitas unik keluarga | Dicek keunikan (`SORT CASES` + `MATCH FILES`) dan nilai kosong/tidak valid (`SYSMIS` / `<= 0`) |
| `wilayah` | Kategorik | Klasifikasi wilayah (`1` = Perkotaan, `2` = Perdesaan) | Divalidasi agar hanya memuat kode `1` atau `2` |
| `jml_art` | Numerik / Rasio | Jumlah anggota rumah tangga (ART) | Divalidasi rentang wajar (`1` s.d. `15`), dikelompokkan (`RECODE`), serta diuji kuadrat/akar |
| `dik_krt` | Kategorik / Ordinal | Tingkat pendidikan kepala rumah tangga (`1`, `2`, `3`) | Divalidasi kode kategori dan ditransformasikan menjadi variabel *dummy* (`dummy_diploma_s1`) |
| `kapita_bulanan` | Numerik / Rasio | Pendapatan per kapita bulanan (Rp) | Dicek nilai `<= 0` & `SYSMIS`; ditransformasikan ke `LN(kapita_bulanan)` dan selisih tabungan |
| `pengeluaran_kapita` | Numerik / Rasio | Pengeluaran per kapita bulanan (Rp) | Dicek kewajaran nilai; dikelompokkan ke kelas pengeluaran & kuartil (`RANK`) |
| `pengeluaran_keluarga` | Numerik / Rasio | Total pengeluaran keluarga per bulan (Rp) | Dicek kewajaran & konsistensi; ditransformasikan ke `LN(pengeluaran_keluarga)` |
| `akses_internet` | Kategorik / Biner | Status akses internet (`0` = Tidak, `1` = Ya) | Divalidasi kode `0`/`1`, dianalisis lewat `CROSSTABS` & Chi-Square, serta digabung dengan `wilayah` |

---

## 🔄 Alur Kerja & Modul Syntax (`02_Syntax/`)

1. **🧹 Data Cleaning & Validasi (`01_cleaning.sps`)**
   * Membuka dataset (`GET FILE` / `DATASET NAME`) dan memeriksa duplikasi `id_keluarga`.
   * Mendeteksi anomali per variabel (`anom_id`, `anom_wilayah`, `anom_art`, `anom_dik`, `anom_kapita`, `anom_peng_kap`, `anom_peng_kel`, `anom_net`) dan menggabungkannya ke `anomali_total`.
   * Menangani nilai hilang sistem (`SYSMIS` / `$SYSMIS`) dan menyimpan data bersih ke `03_Processed\dummy_keluarga_25k_clean.sav` menggunakan `TEMPORARY` + `SELECT IF`.
2. **🛠️ Transformasi Variabel (`02_transformasi.sps`)**
   * Menghitung selisih, rasio/persentase pengeluaran (`COMPUTE`), serta logaritma natural (`LN(...)`) untuk menormalkan kecondongan distribusi.
   * Mengelompokkan variabel kontinu menjadi kategori baru (`RECODE ... INTO`), membuat variabel *dummy*/indikator (`IF` dengan `AND`/`OR`), dan membagi kuartil (`RANK ... /NTILES(4)`).
3. **📈 Statistik Deskriptif (`03_deskriptif.sps`)**
   * Menghitung `MEAN`, `MEDIAN`, `STDDEV`, `MIN`, `MAX`, serta persentil `25, 50, 75` (`DESCRIPTIVES` & `FREQUENCIES`).
   * Membandingkan nilai antar-kelompok (`MEANS`) dan menguji asosiasi kategori (`CROSSTABS` + `CHISQ`).
4. **🎨 Visualisasi Data & Ekspor (`04_visualisasi.sps`)**
   * Membuat histogram dengan kurva normal (`GRAPH /HISTOGRAM(NORMAL)`), grafik batang (`BAR`), grafik garis (`LINE`), *scatter plot* (`SCATTERPLOT`), *boxplot* (`EXAMINE /PLOT=BOXPLOT`), serta grafik *Grammar of Graphics* (`GGRAPH`).
   * Mengekspor hasil ke `04_Output/` menggunakan `OUTPUT EXPORT` (`/PDF` atau `/IMAGE`).
5. **🔬 Uji Beda, Korelasi & Regresi OLS (`05_analisis_lanjutan.sps`)**
   * Menguji beda rata-rata antar-kelompok (`T-TEST` dan `ONEWAY` dengan *Post-Hoc Tukey*).
   * Menganalisis korelasi bivariat (`CORRELATIONS`) dan estimasi regresi linear berganda (`REGRESSION` dengan diagnostik kolinearitas dan residual).

---

## 💡 Catatan Penting Saat Menjalankan SPSS Syntax

> [!IMPORTANT]
> **Aturan Komentar & Eksekusi di SPSS:**
> * Di SPSS Syntax, komentar yang diawali `*` **selalu diletakkan di baris tersendiri** (tidak di sebelah kanan perintah pada baris yang sama) dan **wajib diakhiri tanda titik (`.`)** agar tidak menelan baris perintah di bawahnya.
> * Blok syntax sampai tanda titik (`.`) terakhir sebelum menekan **`Ctrl + R`**, dan pastikan variabel hasil `COMPUTE` / transformasi sudah terbentuk di dataset aktif sebelum menjalankan analisis lanjutan.

---

## 👤 Penulis & Tautan Akademik

* **Nama:** Qorinul Huda
* **GitHub:** [@qorinulhuda](https://github.com/qorinulhuda)
* **RPubs:** [@Huda12](https://rpubs.com/Huda12)
