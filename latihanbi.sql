CREATE TABLE mahasiswa 
(id_mahasiswa INT PRIMARY KEY, nama_mahasiswa VARCHAR(100) NOT NULL);

CREATE TABLE matakuliah 
(id_matakuliah INT PRIMARY KEY, nama_matakuliah VARCHAR(100) NOT NULL);

DROP TABLE nilai;
CREATE TABLE nilai 
(id_nilai INT PRIMARY KEY AUTO_INCREMENT, id_mahasiswa INT, id_matakuliah INT, nilai INT, 
FOREIGN KEY (id_mahasiswa) REFERENCES Mahasiswa(id_mahasiswa), 
FOREIGN KEY (id_matakuliah) REFERENCES MataKuliah(id_matakuliah));

INSERT INTO mahasiswa (id_mahasiswa, nama_mahasiswa) VALUES 
(1, 'Budi'), (2, 'Siti'), (3, 'Agus');

INSERT INTO matakuliah (id_matakuliah, nama_matakuliah) VALUES 
(1, 'Matematika'), (2, 'Fisika'), (3, 'Kimia');

INSERT INTO nilai (id_mahasiswa, id_matakuliah, nilai) VALUES 
(1, 1, 85), (2, 1, 90), (3, 2, 78);

-- prosedur untuk menginput nilai
CREATE PROCEDURE tambah_nilai (
    IN p_id_mahasiswa INT,
    IN p_id_matakuliah INT,
    IN p_nilai INT
)
BEGIN
    INSERT INTO nilai (id_mahasiswa, id_matakuliah, nilai) 
    VALUES (p_id_mahasiswa, p_id_matakuliah, p_nilai);
END;
 CALL tambah_nilai(1, 2, 88);
SELECT * FROM nilai;

-- prosedur untuk mengupdate nilai
CREATE PROCEDURE update_nilai (
    IN p_id_nilai INT,
    IN p_nilai INT
)
BEGIN
    UPDATE nilai
    SET nilai = p_nilai
    WHERE id_nilai = p_id_nilai;
END;
CALL update_nilai(2, 100);
SELECT* FROM nilai;

-- prosedur untuk menghapus nilai
CREATE PROCEDURE hapus_nilai (
    IN p_id_nilai INT
)
BEGIN
    DELETE FROM nilai
    WHERE id_nilai = p_id_nilai;
END;
CALL hapus_nilai(3);
SELECT * FROM nilai;

-- function untuk rata-rata nilai
CREATE or REPLACE Function rata_rata_nilai (p_id_mahasiswa INT)
RETURNS DECIMAL (5,2)
DETERMINISTIC   
begin
    DECLARE avg_nilai DECIMAL(5,2);
    SELECT AVG(nilai) INTO avg_nilai
    FROM nilai
    WHERE id_mahasiswa = p_id_mahasiswa;
    RETURN COALESCE(avg_nilai, 0); 
end;

SELECT rata_rata_nilai(1);

CREATE Function nama_matakuliah (p_id_matakuliah INT)
RETURNS VARCHAR(100)
DETERMINISTIC
begin
    DECLARE nama_matakuliah VARCHAR(100);
    SELECT nama_matakuliah INTO nama_matakuliah
    FROM matakuliah
    WHERE id_matakuliah = p_id_matakuliah;
    RETURN COALESCE(nama_matakuliah);
end;
SELECT nama_matakuliah(1);

-- function untuk menghitung jumlah mahasiswa
CREATE FUNCTION hitung_jumlah_mahasiswa()
RETURNS INT
DETERMINISTIC
BEGIN
    DECLARE total_mahasiswa INT;
    SELECT COUNT(*) INTO total_mahasiswa
    FROM mahasiswa;
    RETURN total_mahasiswa;
END;

SELECT hitung_jumlah_mahasiswa();

CREATE PROCEDURE `cek_status_mahasiswa` (
    IN p_id_mahasiswa INT
    OUT p_status VARCHAR(50)
)

