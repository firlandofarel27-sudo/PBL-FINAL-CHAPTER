-- ============================================================================
-- TITIPIN — Campus Care
-- Skrip lengkap database PostgreSQL (struktur + data), siap impor di pgAdmin.
--
-- Sumber   : database "titipin" di PostgreSQL 18.6 (localhost:5432)
-- Dibuat   : 2026-12-09 dengan pg_dump 18.6
-- Isi      : 5 tipe ENUM, 8 tabel, 5 sequence, 9 foreign key, 16 index,
--            seluruh data (users 8, kategori 5, lokasi 66, pengaturan 4,
--            barang 5, klaim 3).
--            Lokasi = denah resmi Gedung Teknik Sipil / JTI (Lantai 5-8
--            + pos satpam). Status barang: Menunggu Verifikasi, Tersedia,
--            Sudah di OB, Sudah di Satpam, Selesai — constraint
--            `barang_status_sesuai_jenis` mengunci kombinasi sah per jenis.
--
-- CARA IMPOR DI PGADMIN (pilih salah satu):
--
--   A. Lewat Query Tool (disarankan)
--      1. Klik kanan "Databases" -> Create -> Database..., beri nama: titipin
--         (Owner: postgres, Encoding: UTF8).
--      2. Klik kanan database titipin -> Query Tool.
--      3. Buka file ini (ikon folder / Ctrl+O), lalu Execute (F5).
--      4. Refresh tree database; semua tabel dan data akan muncul.
--
--   B. Lewat Restore
--      1. Buat database kosong bernama titipin.
--      2. Klik kanan database -> Restore... -> pilih file titipin.sql
--         (Format: Plain, Encoding: UTF8) -> Restore.
--
-- CATATAN
--   * Skrip ini diawali DROP ... IF EXISTS, jadi aman dijalankan berulang:
--     objek lama dengan nama sama akan dibuat ulang (data lama tertimpa).
--   * Tidak ada CREATE DATABASE di dalamnya — buat database dulu seperti
--     langkah di atas, lalu jalankan skrip ini di dalamnya.
--   * Foto barang/klaim TIDAK ikut di file SQL ini (hanya path-nya, mis.
--     /uploads/xxx.jpg). Salin folder public/uploads secara terpisah bila
--     ingin gambarnya tampil.

--
-- PostgreSQL database dump
--


