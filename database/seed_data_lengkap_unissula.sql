SET client_encoding = 'UTF8';

BEGIN;

-- =========================================================================
-- 1. DATA POLIGON: BATAS KELURAHAN SEKITAR KAMPUS UNISSULA (7 KELURAHAN)
-- =========================================================================
INSERT INTO batas_kelurahan (id_kelurahan, kode_bps, nama_kelurahan, kecamatan, kota, jumlah_penduduk, luas_ha, geom) VALUES
(1, '3374120001', 'Terboyo Kulon', 'Genuk', 'Semarang', 4850, 215.40, ST_Transform(ST_GeomFromText('MULTIPOLYGON(((110.4530 -6.9500, 110.4640 -6.9500, 110.4640 -6.9585, 110.4530 -6.9585, 110.4530 -6.9500)))', 4326), 32749)),
(2, '3374120002', 'Trimulyo', 'Genuk', 'Semarang', 5320, 310.20, ST_Transform(ST_GeomFromText('MULTIPOLYGON(((110.4640 -6.9490, 110.4760 -6.9490, 110.4760 -6.9585, 110.4640 -6.9585, 110.4640 -6.9490)))', 4326), 32749)),
(3, '3374120003', 'Banjardowo', 'Genuk', 'Semarang', 8910, 285.75, ST_Transform(ST_GeomFromText('MULTIPOLYGON(((110.4550 -6.9585, 110.4720 -6.9585, 110.4720 -6.9680, 110.4550 -6.9680, 110.4550 -6.9585)))', 4326), 32749)),
(4, '3374120004', 'Gebangsari', 'Genuk', 'Semarang', 11240, 295.50, ST_Transform(ST_GeomFromText('MULTIPOLYGON(((110.4600 -6.9585, 110.4730 -6.9585, 110.4730 -6.9715, 110.4600 -6.9715, 110.4600 -6.9585)))', 4326), 32749)),
(5, '3374120005', 'Terboyo Wetan', 'Genuk', 'Semarang', 3920, 198.30, ST_Transform(ST_GeomFromText('MULTIPOLYGON(((110.4640 -6.9500, 110.4720 -6.9500, 110.4720 -6.9585, 110.4640 -6.9585, 110.4640 -6.9500)))', 4326), 32749)),
(6, '3374120006', 'Genuksari', 'Genuk', 'Semarang', 9850, 240.10, ST_Transform(ST_GeomFromText('MULTIPOLYGON(((110.4660 -6.9530, 110.4760 -6.9530, 110.4760 -6.9610, 110.4660 -6.9610, 110.4660 -6.9530)))', 4326), 32749)),
(7, '3374110007', 'Tambakrejo', 'Gayamsari', 'Semarang', 12450, 185.60, ST_Transform(ST_GeomFromText('MULTIPOLYGON(((110.4450 -6.9520, 110.4530 -6.9520, 110.4530 -6.9610, 110.4450 -6.9610, 110.4450 -6.9520)))', 4326), 32749))
ON CONFLICT (kode_bps) DO UPDATE SET
    nama_kelurahan = EXCLUDED.nama_kelurahan,
    kecamatan = EXCLUDED.kecamatan,
    jumlah_penduduk = EXCLUDED.jumlah_penduduk,
    luas_ha = EXCLUDED.luas_ha,
    geom = EXCLUDED.geom;

SELECT setval(pg_get_serial_sequence('batas_kelurahan', 'id_kelurahan'), COALESCE((SELECT MAX(id_kelurahan) FROM batas_kelurahan), 1), true);

-- =========================================================================
-- 2. DATA GARIS: RUTE BRT & FEEDER (TERKALIBRASI PERSIS DI AS JALAN RAYA)
-- =========================================================================
TRUNCATE TABLE rute_brt RESTART IDENTITY;

