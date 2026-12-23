# Paket Data & Peta Tematik SIG Kos & Hunian Mahasiswa UNISSULA

Semua layer vektor diekspor langsung dari basis data **PostgreSQL 18 + PostGIS (`sig_kos_unissula`)** dengan sistem referensi koordinat seragam:
- **CRS:** `WGS 84 / UTM Zone 49S` (`EPSG:32749`)
- **Satuan:** Meter

## 1. Isi Folder

### `03_vector_layers/`
- `sig_kos_unissula.gpkg` — GeoPackage tunggal (direkomendasikan untuk QGIS) berisi 5 layer:
  1. `batas_kelurahan` (`Polygon`, 7 fitur) — batas kelurahan sekitar UNISSULA (skematik awal).
  2. `rute_brt` (`LineString`, 4 fitur) — trayek BRT Trans Semarang (`Koridor 2`, `Koridor 7`, `Feeder 2`, `Feeder Genuk`).
  3. `halte_brt` (`Point`, 9 fitur) — halte dan bus stop Trans Semarang.
  4. `kos_hunian_publik` (`Point`, 25 fitur) — titik kos & asrama mahasiswa (**bebas data sensitif**, tanpa nama pemilik/nomor kontak) + hasil jarak halte terdekat & status buffer 300 m.
  5. `buffer_halte_brt_300m` (`Polygon`, 9 fitur) — zona jangkauan 300 m di sekitar tiap halte BRT (`ST_Buffer(geom, 300)`).
- `shp/` — versi ESRI Shapefile (`.shp`, `.dbf`, `.shx`, `.prj`, `.cpg`) untuk masing-masing layer di atas.

### `06_output_maps/`
- `Peta_01_Sebaran_Kos_UNISSULA.pdf` & `.jpg` (A3 Landscape, 300 DPI, skala 1 : 15.000)
- `Peta_02_Analisis_Buffer_300m_BRT_UNISSULA.pdf` & `.jpg` (A3 Landscape, 300 DPI, skala 1 : 15.000)

## 2. Cara Membuka di QGIS & Menyimpan `.qgz`
1. Buka **QGIS Desktop**.
2. Tarik (drag & drop) file `03_vector_layers/sig_kos_unissula.gpkg` ke kanvas peta → centang semua 5 layer → **Add Layers**.
3. Pastikan proyek QGIS menggunakan CRS **`EPSG:32749`** (pojok kanan bawah).
4. Simpan proyek sebagai `gis_workspace/05_qgis_project/SIG_Kos_UNISSULA.qgz`.

## 3. Catatan Privasi & Data
- Data publik tidak menyertakan kolom internal (`nama_pemilik_internal`, `kontak_internal`).
- Poligon `batas_kelurahan` di seed awal masih berupa batas indikatif persegi panjang; dapat diperbarui dengan digitasi/validasi batas kelurahan asli di QGIS.
