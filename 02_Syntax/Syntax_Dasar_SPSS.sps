* Encoding: UTF-8.
NEW FILE.
DATASET CLOSE ALL.
SET SEED 20261201.

INPUT PROGRAM.
LOOP id_keluarga = 1 TO 25000.
  COMPUTE wilayah = TRUNC(RV.UNIFORM(1, 3)).
  COMPUTE jml_art = RND(RV.UNIFORM(1, 7)).
  COMPUTE dik_krt = TRUNC(RV.UNIFORM(1, 4)).
  COMPUTE kapita_bulanan = RND(RV.UNIFORM(500000, 4000000)).
  COMPUTE pengeluaran_kapita = RND(kapita_bulanan * RV.UNIFORM(0.75, 0.95)).
  COMPUTE pengeluaran_keluarga = pengeluaran_kapita * jml_art.
  COMPUTE akses_internet = (RV.UNIFORM(0, 1) > 0.4).
  END CASE.
END LOOP.
END FILE.
END INPUT PROGRAM.
EXECUTE.

* --- Format SPSS terkompresi (.zsav) ---.
SAVE OUTFILE='E:\SPSS_Mikro\Dasar SPSS\03_Processed\dummy_keluarga_25k.zsav'
  /COMPRESSED.

* --- Ekspor ke Excel (.xlsx) tanpa /TABLE (karena /TABLE hanya untuk ODBC) ---.
SAVE TRANSLATE OUTFILE='E:\SPSS_Mikro\Dasar SPSS\03_Processed\dummy_keluarga_25k.xlsx'
  /TYPE=XLSX
  /VERSION=12
  /MAP
  /REPLACE
  /FIELDNAMES
  /CELLS=VALUES.

* --- Ekspor ke CSV (.csv) tanpa keyword ENCODING di dalam /TEXTOPTIONS ---.
SAVE TRANSLATE OUTFILE='E:\SPSS_Mikro\Dasar SPSS\03_Processed\dummy_keluarga_25k.csv'
  /TYPE=CSV
  /MAP
  /REPLACE
  /FIELDNAMES
  /CELLS=VALUES
  /TEXTOPTIONS DELIMITER="," DECIMAL=DOT QUALIFIER='"'.

* =========================================================================
* 1. BUKA DATASET DUMMY KELUARGA (25.000 BARIS)
* =========================================================================.
GET FILE='E:\SPSS_Mikro\Dasar SPSS\03_Processed\dummy_keluarga_25k.sav'.
DATASET NAME data_keluarga WINDOW=FRONT.


* =========================================================================.
* 2. CEK ANOMALI VARIABEL ID_KELUARGA (0 = Wajar, 1 = Anomali)
* =========================================================================.
* ID keluarga tidak boleh kosong (SYSMIS) atau <= 0.
COMPUTE anom_id = 0.  
IF (SYSMIS(id_keluarga) OR id_keluarga <= 0) anom_id = 1.
EXECUTE.

VALUE LABELS anom_id
  0 'Wajar'
  1 'Anomali'.
FREQUENCIES VARIABLES=anom_id.


* =========================================================================
* 3. CEK ANOMALI VARIABEL WILAYAH (0 = Wajar, 1 = Anomali)
* =========================================================================
* Kode wilayah yang valid hanya 1 (Perkotaan) atau 2 (Perdesaan).
COMPUTE anom_wilayah = 0.
IF (SYSMIS(wilayah) OR NOT ANY(wilayah, 1, 2)) anom_wilayah = 1.
EXECUTE.

VALUE LABELS anom_wilayah
  0 'Wajar'
  1 'Anomali'.
FREQUENCIES VARIABLES=anom_wilayah.


* =========================================================================
* 4. CEK ANOMALI VARIABEL JML_ART (0 = Wajar, 1 = Anomali)
* =========================================================================
* Jumlah anggota rumah tangga wajarnya minimal 1 dan maksimal 15 orang.
COMPUTE anom_art = 0.
IF (SYSMIS(jml_art) OR jml_art < 1 OR jml_art > 15) anom_art = 1.
EXECUTE.