INSERT INTO rute_brt (kode_koridor, nama_trayek, arah_rute, jam_operasional, tarif_mahasiswa, geom) VALUES
-- (
--     'Koridor 2',
--     'Terboyo - Sisemut (Ungaran)',
--     'Jl. Raya Kaligawe - RSI Sultan Agung - Gerbang UNISSULA - Terminal Terboyo',
--     '05.30 - 21.00 WIB',
--     1000,
--     ST_Transform(
--         ST_GeomFromText(
--             'MULTILINESTRING((' ||
--             '110.448000 -6.955420, 110.450800 -6.954880, 110.453600 -6.954320, ' ||
--             '110.456800 -6.953700, 110.459150 -6.953240, 110.461500 -6.952780, ' ||
--             '110.463650 -6.952200' ||
--             '))',
--             4326
--         ),
--         32749
--     )
-- ),
(
    'Koridor 2',
    'Terboyo - Sisemut (Ungaran)',
    'Jl. Raya Kaligawe - RSI Sultan Agung - Gerbang UNISSULA - Terminal Terboyo',
    '05.30 - 21.00 WIB',
    1000,
    ST_Transform(
        ST_GeomFromText(
            'MULTILINESTRING((' ||
            '110.448000 -6.957550, 110.463650 -6.956300' ||
            '))',
            4326
        ),
        32749
    )
),
(
    'Koridor 7',
    'Terboyo - Genuk - Balaikota',
    'Terminal Terboyo - Jl. Raya Kaligawe - Simpang Padi Raya - Jl. Kaligawe Km 5,5',
    '05.30 - 21.00 WIB',
    1000,
    ST_Transform(
        ST_GeomFromText(
            'MULTILINESTRING((' ||
            '110.463650 -6.952200, 110.464850 -6.952550, 110.466650 -6.953650, ' ||
            '110.468200 -6.954550, 110.469450 -6.955250, 110.471850 -6.955900, ' ||
            '110.474500 -6.955100, 110.478500 -6.953900' ||
            '))',
            4326
        ),
        32749
    )
),
(
    'Feeder 2',
    'Terminal Terboyo - Wolter Monginsidi - Bangetayu',
    'Simpang Wolter Monginsidi - Jl. Wolter Monginsidi - Simpang Banjardowo',
    '05.30 - 21.00 WIB',
    1000,
    ST_Transform(
        ST_GeomFromText(
            'MULTILINESTRING((' ||
            '110.471850 -6.955900, 110.471950 -6.958500, 110.471950 -6.961200, ' ||
            '110.471850 -6.964200, 110.471650 -6.966800, 110.471450 -6.969800' ||
            '))',
            4326
        ),
        32749
    )
),
(
    'Feeder Genuk',
    'Pengumpan Perum Genuk Indah (Jl. Padi Raya & Jl. Kapas Raya)',
    'Simpang Padi Raya - Jl. Padi Raya - Jl. Kapas Raya',
    '05.30 - 21.00 WIB',
    1000,
    ST_Transform(
        ST_GeomFromText(
            'MULTILINESTRING((' ||
            '110.466650 -6.953650, 110.466550 -6.956200, 110.466350 -6.959200, ' ||
            '110.466150 -6.962000, 110.466000 -6.964500, 110.465900 -6.966800, ' ||
            '110.465850 -6.967750, 110.463800 -6.967650, 110.462200 -6.967550' ||
            '))',
            4326
        ),
        32749
    )
);

-- =========================================================================
-- 3. DATA TITIK: HALTE & BUS STOP BRT TRANS SEMARANG (9 TITIK DI BADAN JALAN)
-- =========================================================================
TRUNCATE TABLE halte_brt RESTART IDENTITY;

