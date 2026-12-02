-- Run once in a new disposable Oracle schema.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK
CREATE TYPE size_varray AS VARRAY(10) OF VARCHAR2(50);
/
CREATE TYPE color_varray AS VARRAY(10) OF VARCHAR2(50);
/

CREATE TYPE user_t AS OBJECT (
  user_id   NUMBER(5),
  name      VARCHAR2(50),
  email     VARCHAR2(50),
  phone     VARCHAR2(50),
  address   VARCHAR2(50)
) NOT FINAL;
/

CREATE TYPE customer_t UNDER user_t (
  loyalty_points   NUMBER(5),
  membership_level VARCHAR2(50)
);
/

CREATE TYPE staff_t UNDER user_t (
  role   VARCHAR2(50),
  salary NUMBER(7,2)
);
/

CREATE TYPE supplier_t AS OBJECT (
  supplier_id  NUMBER(5),
  name         VARCHAR2(50),
  contact_info VARCHAR2(50)
);
/

CREATE TYPE product_t AS OBJECT (
  product_id   NUMBER(5),
  name         VARCHAR2(50),
  brand        VARCHAR2(50),
  price        NUMBER(7,2),
  description  VARCHAR2(50),
  sizes        size_varray,
  colors       color_varray,
  supplier_ref REF supplier_t
);
/

CREATE TYPE order_t AS OBJECT (
  order_id     NUMBER(5),
  customer_ref REF user_t,
  order_date   TIMESTAMP,
  status       VARCHAR2(50),
  total_amount NUMBER(7,2)
);
/

CREATE TYPE order_item_t AS OBJECT (
  orderItem_id NUMBER(5),
  order_id     NUMBER(5),
  product_ref  REF product_t,
  quantity     NUMBER(5),
  unit_price   NUMBER(7,2),
  discount     NUMBER(7,2)
);
/

CREATE TYPE inventory_t AS OBJECT (
  id                NUMBER(5),
  product_ref       REF product_t,
  staff_ref         REF user_t,
  stock_level       NUMBER(5),
  reorder_threshold NUMBER(5),
  last_restocked    TIMESTAMP
);
/

-- ===============================================================
-- 3. Create sequences
-- ===============================================================
CREATE SEQUENCE user_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE supplier_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE product_seq START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE order_seq START WITH 101 INCREMENT BY 1;
CREATE SEQUENCE orderitem_seq START WITH 1 INCREMENT BY 1;

-- ===============================================================
-- 4. Create object tables
-- ===============================================================
CREATE TABLE users OF user_t (
  PRIMARY KEY (user_id),
  email UNIQUE CHECK (email LIKE '%@example.invalid')
);

CREATE TABLE suppliers OF supplier_t (
  PRIMARY KEY (supplier_id)
);

CREATE TABLE products OF product_t (
  PRIMARY KEY (product_id),
  SCOPE FOR (supplier_ref) IS suppliers
);

CREATE TABLE orders OF order_t (
  PRIMARY KEY (order_id),
  SCOPE FOR (customer_ref) IS users
);