-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.klaim DROP CONSTRAINT IF EXISTS fk_klaim_claimer;
ALTER TABLE IF EXISTS ONLY public.klaim DROP CONSTRAINT IF EXISTS fk_klaim_barang;
ALTER TABLE IF EXISTS ONLY public.klaim DROP CONSTRAINT IF EXISTS fk_klaim_admin;
ALTER TABLE IF EXISTS ONLY public.kerusakan_fasilitas DROP CONSTRAINT IF EXISTS fk_kerusakan_pelapor;
ALTER TABLE IF EXISTS ONLY public.kerusakan_fasilitas DROP CONSTRAINT IF EXISTS fk_kerusakan_lokasi;
ALTER TABLE IF EXISTS ONLY public.kerusakan_fasilitas DROP CONSTRAINT IF EXISTS fk_kerusakan_kategori;
ALTER TABLE IF EXISTS ONLY public.barang DROP CONSTRAINT IF EXISTS fk_barang_pelapor;
ALTER TABLE IF EXISTS ONLY public.barang DROP CONSTRAINT IF EXISTS fk_barang_lokasi;
ALTER TABLE IF EXISTS ONLY public.barang DROP CONSTRAINT IF EXISTS fk_barang_kategori;
DROP INDEX IF EXISTS public.klaim_status_expires_idx;
DROP INDEX IF EXISTS public.klaim_satu_pending_per_user_barang;
DROP INDEX IF EXISTS public.klaim_satu_disetujui_per_barang;
DROP INDEX IF EXISTS public.fasilitas_status_idx;
DROP INDEX IF EXISTS public.barang_status_idx;
DROP INDEX IF EXISTS public.barang_pelapor_idx;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_email_key;
ALTER TABLE IF EXISTS ONLY public.pengaturan DROP CONSTRAINT IF EXISTS pengaturan_pkey;
ALTER TABLE IF EXISTS ONLY public.lokasi DROP CONSTRAINT IF EXISTS lokasi_pkey;
ALTER TABLE IF EXISTS ONLY public.klaim DROP CONSTRAINT IF EXISTS klaim_pkey;
ALTER TABLE IF EXISTS ONLY public.klaim DROP CONSTRAINT IF EXISTS klaim_kode_tiket_key;
ALTER TABLE IF EXISTS ONLY public.kerusakan_fasilitas DROP CONSTRAINT IF EXISTS kerusakan_fasilitas_pkey;
ALTER TABLE IF EXISTS ONLY public.kategori DROP CONSTRAINT IF EXISTS kategori_pkey;
ALTER TABLE IF EXISTS ONLY public.catalog_items DROP CONSTRAINT IF EXISTS catalog_items_pkey;
ALTER TABLE IF EXISTS ONLY public.barang DROP CONSTRAINT IF EXISTS barang_pkey;
ALTER TABLE IF EXISTS public.lokasi ALTER COLUMN id_lokasi DROP DEFAULT;
ALTER TABLE IF EXISTS public.klaim ALTER COLUMN id_klaim DROP DEFAULT;
ALTER TABLE IF EXISTS public.kerusakan_fasilitas ALTER COLUMN id_kerusakan DROP DEFAULT;
ALTER TABLE IF EXISTS public.kategori ALTER COLUMN id_kategori DROP DEFAULT;
ALTER TABLE IF EXISTS public.barang ALTER COLUMN id_barang DROP DEFAULT;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.pengaturan;
DROP SEQUENCE IF EXISTS public.lokasi_id_lokasi_seq;
DROP TABLE IF EXISTS public.lokasi;
DROP SEQUENCE IF EXISTS public.klaim_id_klaim_seq;
DROP TABLE IF EXISTS public.klaim;
DROP SEQUENCE IF EXISTS public.kerusakan_fasilitas_id_kerusakan_seq;
DROP TABLE IF EXISTS public.kerusakan_fasilitas;
DROP SEQUENCE IF EXISTS public.kategori_id_kategori_seq;
DROP TABLE IF EXISTS public.kategori;
DROP TABLE IF EXISTS public.catalog_items;
DROP SEQUENCE IF EXISTS public.barang_id_barang_seq;
DROP TABLE IF EXISTS public.barang;
DROP TYPE IF EXISTS public.user_role;
DROP TYPE IF EXISTS public.status_perbaikan;
DROP TYPE IF EXISTS public.status_klaim;
DROP TYPE IF EXISTS public.status_barang;
DROP TYPE IF EXISTS public.jenis_lapor;
--
-- Name: jenis_lapor; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.jenis_lapor AS ENUM (
    'Lost',
    'Found'
);


--
-- Name: status_barang; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.status_barang AS ENUM (
    'Menunggu Verifikasi',
    'Tersedia',
    'Sudah di OB',
    'Sudah di Satpam',
    'Selesai'
);


--
-- Name: status_klaim; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.status_klaim AS ENUM (
    'Diajukan',
    'Disetujui',
    'Ditolak'
);


--
-- Name: status_perbaikan; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.status_perbaikan AS ENUM (
    'Dilaporkan',
    'Proses Perbaikan',
    'Selesai'
);


--
-- Name: user_role; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_role AS ENUM (
    'Admin',
    'Mahasiswa',
    'Super Admin'
);


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: barang; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.barang (
    id_barang integer NOT NULL,
    nama_barang character varying(255) NOT NULL,
    kategori_id integer,
    lokasi_id integer,
    jenis public.jenis_lapor NOT NULL,
    deskripsi text,
    tanggal date,
    foto text,
    status public.status_barang DEFAULT 'Menunggu Verifikasi'::public.status_barang,
    pelapor_id character varying(50),
    lokasi_detail text,
    waktu_kejadian character varying(40),
    prioritas boolean DEFAULT false NOT NULL,
    CONSTRAINT barang_status_sesuai_jenis CHECK ((((jenis = 'Found'::public.jenis_lapor) AND (status = ANY (ARRAY['Menunggu Verifikasi'::public.status_barang, 'Tersedia'::public.status_barang, 'Sudah di OB'::public.status_barang, 'Sudah di Satpam'::public.status_barang, 'Selesai'::public.status_barang]))) OR ((jenis = 'Lost'::public.jenis_lapor) AND (status = ANY (ARRAY['Menunggu Verifikasi'::public.status_barang, 'Sudah di OB'::public.status_barang, 'Sudah di Satpam'::public.status_barang, 'Selesai'::public.status_barang])))))
);


