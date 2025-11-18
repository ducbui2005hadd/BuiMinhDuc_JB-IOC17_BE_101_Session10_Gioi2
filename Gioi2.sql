CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT NOT NULL CHECK (quantity > 0)
);

CREATE FUNCTION update_product_stock()
RETURNS TRIGGER AS $$
BEGIN
    RAISE NOTICE 'Trigger "%" đang chạy cho sự kiện: %', TG_NAME, TG_OP;

    IF (TG_OP = 'INSERT') THEN
        UPDATE products
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;
        RETURN NEW;

    ELSIF (TG_OP = 'DELETE') THEN
        UPDATE products
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;
        RETURN OLD;

    ELSIF (TG_OP = 'UPDATE') THEN
        IF NEW.product_id = OLD.product_id THEN
            UPDATE products
            SET stock = stock - (NEW.quantity - OLD.quantity)
            WHERE id = NEW.product_id;
        ELSE
            UPDATE products
            SET stock = stock + OLD.quantity
            WHERE id = OLD.product_id;
			
            UPDATE products
            SET stock = stock - NEW.quantity
            WHERE id = NEW.product_id;
        END IF;
        
        RETURN NEW;
    END IF;
    
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_stock
    AFTER INSERT OR UPDATE OR DELETE ON orders 
    FOR EACH ROW             
    EXECUTE FUNCTION update_product_stock();


INSERT INTO products (name, stock) VALUES ('Laptop Dell XPS', 100);
INSERT INTO products (name, stock) VALUES ('Chuột Logitech', 50);

SELECT * FROM products;

INSERT INTO orders (product_id, quantity) VALUES (1, 5); 

SELECT * FROM products;

UPDATE orders
SET quantity = 8
WHERE product_id = 1;

SELECT * FROM products;

UPDATE orders
SET product_id = 2, quantity = 2 
WHERE product_id = 1;

SELECT * FROM products;

DELETE FROM orders
WHERE product_id = 2;

SELECT * FROM products;