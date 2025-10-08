CREATE TABLE anggota(
    id_anggota INT(3) PRIMARY KEY NOT NULL,
    nm_anggota VARCHAR(32) NOT NULL,
    alamat TEXT,
    ttl_anggota TEXT,
    status_Anggota VARCHAR(1)
);

CREATE TABLE buku(
    kd_buku int(5) PRIMARY KEY NOT NULL,
    judul_buku VARCHAR(32) NOT NULL,
    pengarang VARCHAR(32),
    jenis_buku VARCHAR(32),
    penerbit VARCHAR(32)
);

CREATE TABLE meminjam(
    id_pinjam INT(3) PRIMARY KEY NOT NULL,
    tgl_pinjam DATE,
    jumlah_pinjam INT(2),
    tanggal_kembali DATE,
    id_anggota INT(3) NOT NULL,
    kd_buku INT(5) NOT NULL,
    CONSTRAINT fk_anggota FOREIGN KEY (id_anggota) REFERENCES anggota(id_anggota),
    CONSTRAINT fk_buku FOREIGN KEY (kd_buku) REFERENCES buku(kd_buku),
    kembali INT(1)
);

INSERT INTO anggota (id_anggota, nm_anggota, alamat, ttl_anggota, status_anggota) 
VALUES
(101, "Muhammad Azkal", "Kuningan, jawa Barat", "Kuningan, 2005-07-31", "A"),
(102, "Aaz", "Bukit Permai, Serang", "jakarta, 2003-03-15", "A"),
(103, "Audhi", "Gang Bhineka", "Tegal, 2001-09-22", "A"),
(104, "Zelly", "Solok, Padang", "Solok, 2002-11-02", "A"),
(105, "Opung", "Citraland Puri", "Serang, 2000-01-19", "A");
SELECT * FROM anggota;

INSERT INTO buku (kd_buku, judul_buku, pengarang, jenis_buku, penerbit) 
VALUES
(10001, "Belajar SQL Dasar", "Andi Prasetyo", "Teknologi", "Informatika Press"),
(10002, "Pemrograman Python", "Dewi Lestari", "Teknologi", "Gramedia"),
(10003, "Ekosistem Mangrove", "Budi Santoso", "Lingkungan", "Oceanic Media"),
(10004, "Kecerdasan Buatan", "Rizky Ananda", "Teknologi", "Ilmu Nusantara"),
(10005, "Bisnis Digital Maritim", "Fajar Nugraha", "Ekonomi", "Samudra Press");
SELECT * FROM buku;


INSERT INTO meminjam (id_pinjam, tgl_pinjam, jumlah_pinjam, tanggal_kembali, id_anggota, kd_buku, kembali) 
VALUES
(201, "2025-10-01", 4, "2025-10-08", 101, 10001, 1),
(202, "2025-10-02", 2, "2025-10-09", 102, 10002, 0),
(203, "2025-10-03", 1, "2025-10-10", 103, 10003, 1),
(205, "2025-10-05", 1, "2025-10-12", 105, 10005, 1);
SELECT * FROM meminjam;

#menampilkan data anggota yang pernah meminjam buku
SELECT anggota.id_anggota, anggota.nm_anggota, anggota.alamat
FROM anggota, meminjam
WHERE anggota.id_anggota = meminjam.id_anggota;

#menampilkan data anggota yang belum pernah meminjam buku
SELECT anggota.id_anggota, anggota.nm_anggota, anggota.alamat
FROM anggota
WHERE anggota.id_anggota NOT IN (SELECT id_anggota FROM meminjam);

#menampilkan seluruh anggota yang meminjam buku hari ini
SELECT anggota.id_anggota, anggota.nm_anggota, meminjam.tgl_pinjam
FROM anggota, meminjam
WHERE anggota.id_anggota = meminjam.id_anggota
AND meminjam.tgl_pinjam = "2025-10-05";

#menampilkan data anggota yang pernah meminjam buku > 3
SELECT anggota.id_anggota, anggota.nm_anggota
FROM anggota, meminjam
WHERE anggota.id_anggota = meminjam.id_anggota
AND meminjam.jumlah_pinjam > "3"

#menampilkan data buku yg belum kembali setelah deadline
SELECT buku.kd_buku, buku.judul_buku, meminjam.tanggal_kembali, meminjam.kembali
FROM buku, meminjam
WHERE buku.kd_buku = meminjam.kd_buku
AND meminjam.kembali = 0
AND meminjam.tanggal_kembali < "2025-10-11";

#mengubah status keanggotaan jadi N buat yg belum minjam buku
UPDATE anggota
SET status_anggota = 'N'
WHERE status_anggota = 'A'
AND id_anggota NOT IN (SELECT id_anggota FROM meminjam);


SELECT * FROM anggota;


