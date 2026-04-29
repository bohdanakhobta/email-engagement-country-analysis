WITH not_count_metrics AS ( -- accounts: dimensions + account_cnt
  SELECT
    s.date AS date,
    sp.country AS country,
    a.send_interval,
    a.is_verified,
    a.is_unsubscribed,
    COUNT(DISTINCT a.id) AS account_cnt
  FROM `DA.account` a
  JOIN `DA.account_session` acs
    ON a.id = acs.account_id
  JOIN `DA.session` s
    ON acs.ga_session_id = s.ga_session_id
  JOIN `DA.session_params` sp
    ON acs.ga_session_id = sp.ga_session_id
  GROUP BY
    s.date,
    sp.country,
    a.send_interval,
    a.is_verified,
    a.is_unsubscribed
),

email_metrics AS ( -- emails: dimensions + email metrics
  SELECT
    DATE_ADD(s.date, INTERVAL ems.sent_date DAY) AS date,
    sp.country AS country,
    a.send_interval,
    a.is_verified,
    a.is_unsubscribed,
    COUNT(DISTINCT ems.id_message) AS sent_msg,
    COUNT(DISTINCT eo.id_message)  AS open_msg,
    COUNT(DISTINCT ev.id_message)  AS visit_msg
  FROM `DA.email_sent` ems
  JOIN `DA.account` a
    ON ems.id_account = a.id
  JOIN `DA.account_session` acs
    ON a.id = acs.account_id
  JOIN `DA.session` s
    ON acs.ga_session_id = s.ga_session_id
  JOIN `DA.session_params` sp
    ON acs.ga_session_id = sp.ga_session_id
  LEFT JOIN `DA.email_open` eo
    ON ems.id_message = eo.id_message
  LEFT JOIN `DA.email_visit` ev
    ON ems.id_message = ev.id_message
  GROUP BY
    1,2,3,4,5
),

union_info AS ( -- UNION of account and email metrics
  SELECT
    date,
    country,
    send_interval,
    is_verified,
    is_unsubscribed,
    account_cnt,
    NULL AS sent_msg,
    NULL AS open_msg,
    NULL AS visit_msg
  FROM not_count_metrics

  UNION ALL

  SELECT
    date,
    country,
    send_interval,
    is_verified,
    is_unsubscribed,
    NULL AS account_cnt,
    sent_msg,
    open_msg,
    visit_msg
  FROM email_metrics
),

daily_metrics AS ( -- aggregation after UNION
  SELECT
    date,
    country,
    send_interval,
    is_verified,
    is_unsubscribed,
    SUM(account_cnt) AS account_cnt,
    SUM(sent_msg)    AS sent_msg,
    SUM(open_msg)    AS open_msg,
    SUM(visit_msg)   AS visit_msg
  FROM union_info
  GROUP BY 1,2,3,4,5
),

-- totals by country (window functions)
country_totals AS (
  SELECT
    date,
    country,
    send_interval,
    is_verified,
    is_unsubscribed,
    account_cnt,
    sent_msg,
    open_msg,
    visit_msg,
    SUM(account_cnt) OVER (PARTITION BY country) AS total_country_account_cnt,
    SUM(sent_msg) OVER (PARTITION BY country)    AS total_country_sent_cnt
  FROM daily_metrics
),

-- country rankings (window functions)
country_ranks AS (
  SELECT
    date,
    country,
    send_interval,
    is_verified,
    is_unsubscribed,
    account_cnt,
    sent_msg,
    open_msg,
    visit_msg,
    total_country_account_cnt,
    total_country_sent_cnt,
    DENSE_RANK() OVER (ORDER BY total_country_account_cnt DESC) AS rank_total_country_account_cnt,
    DENSE_RANK() OVER (ORDER BY total_country_sent_cnt DESC) AS rank_total_country_sent_cnt
  FROM country_totals
)

-- final result
SELECT
  date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed,
  account_cnt,
  sent_msg,
  open_msg,
  visit_msg,
  total_country_account_cnt,
  total_country_sent_cnt,
  rank_total_country_account_cnt,
  rank_total_country_sent_cnt
FROM country_ranks
WHERE
  rank_total_country_account_cnt <= 10
  OR rank_total_country_sent_cnt <= 10
ORDER BY
  date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed;
