<?php

declare(strict_types=1);

/**
 * Formulir tambah dan edit kategori.
 *
 * Satu view melayani dua mode:
 * - `tambah` → POST /admin/kategori
 * - `ubah`   → POST /admin/kategori/{id}
 *
 * @var string                        $mode
 * @var array<string, mixed>|null     $kategori
 * @var array{barang: int, fasilitas: int}  $dipakai
 */

$ubah    = $mode === 'ubah';
$total   = $dipakai['barang'] + $dipakai['fasilitas'];

$aksi = $ubah
    ? url('/admin/kategori/' . (int) $kategori['id_kategori'])
    : url('/admin/kategori');

$nilai = static fn (string $kunci): string => $ubah
    ? old($kunci, (string) ($kategori[$kunci] ?? ''))
    : old($kunci);
?>
<?= App\Core\View::capture('partials/page-heading', [
    'judul' => $ubah ? 'Edit kategori' : 'Tambah kategori',
    'sub'   => $ubah
        ? (string) $kategori['nama_kategori']
        : 'Kategori baru langsung muncul di formulir laporan dan filter katalog.',
    'aksi'  => '<a class="btn outline" href="' . url('/admin/kategori') . '">← Daftar kategori</a>',
]) ?>

<div class="profil-grid">
    <section class="panel">
        <div class="section-head">
            <h2 style="font-size:15px"><?= $ubah ? 'Data kategori' : 'Data kategori baru' ?></h2>
            <span class="status <?= $ubah ? 'blue' : 'green' ?>">
                <?= $ubah ? 'Mode edit' : 'Kategori baru' ?>
            </span>
        </div>

        <form method="post" action="<?= $aksi ?>" class="form-grid">
            <?= csrf_field() ?>

            <div class="field full-width">
                <label for="nama_kategori">Nama kategori *</label>
                <input id="nama_kategori" name="nama_kategori" value="<?= e($nilai('nama_kategori')) ?>"
                       placeholder="Contoh: Alat Tulis" required maxlength="100">
                <p class="field-hint">
                    Tulis nama yang jelas dan tidak terlalu panjang — teks ini muncul pada dropdown
                    formulir laporan dan kartu katalog.
                </p>
                <?php if (error_for('nama_kategori')): ?>
                    <p class="field-error"><?= e((string) error_for('nama_kategori')) ?></p>
                <?php endif; ?>
            </div>

            <div class="field full-width profil-aksi">
                <button class="btn primary" type="submit">
                    <?= $ubah ? 'Simpan perubahan' : '＋ Tambah kategori' ?>
                </button>
                <a class="btn outline" href="<?= url('/admin/kategori') ?>">Batal</a>
            </div>
        </form>
    </section>

    <aside class="profil-side">
        <section class="panel">
            <div class="section-head">
                <h2 style="font-size:15px">Ringkasan</h2>
            </div>

            <?php if ($ubah): ?>
                <div class="profil-meta">
                    <div><span>ID</span><b>#<?= (int) $kategori['id_kategori'] ?></b></div>
                    <div><span>Barang</span><b><?= $dipakai['barang'] ?> laporan</b></div>
                    <div><span>Fasilitas</span><b><?= $dipakai['fasilitas'] ?> laporan</b></div>
                    <div><span>Total dipakai</span><b><?= $total ?> laporan</b></div>
                </div>

                <p class="field-hint" style="margin-top:12px">
                    <?php if ($total > 0): ?>
                        Kategori ini sudah dipakai <?= $total ?> laporan. Namanya masih bisa diubah,
                        tetapi tidak bisa dihapus.
                    <?php else: ?>
                        Kategori ini belum dipakai laporan mana pun, jadi masih bisa dihapus.
                    <?php endif; ?>
                </p>
            <?php else: ?>
                <p class="muted" style="font-size:11px;line-height:1.7;margin:0">
                    Kategori mengelompokkan laporan barang dan kerusakan fasilitas. Nama kategori
                    harus unik agar filter laporan tidak berisi pilihan yang tampak sama.
                </p>
            <?php endif; ?>
        </section>

        <?php if ($ubah && $total === 0): ?>
            <section class="panel">
                <div class="section-head">
                    <h2 style="font-size:15px">Tindakan</h2>
                </div>

                <form method="post" action="<?= url('/admin/kategori/' . (int) $kategori['id_kategori'] . '/hapus') ?>"
                      onsubmit="return confirm('Hapus kategori ini? Tindakan ini tidak bisa dibatalkan.')">
                    <?= csrf_field() ?>
                    <button class="btn outline full" type="submit">Hapus kategori</button>
                </form>
            </section>
        <?php endif; ?>
    </aside>
</div>
