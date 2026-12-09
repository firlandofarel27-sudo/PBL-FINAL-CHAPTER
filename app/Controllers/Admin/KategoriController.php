<?php

declare(strict_types=1);

namespace App\Controllers\Admin;

use App\Controllers\Controller;
use App\Core\Request;
use App\Models\Kategori;

/**
 * Master kategori barang dan fasilitas.
 *
 * Kategori adalah pilihan pada formulir laporan, sehingga penghapusan
 * ditolak bila masih dipakai laporan mana pun. Bila belum dipakai,
 * barisnya benar-benar dihapus karena tidak ada riwayat yang bergantung
 * padanya.
 */
final class KategoriController extends Controller
{
    public function index(Request $request): void
    {
        $keyword = trim((string) $request->query('q', ''));

        $this->view('admin/kategori', [
            'title'   => 'Kategori · TITIPIN',
            'active'  => 'kategori',
            'keyword' => $keyword,
            'items'   => Kategori::search($keyword),
            'stat'    => Kategori::summary(),
        ]);
    }

    /**
     * Halaman formulir tambah kategori.
     */
    public function createForm(): void
    {
        $this->view('admin/kategori-form', [
            'title'    => 'Tambah kategori · TITIPIN',
            'active'   => 'kategori',
            'mode'     => 'tambah',
            'kategori' => null,
            'dipakai'  => ['barang' => 0, 'fasilitas' => 0],
        ]);
    }

    public function store(Request $request): void
    {
        $data = $this->validate($request, static function ($validator): void {
            $validator
                ->required('nama_kategori', 'Nama kategori')
                ->max('nama_kategori', 'Nama kategori', 100);
        }, '/admin/kategori/baru');

        $nama = trim((string) $data['nama_kategori']);

        if ($nama === '') {
            $this->error('Nama kategori tidak boleh hanya berisi spasi.');
            $this->redirect('/admin/kategori/baru');
        }

        if (Kategori::existsName($nama)) {
            $this->error('Kategori "' . $nama . '" sudah ada.');
            $this->redirect('/admin/kategori/baru');
        }

        Kategori::create($nama);

        $this->success('Kategori "' . $nama . '" ditambahkan.');

        $this->redirect('/admin/kategori');
    }

    /**
     * Halaman formulir edit kategori.
     */
    public function editForm(string $id): void
    {
        $kategori = Kategori::find($this->id($id));

        if ($kategori === null) {
            $this->error('Kategori tidak ditemukan.');
            $this->redirect('/admin/kategori');
        }

        $this->view('admin/kategori-form', [
            'title'    => 'Edit ' . $kategori['nama_kategori'] . ' · TITIPIN',
            'active'   => 'kategori',
            'mode'     => 'ubah',
            'kategori' => $kategori,
            'dipakai'  => Kategori::usage((int) $kategori['id_kategori']),
        ]);
    }

    public function update(string $id, Request $request): void
    {
        $idKategori = $this->id($id);
        $kategori   = Kategori::find($idKategori);

        if ($kategori === null) {
            $this->error('Kategori tidak ditemukan.');
            $this->redirect('/admin/kategori');
        }

        $data = $this->validate($request, static function ($validator): void {
            $validator
                ->required('nama_kategori', 'Nama kategori')
                ->max('nama_kategori', 'Nama kategori', 100);
        }, '/admin/kategori/' . $idKategori . '/ubah');

        $nama = trim((string) $data['nama_kategori']);

        if ($nama === '') {
            $this->error('Nama kategori tidak boleh hanya berisi spasi.');
            $this->redirect('/admin/kategori/' . $idKategori . '/ubah');
        }

        if (Kategori::existsName($nama, $idKategori)) {
            $this->error('Kategori "' . $nama . '" sudah dipakai baris lain.');
            $this->redirect('/admin/kategori/' . $idKategori . '/ubah');
        }

        Kategori::update($idKategori, $nama);

        $this->success('Kategori "' . $nama . '" diperbarui.');

        $this->redirect('/admin/kategori');
    }

    public function destroy(string $id): void
    {
        $idKategori = $this->id($id);
        $kategori   = Kategori::find($idKategori);

        if ($kategori === null) {
            $this->error('Kategori tidak ditemukan.');
            $this->redirect('/admin/kategori');
        }

        $pakai = Kategori::usage($idKategori);

        if ($pakai['barang'] + $pakai['fasilitas'] > 0) {
            $this->error(
                'Kategori "' . $kategori['nama_kategori'] . '" masih dipakai '
                . $this->rincianPemakaian($pakai)
                . ', jadi tidak bisa dihapus.'
            );
            $this->redirect('/admin/kategori');
        }

        Kategori::delete($idKategori);

        $this->success('Kategori "' . $kategori['nama_kategori'] . '" dihapus.');

        $this->redirect('/admin/kategori');
    }

    /**
     * Rincian pemakaian dalam bahasa manusia, misalnya
     * "3 laporan barang dan 1 laporan fasilitas".
     *
     * @param  array{barang: int, fasilitas: int}  $pakai
     */
    private function rincianPemakaian(array $pakai): string
    {
        $bagian = [];

        if ($pakai['barang'] > 0) {
            $bagian[] = $pakai['barang'] . ' laporan barang';
        }

        if ($pakai['fasilitas'] > 0) {
            $bagian[] = $pakai['fasilitas'] . ' laporan fasilitas';
        }

        return implode(' dan ', $bagian);
    }
}