begin
    DECLARE p_nilai_rata DECIMAL (5, 2);

    SELECT AVG(nilai) INTO p_nilai_rata
    FROM nilai
    WHERE id_mahasiswa = p_id_mahasiswa;

    IF p_nilai_rata >= 85 THEN
        SET p_status = 'sangat baik';
    ELSE
        SET p_status = 'perlu peningkatan';
    END IF;
end;

CALL cek_status_mahasiswa (2, @status);
SELECT @status AS status_mahasiswa;

CREATE PROCEDURE `kategori_mahasiswa` (
    IN p_id_mahasiswa INT,
    OUT p_kategori VARCHAR(50)
)

begin
    DECLARE p_nilai_rata DECIMAL (5, 2);

    SELECT AVG(nilai) INTO p_nilai_rata
    FROM nilai
    WHERE id_mahasiswa = p_id_mahasiswa;

    SET p_kategori = 
        CASE 
            WHEN p_nilai_rata >= 85 THEN 'sangat baik'
            WHEN p_nilai_rata >= 70 THEN 'baik'
            ELSE 'perlu peningkatan'
        END;
end;

CREATE PROCEDURE hitung_total_nilai(
    IN p_id_mahasiswa INT,
    OUT p_total_nilai INT
)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE nilai INT;
    DECLARE cur CURSOR FOR SELECT nilai FROM nilai WHERE id_mahasiswa = p_id_mahasiswa;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    SET p_total_nilai = 0;
    
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO nilai;
        IF done THEN
            LEAVE read_loop;
        END IF;
        SET p_total_nilai = p_total_nilai + nilai;
    END LOOP;
    CLOSE cur;
END;

CALL hitung_total_nilai(3, @total_nilai);
SELECT @total_nilai AS total_nilai;

trigger adalah sebuah objek database yang secara otomatis dieksekusi atau dipicu oleh peristiwa tertentu pada tabel. Trigger dapat digunakan untuk menjaga integritas data, melakukan audit, atau mengimplementasikan logika bisnis yang kompleks.
triger ada before dan after, contoh trigger adalah sebagai berikut:
CREATE TRIGGER sebelum_insert_nilai
BEFORE INSERT ON nilai 