VALUE LABELS anom_art
  0 'Wajar'
  1 'Anomali'.
FREQUENCIES VARIABLES=anom_art.


* =========================================================================
* 5. CEK ANOMALI VARIABEL DIK_KRT (0 = Wajar, 1 = Anomali)
* =========================================================================
* Kode pendidikan KRT yang valid hanya 1, 2, atau 3.
COMPUTE anom_dik = 0.
IF (SYSMIS(dik_krt) OR NOT ANY(dik_krt, 1, 2, 3)) anom_dik = 1.
EXECUTE.

VALUE LABELS anom_dik
  0 'Wajar'
  1 'Anomali'.
FREQUENCIES VARIABLES=anom_dik.


* =========================================================================
* 6. CEK ANOMALI KAPITA_BULANAN, PENGELUARAN_KAPITA & PENGELUARAN_KELUARGA
* =========================================================================
* Pendapatan per kapita tidak boleh kosong atau <= 0.
COMPUTE anom_kapita = 0.
IF (SYSMIS(kapita_bulanan) OR kapita_bulanan <= 0) anom_kapita = 1.
EXECUTE.

* Pengeluaran per kapita tidak boleh kosong atau <= 0.
COMPUTE anom_peng_kap = 0.
IF (SYSMIS(pengeluaran_kapita) OR pengeluaran_kapita <= 0) anom_peng_kap = 1.
EXECUTE.

* Total pengeluaran keluarga tidak boleh kosong atau <= 0.
COMPUTE anom_peng_kel = 0.
IF (SYSMIS(pengeluaran_keluarga) OR pengeluaran_keluarga <= 0) anom_peng_kel = 1.
EXECUTE.

VALUE LABELS anom_kapita anom_peng_kap anom_peng_kel
  0 'Wajar'
  1 'Anomali'.
FREQUENCIES VARIABLES=anom_kapita anom_peng_kap anom_peng_kel.


* =========================================================================
* 7. CEK ANOMALI VARIABEL AKSES_INTERNET (0 = Wajar, 1 = Anomali)
* =========================================================================
* Status akses internet yang valid hanya 0 (Tidak) atau 1 (Ya).
COMPUTE anom_net = 0.
IF (SYSMIS(akses_internet) OR NOT ANY(akses_internet, 0, 1)) anom_net = 1.
EXECUTE.

VALUE LABELS anom_net
  0 'Wajar'
  1 'Anomali'.
FREQUENCIES VARIABLES=anom_net.

* Mengecek apakah kapita_bulanan kosong di sistem (SYSMIS) atau bernilai <= 0.
IF (SYSMIS(kapita_bulanan) OR kapita_bulanan <= 0) anom_kapita = 1.
EXECUTE.

* Mengubah nilai tidak wajar pada pengeluaran_kapita menjadi kosong di sistem ($SYSMIS).
IF (pengeluaran_kapita < 0) pengeluaran_kapita = $SYSMIS.
EXECUTE.
* =========================================================================
* 8. GABUNGKAN SEMUA PENANDA ANOMALI KE SATU VARIABEL (ANOMALI_TOTAL)
* =========================================================================
* Jika minimal salah satu variabel bernilai 1 (anomali), maka anomali_total = 1.
COMPUTE anomali_total = 0.
IF (anom_id = 1 OR anom_wilayah = 1 OR anom_art = 1 OR anom_dik = 1
    OR anom_kapita = 1 OR anom_peng_kap = 1 OR anom_peng_kel = 1 OR anom_net = 1)
    anomali_total = 1.
EXECUTE.

VALUE LABELS anomali_total
  0 'Semua Variabel Wajar'
  1 'Ada Minimal 1 Anomali'.
FREQUENCIES VARIABLES=anomali_total.

