-- task1
USE library_lab;

SET @search_book_id = 801;
SET @out_title = NULL, @out_price = NULL, @out_stock = NULL;

SELECT title, price, stock
INTO @out_title, @out_price, @out_stock
FROM books
WHERE book_id = @search_book_id;

SELECT
  @search_book_id AS book_id,
  @out_title AS title,
  @out_price AS price,
  @out_stock AS stock;

-- task 2
USE library_lab;

DELIMITER //
CREATE PROCEDURE e12_book_lookup(IN p_book_id INT)
BEGIN
    DECLARE v_title VARCHAR(100);
    DECLARE v_price DECIMAL(6,2);
    DECLARE v_stock INT;
    DECLARE v_found BOOLEAN DEFAULT TRUE;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = FALSE;

    SELECT title, price, stock
    INTO v_title, v_price, v_stock
    FROM books
    WHERE book_id = p_book_id;

    IF v_found THEN
        SELECT p_book_id AS book_id, v_title AS title, v_price AS price, v_stock AS stock;
    ELSE
        SELECT p_book_id AS book_id, 'Book not found' AS message;
    END IF;
END //
DELIMITER ;

-- valid
CALL e12_book_lookup(801);
-- invalid
CALL e12_book_lookup(9999);

-- task 3
USE library_lab;

DELIMITER //
CREATE PROCEDURE e12_book_cursor_stats()
BEGIN
    DECLARE done BOOLEAN DEFAULT FALSE;
    DECLARE v_stock INT;
    DECLARE n_titles INT DEFAULT 0;
    DECLARE total_stock_copies INT DEFAULT 0;

    DECLARE cur_books CURSOR FOR
        SELECT stock FROM books WHERE book_id IS NOT NULL;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;

    OPEN cur_books;

    read_loop: LOOP
        FETCH cur_books INTO v_stock;
        IF done THEN
            LEAVE read_loop;
        END IF;

        SET n_titles = n_titles + 1;
        SET total_stock_copies = total_stock_copies + v_stock;
    END LOOP read_loop;

    CLOSE cur_books;

    SELECT n_titles AS number_of_titles, total_stock_copies AS total_copies_in_stock;
END //
DELIMITER ;

CALL e12_book_cursor_stats();

-- verification
SELECT COUNT(*) AS verify_titles FROM books WHERE book_id IS NOT NULL;
SELECT SUM(stock) AS verify_total_copies FROM books WHERE book_id IS NOT NULL;