CREATE TABLE log_nilai (
    id_log INT PRIMARY KEY AUTO_INCREMENT,
    id_mahasiswa INT,
    id_matakuliah INT,
    nilai INT,
    waktu TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TRIGGER after_insert_nilai
AFTER INSERT ON nilai
FOR EACH ROW
BEGIN
    INSERT INTO log_nilai (id_mahasiswa, id_matakuliah, nilai)
    VALUES (NEW.id_mahasiswa, NEW.id_matakuliah, NEW.nilai);
END;
INSERT INTO nilai (id_mahasiswa, id_matakuliah, nilai) VALUES (2, 3, -120);
SELECT * FROM nilai;
SELECT * FROM log_nilai;

CREATE TRIGGER before_update_nilai
BEFORE UPDATE ON nilai  
FOR EACH ROW
BEGIN
    IF NEW.nilai < 0 OR NEW.nilai > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Nilai harus berada dalam rentang 0 hingga 100';
    END IF;
END;
SELECT * FROM nilai;
SELECT * FROM log_nilai;

ALTER Table mahasiswa ADD rata_rata DECIMAL(5, 2);
CREATE TRIGGER before_update_nilai
BEFORE UPDATE ON nilai
for each ROW
begin
    DECLARE rata_rata DECIMAL(5, 2);
    SELECT AVG(nilai) INTO rata_rata
    FROM nilai
    WHERE id_mahasiswa = NEW.id_mahasiswa;

    UPDATE mahasiswa
    SET rata_rata = rata_rata
    WHERE id_mahasiswa = NEW.id_mahasiswa;  
end;
UPDATE nilai set nilai = 95 WHERE id_nilai = 1;
UPDATE INTO nilai (id_mahasiswa, id_matakuliah, nilai) VALUES (2, 3, -120);
SELECT * FROM mahasiswa;
SELECT * FROM log_nilai;

-- LATIHAN KONDISIONAL: CEK KELULUSAN

CREATE PROCEDURE cek_kelulusan (
    IN p_id_mahasiswa INT,
    OUT p_status_kelulusan VARCHAR(50)
)
BEGIN
    DECLARE p_nilai_rata DECIMAL(5, 2);
    
    SELECT AVG(nilai) INTO p_nilai_rata
    FROM nilai
    WHERE id_mahasiswa = p_id_mahasiswa;
    
    IF p_nilai_rata IS NULL THEN
        SET p_status_kelulusan = 'tidak ada nilai';
    ELSEIF p_nilai_rata >= 75 THEN
        SET p_status_kelulusan = 'lulus';
    ELSE
        SET p_status_kelulusan = 'tidak lulus';
    END IF;
END;

-- Test prosedur cek_kelulusan
CALL cek_kelulusan(1, @status_lulus);
SELECT @status_lulus AS status_kelulusan_mahasiswa_1;

CALL cek_kelulusan(2, @status_lulus);
SELECT @status_lulus AS status_kelulusan_mahasiswa_2;

CALL cek_kelulusan(3, @status_lulus);
SELECT @status_lulus AS status_kelulusan_mahasiswa_3;


-- LATIHAN LOOPING: TOTAL NILAI SEMUA MAHASISWA
CREATE PROCEDURE total_nilai_semua_mahasiswa (
    OUT p_total_nilai_keseluruhan INT
)
BEGIN
    DECLARE done INT DEFAULT FALSE;
    DECLARE p_id_mahasiswa INT;
    DECLARE p_nilai INT;
    DECLARE cur CURSOR FOR SELECT DISTINCT id_mahasiswa FROM nilai;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    
    SET p_total_nilai_keseluruhan = 0;
    
    OPEN cur;
    mahasiswa_loop: LOOP
        FETCH cur INTO p_id_mahasiswa;
        IF done THEN
            LEAVE mahasiswa_loop;
        END IF;
        
        -- Inner loop untuk menghitung total nilai per mahasiswa
        DECLARE nilai_done INT DEFAULT FALSE;
        DECLARE nilai_cursor CURSOR FOR 
            SELECT nilai FROM nilai WHERE id_mahasiswa = p_id_mahasiswa;
        DECLARE CONTINUE HANDLER FOR NOT FOUND SET nilai_done = TRUE;
        
        OPEN nilai_cursor;
        nilai_loop: LOOP
            FETCH nilai_cursor INTO p_nilai;
            IF nilai_done THEN
                LEAVE nilai_loop;
            END IF;
            SET p_total_nilai_keseluruhan = p_total_nilai_keseluruhan + p_nilai;
        END LOOP;
        CLOSE nilai_cursor;
        SET nilai_done = FALSE;
    END LOOP;
    CLOSE cur;
END;

-- Test prosedur total_nilai_semua_mahasiswa
CALL total_nilai_semua_mahasiswa(@total_semua);
SELECT @total_semua AS total_nilai_semua_mahasiswa;


-- LATIHAN ERROR HANDLING: CARI NAMA MATA KULIAH
-- Prosedur cari_nama_matakuliah: Mencari nama mata kuliah dengan error handling
CREATE PROCEDURE cari_nama_matakuliah (
    IN p_id_matakuliah INT,
    OUT p_nama_matakuliah VARCHAR(100),
    OUT p_pesan VARCHAR(255)
)
BEGIN
    DECLARE CONTINUE HANDLER FOR NOT FOUND
    BEGIN
        SET p_nama_matakuliah = NULL;
        SET p_pesan = 'Mata kuliah tidak ditemukan';
    END;
    
    SELECT nama_matakuliah INTO p_nama_matakuliah
    FROM matakuliah
    WHERE id_matakuliah = p_id_matakuliah;
    
    IF p_nama_matakuliah IS NOT NULL THEN
        SET p_pesan = 'Mata kuliah ditemukan';
    END IF;
END;

-- Test prosedur cari_nama_matakuliah
CALL cari_nama_matakuliah(1, @nama_mk, @pesan_mk);
SELECT @nama_mk AS nama_matakuliah, @pesan_mk AS pesan;

CALL cari_nama_matakuliah(2, @nama_mk, @pesan_mk);
SELECT @nama_mk AS nama_matakuliah, @pesan_mk AS pesan;

CALL cari_nama_matakuliah(99, @nama_mk, @pesan_mk);
SELECT @nama_mk AS nama_matakuliah, @pesan_mk AS pesan;


-- TRIGGER: BLOKIR PENGHAPUSAN NILAI DIBAWAH 50
-- Trigger BEFORE DELETE untuk memblokir penghapusan data dengan nilai < 50
DELIMITER //
CREATE TRIGGER blokir_hapus_nilai_dibawah_50
BEFORE DELETE ON nilai
FOR EACH ROW
BEGIN
    IF OLD.nilai < 50 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Tidak dapat menghapus nilai dibawah 50';
    END IF;
END //
DELIMITER ;
INSERT INTO nilai (id_mahasiswa, id_matakuliah, nilai) VALUES (1, 3, 45);

-- TRIGGER: LOG PENGHAPUSAN DATA
-- Trigger AFTER DELETE untuk mencatat data yang dihapus
DELIMITER //
CREATE TRIGGER log_hapus_nilai
AFTER DELETE ON nilai
FOR EACH ROW
BEGIN
    INSERT INTO log_nilai (id_mahasiswa, id_matakuliah, nilai)
    VALUES (OLD.id_mahasiswa, OLD.id_matakuliah, OLD.nilai);
END //
DELIMITER ;

-- Test trigger log: menghapus data dan lihat hasilnya di log_nilai
-- DELETE FROM nilai WHERE id_nilai = 2;
-- SELECT * FROM log_nilai;

-- =====================================================
-- KOLOM TAMBAHAN: TOTAL NILAI DI TABEL MAHASISWA
-- =====================================================
-- Tambahkan kolom total_nilai ke tabel mahasiswa jika belum ada
ALTER TABLE mahasiswa ADD COLUMN IF NOT EXISTS total_nilai INT DEFAULT 0;

-- =====================================================
-- TRIGGER: UPDATE TOTAL NILAI PADA TABEL MAHASISWA
-- =====================================================
-- Trigger BEFORE UPDATE untuk memperbarui total_nilai di tabel mahasiswa
DELIMITER //
CREATE TRIGGER update_total_nilai_mahasiswa
BEFORE UPDATE ON nilai
FOR EACH ROW
BEGIN
    DECLARE p_total_nilai INT;
    
    -- Hitung total nilai untuk mahasiswa
    SELECT COALESCE(SUM(nilai), 0) INTO p_total_nilai
    FROM nilai
    WHERE id_mahasiswa = NEW.id_mahasiswa;
    
    -- Update tabel mahasiswa dengan total nilai baru
    UPDATE mahasiswa
    SET total_nilai = p_total_nilai
    WHERE id_mahasiswa = NEW.id_mahasiswa;
END //
DELIMITER ;

-- Trigger AFTER INSERT untuk update total_nilai saat INSERT
DELIMITER //
CREATE TRIGGER insert_total_nilai_mahasiswa
AFTER INSERT ON nilai
FOR EACH ROW
BEGIN
    DECLARE p_total_nilai INT;
    
    -- Hitung total nilai untuk mahasiswa
    SELECT COALESCE(SUM(nilai), 0) INTO p_total_nilai
    FROM nilai
    WHERE id_mahasiswa = NEW.id_mahasiswa;
    
    -- Update tabel mahasiswa dengan total nilai baru
    UPDATE mahasiswa
    SET total_nilai = p_total_nilai
    WHERE id_mahasiswa = NEW.id_mahasiswa;
END //
DELIMITER ;

SELECT * FROM mahasiswa;
