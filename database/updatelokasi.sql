-- Daftar ruangan resmi Gedung Teknik Sipil / JTI (Lantai 5-8).
--
-- Menyesuaikan model `lokasi` aplikasi:
--   * satu baris = satu ruangan;
--   * kolom `gedung` menyimpan lantai + sisi (mis. "Lantai 6 Timur");
--   * lokasi lama tidak dihapus, hanya dinonaktifkan (`aktif = false`),
--     supaya laporan lama tetap menunjuk nama lokasi yang benar.
--
-- Idempoten: aman dijalankan berulang. Tidak memakai constraint unik
-- (nama_lokasi, gedung) karena admin memang boleh membuat nama ruangan
-- yang sama di lantai berbeda, dan data lama bisa saja sudah duplikat.

begin;

-- 1. Daftar ruangan resmi.
create temp table seed_lokasi (nama_lokasi varchar(100) not null, gedung varchar(50) not null)
on commit drop;

insert into seed_lokasi (nama_lokasi, gedung) values
    -- ==========================================
    -- LANTAI 5 (Gedung Teknik Sipil / JTI)
    -- ==========================================
    -- Sisi Barat (kanan denah)
    ('Ruang Teknisi', 'Lantai 5 Barat'),
    ('LPY 1 (Lab Proyek 1)', 'Lantai 5 Barat'),
    ('RT.1 (Ruang Teori 1)', 'Lantai 5 Barat'),
    ('RT.2 (Ruang Teori 2)', 'Lantai 5 Barat'),
    ('RT.3 (Ruang Teori 3)', 'Lantai 5 Barat'),
    ('RT.4 (Ruang Teori 4)', 'Lantai 5 Barat'),
    ('RT.5 (Ruang Teori 5)', 'Lantai 5 Barat'),
    ('RT.6 (Ruang Teori 6)', 'Lantai 5 Barat'),
    ('RT.7 (Ruang Teori 7)', 'Lantai 5 Barat'),
    ('Toilet Lantai 5 Barat', 'Lantai 5 Barat'),

    -- ==========================================
    -- LANTAI 6 (Gedung Teknik Sipil / JTI)
    -- ==========================================
    -- Sisi Timur (kiri denah)
    ('Workshop', 'Lantai 6 Timur'),
    ('LPY 3 (Lab Proyek 3)', 'Lantai 6 Timur'),
    ('LPY 2 (Lab Proyek 2)', 'Lantai 6 Timur'),
    ('Ruang Arsip', 'Lantai 6 Timur'),
    ('Mushola Lantai 6', 'Lantai 6 Timur'),
    ('LSI 3 (Lab Sistem Informasi 3)', 'Lantai 6 Timur'),
    ('LSI 2 (Lab Sistem Informasi 2)', 'Lantai 6 Timur'),
    ('LSI 1 (Lab Sistem Informasi 1)', 'Lantai 6 Timur'),
    ('Ruang Baca', 'Lantai 6 Timur'),
    ('Toilet Lantai 6 Timur', 'Lantai 6 Timur'),
    -- Sisi Barat (kanan denah)
    ('Ruang Rapat', 'Lantai 6 Barat'),
    ('RD.6 (Ruang Dosen 6)', 'Lantai 6 Barat'),
    ('RD.5 (Ruang Dosen 5)', 'Lantai 6 Barat'),
    ('RD.4 (Ruang Dosen 4)', 'Lantai 6 Barat'),
    ('RD.3 (Ruang Dosen 3)', 'Lantai 6 Barat'),
    ('RD.2 (Ruang Dosen 2)', 'Lantai 6 Barat'),
    ('RD.1 (Ruang Dosen 1)', 'Lantai 6 Barat'),
    ('R. Kajur / R. Pimpinan', 'Lantai 6 Barat'),
    ('Ruang Admin', 'Lantai 6 Barat'),
    ('Toilet Lantai 6 Barat', 'Lantai 6 Barat'),

    -- ==========================================
    -- LANTAI 7 (Gedung Teknik Sipil / JTI)
    -- ==========================================
    -- Sisi Timur (kiri denah)
    ('LPR 2 (Lab Pemrograman 2)', 'Lantai 7 Timur'),
    ('LPR 4 (Lab Pemrograman 4)', 'Lantai 7 Timur'),
    ('LPR 6 (Lab Pemrograman 6)', 'Lantai 7 Timur'),
    ('LPR 7 (Lab Pemrograman 7)', 'Lantai 7 Timur'),
    ('Ruang Server', 'Lantai 7 Timur'),
    ('LPR 1 (Lab Pemrograman 1)', 'Lantai 7 Timur'),
    ('LPR 3 (Lab Pemrograman 3)', 'Lantai 7 Timur'),
    ('LPR 5 (Lab Pemrograman 5)', 'Lantai 7 Timur'),
    ('LKJ 1 (Lab Komputer Jaringan 1)', 'Lantai 7 Timur'),
    ('Toilet Lantai 7 Timur', 'Lantai 7 Timur'),
    -- Sisi Barat (kanan denah)
    ('Ruang Teknisi Lantai 7', 'Lantai 7 Barat'),
    ('LPR 8 (Lab Pemrograman 8)', 'Lantai 7 Barat'),
    ('LIG 1 (Lab Visi Komputer / Grafika 1)', 'Lantai 7 Barat'),
    ('LIG 2 (Lab Visi Komputer / Grafika 2)', 'Lantai 7 Barat'),
    ('LAI 1 (Lab Kecerdasan Buatan 1)', 'Lantai 7 Barat'),
    ('LKJ 2 (Lab Komputer Jaringan 2)', 'Lantai 7 Barat'),
    ('LKJ 3 (Lab Komputer Jaringan 3)', 'Lantai 7 Barat'),
    ('LERP 1 (Lab ERP 1)', 'Lantai 7 Barat'),
    ('LPY 4 (Lab Proyek 4)', 'Lantai 7 Barat'),
    ('Toilet Lantai 7 Barat', 'Lantai 7 Barat'),

    -- ==========================================
    -- LANTAI 8 (Gedung Teknik Sipil / JTI)
    -- ==========================================
    -- Sisi Timur (kiri denah)
    ('IS (Lab Information System)', 'Lantai 8 Timur'),
    ('DT (Lab Data Technology)', 'Lantai 8 Timur'),
    ('Studio', 'Lantai 8 Timur'),
    ('NCS (Lab Network & Cyber Security)', 'Lantai 8 Timur'),
    ('Toilet Lantai 8 Timur', 'Lantai 8 Timur'),
    ('IVSS (Lab Intelligent Vision & Smart System)', 'Lantai 8 Timur'),
    ('BA (Lab Business Analytics)', 'Lantai 8 Timur'),
    ('SE (Lab Software Engineering)', 'Lantai 8 Timur'),
    ('MMT (Lab Multimedia)', 'Lantai 8 Timur'),
    ('R. Rapat (Ruang Rapat)', 'Lantai 8 Timur'),
    -- Sisi Barat (kanan denah)
    ('Toilet Lantai 8 Barat', 'Lantai 8 Barat'),
    ('RT.9 (Ruang Teori 9)', 'Lantai 8 Barat'),
    ('RT.8 (Ruang Teori 8)', 'Lantai 8 Barat'),
    ('Auditorium', 'Lantai 8 Barat'),
    ('Kantin Lantai 8', 'Lantai 8 Barat'),

    -- ==========================================
    -- POS PENJAGAAN & AREA UMUM JTI
    -- ==========================================
    ('Pos Satpam Utama JTI', 'Lantai 1 / Area Utama');

-- 2. Nonaktifkan seluruh lokasi lama (placeholder "Ruangan 1-8"),
--    tanpa menghapusnya agar riwayat laporan tetap terbaca.
update lokasi set aktif = false;

-- 3. Tambahkan ruangan yang belum ada.
insert into lokasi (nama_lokasi, gedung, aktif)
select s.nama_lokasi, s.gedung, true
from seed_lokasi s
where not exists (
    select 1 from lokasi l
    where l.nama_lokasi = s.nama_lokasi and l.gedung = s.gedung
);

-- 4. Aktifkan kembali ruangan resmi yang mungkin pernah dinonaktifkan.
update lokasi l
set aktif = true
from seed_lokasi s
where l.nama_lokasi = s.nama_lokasi and l.gedung = s.gedung;

commit;