CREATE TABLE orderitem OF order_item_t (
  PRIMARY KEY (orderItem_id),
  SCOPE FOR (product_ref) IS products,
  FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE inventory OF inventory_t (
  PRIMARY KEY (id),
  SCOPE FOR (product_ref) IS products,
  SCOPE FOR (staff_ref) IS users
);

-- ===============================================================
-- 5. Triggers
-- ===============================================================
CREATE OR REPLACE TRIGGER chk_staff_inventory
BEFORE INSERT OR UPDATE ON inventory
FOR EACH ROW
DECLARE
  v_role VARCHAR2(20);
BEGIN
  SELECT TREAT(VALUE(u) AS staff_t).role
  INTO v_role
  FROM users u
  WHERE REF(u) = :NEW.staff_ref;
  IF v_role IS NULL OR v_role <> 'STAFF' THEN
    RAISE_APPLICATION_ERROR(-20001, 'Only STAFF can manage inventory.');
  END IF;
END;
/

CREATE OR REPLACE TRIGGER chk_customer_order
BEFORE INSERT OR UPDATE ON orders
FOR EACH ROW
DECLARE
  v_role VARCHAR2(20);
BEGIN
  SELECT TREAT(VALUE(u) AS customer_t).membership_level
  INTO v_role
  FROM users u
  WHERE REF(u) = :NEW.customer_ref;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    RAISE_APPLICATION_ERROR(-20002, 'Only CUSTOMERS can place orders.');
END;
/

-- ===============================================================
-- 5b. Stored Function + Procedure
-- ===============================================================
CREATE OR REPLACE FUNCTION calc_order_total(p_order_id NUMBER)
RETURN NUMBER IS
  v_total NUMBER;
BEGIN
  SELECT SUM(oi.quantity * oi.unit_price * (1 - NVL(oi.discount,0)))
    INTO v_total
    FROM orderitem oi
   WHERE oi.order_id = p_order_id;
  RETURN NVL(v_total, 0);
END;
/

CREATE OR REPLACE PROCEDURE update_all_order_totals IS
BEGIN
  FOR r IN (SELECT order_id FROM orders) LOOP
    UPDATE orders
       SET total_amount = calc_order_total(r.order_id)
     WHERE order_id = r.order_id;
  END LOOP;
END;
/

-- ===============================================================
-- 6. Data Inserts
-- ===============================================================

-- Users
INSERT INTO users VALUES(customer_t(user_seq.NEXTVAL,'Demo User 01','user01@example.invalid','202-555-0101','Demo Region',100,'Gold'));
INSERT INTO users VALUES(customer_t(user_seq.NEXTVAL,'Demo User 02','user02@example.invalid','202-555-0102','Demo Region',50,'Silver'));
INSERT INTO users VALUES(customer_t(user_seq.NEXTVAL,'Demo User 03','user03@example.invalid','202-555-0103','Demo Region',80,'Gold'));
INSERT INTO users VALUES(customer_t(user_seq.NEXTVAL,'Demo User 04','user04@example.invalid','202-555-0104','Demo Region',70,'Silver'));
INSERT INTO users VALUES(customer_t(user_seq.NEXTVAL,'Demo User 05','user05@example.invalid','202-555-0105','Demo Region',60,'Bronze'));
INSERT INTO users VALUES(customer_t(user_seq.NEXTVAL,'Demo User 06','user06@example.invalid','202-555-0106','Demo Region',200,'Platinum'));
INSERT INTO users VALUES(customer_t(user_seq.NEXTVAL,'Demo User 07','user07@example.invalid','202-555-0107','Demo Region',250,'Platinum'));
INSERT INTO users VALUES(customer_t(user_seq.NEXTVAL,'Demo User 08','user08@example.invalid','202-555-0108','Demo Region',180,'Gold'));
INSERT INTO users VALUES(customer_t(user_seq.NEXTVAL,'Demo User 09','user09@example.invalid','202-555-0109','Demo Region',120,'Gold'));

INSERT INTO users VALUES(staff_t(user_seq.NEXTVAL,'Demo User 10','user10@example.invalid','202-555-0110','Demo Region','STAFF',1200));
INSERT INTO users VALUES(staff_t(user_seq.NEXTVAL,'Demo User 11','user11@example.invalid','202-555-0111','Demo Region','STAFF',1100));
INSERT INTO users VALUES(staff_t(user_seq.NEXTVAL,'Demo User 12','user12@example.invalid','202-555-0112','Demo Region','STAFF',1000));

-- Suppliers
INSERT INTO suppliers VALUES(supplier_t(supplier_seq.NEXTVAL,'Demo Supplier 1','supplier1@example.invalid'));
INSERT INTO suppliers VALUES(supplier_t(supplier_seq.NEXTVAL,'Demo Supplier 2','supplier2@example.invalid'));
INSERT INTO suppliers VALUES(supplier_t(supplier_seq.NEXTVAL,'Demo Supplier 3','supplier3@example.invalid'));
INSERT INTO suppliers VALUES(supplier_t(supplier_seq.NEXTVAL,'Demo Supplier 4','supplier4@example.invalid'));
INSERT INTO suppliers VALUES(supplier_t(supplier_seq.NEXTVAL,'Demo Supplier 5','supplier5@example.invalid'));

-- Products (10)
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'Predator Boots','Demo Supplier 1',180,'Firm ground boots',
  size_varray('40','41','42'),color_varray('black','red'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 1')));
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'Home Jersey','Demo Supplier 2',80,'Club Jersey',
  size_varray('S','M','L'),color_varray('blue','white'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 2')));
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'Goalkeeper Gloves','Demo Supplier 3',55,'Grip gloves',
  size_varray('M','L'),color_varray('yellow','black'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 3')));
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'Training Shorts','Demo Supplier 5',45,'Breathable shorts',
  size_varray('S','M','L','XL'),color_varray('black','white'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 5')));
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'Women Fit Jersey','Demo Supplier 2',70,'Slim-fit jersey',
  size_varray('S','M','L'),color_varray('pink','white'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 2')));
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'FIFA Pro Ball','Demo Supplier 1',120,'Match ball size 5',
  size_varray('5'),color_varray('white','black'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 1')));
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'Training Cones (20 pcs)','Demo Supplier 2',25,'Agility cones',
  size_varray('STD'),color_varray('orange'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 2')));
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'Shin Guards','Demo Supplier 4',35,'Protective shin guards',
  size_varray('M','L'),color_varray('black'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 4')));
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'Agility Ladder','Demo Supplier 3',40,'Speed training ladder',
  size_varray('STD'),color_varray('yellow'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 3')));
INSERT INTO products VALUES(product_t(product_seq.NEXTVAL,'Whistle','Demo Supplier 4',10,'Coach whistle',
  size_varray('STD'),color_varray('silver'),(SELECT REF(s) FROM suppliers s WHERE s.name='Demo Supplier 4')));

-- Orders (6 total, no items here)
INSERT INTO orders VALUES(order_t(order_seq.NEXTVAL,(SELECT REF(u) FROM users u WHERE u.name='Demo User 01'),SYSTIMESTAMP,'Pending',NULL));
INSERT INTO orders VALUES(order_t(order_seq.NEXTVAL,(SELECT REF(u) FROM users u WHERE u.name='Demo User 02'),SYSTIMESTAMP,'Completed',NULL));
INSERT INTO orders VALUES(order_t(order_seq.NEXTVAL,(SELECT REF(u) FROM users u WHERE u.name='Demo User 04'),SYSTIMESTAMP,'Processing',NULL));
INSERT INTO orders VALUES(order_t(order_seq.NEXTVAL,(SELECT REF(u) FROM users u WHERE u.name='Demo User 03'),SYSTIMESTAMP,'Completed',NULL));
INSERT INTO orders VALUES(order_t(order_seq.NEXTVAL,(SELECT REF(u) FROM users u WHERE u.name='Demo User 04'),SYSTIMESTAMP,'Pending',NULL));
INSERT INTO orders VALUES(order_t(order_seq.NEXTVAL,(SELECT REF(u) FROM users u WHERE u.name='Demo User 05'),SYSTIMESTAMP,'Completed',NULL));

-- OrderItems
-- Order 101 (Mg Mg)
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,101,(SELECT REF(p) FROM products p WHERE p.name='Predator Boots'),2,180,0));
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,101,(SELECT REF(p) FROM products p WHERE p.name='Home Jersey'),1,80,0.1));

-- Order 102 (Ko Ko)
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,102,(SELECT REF(p) FROM products p WHERE p.name='Goalkeeper Gloves'),1,55,0));
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,102,(SELECT REF(p) FROM products p WHERE p.name='FIFA Pro Ball'),1,120,0.05));

-- Order 103 (Aung Aung)
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,103,(SELECT REF(p) FROM products p WHERE p.name='Training Cones (20 pcs)'),3,25,0));
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,103,(SELECT REF(p) FROM products p WHERE p.name='Shin Guards'),2,35,0.05));

