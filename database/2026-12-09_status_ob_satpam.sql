-- ============================================================
-- TITIPIN — Status "Sudah di OB" dan "Sudah di Satpam"
--
-- Status barang kini menyatakan KEBERADAAN barang, bukan jenis laporan:
--
--   Menunggu Verifikasi -> belum dicek petugas
--   Tersedia            -> ada di posko penemuan
--   Sudah di OB         -> dititipkan di OB Gedung JTI
--   Sudah di Satpam     -> dititipkan di Pos Satpam Utama JTI
--   Selesai             -> sudah diserahkan ke pemilik
--
-- Barang bisa diklaim ketika statusnya `Tersedia`, `Sudah di OB`, atau
-- `Sudah di Satpam`. Klaim tetap harus lewat redeem kode + foto serah
-- terima, dan setelah disetujui status berubah menjadi `Selesai`.
--
-- Idempoten: aman dijalankan berulang.
--   psql -U postgres -d titipin -f database/2026-12-09_status_ob_satpam.sql
-- ============================================================

-- 1. Tambah nilai enum. Dijalankan di luar transaksi karena PostgreSQL
--    melarang pemakaian nilai baru pada transaksi yang sama.
alter type status_barang add value if not exists 'Sudah di OB' after 'Tersedia';
alter type status_barang add value if not exists 'Sudah di Satpam' after 'Sudah di OB';

begin;

-- 2. Data lama: laporan barang hilang yang dulu sempat "Tersedia"
--    dikembalikan ke antrean verifikasi, karena `Tersedia` berarti
--    barang fisik ada di posko.
update barang
set status = 'Menunggu Verifikasi'
where jenis = 'Lost'
  and status = 'Tersedia';

-- 3. Ganti constraint lama dengan aturan baru: `Tersedia` tetap khusus
--    barang temuan, karena untuk laporan kehilangan status itu berarti
--    "ada di posko" padahal barangnya justru belum ditemukan.
do $$
begin
    if exists (
        select 1 from pg_constraint where conname = 'barang_status_sesuai_jenis'
    ) then
        alter table barang drop constraint barang_status_sesuai_jenis;
    end if;

    alter table barang
        add constraint barang_status_sesuai_jenis
        check (
            (jenis = 'Found' and status in ('Menunggu Verifikasi', 'Tersedia', 'Sudah di OB', 'Sudah di Satpam', 'Selesai'))
            or (jenis = 'Lost' and status in ('Menunggu Verifikasi', 'Sudah di OB', 'Sudah di Satpam', 'Selesai'))
        );
end $$;

commit;
