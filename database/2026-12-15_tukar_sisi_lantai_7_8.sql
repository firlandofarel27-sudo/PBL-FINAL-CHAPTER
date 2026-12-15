-- Menukar sisi ruangan Lantai 7 dan 8 pada master lokasi.
--
-- Denah yang dipakai sebelumnya menempatkan ruangan Lantai 7 dan 8
-- pada sisi yang terbalik: kelompok yang tercatat "Timur" seharusnya
-- "Barat", dan sebaliknya. Id laporan tidak berubah karena baris
-- `lokasi` diperbarui di tempat.
--
-- Idempoten: penjaga EXISTS hanya cocok selama data masih memakai
-- penempatan lama, sehingga menjalankan ulang berkas ini tidak menukar
-- kembali ruangan.

begin;

-- Lantai 7: tukar sisi Barat dan Timur, termasuk nama toilet.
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

-- Lantai 8: tukar sisi Barat dan Timur, termasuk nama toilet.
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

commit;
