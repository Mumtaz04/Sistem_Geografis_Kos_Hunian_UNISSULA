# Ringkasan Struktur Folder & Arsitektur Proyek
**Sistem Informasi Geografis (SIG) Kos & Hunian Mahasiswa UNISSULA**

Dokumen ini merangkum seluruh folder, file utama, basis data spasial, API backend, dan antarmuka WebGIS yang terdapat pada direktori proyek `Sistem_Geografis_Kos_Hunian_UNISSULA` sebagai bahan penyusunan dokumen proposal.

---

## 1. Ringkasan Direktori Utama (Root Project)

| No | Folder / File | Fungsi / Deskripsi |
|---|---|---|
| 1 | `webgis_app/` | Aplikasi utama WebGIS berbasis **Laravel (PHP)** pada sisi backend/API dan **Vue 3 + Tailwind CSS + Vite + Google Maps JavaScript API** pada sisi frontend. |
| 2 | `database/` | Berisi skema basis data spasial **PostgreSQL/PostGIS** (`init_postgis_schema.sql`) dan data awal terkalibrasi (`seed_data_lengkap_unissula.sql`). |
| 3 | `docs/` | Dokumentasi teknis proyek, berisi kamus data & SOP (`01_Kamus_Data_dan_SOP.md`) serta sub-folder `logbook_anggota/`. |
| 4 | `.ai/` | Konfigurasi internal asisten pengembangan (`AGENT_CONFIG.md`). |
| 5 | `teks.md` | Ringkasan struktur folder dan arsitektur sistem untuk bahan penyusunan proposal. |

---

## 2. Rincian Folder `database/` (Basis Data Spasial PostGIS)

Sistem menggunakan sistem referensi koordinat penyimpanan **EPSG:32749 (UTM Zone 49S)** dan transformasi keluaran **EPSG:4326 (WGS 84)** untuk ditampilkan pada peta web.

1. **`database/init_postgis_schema.sql`** — Mendefinisikan struktur tabel spasial & indeks GIST:
   - `batas_kelurahan` (`MultiPolygon`): 7 wilayah kelurahan sekitar kampus UNISSULA (Terboyo Kulon, Trimulyo, Banjardowo, Gebangsari, Terboyo Wetan, Genuksari, Tambakrejo).
   - `jaringan_jalan` (`MultiLineString`): Data jaringan jalan beserta fungsi, perkerasan, lebar, dan status genangan/banjir.
   - `rute_brt` (`MultiLineString`): Trayek BRT Trans Semarang & Feeder menuju kawasan UNISSULA (`Koridor 2`, `Koridor 7`, `Feeder 2`, `Feeder Genuk`).
   - `halte_brt` (`Point`): 9 titik halte dan bus stop Trans Semarang di sekitar Jl. Raya Kaligawe, Jl. Padi Raya, Jl. Kapas Raya, dan Jl. Wolter Monginsidi.
   - `kos_hunian` (`Point`): Data kos dan asrama mahasiswa yang berelasi *many-to-one* ke `batas_kelurahan`.
   - `vw_kos_publik` (`View`): View publik yang menyaring kolom sensitif (nama pemilik & kontak internal) serta menghitung otomatis jarak ke halte BRT terdekat menggunakan `ST_Distance` & operator KNN `<->`.

2. **`database/seed_data_lengkap_unissula.sql`** — Berisi data awal:
   - 7 poligon kelurahan di Kecamatan Genuk & Gayamsari.
   - 4 rute BRT/Feeder Trans Semarang.
   - 9 titik Halte/Bus Stop BRT (termasuk penyesuaian koordinat `Halte Gerbang Utama UNISSULA` dan `Halte RSI Sultan Agung` di Jl. Raya Kaligawe).
   - 25 titik Kos & Asrama Mahasiswa (termasuk perhitungan `jarak_kampus_m` otomatis dari titik kampus UNISSULA).

---

## 3. Rincian Folder `webgis_app/` (Aplikasi WebGIS Laravel + Vue)

### A. Backend & API (`app/`, `routes/`)
- **`routes/web.php`**: Mengarahkan route utama `/` ke tampilan `welcome.blade.php`.
- **`routes/api.php`**: Menyediakan endpoint REST API GeoJSON di bawah prefix `/api/v1`:
  - `GET /api/v1/kos` — Mengambil seluruh data kos/hunian dalam format GeoJSON `FeatureCollection` (`KosController@index`, mendukung filter `jenis` dan `max_harga`).
  - `GET /api/v1/kos/near-brt` — Analisis spasial PostGIS `ST_DWithin` untuk menyaring kos dengan radius $\le$ 300 meter dari halte BRT (`KosController@nearBrt`).
  - `GET /api/v1/rute-brt` — Mengambil data garis rute BRT Trans Semarang (`BrtController@rute`).
  - `GET /api/v1/halte-brt` — Mengambil data titik halte BRT (`BrtController@halte`).
  - `GET /api/v1/kelurahan` — Mengambil data poligon batas kelurahan (`KelurahanController@index`).