* Save file baru yang sudah clean
* Menyimpan hanya baris data yang wajar (anomali_total = 0) tanpa variabel penanda anomali.
TEMPORARY.
SELECT IF (anomali_total = 0).
SAVE OUTFILE='E:\SPSS_Mikro\Dasar SPSS\03_Processed\dummy_keluarga_25k_clean.sav'
  /DROP=anom_id anom_wilayah anom_art anom_dik anom_kapita anom_peng_kap anom_peng_kel anom_net anomali_total.
EXECUTE.

* =========================================================================
* 9. TRANSFORMASI
* =========================================================================
* Membuka dataset bersih.
GET FILE='E:\SPSS_Mikro\Dasar SPSS\03_Processed\dummy_keluarga_25k_clean.sav'.
DATASET NAME data_clean WINDOW=FRONT.

* 1. Membuat variabel rasio pengeluaran terhadap pendapatan per kapita (dalam persen).
COMPUTE rasio_konsumsi = (pengeluaran_kapita / kapita_bulanan) * 100.

* 2. Membuat variabel logaritma natural (ln) untuk pendapatan & pengeluaran keluarga.
COMPUTE ln_kapita = LN(kapita_bulanan).
COMPUTE ln_peng_kel = LN(pengeluaran_keluarga).

* 3. Mengelompokkan jumlah ART menjadi 3 kategori dengan RECODE.
RECODE jml_art (1 thru 2 = 1) (3 thru 4 = 2) (5 thru hi = 3) INTO kat_art.

* 4. Mengelompokkan pengeluaran per kapita menjadi 3 kelas ekonomi dengan RECODE.
RECODE pengeluaran_kapita (lo thru 1200000 = 1) (1200000.01 thru 2500000 = 2) (2500000.01 thru hi = 3) INTO kelas_ekonomi.
EXECUTE.

* Mengatur format angka desimal untuk variabel baru.
FORMATS rasio_konsumsi ln_kapita ln_peng_kel (F8.2) kat_art kelas_ekonomi (F2.0).

* Memberi label variabel untuk variabel turunan.
VARIABLE LABELS
  rasio_konsumsi 'Rasio pengeluaran terhadap pendapatan per kapita (%)'
  ln_kapita 'Logaritma natural pendapatan per kapita'
  ln_peng_kel 'Logaritma natural total pengeluaran keluarga'
  kat_art 'Kategori jumlah anggota rumah tangga'
  kelas_ekonomi 'Kelas ekonomi berdasarkan pengeluaran per kapita'.

* Memberi label nilai untuk variabel kategori baru.
VALUE LABELS kat_art
  1 'Keluarga Kecil (1-2 ART)'
  2 'Keluarga Sedang (3-4 ART)'
  3 'Keluarga Besar (5+ ART)'.

VALUE LABELS kelas_ekonomi
  1 'Bawah (<= Rp1,2 Juta)'
  2 'Menengah (Rp1,2 - Rp2,5 Juta)'
  3 'Atas (> Rp2,5 Juta)'.

* =========================================================================
* 10. STATISTIK DESKRIPTIF
* =========================================================================

* 1. Statistik ringkasan variabel numerik (Mean, Std Dev, Min, Max).
DESCRIPTIVES VARIABLES=jml_art kapita_bulanan pengeluaran_kapita pengeluaran_keluarga rasio_konsumsi ln_peng_kel
  /STATISTICS=MEAN STDDEV MIN MAX.

* 2. Statistik kuartil & median (persentil 25, 50, 75) tanpa tabel frekuensi panjang.
FREQUENCIES VARIABLES=kapita_bulanan pengeluaran_kapita pengeluaran_keluarga
  /FORMAT=NOTABLE
  /PERCENTILES=25 50 75
  /STATISTICS=MEAN MEDIAN STDDEV MIN MAX.

