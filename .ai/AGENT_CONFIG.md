# AGENT CONFIGURATION & SYSTEM ARCHITECTURE
**Project:** Sistem Informasi Geografis Kos & Hunian Mahasiswa di Sekitar UNISSULA Semarang
**Role Standard:** Senior Fullstack & GIS Developer
**Course Milestone Alignment:** Tahap 1 (Proposal) hingga Tahap 5 (Peta Tematik & Web GIS)

---

## 1. WORKFLOW & ENGINEERING GUARDRAILS
1. **Alur Subsistem SIG Wajib:** Setiap pengembangan fitur maupun pengolahan data harus mengikuti urutan baku:
   `Input Data -> Manajemen Data -> Analisis Data -> Keluaran`.
2. **Standar Sistem Referensi Koordinat (CRS):**
   - **Penyimpanan & Analisis Jarak/Luas (QGIS & PostGIS):** Wajib menggunakan proyeksi metrik lokal **WGS 84 / UTM Zone 49S (`EPSG:32749`)** agar operasi `ST_Buffer` (radius 300 meter) dan `ST_Distance` menghasilkan satuan meter yang akurat.
   - **Pertukaran API & Rendering Web GIS (GeoJSON / Leaflet):** Ditransformasikan secara *on-the-fly* melalui fungsi PostGIS `ST_Transform(geom, 4326)` ke **WGS 84 Geographic (`EPSG:4326`)**.
3. **Aturan Privasi & Etika Data (HARD CONSTRAINT):**
   - Data mentah survei lapangan boleh mencatat nama pengelola/pemilik kos untuk keperluan validasi internal.
   - **DILARANG KERAS** mengekspor, menampilkan pada *popup* peta tematik, atau menyertakan atribut **nama penghuni, nama pemilik, dan nomor telepon/HP** pada API publik Laravel (`PublicKosResource`) maupun layer GeoJSON Web GIS.
   - Seluruh dokumentasi foto bangunan kos wajib mengantongi izin pemilik/pengelola.
4. **Integritas Topologi & Orisinalitas Data:**
   - Dilarang menggunakan *shapefile* unduhan mentah tanpa proses digitasi ulang/validasi mandiri.
   - Layer garis (`jaringan_jalan`, `rute_brt`) wajib bebas dari *overshoot*, *undershoot*, dan *dangles* (`snapping` toleransi 1-2 meter).
   - Layer poligon (`batas_kelurahan`) wajib bebas dari *gaps* (celah) dan *overlaps* (tumpang tindih).

---

## 2. ARSITEKTUR SISTEM WEB GIS (LARAVEL + POSTGIS + VUE.JS + LEAFLET)
- **GIS Desktop Layer (QGIS):** Melakukan *georeferencing*, digitasi *on-screen*, pembersihan topologi, analisis spasial (*buffer*, *overlay*, *spatial query*), dan *layout* peta cetak (>= 300 DPI). Layer final diimpor ke PostgreSQL menggunakan `ogr2ogr` atau QGIS DB Manager.
- **Database Layer (PostgreSQL 16 + PostGIS 3.4):** Menyimpan tabel vektor berindeks spasial (`GIST`) dalam `EPSG:32749` serta relasi *one-to-many* antara `kelurahan` dan `kos_hunian`.
- **Backend API Layer (Laravel 11):**
  - Menyediakan endpoint RESTful berformat **GeoJSON FeatureCollection** (`/api/v1/kos`, `/api/v1/kos/near-brt`, `/api/v1/rute-brt`, `/api/v1/halte-brt`, `/api/v1/kelurahan`).
  - Menerapkan *API Resource* ketat (`PublicKosResource`) untuk memblokir kolom sensitif (`nama_pemilik_internal`, `kontak_internal`) di level serialisasi JSON.
- **Frontend Map Layer (Vue.js 3 + Leaflet.js):**
  - Menampilkan *basemap* OpenStreetMap / CartoDB Positron.
  - Merender layer poligon kelurahan, garis jalan & rute BRT (Koridor 2, Koridor 7, Feeder Genuk), titik halte BRT, dan klaster titik kos.
  - Menyediakan simulasi interaktif radius *buffer* 300 meter di sekitar halte BRT menuju UNISSULA.

---

## 3. SKEMA DATABASE SPASIAL (POSTGIS)
- **Relasi Utama:** `batas_kelurahan (1) ---> (N) kos_hunian` (melalui `id_kelurahan` / spatial join `ST_Within`).
- **Indeks Spasial:** Wajib membuat `CREATE INDEX ... USING GIST (geom)` pada seluruh tabel spasial untuk menjamin kecepatan *query* spasial.
- **Keamanan Akses:** Publik hanya membaca melalui *Database View* `vw_kos_publik` yang tidak menyertakan kolom identitas pribadi.
