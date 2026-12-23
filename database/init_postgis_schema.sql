-- Aktifkan ekstensi PostGIS
CREATE EXTENSION IF NOT EXISTS postgis;

-- 1. TABEL POLIGON: BATAS KELURAHAN (KECAMATAN GENUK, KOTA SEMARANG)
CREATE TABLE batas_kelurahan (
    id_kelurahan SERIAL PRIMARY KEY,
    kode_bps VARCHAR(15) UNIQUE NOT NULL,
    nama_kelurahan VARCHAR(100) NOT NULL,
    kecamatan VARCHAR(100) DEFAULT 'Genuk',
    kota VARCHAR(100) DEFAULT 'Semarang',
    jumlah_penduduk INTEGER,
    luas_ha NUMERIC(10, 2),
    geom GEOMETRY(MultiPolygon, 32749) NOT NULL
);
CREATE INDEX idx_kelurahan_geom ON batas_kelurahan USING GIST (geom);

-- 2. TABEL GARIS: JARINGAN JALAN
CREATE TABLE jaringan_jalan (
    id_jalan SERIAL PRIMARY KEY,
    nama_jalan VARCHAR(150) NOT NULL,
    fungsi_jalan VARCHAR(50) NOT NULL, -- Arteri Primer, Kolektor, Lokal, Lingkungan
    perkerasan VARCHAR(50),            -- Aspal, Beton, Paving
    lebar_meter NUMERIC(5, 2),
    status_banjir VARCHAR(30),         -- Aman, Rawan Genangan/Rob
    geom GEOMETRY(MultiLineString, 32749) NOT NULL
);
CREATE INDEX idx_jalan_geom ON jaringan_jalan USING GIST (geom);

-- 3. TABEL GARIS: RUTE BRT TRANS SEMARANG (MENUJU UNISSULA)
CREATE TABLE rute_brt (
    id_rute SERIAL PRIMARY KEY,
    kode_koridor VARCHAR(20) NOT NULL, -- Koridor 2, Koridor 7, Feeder 2
    nama_trayek VARCHAR(150) NOT NULL,
    arah_rute VARCHAR(100),
    jam_operasional VARCHAR(50) DEFAULT '05.30 - 21.00 WIB',
    tarif_mahasiswa INTEGER DEFAULT 1000,
    geom GEOMETRY(MultiLineString, 32749) NOT NULL
);
CREATE INDEX idx_rute_brt_geom ON rute_brt USING GIST (geom);

-- 4. TABEL TITIK: HALTE BRT TRANS SEMARANG
CREATE TABLE halte_brt (
    id_halte SERIAL PRIMARY KEY,
    nama_halte VARCHAR(120) NOT NULL,
    kode_koridor VARCHAR(50) NOT NULL,
    jenis_halte VARCHAR(50),           -- Halte Permanen, Portable, Rambu Bus Stop
    akses_kampus VARCHAR(100),         -- Gerbang Utama UNISSULA, RSI Sultan Agung, dll.
    kondisi_fisik VARCHAR(30),
    geom GEOMETRY(Point, 32749) NOT NULL
);
CREATE INDEX idx_halte_brt_geom ON halte_brt USING GIST (geom);

-- 5. TABEL TITIK: KOS & HUNIAN MAHASISWA (RELASI MANY-TO-ONE KE KELURAHAN)
CREATE TABLE kos_hunian (
    id_kos SERIAL PRIMARY KEY,
    id_kelurahan INTEGER REFERENCES batas_kelurahan(id_kelurahan) ON UPDATE CASCADE ON DELETE RESTRICT,
    nama_kos VARCHAR(150) NOT NULL,
    jenis_hunian VARCHAR(30) NOT NULL, -- Kos Putra, Kos Putri, Kos Campur, Kontrakan
    harga_per_bulan INTEGER NOT NULL,
    jumlah_kamar INTEGER NOT NULL,
    kamar_tersedia INTEGER DEFAULT 0,
    fasilitas_utama TEXT,              -- WiFi, Kamar Mandi Dalam, AC, Parkir Motor
    jarak_kampus_m NUMERIC(8, 2),
    -- Kolom internal (DILARANG diekspos ke API publik / peta cetak)
    nama_pemilik_internal VARCHAR(100),
    kontak_internal VARCHAR(30),
    izin_survei BOOLEAN DEFAULT TRUE,
    foto_url VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    geom GEOMETRY(Point, 32749) NOT NULL
);
CREATE INDEX idx_kos_geom ON kos_hunian USING GIST (geom);

-- 6. PUBLIC VIEW (PRIVACY-SAFE LAYER UNTUK LARAVEL API & LEAFLET)
CREATE OR REPLACE VIEW vw_kos_publik AS
SELECT
    k.id_kos,
    k.nama_kos,
    k.jenis_hunian,
    k.harga_per_bulan,
    k.jumlah_kamar,
    k.kamar_tersedia,
    k.fasilitas_utama,
    k.jarak_kampus_m,
    k.foto_url,
    kel.nama_kelurahan,
    ROUND(ST_Distance(k.geom, h.geom)::NUMERIC, 2) AS jarak_halte_terdekat_m,
    h.nama_halte AS halte_terdekat,
    ST_AsGeoJSON(ST_Transform(k.geom, 4326))::json AS geometry
FROM kos_hunian k
LEFT JOIN batas_kelurahan kel ON k.id_kelurahan = kel.id_kelurahan
CROSS JOIN LATERAL (
    SELECT nama_halte, geom
    FROM halte_brt
    ORDER BY k.geom <-> geom
    LIMIT 1
) h;