* 3. Distribusi frekuensi seluruh variabel kategorik.
FREQUENCIES VARIABLES=wilayah dik_krt akses_internet kat_art kelas_ekonomi
  /ORDER=ANALYSIS.

* 4. Perbandingan rata-rata & median pengeluaran menurut wilayah dan pendidikan KRT.
MEANS TABLES=pengeluaran_kapita pengeluaran_keluarga rasio_konsumsi BY wilayah dik_krt
  /CELLS=MEAN COUNT STDDEV MEDIAN.

* 5. Tabulasi silang kelas ekonomi menurut akses internet + uji Chi-Square.
CROSSTABS
  /TABLES=kelas_ekonomi BY akses_internet
  /FORMAT=AVALUE TABLES
  /STATISTICS=CHISQ
  /CELLS=COUNT ROW COLUMN TOTAL.

* Simpan pembaruan variabel baru ke file clean.
SAVE OUTFILE='E:\SPSS_Mikro\Dasar SPSS\03_Processed\dummy_keluarga_25k_clean.sav'.

* =========================================================================
* 11. VISUALISASI
* =========================================================================
* Histogram pendapatan per kapita dilengkapi kurva distribusi normal.
GRAPH
  /HISTOGRAM(NORMAL)=kapita_bulanan.

* Histogram total pengeluaran keluarga per bulan.
GRAPH
  /HISTOGRAM(NORMAL)=pengeluaran_keluarga.

* Grafik batang jumlah keluarga berdasarkan tingkat pendidikan KRT.
GRAPH
  /BAR(SIMPLE)=COUNT BY dik_krt.

* Grafik batang rata-rata pengeluaran per kapita menurut wilayah (Perkotaan vs Perdesaan).
GRAPH
  /BAR(SIMPLE)=MEAN(pengeluaran_kapita) BY wilayah.

* Grafik batang berkelompok (clustered): rata-rata pengeluaran per kapita per wilayah & pendidikan KRT.
GRAPH
  /BAR(GROUPED)=MEAN(pengeluaran_kapita) BY wilayah BY dik_krt.

* Boxplot pengeluaran per kapita berdasarkan wilayah (pakai EXAMINE, bukan GRAPH).
EXAMINE VARIABLES=pengeluaran_kapita BY wilayah
  /PLOT=BOXPLOT
  /STATISTICS=NONE
  /NOTOTAL.

* Boxplot berkelompok: pengeluaran per kapita menurut dik_krt dan akses_internet.
EXAMINE VARIABLES=pengeluaran_kapita BY dik_krt
  /PLOT=BOXPLOT
  /STATISTICS=NONE
  /NOTOTAL.

* Grafik garis rata-rata total pengeluaran keluarga berdasarkan jumlah ART.
GRAPH
  /LINE(SIMPLE)=MEAN(pengeluaran_keluarga) BY jml_art.

* Grafik garis per kelompok wilayah (multiple line chart).
GRAPH
  /LINE(MULTIPLE)=MEAN(pengeluaran_keluarga) BY jml_art BY wilayah.

* Scatter plot hubungan kapita_bulanan (sumbu Y) dan pengeluaran_kapita (sumbu X).
GRAPH
  /SCATTERPLOT(BIVAR)=pengeluaran_kapita WITH kapita_bulanan.

* GGRAPH: Grafik batang rata-rata pengeluaran per kapita per wilayah.
GGRAPH
  /GRAPHDATASET NAME="graphdataset" VARIABLES=wilayah MEAN(pengeluaran_kapita)[name="MEAN_peng_kap"] MISSING=LISTWISE REPORTMISSING=NO
  /GRAPHSPEC SOURCE=INLINE.
BEGIN GPL
  SOURCE: s=userSource(id("graphdataset"))
  DATA: wilayah=col(source(s), name("wilayah"), unit.category())
  DATA: MEAN_peng_kap=col(source(s), name("MEAN_peng_kap"))
  GUIDE: axis(dim(1), label("Wilayah"))
  GUIDE: axis(dim(2), label("Rata-Rata Pengeluaran per Kapita (Rp)"))
  ELEMENT: interval(position(wilayah*MEAN_peng_kap), shape.interior(shape.square))
