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
    -- Sisi Barat
    ('LPR 2 (Lab Pemrograman 2)', 'Lantai 7 Barat'),
    ('LPR 4 (Lab Pemrograman 4)', 'Lantai 7 Barat'),
    ('LPR 6 (Lab Pemrograman 6)', 'Lantai 7 Barat'),
    ('LPR 7 (Lab Pemrograman 7)', 'Lantai 7 Barat'),
    ('Ruang Server', 'Lantai 7 Barat'),
    ('LPR 1 (Lab Pemrograman 1)', 'Lantai 7 Barat'),
    ('LPR 3 (Lab Pemrograman 3)', 'Lantai 7 Barat'),
    ('LPR 5 (Lab Pemrograman 5)', 'Lantai 7 Barat'),
    ('LKJ 1 (Lab Komputer Jaringan 1)', 'Lantai 7 Barat'),
    ('Toilet Lantai 7 Barat', 'Lantai 7 Barat'),
    -- Sisi Timur
    ('Ruang Teknisi Lantai 7', 'Lantai 7 Timur'),
    ('LPR 8 (Lab Pemrograman 8)', 'Lantai 7 Timur'),
    ('LIG 1 (Lab Visi Komputer / Grafika 1)', 'Lantai 7 Timur'),
    ('LIG 2 (Lab Visi Komputer / Grafika 2)', 'Lantai 7 Timur'),
    ('LAI 1 (Lab Kecerdasan Buatan 1)', 'Lantai 7 Timur'),
    ('LKJ 2 (Lab Komputer Jaringan 2)', 'Lantai 7 Timur'),
    ('LKJ 3 (Lab Komputer Jaringan 3)', 'Lantai 7 Timur'),
    ('LERP 1 (Lab ERP 1)', 'Lantai 7 Timur'),
    ('LPY 4 (Lab Proyek 4)', 'Lantai 7 Timur'),
    ('Toilet Lantai 7 Timur', 'Lantai 7 Timur'),

    -- ==========================================
    -- LANTAI 8 (Gedung Teknik Sipil / JTI)
    -- ==========================================
    -- Sisi Barat
    ('IS (Lab Information System)', 'Lantai 8 Barat'),
    ('DT (Lab Data Technology)', 'Lantai 8 Barat'),
    ('Studio', 'Lantai 8 Barat'),
    ('NCS (Lab Network & Cyber Security)', 'Lantai 8 Barat'),
    ('Toilet Lantai 8 Barat', 'Lantai 8 Barat'),
    ('IVSS (Lab Intelligent Vision & Smart System)', 'Lantai 8 Barat'),
    ('BA (Lab Business Analytics)', 'Lantai 8 Barat'),
    ('SE (Lab Software Engineering)', 'Lantai 8 Barat'),
    ('MMT (Lab Multimedia)', 'Lantai 8 Barat'),
    ('R. Rapat (Ruang Rapat)', 'Lantai 8 Barat'),
    -- Sisi Timur
    ('Toilet Lantai 8 Timur', 'Lantai 8 Timur'),
    ('RT.9 (Ruang Teori 9)', 'Lantai 8 Timur'),
    ('RT.8 (Ruang Teori 8)', 'Lantai 8 Timur'),
    ('Auditorium', 'Lantai 8 Timur'),
    ('Kantin Lantai 8', 'Lantai 8 Timur'),

    -- ==========================================
    -- POS PENJAGAAN & AREA UMUM JTI
    -- ==========================================
    ('Pos Satpam Utama JTI', 'Lantai 1 / Area Utama');

-- 2. Koreksi sisi ruangan Lantai 7 dan 8 untuk database yang masih
--    memakai penempatan lama. Penjaga EXISTS membuat blok ini hanya
--    berjalan sekali sehingga berkas tetap idempoten.
update lokasi
set gedung = case gedung
        when 'Lantai 7 Timur' then 'Lantai 7 Barat'
        when 'Lantai 7 Barat' then 'Lantai 7 Timur'
        else gedung
    end,
    nama_lokasi = case nama_lokasi
        when 'Toilet Lantai 7 Timur' then 'Toilet Lantai 7 Barat'
        when 'Toilet Lantai 7 Barat' then 'Toilet Lantai 7 Timur'
        else nama_lokasi
    end
where gedung in ('Lantai 7 Timur', 'Lantai 7 Barat')
  and exists (
      select 1 from lokasi
      where nama_lokasi = 'LPR 2 (Lab Pemrograman 2)'
        and gedung = 'Lantai 7 Timur'
  );

update lokasi
set gedung = case gedung
        when 'Lantai 8 Timur' then 'Lantai 8 Barat'
        when 'Lantai 8 Barat' then 'Lantai 8 Timur'
        else gedung
    end,
    nama_lokasi = case nama_lokasi
        when 'Toilet Lantai 8 Timur' then 'Toilet Lantai 8 Barat'
        when 'Toilet Lantai 8 Barat' then 'Toilet Lantai 8 Timur'
        else nama_lokasi
    end
where gedung in ('Lantai 8 Timur', 'Lantai 8 Barat')
  and exists (
      select 1 from lokasi
      where nama_lokasi = 'IS (Lab Information System)'
        and gedung = 'Lantai 8 Timur'
  );

-- 3. Nonaktifkan seluruh lokasi lama (placeholder "Ruangan 1-8"),
--    tanpa menghapusnya agar riwayat laporan tetap terbaca.
update lokasi set aktif = false;

-- 4. Tambahkan ruangan yang belum ada.
insert into lokasi (nama_lokasi, gedung, aktif)
select s.nama_lokasi, s.gedung, true
from seed_lokasi s
where not exists (
    select 1 from lokasi l
    where l.nama_lokasi = s.nama_lokasi and l.gedung = s.gedung
);

-- 5. Aktifkan kembali ruangan resmi yang mungkin pernah dinonaktifkan.
update lokasi l
set aktif = true
from seed_lokasi s
where l.nama_lokasi = s.nama_lokasi and l.gedung = s.gedung;

commit;