--
-- Name: barang_id_barang_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.barang_id_barang_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: barang_id_barang_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.barang_id_barang_seq OWNED BY public.barang.id_barang;


--
-- Name: catalog_items; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.catalog_items (
    id character varying(20) NOT NULL,
    item_type character varying(20) NOT NULL,
    title character varying(150) NOT NULL,
    location character varying(150) NOT NULL,
    reported_date date NOT NULL,
    status character varying(30) NOT NULL,
    storage_post character varying(100),
    redeem_code character varying(50),
    room_or_building character varying(120),
    damage_level character varying(50)
);


--
-- Name: kategori; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kategori (
    id_kategori integer NOT NULL,
    nama_kategori character varying(100) NOT NULL
);


--
-- Name: kategori_id_kategori_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kategori_id_kategori_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kategori_id_kategori_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kategori_id_kategori_seq OWNED BY public.kategori.id_kategori;


--
-- Name: kerusakan_fasilitas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.kerusakan_fasilitas (
    id_kerusakan integer NOT NULL,
    nama_fasilitas character varying(255) NOT NULL,
    kategori_id integer,
    lokasi_id integer,
    deskripsi_kerusakan text,
    foto text,
    tanggal_lapor date NOT NULL,
    status public.status_perbaikan DEFAULT 'Dilaporkan'::public.status_perbaikan,
    pelapor_id character varying(50),
    catatan_teknisi text,
    lokasi_detail text,
    waktu_kejadian character varying(40)
);


--
-- Name: kerusakan_fasilitas_id_kerusakan_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.kerusakan_fasilitas_id_kerusakan_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: kerusakan_fasilitas_id_kerusakan_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.kerusakan_fasilitas_id_kerusakan_seq OWNED BY public.kerusakan_fasilitas.id_kerusakan;


--
-- Name: klaim; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.klaim (
    id_klaim integer NOT NULL,
    kode_tiket character varying(20),
    item_id integer,
    claimer_id character varying(50),
    admin_id character varying(50),
    bukti_kepemilikan text NOT NULL,
    bukti_serah_terima text,
    status_klaim public.status_klaim DEFAULT 'Diajukan'::public.status_klaim,
    redeem_code_hash text,
    redeem_expires_at timestamp with time zone,
    redeem_used_at timestamp with time zone,
    alasan_penolakan text,
    ciri_khusus text
);


--
-- Name: klaim_id_klaim_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.klaim_id_klaim_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: klaim_id_klaim_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.klaim_id_klaim_seq OWNED BY public.klaim.id_klaim;


--
-- Name: lokasi; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lokasi (
    id_lokasi integer NOT NULL,
    nama_lokasi character varying(100) NOT NULL,
    gedung character varying(50),
    aktif boolean DEFAULT true NOT NULL
);


--
-- Name: lokasi_id_lokasi_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lokasi_id_lokasi_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lokasi_id_lokasi_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lokasi_id_lokasi_seq OWNED BY public.lokasi.id_lokasi;


--
-- Name: pengaturan; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pengaturan (
    kunci text NOT NULL,
    nilai text NOT NULL
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    nim character varying(50) NOT NULL,
    username character varying(100) NOT NULL,
    nama_lengkap character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    foto_profil text,
    role public.user_role DEFAULT 'Mahasiswa'::public.user_role NOT NULL,
    jurusan character varying(100),
    kelas character varying(50),
    no_telepon character varying(20),
    status_akun character varying(20) DEFAULT 'Aktif'::character varying NOT NULL,
    CONSTRAINT users_status_akun_check CHECK (((status_akun)::text = ANY ((ARRAY['Aktif'::character varying, 'Ditangguhkan'::character varying])::text[])))
);