INSERT INTO halte_brt (nama_halte, kode_koridor, jenis_halte, akses_kampus, kondisi_fisik, geom) VALUES
-- ('Halte Gerbang Utama UNISSULA', 'Koridor 2', 'Halte Permanen', 'Gerbang Utama Kampus UNISSULA (40 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.459150 -6.953240)', 4326), 32749)),
-- ('Halte RSI Sultan Agung', 'Koridor 2', 'Halte Permanen', 'Sisi Barat Kampus & RSI Sultan Agung (220 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.456800 -6.953700)', 4326), 32749)),
('Halte Gerbang Utama UNISSULA', 'Koridor 2', 'Halte Permanen', 'Gerbang Utama Kampus UNISSULA - Jl. Raya Kaligawe (40 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.459150 -6.956750)', 4326), 32749)),
('Halte RSI Sultan Agung', 'Koridor 2', 'Halte Permanen', 'Depan RSI Sultan Agung - Jl. Raya Kaligawe (220 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.456800 -6.956950)', 4326), 32749)),
('Halte Simpang Padi Raya (Genuk Indah)', 'Koridor 7, Feeder Genuk', 'Halte Portable', 'Pertigaan Akses Utama Jl. Padi Raya Genuk Indah (820 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.466650 -6.953650)', 4326), 32749)),
('Halte Kaligawe Km 5,5 (Genuksari)', 'Koridor 7', 'Halte Portable', 'Akses Kos Sisi Timur Genuksari & Terboyo Wetan (1.100 m)', 'Cukup', ST_Transform(ST_GeomFromText('POINT(110.469450 -6.955250)', 4326), 32749)),
('Halte Genuk Indah Timur (Wolter Monginsidi)', 'Feeder 2', 'Halte Portable', 'Koridor Timur Perumahan Genuk Indah / Gebangsari (1.620 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.471950 -6.961200)', 4326), 32749)),
('Halte Genuk Indah Selatan (Simpang Banjardowo)', 'Feeder 2', 'Halte Portable', 'Koridor Selatan Genuk Indah / Simpang Banjardowo (1.850 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.471650 -6.966800)', 4326), 32749)),
('Bus Stop Padi Raya Utara (Genuk Indah)', 'Feeder Genuk', 'Rambu Bus Stop', 'Klaster Kos Jl. Padi Utara & Padi Tengah (1.380 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.466000 -6.964500)', 4326), 32749)),
('Bus Stop Padi Raya Selatan (Genuk Indah)', 'Feeder Genuk', 'Rambu Bus Stop', 'Klaster Kos Jl. Padi Raya Selatan & Blok B/E (1.710 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.465850 -6.967750)', 4326), 32749)),
('Bus Stop Kapas Raya (Pondok Hijau)', 'Feeder Genuk', 'Rambu Bus Stop', 'Klaster Kos Jl. Kapas Raya & Murti Indah (1.670 m)', 'Baik', ST_Transform(ST_GeomFromText('POINT(110.462800 -6.967600)', 4326), 32749));

-- =========================================================================
-- 4. DATA TITIK: 25 KOS & HUNIAN MAHASISWA UNISSULA (SURVEI LAPANGAN)
-- =========================================================================
TRUNCATE TABLE kos_hunian RESTART IDENTITY;

