-- Q1
SELECT status, COUNT(*) AS trans_cnt
FROM cleaned_transactions
GROUP BY status
ORDER BY trans_cnt DESC
;

-- Q2
SELECT merchant_name, SUM(amount_usd) AS capt_gmv_by_merchant
from cleaned_transactions
where status = 'captured'
GROUP BY merchant_name
ORDER BY capt_gmv_by_merchant DESC
;

-- Q3
SELECT merchant_name, SUM(amount_usd) as capt_gmv_by_merchant
from cleaned_transactions
WHERE status = 'captured'
GROUP BY merchant_name
ORDER BY capt_gmv_by_merchant DESC
limit 10
;

-- Q4
SELECT transaction_date, SUM(amount_usd) AS total_gmv_usd, SUM(CASE WHEN status = 'captured' then 1 ELSE 0 END) AS success_trans
FROM cleaned_transactions
GROUP BY transaction_date
ORDER BY transaction_date
;

-- Q5
select merchant_name,
       SUM(CASE WHEN status = 'chargeback' THEN 1 ELSE 0 END) AS chargeback_count,
       COUNT(*) AS total_transactions,
       SUM(CASE WHEN status = 'chargeback' THEN 1 ELSE 0 END) * 1.0 / COUNT(*) AS chargeback_ratio
FROM cleaned_transactions
group by merchant_name
having SUM(CASE WHEN status = 'chargeback' THEN 1 ELSE 0 END) * 1.0 / COUNT(*) > 0.01
ORDER BY chargeback_ratio desc
;

-- Q6
SELECT gateway_region AS region, AVG(risk_score) AS avg_risk_score, COUNT(*) AS trans_cnt
FROM cleaned_transactions
GROUP BY gateway_region
HAVING AVG(risk_score) > 50 AND COUNT(*) > 20
;

-- Q7
SELECT user_id, transaction_date, COUNT(*) AS issue_count
FROM cleaned_transactions
where status in ('failed', 'chargeback')
group by user_id, transaction_date
having COUNT(*) >= 3
;

-- Q8
SELECT merchant_name,
       SUM(CASE WHEN status = 'chargeback' THEN 1 ELSE 0 END) AS chargeback_count,
       COUNT(DISTINCT CASE WHEN status = 'chargeback' THEN user_id ELSE NULL END) AS unique_affected_users,
       SUM(CASE WHEN status = 'chargeback' THEN amount_usd ELSE 0 END) AS chargeback_amount
FROM cleaned_transactions
GROUP BY merchant_name
ORDER BY chargeback_amount desc