--
-- Name: barang id_barang; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.barang ALTER COLUMN id_barang SET DEFAULT nextval('public.barang_id_barang_seq'::regclass);


--
-- Name: kategori id_kategori; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kategori ALTER COLUMN id_kategori SET DEFAULT nextval('public.kategori_id_kategori_seq'::regclass);


--
-- Name: kerusakan_fasilitas id_kerusakan; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kerusakan_fasilitas ALTER COLUMN id_kerusakan SET DEFAULT nextval('public.kerusakan_fasilitas_id_kerusakan_seq'::regclass);


--
-- Name: klaim id_klaim; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.klaim ALTER COLUMN id_klaim SET DEFAULT nextval('public.klaim_id_klaim_seq'::regclass);


--
-- Name: lokasi id_lokasi; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lokasi ALTER COLUMN id_lokasi SET DEFAULT nextval('public.lokasi_id_lokasi_seq'::regclass);


--
-- Data for Name: barang; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.barang (id_barang, nama_barang, kategori_id, lokasi_id, jenis, deskripsi, tanggal, foto, status, pelapor_id, lokasi_detail, waktu_kejadian, prioritas) VALUES (61, 'dompet pink', 2, 108, 'Found', 'asdasdas', '2026-12-09', 'barang_20261209_174517_985530c5.png', 'Selesai', '000000003', 'bawah meja', NULL, false);
INSERT INTO public.barang (id_barang, nama_barang, kategori_id, lokasi_id, jenis, deskripsi, tanggal, foto, status, pelapor_id, lokasi_detail, waktu_kejadian, prioritas) VALUES (51, 'dompet pink', 2, 116, 'Lost', 'ada aja', '2026-12-09', 'barang_20261209_171612_c4419f05.png', 'Menunggu Verifikasi', '000000003', 'bawah meja', '08.00 – 10.00', false);
INSERT INTO public.barang (id_barang, nama_barang, kategori_id, lokasi_id, jenis, deskripsi, tanggal, foto, status, pelapor_id, lokasi_detail, waktu_kejadian, prioritas) VALUES (47, 'dompet pink', 2, 108, 'Found', 'ada di wastafel', '2026-12-09', 'barang_20261209_170001_10716b17.jpg', 'Selesai', '000000003', NULL, '08.00 – 10.00', false);
INSERT INTO public.barang (id_barang, nama_barang, kategori_id, lokasi_id, jenis, deskripsi, tanggal, foto, status, pelapor_id, lokasi_detail, waktu_kejadian, prioritas) VALUES (52, 'dompet', 2, 109, 'Lost', 'kolong meja', '2026-12-09', 'barang_20261209_171739_d6a48d1e.png', 'Menunggu Verifikasi', '000000003', 'bawah kolong', NULL, false);
INSERT INTO public.barang (id_barang, nama_barang, kategori_id, lokasi_id, jenis, deskripsi, tanggal, foto, status, pelapor_id, lokasi_detail, waktu_kejadian, prioritas) VALUES (48, 'sepatu', 2, 160, 'Found', 'sepatu wanra putih', '2026-12-09', 'barang_20261209_170630_27e31ff3.jpg', 'Selesai', '1234567', 'di bawah meja belakang kelas', '14.00 – 16.00', false);


--
-- Data for Name: catalog_items; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.catalog_items (id, item_type, title, location, reported_date, status, storage_post, redeem_code, room_or_building, damage_level) VALUES ('BRG-01', 'LOST', 'Tumbler Hitam', 'Gedung Sipil Lt. 2', '2026-11-10', 'OPEN', 'Pos Satpam JTI', 'RDM-8821', NULL, NULL);
INSERT INTO public.catalog_items (id, item_type, title, location, reported_date, status, storage_post, redeem_code, room_or_building, damage_level) VALUES ('FSL-04', 'FACILITY', 'AC Tidak Dingin', 'Lab Komputasi 2', '2026-11-12', 'IN_PROGRESS', NULL, NULL, 'Gedung TI Lt. 3', 'Sedang');


