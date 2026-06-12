--Q1

CREATE TABLE transactions
(
    transaction_id INT PRIMARY KEY,
    merchant_id INT,
    credit_card_id INT,
    amount INT,
    transaction_timestamp TIMESTAMP
);

INSERT INTO transactions
VALUES
(1, 101, 1, 100, '2022-09-25 12:00:00'),
(2, 101, 1, 100, '2022-09-25 12:08:00'),
(3, 101, 1, 100, '2022-09-25 12:28:00'),
(4, 102, 2, 300, '2022-09-25 12:00:00'),
(6, 102, 2, 400, '2022-09-25 14:00:00');


WITH cte AS
(
    SELECT *,
           LAG(transaction_timestamp) OVER
           (
               PARTITION BY merchant_id,
                            credit_card_id,
                            amount
               ORDER BY transaction_timestamp
           ) AS prev_time
    FROM transactions
)
SELECT COUNT(*) AS payment_count
FROM cte
WHERE transaction_timestamp - prev_time
      <= INTERVAL '10 minutes';


--Q2
CREATE TABLE user_actions
(
    user_id INT,
    event_id INT,
    event_type VARCHAR(20),
    event_date TIMESTAMP
);

INSERT INTO user_actions
VALUES
(445, 7765, 'sign-in', '2022-06-05 12:00:00'),
(742, 6458, 'sign-in', '2022-06-10 12:00:00'),
(648, 3124, 'like', '2022-06-18 12:00:00'),
(445, 3634, 'like', '2022-07-05 12:00:00'),
(742, 1374, 'comment', '2022-07-15 12:00:00'),
(999, 5555, 'sign-in', '2022-07-20 12:00:00');

SELECT
    7 AS month,
    COUNT(DISTINCT july.user_id) AS monthly_active_users
FROM user_actions july
JOIN user_actions june
ON july.user_id = june.user_id
WHERE EXTRACT(MONTH FROM july.event_date) = 7
  AND EXTRACT(YEAR FROM july.event_date) = 2022
  AND EXTRACT(MONTH FROM june.event_date) = 6
  AND EXTRACT(YEAR FROM june.event_date) = 2022;


--Q3
CREATE TABLE Submissions
(
    sub_id INT,
    parent_id INT
);

INSERT INTO Submissions (sub_id, parent_id)
VALUES
(1, NULL),
(2, NULL),
(1, NULL),
(12, NULL),
(3, 1),
(5, 2),
(3, 1),
(4, 1),
(9, 1),
(10, 2),
(6, 7);

WITH posts AS
(
    SELECT DISTINCT sub_id AS post_id
    FROM Submissions
    WHERE parent_id IS NULL
)
SELECT
    p.post_id,
    COUNT(DISTINCT s.sub_id) AS number_of_comments
FROM posts p
LEFT JOIN Submissions s
       ON p.post_id = s.parent_id
GROUP BY p.post_id
ORDER BY p.post_id;