-- Order 104 (Hla Hla)
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,104,(SELECT REF(p) FROM products p WHERE p.name='Agility Ladder'),1,40,0));

-- Order 105 (Aung Aung)
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,105,(SELECT REF(p) FROM products p WHERE p.name='Training Shorts'),1,45,0));
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,105,(SELECT REF(p) FROM products p WHERE p.name='Women Fit Jersey'),2,70,0));
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,105,(SELECT REF(p) FROM products p WHERE p.name='Whistle'),2,10,0));

-- Order 106 (Mya Mya)
INSERT INTO orderitem VALUES(order_item_t(orderitem_seq.NEXTVAL,106,(SELECT REF(p) FROM products p WHERE p.name='Training Cones (20 pcs)'),2,25,0));

-- Inventory (10 products)
INSERT INTO inventory VALUES(inventory_t(1,(SELECT REF(p) FROM products p WHERE p.name='Predator Boots'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 10'),20,5,SYSTIMESTAMP));
INSERT INTO inventory VALUES(inventory_t(2,(SELECT REF(p) FROM products p WHERE p.name='Home Jersey'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 11'),35,5,SYSTIMESTAMP));
INSERT INTO inventory VALUES(inventory_t(3,(SELECT REF(p) FROM products p WHERE p.name='Goalkeeper Gloves'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 12'),15,5,SYSTIMESTAMP));
INSERT INTO inventory VALUES(inventory_t(4,(SELECT REF(p) FROM products p WHERE p.name='Training Shorts'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 10'),25,5,SYSTIMESTAMP));
INSERT INTO inventory VALUES(inventory_t(5,(SELECT REF(p) FROM products p WHERE p.name='Women Fit Jersey'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 11'),30,5,SYSTIMESTAMP));
INSERT INTO inventory VALUES(inventory_t(6,(SELECT REF(p) FROM products p WHERE p.name='FIFA Pro Ball'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 12'),10,5,SYSTIMESTAMP));
INSERT INTO inventory VALUES(inventory_t(7,(SELECT REF(p) FROM products p WHERE p.name='Training Cones (20 pcs)'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 10'),50,5,SYSTIMESTAMP));
INSERT INTO inventory VALUES(inventory_t(8,(SELECT REF(p) FROM products p WHERE p.name='Shin Guards'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 11'),25,5,SYSTIMESTAMP));
INSERT INTO inventory VALUES(inventory_t(9,(SELECT REF(p) FROM products p WHERE p.name='Agility Ladder'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 12'),18,5,SYSTIMESTAMP));
INSERT INTO inventory VALUES(inventory_t(10,(SELECT REF(p) FROM products p WHERE p.name='Whistle'),(SELECT REF(u) FROM users u WHERE u.name='Demo User 10'),40,5,SYSTIMESTAMP));

COMMIT;
