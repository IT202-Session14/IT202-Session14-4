DELIMITER //
CREATE PROCEDURE process_payment(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_status VARCHAR(100)
)
BEGIN
    DECLARE v_balance DECIMAL(18,2);
    START TRANSACTION;
    IF p_amount <= 0 THEN
        ROLLBACK;
        SET p_status = 'phai lon hon 0';
    ELSE
        SELECT balance INTO v_balance 
        FROM wallets 
        WHERE patient_id = p_patient_id;
        IF v_balance < p_amount THEN
		ROLLBACK;
		SET p_status = 'so du khong du';
        ELSE
            UPDATE wallets 
            SET balance = balance - p_amount 
            WHERE patient_id = p_patient_id;
            UPDATE patient_invoices 
            SET total_due = total_due - p_amount
            WHERE patient_id = p_patient_id;
            COMMIT;
            SET p_status = 'thanh toan thanh cong';
        END IF;
    END IF;

END //

DELIMITER ;