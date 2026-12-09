<?php

declare(strict_types=1);

namespace App\Models;

/**
 * Master kategori barang dan fasilitas.
 *
 * Kategori dipakai sebagai pilihan pada formulir laporan, filter katalog,
 * dan filter halaman admin. Laporan lama harus tetap terbaca, sehingga
 * kategori yang sudah dipakai tidak boleh dihapus — penghapusan hanya
 * diizinkan bila belum ada laporan yang menunjuknya.
 */
final class Kategori extends Model
{
    /**
     * Proyeksi satu baris kategori beserta jumlah laporan yang memakainya.
     *
     * Subquery dipakai agar jumlah barang dan fasilitas tetap terpisah;
     * keduanya berasal dari tabel berbeda sehingga tidak bisa di-JOIN
     * langsung tanpa menggandakan baris.
     */
    private const SELECT = "
        SELECT k.id_kategori, k.nama_kategori,
               (SELECT count(*) FROM barang b WHERE b.kategori_id = k.id_kategori) AS barang,
               (SELECT count(*) FROM kerusakan_fasilitas f WHERE f.kategori_id = k.id_kategori) AS fasilitas
        FROM kategori k
    ";

    /**
     * Seluruh kategori untuk dropdown formulir dan filter.
     *
     * @return array<int, array<string, mixed>>
     */
    public static function all(): array
    {
        return self::rows('SELECT id_kategori, nama_kategori FROM kategori ORDER BY nama_kategori');
    }

    /**
     * Daftar kategori untuk halaman manajemen, dengan jumlah pemakaian.
     *
     * @return array<int, array<string, mixed>>
     */
    public static function search(string $keyword): array
    {
        $where  = '';
        $params = [];

        if ($keyword !== '') {
            $where    = ' WHERE k.nama_kategori ILIKE ?';
            $params[] = '%' . $keyword . '%';
        }

        return self::rows(self::SELECT . $where . ' ORDER BY k.nama_kategori', $params);
    }

    /**
     * Ringkasan untuk kartu statistik halaman manajemen.
     *
     * Dihitung dari seluruh kategori, bukan dari hasil pencarian, supaya
     * angkanya tidak berubah saat pengguna mengetik kata kunci.
     *
     * @return array{total: int, terpakai: int, laporan: int}
     */
    public static function summary(): array
    {
        $row = self::row(
            'SELECT count(*) AS total,
                    count(*) FILTER (WHERE barang + fasilitas > 0) AS terpakai,
                    coalesce(sum(barang + fasilitas), 0) AS laporan
             FROM (' . self::SELECT . ') AS rekap'
        );

        return [
            'total'    => (int) ($row['total'] ?? 0),
            'terpakai' => (int) ($row['terpakai'] ?? 0),
            'laporan'  => (int) ($row['laporan'] ?? 0),
        ];
    }

    /**
     * @return array<string, mixed>|null
     */
    public static function find(int $id): ?array
    {
        return self::row('SELECT id_kategori, nama_kategori FROM kategori WHERE id_kategori = ?', [$id]);
    }

    public static function create(string $nama): void
    {
        self::execute('INSERT INTO kategori (nama_kategori) VALUES (?)', [$nama]);
    }

    public static function update(int $id, string $nama): void
    {
        self::execute('UPDATE kategori SET nama_kategori = ? WHERE id_kategori = ?', [$nama, $id]);
    }

    public static function delete(int $id): void
    {
        self::execute('DELETE FROM kategori WHERE id_kategori = ?', [$id]);
    }

    public static function exists(int $id): bool
    {
        return self::scalar('SELECT 1 FROM kategori WHERE id_kategori = ?', [$id]) !== false;
    }

    /**
     * Apakah nama kategori sudah dipakai baris lain.
     *
     * Pencocokan tanpa membedakan huruf besar/kecil supaya "Elektronik"
     * dan "elektronik" tidak menjadi dua kategori yang tampak sama pada
     * dropdown laporan.
     */
    public static function existsName(string $nama, ?int $kecuali = null): bool
    {
        $sql    = 'SELECT 1 FROM kategori WHERE nama_kategori ILIKE ?';
        $params = [$nama];

        if ($kecuali !== null) {
            $sql     .= ' AND id_kategori <> ?';
            $params[] = $kecuali;
        }

        return self::scalar($sql, $params) !== false;
    }

    /**
     * Jumlah laporan barang dan fasilitas yang memakai satu kategori.
     *
     * @return array{barang: int, fasilitas: int}
     */
    public static function usage(int $id): array
    {
        $row = self::row(
            'SELECT (SELECT count(*) FROM barang WHERE kategori_id = ?) AS barang,
                    (SELECT count(*) FROM kerusakan_fasilitas WHERE kategori_id = ?) AS fasilitas',
            [$id, $id]
        );

        return [
            'barang'    => (int) ($row['barang'] ?? 0),
            'fasilitas' => (int) ($row['fasilitas'] ?? 0),
        ];
    }

    public static function countAll(): int
    {
        return (int) self::scalar('SELECT count(*) FROM kategori');
    }
}
