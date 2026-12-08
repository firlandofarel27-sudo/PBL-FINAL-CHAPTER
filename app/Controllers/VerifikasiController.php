<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Core\AppException;
use App\Core\Auth;
use App\Core\Request;
use App\Models\Klaim;
use App\Services\ClaimService;

/**
 * Verifikasi klaim oleh petugas.
 *
 * Petugas memasukkan kode tiket untuk menemukan klaim, lalu meminta kode
 * redeem 5 karakter dari pengklaim. Persetujuan hanya sah lewat kode itu.
 */
final class VerifikasiController extends Controller
{
    public function index(Request $request): void
    {
        Klaim::expire();

        $kode   = (string) $request->query('kode', '');
        $klaim  = $kode === '' ? null : Klaim::findByTicket($kode);

        if ($kode !== '' && $klaim === null) {
            $this->error('Kode tiket "' . $kode . '" tidak ditemukan.');
        }

        $this->view('verifikasi/index', [
            'title'   => 'Verifikasi klaim · TITIPIN',
            'active'  => 'verifikasi',
            'kode'    => $kode,
            'klaim'   => $klaim,
            'pending' => Klaim::all(['status' => 'Diajukan']),
        ]);
    }

    /**
     * Mencari klaim berdasarkan kode tiket.
     */
    public function lookup(Request $request): void
    {
        $data = $this->validate($request, static function ($validator): void {
            $validator->required('kode_tiket', 'Kode tiket');
        }, '/verifikasi');

        $this->redirect('/verifikasi?kode=' . rawurlencode((string) $data['kode_tiket']));
    }

    /**
     * Menyetujui klaim dengan kode redeem dan foto serah terima.
     */
    public function redeem(string $id, Request $request): void
    {
        $kodeTiket = (string) $request->input('kode_tiket', '');
        $kembali   = $kodeTiket === '' ? '/verifikasi' : '/verifikasi?kode=' . rawurlencode($kodeTiket);

        $data = $this->validate($request, static function ($validator): void {
            $validator->required('redeem_code', 'Kode redeem');
        }, $kembali);

        $file = $request->file('bukti_serah_terima');

        if ($file === null) {
            $this->error('Foto serah terima wajib diunggah: foto pengambil barang bersama petugas/satpam.');
            $this->redirect($kembali);
        }

        try {
            $klaim = ClaimService::redeem(
                $this->id($id),
                (string) $data['redeem_code'],
                (string) Auth::id(),
                $file
            );
        } catch (AppException $e) {
            $this->error($e->getMessage());
            $this->redirect($kembali);
        }

        $this->success(
            'Klaim ' . $klaim['kode_tiket'] . ' disetujui. Barang "' . $klaim['nama_barang'] . '" ditandai selesai.'
        );

        $this->redirect('/verifikasi');
    }

    /**
     * Menolak klaim dari halaman verifikasi.
     */
    public function reject(string $id, Request $request): void
    {
        $kodeTiket = (string) $request->input('kode_tiket', '');
        $kembali   = $kodeTiket === '' ? '/verifikasi' : '/verifikasi?kode=' . rawurlencode($kodeTiket);

        $data = $this->validate($request, static function ($validator): void {
            $validator
                ->required('alasan_penolakan', 'Alasan penolakan')
                ->max('alasan_penolakan', 'Alasan penolakan', 255);
        }, $kembali);

        try {
            $klaim = ClaimService::reject(
                $this->id($id),
                (string) $data['alasan_penolakan'],
                (string) Auth::id()
            );
        } catch (AppException $e) {
            $this->error($e->getMessage());
            $this->redirect($kembali);
        }

        $this->success('Klaim ' . $klaim['kode_tiket'] . ' ditolak. Barang tetap tersedia untuk pengklaim lain.');

        $this->redirect($kembali);
    }
}