--
-- Data for Name: kategori; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.kategori (id_kategori, nama_kategori) VALUES (1, 'Aksesoris & Kunci');
INSERT INTO public.kategori (id_kategori, nama_kategori) VALUES (5, 'Furnitur Gedung');
INSERT INTO public.kategori (id_kategori, nama_kategori) VALUES (3, 'Elektronik & Kelistrikan');
INSERT INTO public.kategori (id_kategori, nama_kategori) VALUES (4, 'Dokumen Penting (KTM, KTP, Dompet, dll)');
INSERT INTO public.kategori (id_kategori, nama_kategori) VALUES (2, 'Barang Pribadi (Tas, Botol Minum, Jaket, dll)');


--
-- Data for Name: kerusakan_fasilitas; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: klaim; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.klaim (id_klaim, kode_tiket, item_id, claimer_id, admin_id, bukti_kepemilikan, bukti_serah_terima, status_klaim, redeem_code_hash, redeem_expires_at, redeem_used_at, alasan_penolakan, ciri_khusus) VALUES (36, 'KLM-A2394639', 48, '000000003', '000000001', 'bukti_20261209_170712_952a6e8a.jpg', 'serah_20261209_171955_2b3ff9ec.jpg', 'Disetujui', '$2y$10$lK6tgvlJ5/sB5rUJEiEJA.qFGEDBNfXuoeTxPLFCgslv.ClZHgYOy', '2026-12-10 17:07:12.669365+07', '2026-12-09 17:19:55.664031+07', NULL, 'sepatu warna putih');
INSERT INTO public.klaim (id_klaim, kode_tiket, item_id, claimer_id, admin_id, bukti_kepemilikan, bukti_serah_terima, status_klaim, redeem_code_hash, redeem_expires_at, redeem_used_at, alasan_penolakan, ciri_khusus) VALUES (45, 'KLM-3422D23D', 61, '1234567', '000000001', 'bukti_20261209_174552_b18c0e34.jpg', 'serah_20261209_174617_5b654866.jpg', 'Disetujui', '$2y$10$gqkiP0UpVLowCOpkgeBsi.8JRQ0El8vLoex4uC2ogxXjwFxKO9QoS', '2026-12-10 17:45:52.098482+07', '2026-12-09 17:46:17.238696+07', NULL, 'asdasd');
INSERT INTO public.klaim (id_klaim, kode_tiket, item_id, claimer_id, admin_id, bukti_kepemilikan, bukti_serah_terima, status_klaim, redeem_code_hash, redeem_expires_at, redeem_used_at, alasan_penolakan, ciri_khusus) VALUES (35, 'KLM-8B64E5B5', 47, '1234567', '000000001', 'bukti_20261209_170117_6207807f.jpg', 'serah_20261209_170207_ea122270.jpg', 'Disetujui', '$2y$10$qoC176L6BLNWS4Kf6wTZuu.lIOywJuWUR1.GkqReNzrFYtiFhCnka', '2026-12-10 17:01:17.811605+07', '2026-12-09 17:02:07.425084+07', NULL, 'pinggir dompetnya warna coklat');


