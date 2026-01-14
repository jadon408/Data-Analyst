CREATE DATABASE customer_segmentation;
USE customer_segmentation;
CREATE TABLE customers (
customer_id INT PRIMARY KEY,
name VARCHAR(100),
email VARCHAR(100),
city VARCHAR(50),
created_at DATE
);
CREATE TABLE orders (
order_id INT PRIMARY KEY,
customer_id INT,
order_date DATE,
order_amount DECIMAL(10,2),
FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO customers VALUES
(1, 'Amit Kumar', 'amit@gmail.com', 'Delhi', '1999-03-24'),
(2, 'Neha Verma', 'neha@gmail.com', 'Mumbai', '2023-02-15'),
(3, 'Rahul Mehta', 'rahul@gmail.com', 'Ahmedabad', '2023-03-20'),
(4, 'Pooja Singh', 'pooja@gmail.com', 'Jaipur', '2023-04-05'),
(5, 'Rohit Gupta', 'rohit@gmail.com', 'Bangalore', '2023-05-18'),
(6, 'Sneha Patel', 'sneha@gmail.com', 'Surat', '2023-06-25');

INSERT INTO orders VALUES
(101, 1, '2023-06-01', 1200),
(102, 1, '2023-06-10', 1800),
(103, 2, '2023-06-15', 9000),
(104, 2, '2023-06-20', 8500),
(105, 3, '2023-06-25', 2500),
(106, 4, '2023-07-01', 400),
(107, 5, '2023-07-05', 15000),
(108, 5, '2023-07-10', 12000),
(109, 6, '2023-07-12', 3000);

CREATE VIEW customer_metrics AS
SELECT
    c.customer_id,
    c.name,
    COUNT(o.order_id) AS total_orders,
    COALESCE(SUM(o.order_amount), 0) AS total_spend
FROM customers c
LEFT JOIN orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.name;

CREATE VIEW customer_ranked AS
SELECT *,
       NTILE(3) OVER (ORDER BY total_spend) AS spend_group
FROM customer_metrics;

CREATE VIEW customer_segments AS
SELECT
    customer_id,
    name,
    total_orders,
    total_spend,
    CASE
        WHEN spend_group = 1 THEN 'Bronze'
        WHEN spend_group = 2 THEN 'Silver'
        WHEN spend_group = 3 THEN 'Gold'
    END AS segment
FROM customer_ranked;

SELECT
    segment,
    COUNT(*) AS customer_count,
    ROUND(AVG(total_spend), 2) AS avg_spend,
    ROUND(AVG(total_orders), 2) AS avg_orders
FROM customer_segments
GROUP BY segment;

SELECT * FROM customer_segments;






