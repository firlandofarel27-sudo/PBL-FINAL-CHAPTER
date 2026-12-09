<?php

declare(strict_types=1);

/**
 * Daftar kategori barang dan fasilitas.
 *
 * Kolom "Dipakai" menunjukkan berapa laporan yang menunjuk kategori itu.
 * Kategori yang masih dipakai tidak bisa dihapus agar nama kategori pada
 * laporan lama tidak hilang (foreign key memakai ON DELETE SET NULL).
 *
 * @var string                            $keyword
 * @var array<int, array<string, mixed>>  $items
 * @var array{total: int, terpakai: int, laporan: int}  $stat
 */

$belumDipakai = $stat['total'] - $stat['terpakai'];
?>
<?= App\Core\View::capture('partials/page-heading', [
    'judul' => 'Kategori',
    'sub'   => 'Kelompokkan barang dan fasilitas agar laporan mudah dicari.',
    'aksi'  => '<a class="btn primary" href="' . url('/admin/kategori/baru') . '">＋ Tambah kategori</a>',
]) ?>

<div class="stats">
    <article class="stat-card">
        <div class="stat-icon">▩</div>
        <div class="stat-label">Total kategori</div>
        <div class="stat-number"><?= $stat['total'] ?></div>
        <div class="stat-note">Tersedia di formulir laporan</div>
    </article>

    <article class="stat-card">
        <div class="stat-icon">▤</div>
        <div class="stat-label">Sudah dipakai</div>
        <div class="stat-number"><?= $stat['terpakai'] ?></div>
        <div class="stat-note">Dipakai minimal satu laporan</div>
    </article>

    <article class="stat-card">
        <div class="stat-icon">◇</div>
        <div class="stat-label">Belum dipakai</div>
        <div class="stat-number"><?= $belumDipakai ?></div>
        <div class="stat-note">Masih bisa dihapus</div>
    </article>

    <article class="stat-card">
        <div class="stat-icon">▦</div>
        <div class="stat-label">Laporan terklasifikasi</div>
        <div class="stat-number"><?= $stat['laporan'] ?></div>
        <div class="stat-note">Barang dan fasilitas</div>
    </article>
</div>

<form class="toolbar" method="get" action="<?= url('/admin/kategori') ?>">
    <div class="searchbox">
        ⌕ <input type="search" name="q" value="<?= e($keyword) ?>" placeholder="Cari nama kategori...">
    </div>

    <button class="btn outline" type="submit">Cari</button>
    <a class="btn outline" href="<?= url('/admin/kategori') ?>">Reset</a>
</form>

<section class="panel">
    <div class="section-head">
        <h2>Daftar kategori</h2>
        <span class="status"><?= count($items) ?> kategori</span>
    </div>

    <?php if ($items === []): ?>
        <div class="empty-state">
            <div class="empty-state-icon">▩</div>
            <h3>Tidak ada kategori yang cocok</h3>
            <p>Coba kata kunci lain atau tambahkan kategori baru.</p>
            <a class="btn primary" href="<?= url('/admin/kategori') ?>">Tampilkan semua</a>
        </div>
    <?php else: ?>
        <div class="table-wrap">
            <table class="data-table tabel-kategori">
                <thead>
                <tr>
                    <th>KATEGORI</th>
                    <th>DIPAKAI</th>
                    <th>AKSI</th>
                </tr>
                </thead>
                <tbody>
                <?php foreach ($items as $item): ?>
                    <?php
                    $id        = (int) $item['id_kategori'];
                    $barang    = (int) $item['barang'];
                    $fasilitas = (int) $item['fasilitas'];
                    $total     = $barang + $fasilitas;
                    ?>
                    <tr>
                        <td><b><?= e((string) $item['nama_kategori']) ?></b></td>
                        <td>
                            <?php if ($total === 0): ?>
                                <span class="muted" style="font-size:11px">Belum dipakai</span>
                            <?php else: ?>
                                <?php if ($barang > 0): ?>
                                    <span class="status blue"><?= $barang ?> barang</span>
                                <?php endif; ?>
                                <?php if ($fasilitas > 0): ?>
                                    <span class="status"><?= $fasilitas ?> fasilitas</span>
                                <?php endif; ?>
                            <?php endif; ?>
                        </td>
                        <td>
                            <div class="table-actions">
                                <a class="btn small outline"
                                   href="<?= url('/admin/kategori/' . $id . '/ubah') ?>">Edit</a>

                                <?php if ($total > 0): ?>
                                    <button class="btn small outline" type="button" disabled
                                            title="Masih dipakai <?= $total ?> laporan">Hapus</button>
                                <?php else: ?>
                                    <form method="post" action="<?= url('/admin/kategori/' . $id . '/hapus') ?>"
                                          class="inline-form"
                                          onsubmit="return confirm('Hapus kategori ini? Tindakan ini tidak bisa dibatalkan.')">
                                        <?= csrf_field() ?>
                                        <button class="btn small outline" type="submit">Hapus</button>
                                    </form>
                                <?php endif; ?>
                            </div>
                        </td>
                    </tr>
                <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    <?php endif; ?>
</section>
