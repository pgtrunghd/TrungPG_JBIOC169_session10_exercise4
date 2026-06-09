CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(id),
    quantity INT NOT NULL
);

CREATE OR REPLACE FUNCTION update_product_stock()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'INSERT') THEN
        UPDATE products 
        SET stock = stock - NEW.quantity
        WHERE id = NEW.product_id;
        RETURN NEW;

    ELSIF (TG_OP = 'UPDATE') THEN
        UPDATE products 
        SET stock = stock - (NEW.quantity - OLD.quantity)
        WHERE id = NEW.product_id;
        RETURN NEW;

    ELSIF (TG_OP = 'DELETE') THEN
        UPDATE products 
        SET stock = stock + OLD.quantity
        WHERE id = OLD.product_id;
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_manage_stock
AFTER INSERT OR UPDATE OR DELETE ON orders
FOR EACH ROW
EXECUTE FUNCTION update_product_stock();

INSERT INTO products (name, stock) VALUES 
('iPhone 15 Pro', 50),
('Samsung Galaxy S24', 50);

INSERT INTO orders (product_id, quantity) VALUES (1, 5);

UPDATE orders SET quantity = 8 WHERE id = 1;

DELETE FROM orders WHERE id = 1;

SELECT * FROM products;