--
-- Data for Name: lokasi; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (99, 'Ruang Teknisi', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (100, 'LPY 1 (Lab Proyek 1)', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (101, 'RT.1 (Ruang Teori 1)', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (102, 'RT.2 (Ruang Teori 2)', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (103, 'RT.3 (Ruang Teori 3)', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (104, 'RT.4 (Ruang Teori 4)', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (105, 'RT.5 (Ruang Teori 5)', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (106, 'RT.6 (Ruang Teori 6)', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (107, 'RT.7 (Ruang Teori 7)', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (108, 'Toilet Lantai 5 Barat', 'Lantai 5 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (109, 'Workshop', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (110, 'LPY 3 (Lab Proyek 3)', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (111, 'LPY 2 (Lab Proyek 2)', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (112, 'Ruang Arsip', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (113, 'Mushola Lantai 6', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (114, 'LSI 3 (Lab Sistem Informasi 3)', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (115, 'LSI 2 (Lab Sistem Informasi 2)', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (116, 'LSI 1 (Lab Sistem Informasi 1)', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (117, 'Ruang Baca', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (118, 'Toilet Lantai 6 Timur', 'Lantai 6 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (119, 'Ruang Rapat', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (120, 'RD.6 (Ruang Dosen 6)', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (121, 'RD.5 (Ruang Dosen 5)', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (122, 'RD.4 (Ruang Dosen 4)', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (123, 'RD.3 (Ruang Dosen 3)', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (124, 'RD.2 (Ruang Dosen 2)', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (125, 'RD.1 (Ruang Dosen 1)', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (126, 'R. Kajur / R. Pimpinan', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (127, 'Ruang Admin', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (128, 'Toilet Lantai 6 Barat', 'Lantai 6 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (129, 'LPR 2 (Lab Pemrograman 2)', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (130, 'LPR 4 (Lab Pemrograman 4)', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (131, 'LPR 6 (Lab Pemrograman 6)', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (132, 'LPR 7 (Lab Pemrograman 7)', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (133, 'Ruang Server', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (134, 'LPR 1 (Lab Pemrograman 1)', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (135, 'LPR 3 (Lab Pemrograman 3)', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (136, 'LPR 5 (Lab Pemrograman 5)', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (137, 'LKJ 1 (Lab Komputer Jaringan 1)', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (138, 'Toilet Lantai 7 Timur', 'Lantai 7 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (139, 'Ruang Teknisi Lantai 7', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (140, 'LPR 8 (Lab Pemrograman 8)', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (141, 'LIG 1 (Lab Visi Komputer / Grafika 1)', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (142, 'LIG 2 (Lab Visi Komputer / Grafika 2)', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (143, 'LAI 1 (Lab Kecerdasan Buatan 1)', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (144, 'LKJ 2 (Lab Komputer Jaringan 2)', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (145, 'LKJ 3 (Lab Komputer Jaringan 3)', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (146, 'LERP 1 (Lab ERP 1)', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (147, 'LPY 4 (Lab Proyek 4)', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (148, 'Toilet Lantai 7 Barat', 'Lantai 7 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (149, 'IS (Lab Information System)', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (150, 'DT (Lab Data Technology)', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (151, 'Studio', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (152, 'NCS (Lab Network & Cyber Security)', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (153, 'Toilet Lantai 8 Timur', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (154, 'IVSS (Lab Intelligent Vision & Smart System)', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (155, 'BA (Lab Business Analytics)', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (156, 'SE (Lab Software Engineering)', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (157, 'MMT (Lab Multimedia)', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (158, 'R. Rapat (Ruang Rapat)', 'Lantai 8 Timur', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (159, 'Toilet Lantai 8 Barat', 'Lantai 8 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (160, 'RT.9 (Ruang Teori 9)', 'Lantai 8 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (161, 'RT.8 (Ruang Teori 8)', 'Lantai 8 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (162, 'Auditorium', 'Lantai 8 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (163, 'Kantin Lantai 8', 'Lantai 8 Barat', true);
INSERT INTO public.lokasi (id_lokasi, nama_lokasi, gedung, aktif) VALUES (164, 'Pos Satpam Utama JTI', 'Lantai 1 / Area Utama', true);


--
-- Data for Name: pengaturan; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.pengaturan (kunci, nilai) VALUES ('nama_aplikasi', 'TITIPIN Campus Care');
INSERT INTO public.pengaturan (kunci, nilai) VALUES ('retensi_hari', '90');
INSERT INTO public.pengaturan (kunci, nilai) VALUES ('target_selesai', '85');
INSERT INTO public.pengaturan (kunci, nilai) VALUES ('notifikasi_email', 'Aktif');


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.users (nim, username, nama_lengkap, email, password, foto_profil, role, jurusan, kelas, no_telepon, status_akun) VALUES ('254107020040', 'unggul_s', 'Muhammad Unggul Satria Adjie', 'unggul@mahasiswa.com', '$2y$10$Sc/lgvTFLo17DweiFBeOGu4hEmFNGLWE3YAOtag8nTdDgSrL5nX7W', NULL, 'Mahasiswa', 'Teknologi Informasi', 'D-IV TI-2G', '081234567890', 'Aktif');
INSERT INTO public.users (nim, username, nama_lengkap, email, password, foto_profil, role, jurusan, kelas, no_telepon, status_akun) VALUES ('12344567646', 'unggul_s', 'Muhammad Unggul Satria Adjie', 'satria@mahasiswa.com', '$2y$12$w1uVZfQChKk9sKJVpcqdLeM93yxvltL5Q4HzQnyDpmgcnxdC.Xlia', NULL, 'Mahasiswa', 'Teknologi Informasi', 'D-IV TI-2G', '081234567890', 'Aktif');
INSERT INTO public.users (nim, username, nama_lengkap, email, password, foto_profil, role, jurusan, kelas, no_telepon, status_akun) VALUES ('123456789', 'satria_a', 'Muhammad Unggul Satria Adjie', 'satria@siswa.com', '$2y$12$nxpyXZfTBnd6v19osJDusOTDV3jTRXQ0X/URQegG2XjDgiYKvNoAK', NULL, 'Mahasiswa', 'Teknologi Informasi', 'D-IV TI-2G', '081234567890', 'Aktif');
INSERT INTO public.users (nim, username, nama_lengkap, email, password, foto_profil, role, jurusan, kelas, no_telepon, status_akun) VALUES ('000000002', 'super_titipin', 'Super Admin TITIPIN', 'super@titipin.ac.id', '$2y$12$N.Wb5St5fN2ZwKxf6G.wru8Bzpv/yqVg6LEKtNzASG4MljiPRH.cC', NULL, 'Super Admin', NULL, NULL, NULL, 'Aktif');
INSERT INTO public.users (nim, username, nama_lengkap, email, password, foto_profil, role, jurusan, kelas, no_telepon, status_akun) VALUES ('1234567', 'kuy', 'kuykuy', 'kuy@gmail.com', '$2y$10$Hghq7uh1Xjs4EcYJibDkwOs42BczUskYovJ2.kxi1SFQbzaajdDyi', NULL, 'Mahasiswa', 'Teknik Informatika', 'TI-2A', '088888', 'Aktif');
INSERT INTO public.users (nim, username, nama_lengkap, email, password, foto_profil, role, jurusan, kelas, no_telepon, status_akun) VALUES ('254107060076', 'mlveens', 'Melvin Karya Wiryawan', 'melvin@polinema.ac.id', '$2y$10$OkFQJTtKlz8GiEinaWHGqu0XUzXIiNqkigL4t7uyhzQgDOug1wM2K', NULL, 'Mahasiswa', 'Sistem Informasi Bisnis', 'SIB-2G', '089661033838', 'Aktif');
INSERT INTO public.users (nim, username, nama_lengkap, email, password, foto_profil, role, jurusan, kelas, no_telepon, status_akun) VALUES ('000000001', 'admin_titipin', 'Admin Titipin', 'admin@titipin.ac.id', '$2y$12$FYzTM81PVUo5QTUqMLOgGeLh.aPgYBDYyLegSy7xwxFilEY2StRqm', NULL, 'Admin', NULL, NULL, NULL, 'Aktif');
INSERT INTO public.users (nim, username, nama_lengkap, email, password, foto_profil, role, jurusan, kelas, no_telepon, status_akun) VALUES ('000000003', 'nadia_putri', 'Mahasiswa', 'mahasiswa@titipin.ac.id', '$2y$12$TvW3mAAcCNnpe0Gh6pK3HeWFJTrSoGsjfrxic9YIUWr6wQsIVtunG', NULL, 'Mahasiswa', 'Teknik Informatika', 'TI-2A', NULL, 'Aktif');


--
-- Name: barang_id_barang_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.barang_id_barang_seq', 63, true);


--
-- Name: kategori_id_kategori_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.kategori_id_kategori_seq', 9, true);


--
-- Name: kerusakan_fasilitas_id_kerusakan_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.kerusakan_fasilitas_id_kerusakan_seq', 5, true);


--
-- Name: klaim_id_klaim_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.klaim_id_klaim_seq', 47, true);


--
-- Name: lokasi_id_lokasi_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.lokasi_id_lokasi_seq', 164, true);


--
-- Name: barang barang_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.barang
    ADD CONSTRAINT barang_pkey PRIMARY KEY (id_barang);


--
-- Name: catalog_items catalog_items_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.catalog_items
    ADD CONSTRAINT catalog_items_pkey PRIMARY KEY (id);


--
-- Name: kategori kategori_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kategori
    ADD CONSTRAINT kategori_pkey PRIMARY KEY (id_kategori);


--
-- Name: kerusakan_fasilitas kerusakan_fasilitas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kerusakan_fasilitas
    ADD CONSTRAINT kerusakan_fasilitas_pkey PRIMARY KEY (id_kerusakan);


--
-- Name: klaim klaim_kode_tiket_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.klaim
    ADD CONSTRAINT klaim_kode_tiket_key UNIQUE (kode_tiket);


--
-- Name: klaim klaim_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.klaim
    ADD CONSTRAINT klaim_pkey PRIMARY KEY (id_klaim);


--
-- Name: lokasi lokasi_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lokasi
    ADD CONSTRAINT lokasi_pkey PRIMARY KEY (id_lokasi);


--
-- Name: pengaturan pengaturan_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pengaturan
    ADD CONSTRAINT pengaturan_pkey PRIMARY KEY (kunci);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (nim);


--
-- Name: barang_pelapor_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX barang_pelapor_idx ON public.barang USING btree (pelapor_id);


--
-- Name: barang_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX barang_status_idx ON public.barang USING btree (status);


--
-- Name: fasilitas_status_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX fasilitas_status_idx ON public.kerusakan_fasilitas USING btree (status);


--
-- Name: klaim_satu_disetujui_per_barang; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX klaim_satu_disetujui_per_barang ON public.klaim USING btree (item_id) WHERE (status_klaim = 'Disetujui'::public.status_klaim);


--
-- Name: klaim_satu_pending_per_user_barang; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX klaim_satu_pending_per_user_barang ON public.klaim USING btree (item_id, claimer_id) WHERE (status_klaim = 'Diajukan'::public.status_klaim);


--
-- Name: klaim_status_expires_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX klaim_status_expires_idx ON public.klaim USING btree (status_klaim, redeem_expires_at);


--
-- Name: barang fk_barang_kategori; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.barang
    ADD CONSTRAINT fk_barang_kategori FOREIGN KEY (kategori_id) REFERENCES public.kategori(id_kategori) ON DELETE SET NULL;


--
-- Name: barang fk_barang_lokasi; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.barang
    ADD CONSTRAINT fk_barang_lokasi FOREIGN KEY (lokasi_id) REFERENCES public.lokasi(id_lokasi) ON DELETE SET NULL;


--
-- Name: barang fk_barang_pelapor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.barang
    ADD CONSTRAINT fk_barang_pelapor FOREIGN KEY (pelapor_id) REFERENCES public.users(nim) ON DELETE CASCADE;


--
-- Name: kerusakan_fasilitas fk_kerusakan_kategori; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kerusakan_fasilitas
    ADD CONSTRAINT fk_kerusakan_kategori FOREIGN KEY (kategori_id) REFERENCES public.kategori(id_kategori) ON DELETE SET NULL;


--
-- Name: kerusakan_fasilitas fk_kerusakan_lokasi; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kerusakan_fasilitas
    ADD CONSTRAINT fk_kerusakan_lokasi FOREIGN KEY (lokasi_id) REFERENCES public.lokasi(id_lokasi) ON DELETE SET NULL;


--
-- Name: kerusakan_fasilitas fk_kerusakan_pelapor; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.kerusakan_fasilitas
    ADD CONSTRAINT fk_kerusakan_pelapor FOREIGN KEY (pelapor_id) REFERENCES public.users(nim) ON DELETE CASCADE;


--
-- Name: klaim fk_klaim_admin; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.klaim
    ADD CONSTRAINT fk_klaim_admin FOREIGN KEY (admin_id) REFERENCES public.users(nim) ON DELETE SET NULL;


--
-- Name: klaim fk_klaim_barang; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.klaim
    ADD CONSTRAINT fk_klaim_barang FOREIGN KEY (item_id) REFERENCES public.barang(id_barang) ON DELETE CASCADE;


--
-- Name: klaim fk_klaim_claimer; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.klaim
    ADD CONSTRAINT fk_klaim_claimer FOREIGN KEY (claimer_id) REFERENCES public.users(nim) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--