### B. Frontend & Peta (`resources/`)
- **`resources/views/welcome.blade.php`**: Halaman utama HTML yang memuat **Google Maps JavaScript API** (`libraries=geometry,directions`), **Font Awesome 6**, serta aset Vite (`app.css`, `app.js`).
- **`resources/js/app.js`**: Entry point Vue 3 yang me-mount komponen `MapCanvas.vue` ke `#app`.
- **`resources/css/app.css`**: Konfigurasi styling berbasis **Tailwind CSS v4**.
- **`resources/js/components/MapCanvas.vue`**: Komponen utama antarmuka SIG dengan fitur:
  - **Peta Interaktif Google Maps**: Menampilkan 4 layer GeoJSON (Batas Kelurahan, Rute BRT yang di-*snap* ke jalan Google Maps via `DirectionsService`, Halte BRT + Buffer 300m, dan Titik Kos).
  - **Pencarian & Filter Terintegrasi**:
    - *Cari Nama Kos* dengan dropdown *autocomplete* yang langsung fokus/zoom dan membuka `InfoWindow` kos terpilih.
    - *Pilih Kelurahan* dengan dropdown otomatis dari data poligon dan fitur *auto-fit bounds* ke batas kelurahan terpilih.
    - Filter kategori hunian (*Semua / Putra / Putri / Campur*), filter radius $\le$ 300m Halte BRT, serta tombol reset *Tampilkan Semua Kos*.
    - Deteksi lokasi pengguna (*Geolocation*) dan fitur *Rute Jalan ke Kos* (`DirectionsRenderer`).
  - **Dashboard & Statistik**: Sidebar daftar kos berbentuk *card* berlabel kategori, kontrol *toggle* layer peta, dan 4 kartu ringkasan statistik (Total Kos, Kamar Tersedia, Tampil di Peta, dan Jumlah Halte BRT).
- **`resources/js/components/_backup_before_road_snap/` & `_backup_before_halte_snap/`**: Arsip cadangan kode komponen sebelum pembaruan *road-snapping* rute dan halte BRT.

### C. Konfigurasi & Aset Build
- **`package.json` & `vite.config.js`**: Konfigurasi dependensi frontend (`vue`, `@vitejs/plugin-vue`, `tailwindcss`, `vite`) untuk kompilasi aset ke `public/build/`.
- **`composer.json`**: Konfigurasi dependensi PHP/Laravel versi backend.
- **`.env` / `.env.example`**: Konfigurasi koneksi basis data PostgreSQL (`DB_DATABASE=sig_kos_unissula`).

---

## 4. Rincian Folder `gis_workspace/` (Tahapan Pengolahan Spasial)

1. `01_raw_data/` — Penyimpanan data mentah hasil survei lapangan (koordinat GPS, tabel atribut, sketsa).
2. `02_georeferenced/` — Penyimpanan citra/peta dasar yang telah melalui proses georeferensi.
3. `03_vector_layers/` — Penyimpanan layer vektor (Shapefile/GeoJSON) untuk titik kos, halte, rute, jalan, dan batas administrasi.
4. `04_topology_reports/` — Laporan hasil pengecekan topologi (validasi overlap/gap poligon dan konektivitas garis).
5. `05_qgis_project/` — File proyek QGIS (`.qgz`/`.qgs`).
6. `06_output_maps/` — Hasil ekspor layout peta cetak atau gambar peta tematik.

---

## 5. Teknologi yang Digunakan (Ringkasan untuk Bab Metodologi / Implementasi Proposal)

- **Basis Data Spasial**: PostgreSQL + Ekstensi PostGIS (SRID `32749` & `4326`, indeks `GIST`, fungsi `ST_DWithin`, `ST_Distance`, `ST_Transform`, `ST_AsGeoJSON`).
- **Backend Web**: PHP dengan Framework Laravel (REST API berformat GeoJSON).
- **Frontend WebGIS**: Vue.js 3, Tailwind CSS, Vite.
- **Layanan Peta & Routing**: Google Maps JavaScript API (`Map`, `Data`, `Marker`, `Circle`, `Polyline`, `InfoWindow`, `DirectionsService`, `DirectionsRenderer`, `geometry`).
