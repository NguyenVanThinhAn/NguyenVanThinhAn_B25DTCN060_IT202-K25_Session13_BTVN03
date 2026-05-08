SET SQL_SAFE_UPDATES = false;
DROP DATABASE test;
CREATE DATABASE test;

USE test;

CREATE TABLE Medicines(
	medi_id INT primary key auto_increment,
    medi_name varchar(255),
    price decimal(10,4)
);

CREATE TABLE Price_Changes_Log(
	log_id INT primary key auto_increment,
    update_type varchar(50) check(update_type IN("TĂNG GIÁ","GIẢM GIÁ")),
    old_price_record decimal(10,4),
    new_price_record decimal(10,4),
    price_difference decimal(10,4)
);

INSERT INTO Medicines (medi_name, price) VALUES
('Paracetamol 500mg', 1.5000),
('Amoxicillin 250mg', 2.7500),
('Ibuprofen 400mg', 3.2000),
('Cetirizine 10mg', 1.8000),
('Omeprazole 20mg', 4.5000),
('Metformin 500mg', 2.1000),
('Aspirin 100mg', 1.2000),
('Azithromycin 500mg', 5.7500),
('Vitamin C 1000mg', 0.9000),
('Loratadine 10mg', 1.6000);

DELIMITER //
CREATE TRIGGER medicines_price_log
BEFORE UPDATE
ON Medicines
FOR EACH ROW

BEGIN
	DECLARE out_price_change_msg varchar(255);
    DECLARE price_diff decimal(10,4);
    
	IF old.price = new.price THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = "Thay đổi giá mới phải khác giá cũ";
	ELSEIF old.price < new.price THEN
		SET out_price_change_msg = "TĂNG GIÁ";
        SET price_diff = new.price - old.price;
	ELSE
		SET out_price_change_msg = "GIẢM GIÁ";
        SET price_diff = old.price - new.price;
    END IF;
    
    INSERT INTO Price_Changes_Log(update_type,old_price_record,new_price_record,price_difference)
    VALUES(out_price_change_msg,old.price,new.price,price_diff);
END //

DELIMITER ;

UPDATE Medicines
SET price = price * 1.1;

UPDATE Medicines
SET price = price * 0.9
LIMIT 3;

SELECT *
FROM Price_Changes_Log;