<?php

declare(strict_types=1);

namespace App\Services;

use App\Core\AppException;
use App\Core\Database;
use App\Models\Barang;
use App\Models\Klaim;
use PDO;

/**
 * Aturan bisnis klaim barang temuan.
 *
 * Seluruh keputusan penting (barang harus temuan dan tersedia, satu klaim
 * aktif per pengguna per barang, bukti wajib, kode redeem ber-hash dengan
 * masa berlaku 24 jam) berada di kelas ini agar tidak terduplikasi di
 * controller maupun view.
 */
final class ClaimService
{
    /**
     * Mengajukan klaim baru dan mengembalikan kode redeem sekali pakai.
     *
     * @param  array{name: string, type: string, tmp_name: string, error: int, size: int}  $file
     * @return array{klaim: array<string, mixed>, redeem_code: string}
     *
     * @throws AppException Bila klaim tidak memenuhi aturan.
     */
    public static function create(int $itemId, string $claimerNim, array $file, string $ciriKhusus = ''): array
    {
        Klaim::expire();

        $barang = self::availableItem($itemId, $claimerNim);

        $bukti = UploadService::store($file, 'bukti', 'klaim');

        $pdo = Database::pdo();

        try {
            $pdo->beginTransaction();

            /* Kunci baris barang agar dua pengguna tidak bisa mengklaim
               barang yang sama pada saat bersamaan. */
            $stmt = $pdo->prepare(
                "SELECT id_barang, jenis, status, pelapor_id FROM barang WHERE id_barang = ? FOR UPDATE"
            );
            $stmt->execute([$itemId]);
            $locked = $stmt->fetch();

            if (!$locked || !status_bisa_diklaim((string) $locked['status'])) {
                throw new AppException('Barang tidak tersedia untuk diklaim saat ini.');
            }

            if ($locked['pelapor_id'] === $claimerNim) {
                throw new AppException('Kamu tidak dapat mengklaim barang yang kamu laporkan sendiri.');
            }

            if (Klaim::hasActiveClaim($itemId, $claimerNim)) {
                throw new AppException('Kamu sudah punya klaim aktif untuk barang ini.');
            }

            $redeemCode = self::generateRedeemCode();
            $kodeTiket  = 'KLM-' . strtoupper(bin2hex(random_bytes(4)));

            $insert = $pdo->prepare(
                "INSERT INTO klaim
                    (kode_tiket, item_id, claimer_id, bukti_kepemilikan, ciri_khusus, status_klaim, redeem_code_hash, redeem_expires_at)
                 VALUES (?, ?, ?, ?, ?, 'Diajukan', ?, NOW() + make_interval(hours => ?))
                 RETURNING id_klaim, kode_tiket, redeem_expires_at"
            );
            $insert->execute([
                $kodeTiket,
                $itemId,
                $claimerNim,
                $bukti,
                $ciriKhusus === '' ? null : $ciriKhusus,
                password_hash($redeemCode, PASSWORD_DEFAULT),
                (int) config('app.redeem.ttl_hours', 24),
            ]);

            $klaim = $insert->fetch();

            $pdo->commit();

            return [
                'klaim'       => $klaim,
                'redeem_code' => $redeemCode,
            ];
        } catch (\Throwable $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }

            UploadService::delete($bukti);

            if ($e instanceof AppException) {
                throw $e;
            }

            if (str_contains($e->getMessage(), 'klaim_satu_pending_per_user_barang')) {
                throw new AppException('Kamu sudah punya klaim aktif untuk barang ini.');
            }

            throw $e;
        }
    }

    /**
     * Menyetujui klaim dengan memverifikasi kode redeem dari pengklaim.
     *
     * Barang langsung ditandai Selesai dan klaim pending lain pada barang
     * yang sama otomatis ditolak.
     *
     * Foto serah terima wajib: memperlihatkan pengambil barang bersama
     * petugas/satpam yang menyerahkan barang, sebagai bukti kuat bila
     * terjadi kekeliruan barang di kemudian hari.
     *
     * @param  array{name: string, type: string, tmp_name: string, error: int, size: int}  $file
     * @return array<string, mixed>
     *
     * @throws AppException Bila kode salah, kedaluwarsa, foto tidak ada, atau barang sudah diambil.
     */
    public static function redeem(int $claimId, string $code, string $adminNim, array $file): array
    {
        Klaim::expire();

        if (($file['error'] ?? UPLOAD_ERR_NO_FILE) === UPLOAD_ERR_NO_FILE) {
            throw new AppException('Foto serah terima wajib diunggah sebelum barang diserahkan.');
        }

        $code = self::normalizeCode($code);

        if (!self::isValidCodeFormat($code)) {
            throw new AppException('Kode redeem harus 5 karakter huruf atau angka.');
        }

        $pdo = Database::pdo();
        $buktiSerah = null;

        try {
            $pdo->beginTransaction();

            $stmt = $pdo->prepare(
                'SELECT k.*, b.nama_barang, b.status AS status_barang,
                        CASE WHEN k.redeem_expires_at IS NULL OR k.redeem_expires_at <= NOW() THEN 1 ELSE 0 END AS redeem_expired
                 FROM klaim k
                 JOIN barang b ON b.id_barang = k.item_id
                 WHERE k.id_klaim = ?
                 FOR UPDATE OF k, b'
            );
            $stmt->execute([$claimId]);
            $klaim = $stmt->fetch();

            if (!$klaim) {
                throw new AppException('Klaim tidak ditemukan.');
            }

            if ($klaim['status_klaim'] === 'Disetujui') {
                throw new AppException('Klaim ini sudah disetujui dan tidak bisa diredeem lagi.');
            }

            if ($klaim['status_klaim'] === 'Ditolak') {
                throw new AppException(
                    'Klaim tidak dapat diproses: ' . ($klaim['alasan_penolakan'] ?: 'klaim sudah ditolak.')
                );
            }

            if ((int) $klaim['redeem_expired'] === 1) {
                Klaim::reject($claimId, 'Kode redeem kedaluwarsa (24 jam).');
                $pdo->commit();

                throw new AppException('Kode redeem sudah kedaluwarsa. Klaim otomatis ditolak.');
            }

            if (empty($klaim['redeem_code_hash'])) {
                throw new AppException('Klaim ini tidak memiliki kode redeem.');
            }

            if (!password_verify($code, (string) $klaim['redeem_code_hash'])) {
                throw new AppException('Kode redeem tidak valid.');
            }

            if (empty($klaim['bukti_kepemilikan'])) {
                throw new AppException('Bukti kepemilikan belum diunggah. Klaim tidak dapat disetujui.');
            }

            if (!status_bisa_diklaim((string) $klaim['status_barang'])) {
                if ($klaim['status_barang'] === 'Selesai') {
                    Klaim::reject($claimId, 'Barang sudah diklaim pengguna lain.');
                    $pdo->commit();

                    throw new AppException('Barang sudah diklaim pengguna lain. Klaim ini otomatis ditolak.');
                }

                throw new AppException(
                    'Barang tidak tersedia untuk diserahkan. Status saat ini: '
                    . status_label((string) $klaim['status_barang'], 'status_barang') . '.'
                );
            }

            $buktiSerah = UploadService::store($file, 'serah', 'klaim');

            $update = $pdo->prepare(
                "UPDATE klaim
                 SET status_klaim = 'Disetujui', admin_id = ?, redeem_used_at = NOW(),
                     bukti_serah_terima = ?, alasan_penolakan = NULL
                 WHERE id_klaim = ?"
            );
            $update->execute([$adminNim, $buktiSerah, $claimId]);

            /* Compare-and-swap: tutup hanya bila status masih sama dengan
               yang dibaca di awal transaksi. Status bisa berupa `Tersedia`,
               `Sudah di OB`, atau `Sudah di Satpam` — semuanya berarti
               barang sudah dipegang petugas. */
            $close = $pdo->prepare(
                "UPDATE barang SET status = 'Selesai' WHERE id_barang = ? AND status = ?"
            );
            $close->execute([$klaim['item_id'], $klaim['status_barang']]);

            if ($close->rowCount() !== 1) {
                throw new AppException('Barang gagal ditutup karena statusnya sudah berubah.');
            }

            Klaim::rejectOthers((int) $klaim['item_id'], $claimId, 'Barang sudah diklaim pengguna lain.');

            $pdo->commit();

            return $klaim;
        } catch (\Throwable $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }

            UploadService::delete($buktiSerah);

            throw $e;
        }
    }

    /**
     * Menolak klaim dari halaman verifikasi dengan alasan yang tercatat.
     *
     * Barang tetap Tersedia sehingga pengklaim lain masih bisa diproses.
     *
     * @return array<string, mixed>
     *
     * @throws AppException Bila klaim sudah disetujui/ditolak atau alasan kosong.
     */
    public static function reject(int $claimId, string $reason, string $adminNim): array
    {
        Klaim::expire();

        $reason = trim($reason);

        if ($reason === '') {
            throw new AppException('Alasan penolakan wajib diisi.');
        }

        $pdo = Database::pdo();

        try {
            $pdo->beginTransaction();

            $stmt = $pdo->prepare(
                'SELECT k.*, b.nama_barang
                 FROM klaim k
                 JOIN barang b ON b.id_barang = k.item_id
                 WHERE k.id_klaim = ?
                 FOR UPDATE OF k'
            );
            $stmt->execute([$claimId]);
            $klaim = $stmt->fetch();

            if (!$klaim) {
                throw new AppException('Klaim tidak ditemukan.');
            }

            if ($klaim['status_klaim'] === 'Disetujui') {
                throw new AppException('Klaim yang sudah disetujui tidak dapat ditolak.');
            }

            if ($klaim['status_klaim'] === 'Ditolak') {
                throw new AppException('Klaim ini sudah ditolak sebelumnya.');
            }

            $update = $pdo->prepare(
                "UPDATE klaim
                 SET status_klaim = 'Ditolak', alasan_penolakan = ?, admin_id = ?
                 WHERE id_klaim = ? AND status_klaim = 'Diajukan'"
            );
            $update->execute([$reason, $adminNim, $claimId]);

            if ($update->rowCount() !== 1) {
                throw new AppException('Status klaim sudah berubah. Muat ulang halaman verifikasi.');
            }

            $pdo->commit();

            return $klaim;
        } catch (\Throwable $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }

            throw $e;
        }
    }

    /**
     * Kode redeem acak 5 karakter tanpa huruf/angka yang mudah tertukar.
     */
    public static function generateRedeemCode(): string
    {
        $alphabet = (string) config('app.redeem.alphabet');
        $length   = (int) config('app.redeem.length', 5);
        $max      = strlen($alphabet) - 1;
        $code     = '';

        for ($i = 0; $i < $length; $i++) {
            $code .= $alphabet[random_int(0, $max)];
        }

        return $code;
    }

    public static function normalizeCode(string $code): string
    {
        return strtoupper((string) preg_replace('/[^A-Za-z0-9]/', '', $code));
    }

    public static function isValidCodeFormat(string $code): bool
    {
        $alphabet = (string) config('app.redeem.alphabet');

        return strlen($code) === (int) config('app.redeem.length', 5)
            && strspn($code, $alphabet) === strlen($code);
    }

    /**
     * Alasan sebuah barang tidak bisa diklaim oleh pengguna ini.
     *
     * Satu-satunya sumber aturan "boleh klaim atau tidak". Dipakai oleh
     * `availableItem()` (melempar exception), kartu katalog, beranda, dan
     * halaman detail, sehingga tombol klaim tidak mungkin berbeda antar
     * halaman. Mengembalikan `null` bila barang boleh diklaim.
     *
     * Kelayakan ditentukan STATUS, bukan jenis: barang bisa diklaim ketika
     * statusnya menunjukkan barang sudah dipegang petugas (`Tersedia`,
     * `Sudah di OB`, `Sudah di Satpam`). Laporan kehilangan ikut bisa
     * diklaim begitu barangnya dititipkan ke OB atau pos satpam.
     *
     * Pemeriksaan klaim aktif dilakukan pemanggil karena butuh query;
     * hasilnya diteruskan lewat `$punyaKlaimAktif` agar fungsi ini tetap
     * murni dan bisa dipanggil di dalam loop tanpa query per kartu.
     *
     * @param  array<string, mixed>  $barang
     */
    public static function alasanTidakBisaDiklaim(
        array $barang,
        ?string $nim,
        bool $punyaKlaimAktif = false
    ): ?string {
        $status = (string) ($barang['status'] ?? '');
        $jenis  = (string) ($barang['jenis'] ?? '');

        if (!status_bisa_diklaim($status)) {
            if ($status === 'Selesai') {
                return 'Laporan ini sudah selesai dan tidak bisa diklaim lagi.';
            }

            if ($status === 'Menunggu Verifikasi' && $jenis === 'Lost') {
                return 'Laporan kehilangan masih ditinjau petugas. Klaim dibuka setelah '
                    . 'barangnya tercatat di OB atau pos satpam.';
            }

            return 'Barang belum bisa diklaim. Status saat ini: '
                . status_label($status, 'status_barang') . '.';
        }

        if ($nim !== null && $nim !== '' && (string) ($barang['pelapor_id'] ?? '') === $nim) {
            return 'Kamu tidak dapat mengklaim barang yang kamu laporkan sendiri.';
        }

        if ($punyaKlaimAktif) {
            return 'Kamu sudah punya klaim aktif untuk barang ini.';
        }

        return null;
    }

    /**
     * Memastikan barang boleh diklaim oleh pengguna ini.
     *
     * @return array<string, mixed>
     */
    private static function availableItem(int $itemId, string $claimerNim): array
    {
        $barang = Barang::find($itemId);

        if ($barang === null) {
            throw new AppException('Barang tidak ditemukan.');
        }

        $alasan = self::alasanTidakBisaDiklaim(
            $barang,
            $claimerNim,
            Klaim::hasActiveClaim($itemId, $claimerNim)
        );

        if ($alasan !== null) {
            throw new AppException($alasan);
        }

        return $barang;
    }
}