WITH raw_kos (id_kelurahan, nama_kos, jenis_hunian, harga_per_bulan, jumlah_kamar, kamar_tersedia, fasilitas_utama, lon, lat) AS (
VALUES
    (1, 'Asrama Unissula Gedung A', 'Asrama Mahasiswa', 500000, 100, 10, 'Gedung 4 lantai, ruangan bersih, operasional 24 jam, lokasi di dalam kampus | Kapasitas: 2-4 Orang/Kamar (±100+ Kamar) | Alamat: Jl. Kaligawe Raya, Terboyo Kulon', 110.456590, -6.954019),
    (1, 'Pesantren Mahasiswa Sultan Agung', 'Asrama Mahasiswa', 525000, 150, 15, 'Hunian resmi kampus dengan pembinaan keislaman, sangat dekat gedung kuliah | Kapasitas: 2-4 Orang/Kamar (±150+ Kamar) | Alamat: Jl. Kaligawe Raya KM 4, Terboyo Kulon', 110.458737, -6.952868),
    (1, 'PESANMASA Putri Unissula Gedung B', 'Asrama Putri', 525000, 100, 10, 'Hunian khusus putri di lingkungan kampus, jam gerbang 08.00-21.00 WIB | Kapasitas: 2-4 Orang/Kamar (±100+ Kamar) | Alamat: Terboyo Kulon, Kec. Genuk', 110.456706, -6.953832),
    (1, 'Asrama mahasiswa', 'Asrama Mahasiswa', 500000, 80, 8, 'Unit gedung asrama di dalam kawasan kampus UNISSULA | Kapasitas: 2-4 Orang/Kamar (±80+ Kamar) | Alamat: 2FW4+CJW Unissula, Terboyo Kulon', 110.456575, -6.953900),
    (4, 'Kos AC Putri Candra Kasih', 'Kos Putri', 650000, 15, 3, 'AC, WiFi, dapur bersama, KM dalam/luar, pembersihan rutin mingguan | Tarif: Non-AC Rp650rb / AC Rp950rb | Alamat: Jl. Padi Utara III No. 101, Gebangsari', 110.463853, -6.964583),
    (4, 'Kost Putri PH2 (Dkt Unissula)', 'Kos Putri', 650000, 12, 2, 'Hunian khusus mahasiswi di koridor utama Jalan Padi Tengah Raya | Kapasitas: 1 Orang/Kamar (±12-16 Kamar) | Alamat: Jl. Padi Tengah Raya No. 182, Gebangsari', 110.464300, -6.964542),
    (4, 'Kost Putri BSA Nusantara', 'Kos Putri', 700000, 12, 2, 'Kebersihan terjaga, pengelola sigap menangani keluhan penghuni | Kapasitas: 1 Orang/Kamar (±12-18 Kamar) | Alamat: Genuk Indah, Gebangsari, Kec. Genuk', 110.466648, -6.967589),
    (4, 'Kost Putri Pondok Hijau I - Kost Mahasiswa Unissula', 'Kos Putri', 700000, 15, 3, 'Pilihan kos putri strategis di kawasan Jalan Kapas Raya | Kapasitas: 1 Orang/Kamar (±15-20 Kamar) | Alamat: Jl. Kapas Raya No. 833 Blok D, Gebangsari', 110.462753, -6.967574),
    (4, 'Kost Putri Buwik Unissula', 'Kos Putri', 800000, 10, 2, 'Bangunan tergolong baru, lingkungan tenang, KM dalam, dekat masjid & kuliner | Kapasitas: 1 Orang/Kamar (±10-14 Kamar) | Alamat: Jl. Padi XII, Murti Indah No. C.893, Gebangsari', 110.462581, -6.969069),
    (4, 'Kost Putri Exclusive House of Ida', 'Kos Putri', 1200000, 12, 2, 'Area jemur luas, dapur, kulkas bersama, akses 24 jam | Kapasitas: 1 Orang/Kamar (±12-16 Kamar) | Alamat: Perum Genuk Indah Jl. Padi XIII No. 19, Gebangsari', 110.463213, -6.969531),
    (4, 'KOST PUTRI OHANA HOUSE GENUK INDAH', 'Kos Putri', 900000, 12, 2, 'Buka 24 jam, lingkungan bersih, pengelola ramah, dekat pusat aktivitas mahasiswa | Tarif: Mulai Rp900rb-Rp1,3jt | Alamat: Jl. Padi Utara IV No. 129, Gebangsari', 110.463006, -6.964246),
    (4, 'Kost YELLOW GREEN', 'Kos Putri', 950000, 10, 2, 'AC, KM dalam, listrik termasuk biaya sewa, dekat minimarket, ATM & kuliner | Kapasitas: 1 Orang/Kamar (±10-15 Kamar) | Alamat: Jl. Padi Utara IX No. 10, Gebangsari', 110.465569, -6.964973),
    (4, 'Kost putri MAHAMERU', 'Kos Putri', 650000, 10, 2, 'Hunian mahasiswi di koridor utama Jl. Padi Raya | Kapasitas: 1 Orang/Kamar (±10-15 Kamar) | Alamat: Jl. Padi Raya No. 645 Blk F, Gebangsari', 110.466019, -6.965671),
    (4, 'Kost Putri Genuk Indah E626', 'Kos Putri', 650000, 10, 2, 'Opsi hunian putri di sepanjang jalan utama Perumahan Genuk Indah | Kapasitas: 1 Orang/Kamar (±10-14 Kamar) | Alamat: Jl. Padi Raya No. E626, Gebangsari', 110.465811, -6.966642),
    (4, 'KOST PISTARI HOUSE_1', 'Kos Putri', 1300000, 12, 2, 'Desain kamar mezanin modern, AC, water heater, KM dalam, TV, meja belajar, WiFi | Kapasitas: 1-2 Orang/Kamar (±12-16 Kamar) | Alamat: Jl. Padi Raya No. 112 Blk B, Gebangsari', 110.465837, -6.968075),
    (4, 'Kost Putra Mahasiswa Unissula', 'Kos Putra', 650000, 10, 2, 'Kamar luas dengan area taman luar yang terawat | Kapasitas: 1 Orang/Kamar (±10-14 Kamar) | Alamat: 2FQ9+GRQ, Gebangsari, Kec. Genuk', 110.469597, -6.961161),
    (4, 'KOS PUTRA VICTORY', 'Kos Putra', 950000, 12, 2, 'Kamar ber-AC dengan kamar mandi dalam, WiFi gratis, dan akses 24 jam | Kapasitas: 1 Orang/Kamar (±12-18 Kamar) | Alamat: Jl. Padi Raya No. I 252, Gebangsari', 110.466001, -6.964231),
    (4, 'Kost Putra Sultan', 'Kos Putra', 700000, 10, 2, 'Kamar mandi bersih, mesin cuci, area jemur indoor, perabot kamar lengkap | Kapasitas: 1 Orang/Kamar (±10-15 Kamar) | Alamat: Jl. Kapas 5 No. 58, Gebangsari', 110.466754, -6.969216),
    (4, 'Kos Mutiara Genuk Indah', 'Kos Campur', 650000, 12, 2, 'Keamanan terjaga dengan penjaga kos di lokasi, akses cepat ke gerbang UNISSULA | Kapasitas: 1 Orang/Kamar (±12-16 Kamar) | Alamat: Gebangsari, Kec. Genuk, Kota Semarang', 110.466944, -6.963845),
    (4, 'New Singgasana Kost (NSK)', 'Kos Campur', 1350000, 10, 2, 'Kamar AC, KM dalam, parkir gerbang aman, suasana tenang | Tarif: Standard Rp1,35jt / Harian Rp150rb | Alamat: Genuksari RT 8 RW 6 No. 4A, Gebangsari', 110.469892, -6.964973),
    (4, 'KOS SULTHAN', 'Kos Campur', 600000, 10, 2, 'Tarif terjangkau di kawasan Perumahan Genuk Indah | Kapasitas: 1 Orang/Kamar (±10-14 Kamar) | Alamat: Jl. Kapas Utara XIII Perum Genuk Indah No. 115 Blok H', 110.468949, -6.965004),
    (7, 'Kost Putri Dekat Unissula', 'Kos Putri', 700000, 12, 2, 'Berlokasi di sisi barat kampus, area parkir luas dan lingkungan bersih | Kapasitas: 1 Orang/Kamar (±12-16 Kamar) | Alamat: Jl. Tenggang Raya No. 43, Tambakrejo, Gayamsari', 110.449228, -6.956736),
    (4, 'Padira Kos', 'Kos Campur', 750000, 15, 3, 'Titik strategis Jl. Padi Raya, dikelilingi fotokopi, ATK, laundry, dibersihkan pagi & sore | Kapasitas: 1 Orang/Kamar (±15-20 Kamar) | Alamat: Jl. Padi Raya Blok i No. 3, Genuk Indah', 110.465968, -6.964753),
    (5, 'Kost Wanadica', 'Kos Campur', 650000, 10, 2, 'Sisi timur kampus UNISSULA, mudah dijangkau dari jalan utama, fasilitas lengkap & nyaman | Kapasitas: 1 Orang/Kamar (±10-15 Kamar) | Alamat: Terboyo Wetan, Kec. Genuk, Kota Semarang', 110.467970, -6.955462),
    (6, 'Kost GRIYA AL FATTAH (Putri)', 'Kos Putri', 600000, 12, 2, 'Lingkungan bersih, bebas banjir, WiFi, dapur bersama, tarif ramah mahasiswa | Kapasitas: 1 Orang/Kamar (±12-16 Kamar) | Alamat: Jl. Kaligawe Km 5,5 No. 339, RT.01/RW.8, Genuksari', 110.469461, -6.955504)
)
INSERT INTO kos_hunian (id_kelurahan, nama_kos, jenis_hunian, harga_per_bulan, jumlah_kamar, kamar_tersedia, fasilitas_utama, jarak_kampus_m, izin_survei, geom)
SELECT
    id_kelurahan,
    nama_kos,
    jenis_hunian,
    harga_per_bulan,
    jumlah_kamar,
    kamar_tersedia,
    fasilitas_utama,
    ROUND(
        ST_Distance(
            ST_Transform(ST_SetSRID(ST_MakePoint(lon, lat), 4326), 32749),
            ST_Transform(ST_SetSRID(ST_MakePoint(110.459300, -6.953600), 4326), 32749)
        )::NUMERIC,
        2
    ) AS jarak_kampus_m,
    TRUE,
    ST_Transform(ST_SetSRID(ST_MakePoint(lon, lat), 4326), 32749) AS geom
FROM raw_kos;

COMMIT;