END GPL.

* Mengekspor seluruh isi/grafik di Output Viewer aktif ke format PNG di folder 04_Output.
* Mengekspor isi/grafik di Output Viewer aktif ke PNG menggunakan IMAGEFILE.
* Cara 1: Mengekspor seluruh isi Output Viewer (termasuk tabel & grafik) ke PDF.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=VISIBLE MODELVIEWS=VISIBLE
  /PDF DOCUMENTFILE='E:\SPSS_Mikro\Dasar SPSS\04_Output\laporan_visualisasi.pdf'.

* Cara 2: Mengekspor grafik/item output menggunakan subcommand /IMAGE.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=VISIBLE MODELVIEWS=VISIBLE
  /IMAGE IMAGEFILE='E:\SPSS_Mikro\Dasar SPSS\04_Output\visualisasi_keluarga.png'
    IMAGEFORMAT=PNG.

* =========================================================================
* 12. Uji Beda Rata-Rata Antar Kelompok (T-TEST & ONEWAY)
* =========================================================================
* 1. Independent-Samples T-Test: membandingkan rata-rata pengeluaran_kapita antara Perkotaan (1) dan Perdesaan (2).
T-TEST GROUPS=wilayah(1, 2)
  /MISSING=ANALYSIS
  /VARIABLES=pengeluaran_kapita kapita_bulanan
  /CRITERIA=CI(.95).

* 2. One-Way ANOVA: membandingkan rata-rata ln_peng_kel di 3 kelompok pendidikan KRT (dik_krt: 1, 2, 3) + uji Post-Hoc Tukey.
ONEWAY ln_peng_kel BY dik_krt
  /STATISTICS=DESCRIPTIVES HOMOGENEITY
  /POSTHOC=TUKEY ALPHA(0.05)
  /MISSING=ANALYSIS.

* =========================================================================
* 13. Korelasi & Regresi Linear Berganda (CORRELATIONS & REGRESSION)
* =========================================================================
* Pastikan variabel transformasi tersedia di dataset aktif.
IF (SYSMIS(ln_peng_kel) AND pengeluaran_keluarga > 0) ln_peng_kel = LN(pengeluaran_keluarga).
IF (SYSMIS(ln_kapita) AND kapita_bulanan > 0) ln_kapita = LN(kapita_bulanan).

COMPUTE dummy_diploma_s1 = 0.
IF (dik_krt = 3) dummy_diploma_s1 = 1.
EXECUTE.

* 1. Matriks korelasi Pearson antar variabel numerik & indikator utama.
CORRELATIONS
  /VARIABLES=ln_peng_kel ln_kapita jml_art dummy_diploma_s1 akses_internet
  /PRINT=TWOTAIL NOSIG
  /MISSING=PAIRWISE.

* 2. Regresi Linear Berganda (OLS) untuk ln_peng_kel.
REGRESSION
  /MISSING LISTWISE
  /STATISTICS COEFFS OUTS R ANOVA COLLIN TOL
  /CRITERIA=PIN(.05) POUT(.10)
  /NOORIGIN
  /DEPENDENT ln_peng_kel
  /METHOD=ENTER ln_kapita jml_art dummy_diploma_s1 akses_internet
  /SCATTERPLOT=(*ZRESID ,*ZPRED)
  /RESIDUALS NORMPROB(ZRESID).

* Mengekspor output yang terlihat di Output Viewer ke dokumen PDF.
OUTPUT EXPORT
  /CONTENTS EXPORT=VISIBLE LAYERS=VISIBLE MODELVIEWS=VISIBLE
  /PDF DOCUMENTFILE='E:\SPSS_Mikro\Dasar SPSS\04_Output\Laporan_Analisis_Keluarga_25k.pdf'.
