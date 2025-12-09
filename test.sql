-- 設問1．すべてのユーザー情報を取得するSQLを書いてください
SELECT * FROM users;

-- 設問2．2024年に作成されたユーザーを取得するSQLを書いてください
SELECT * FROM `users` WHERE created_at BETWEEN '2024-01-01' AND '2024-12-31';

-- 設問3．30歳未満かつ女性のユーザーを取得するSQLを書いてください
SELECT * FROM `users` WHERE age < 30 AND gender = 'female';

-- 設問4．全商品の一覧(商品名と価格)を取得するSQLを書いてください
SELECT product_name, price FROM `products`;

-- 設問5．ordersとusersを結合し、ユーザー名と注文日を取得するSQLを書いてください
SELECT users.name, orders.order_date FROM orders JOIN users ON users.id = orders.user_id;

-- 設問6．order_itemsとproductsを結合し、各明細ごとに商品名と数量、単価、金額(単価×数量)を取得するSQLを書いてください
SELECT products.product_name, order_items.quantity, products.price, (products.price * order_items.quantity) AS '合計金額' FROM order_items JOIN products ON order_items.product_id = products.id;

-- 設問7．ユーザーごとの注文件数を取得するSQLを書いてください
SELECT users.name, COUNT(orders.user_id) AS 'ユーザーごとの注文件数' FROM users LEFT JOIN orders ON users.id = orders.user_id GROUP BY users.id;

-- 設問8．各ユーザーの総購入金額(明細の合計)を取得するSQLを書いてください
SELECT users.name, SUM(products.price * order_items.quantity) AS '総購入金額' 
FROM users 
JOIN orders ON users.id = orders.user_id 
JOIN order_items ON orders.id = order_items.order_id 
JOIN products ON order_items.product_id = products.id 
GROUP BY users.id;

-- 設問9．最も注文金額が高かったユーザーの名前と金額を取得するSQLを書いてください
SELECT users.name, SUM(products.price * order_items.quantity) AS 'Total_Amount' 
FROM users 
JOIN orders ON users.id = orders.user_id 
JOIN order_items ON orders.id = order_items.order_id 
JOIN products ON order_items.product_id = products.id 
GROUP BY users.id 
ORDER BY Total_Amount DESC 
LIMIT 1;

-- 設問10．各商品が何回注文されたか(order_itemsの合計数量)を取得するSQLを書いてください
SELECT products.product_name, COALESCE(SUM(order_items.quantity), 0) AS '合計注文回数' 
FROM products LEFT JOIN order_items ON products.id = order_items.product_id 
GROUP BY products.id;

-- 設問11．注文が1回もないユーザーを取得するSQLを書いてください
SELECT users.name 
FROM users 
LEFT JOIN orders ON users.id = orders.user_id 
WHERE orders.user_id IS NULL;

-- 設問12．1回の注文で2種類以上の商品を購入した注文のIDを取得するSQLを書いてください
SELECT order_id FROM order_items GROUP BY order_id HAVING COUNT(order_id) >= 2;

-- 設問13．「テレビ」という商品を注文したすべてのユーザー名を取得するSQLを書いてください
SELECT DISTINCT users.name 
FROM users 
JOIN orders ON users.id = orders.user_id 
JOIN order_items ON orders.id = order_items.order_id 
JOIN products ON order_items.product_id = products.id 
WHERE products.product_name = 'テレビ';

-- 設問14．明細ごとの注文日、ユーザー名、商品名、数量、合計金額を一覧で取得するSQLを書いてください
SELECT orders.order_date, users.name, products.product_name, order_items.quantity, (products.price * order_items.quantity) AS '合計金額' 
FROM order_items 
JOIN orders ON order_items.order_id = orders.id 
JOIN users ON orders.user_id = users.id 
JOIN products ON order_items.product_id = products.id;

-- 設問15．最も多く購入された商品(数量ベース)の商品名を取得するSQLを書いてください
SELECT products.product_name 
FROM order_items 
JOIN products ON order_items.product_id = products.id 
GROUP BY products.id 
ORDER BY SUM(order_items.quantity) DESC 
LIMIT 1;

-- 設問16．各月の注文件数を取得するSQLを書いてください(order_dateの年月を使う)
SELECT DATE_FORMAT(order_date, '%Y-%m') AS order_month, COUNT(orders.id) 
FROM orders 
GROUP BY order_month 
ORDER BY order_month;

-- 設問17．注文のない商品を取得するSQLを書いてください
SELECT products.product_name 
FROM products 
LEFT JOIN order_items ON products.id = order_items.product_id 
WHERE order_items.product_id IS NULL;

-- 設問18．order_items.product_idにインデックスを追加するSQLを書いてください
CREATE INDEX idx_product_id ON order_items(product_id);

-- 設問19．ユーザーごとの平均注文金額を取得するSQLを書いてください
SELECT 
    users.name,
    AVG(order_totals.total_amount) AS '平均注文金額'
FROM users 
JOIN(
    SELECT 
        orders.user_id,
        SUM(order_items.quantity * products.price) AS total_amount
    FROM orders 
    JOIN order_items ON orders.id = order_items.order_id
    JOIN products ON order_items.product_id = products.id
    GROUP BY orders.id
) AS order_totals 
ON users.id = order_totals.user_id
GROUP BY users.id;

-- 設問20．各ユーザーの最新注文日のみを取得するSQLを書いてください
SELECT users.name, MAX(orders.order_date) AS '最新注文日'
FROM users 
JOIN orders ON users.id = orders.user_id 
GROUP BY users.id;

-- 設問21．新規ユーザー「中村愛(25歳・女性・2025-06-01作成)」をusersテーブルに追加するSQLを書いてください
INSERT INTO users(id, name, age, gender, created_at)
VALUES (6, '中村愛', 25, 'female', '2025-06-01');

-- 設問22．商品「エアコン(価格：60000円)」をproductsテーブルに追加するSQLを書いてください
INSERT INTO products(id, product_name, price)
VALUES (6, 'エアコン', 60000);

-- 設問23．ユーザーIDが1の人が2025-06-10に行った新しい注文(orders)を追加するSQLを書いてください。注文IDは10とします。
INSERT INTO orders(id, user_id, order_date)
VALUES (10, 1, '2025-06-10');

-- 設問24．上記の注文(注文ID：10)に対して、「エアコン(商品ID：6)」を1つ購入したことを表すorder_itemsを追加するSQLを書いてください。
INSERT INTO order_items(id, order_id, product_id, quantity)
VALUES (10, 10, 6, 1);

-- 設問25．ユーザー「田中美咲」の年齢を23歳から24歳に更新するSQLを書いてください
UPDATE users
SET age = 24
WHERE id = 4;

-- 設問26．全ての商品価格を10%値上げするSQLを書いてください
UPDATE products
SET price = price * 1.10;

-- 設問27．2024年5月以前に行われた注文(orders)のorder_dateをすべて「2024-05-01」に統一する(更新する)SQLを書いてください
UPDATE orders
SET order_date = '2024-05-01'
WHERE order_date < '2024-05-01';

-- 設問28．ユーザー名が「高橋健一」のレコードをusersテーブルから削除するSQLを書いてください
DELETE FROM users
WHERE name = '高橋健一';

-- 設問29．注文IDが5の明細(order_items)をすべて削除するSQLを書いてください
DELETE FROM order_items
WHERE order_id = 5;

-- 設問30．一度も注文されたことがない商品をproductsテーブルから削除するSQLを書いてください
DELETE products
FROM products
LEFT JOIN order_items ON products.id = order_items.product_id
WHERE order_items.product_id IS NULL;