-- Each query below answers one help-desk management question.

-- 1. Total rows, unique ticket IDs, and tickets with missing IDs.
SELECT COUNT(*) AS ticket_rows,
       COUNT(DISTINCT ticket_id) AS unique_ticket_ids,
       SUM(missing_id_flag) AS rows_missing_ticket_id
FROM helpdesk_ticket;

-- 2. Tickets by priority. JOIN converts the numeric key into a readable label.
SELECT p.priority_name, COUNT(*) AS ticket_count
FROM helpdesk_ticket t
JOIN dim_priority p ON p.priority_id = t.priority_id
WHERE t.duplicate_id_flag = 0 AND missing_id_flag = 0
GROUP BY p.priority_name
ORDER BY ticket_count DESC, p.priority_name;

-- 3. Tickets by category/issue type. Keep every category so this total
-- reconciles with Python and Power BI.
SELECT c.category_name, COUNT(*) AS ticket_count
FROM helpdesk_ticket t
JOIN dim_category c ON c.category_id = t.category_id
WHERE t.duplicate_id_flag = 0 AND missing_id_flag = 0
GROUP BY c.category_name
ORDER BY ticket_count DESC, c.category_name;

-- HAVING concept example only: highlight categories with at least 10 tickets.
-- Do not use this filtered output as the all-category total.
SELECT c.category_name, COUNT(*) AS ticket_count
FROM helpdesk_ticket t
JOIN dim_category c ON c.category_id = t.category_id
WHERE t.duplicate_id_flag = 0 AND t.missing_id_flag = 0
GROUP BY c.category_name
HAVING COUNT(*) >= 10
ORDER BY ticket_count DESC, c.category_name;

-- 4. Average resolution time in hours (resolved tickets with valid durations only).
SELECT ROUND(AVG(resolution_hours), 2) AS average_resolution_hours,
       COUNT(resolution_hours) AS tickets_in_average
FROM helpdesk_ticket
WHERE resolution_hours IS NOT NULL
  AND status_id = (SELECT status_id FROM dim_status WHERE status_name = 'Resolved')
  AND resolved_at IS NOT NULL
  AND negative_duration_flag = 0
  AND duplicate_id_flag = 0 AND missing_id_flag = 0;

-- 5. SLA percentage uses the assumed project SLA policy unless a source SLA
-- outcome was provided. It is not official company policy.
SELECT COUNT(sla_breached) AS tickets_with_sla_result,
       SUM(CASE WHEN sla_breached = 1 THEN 1 ELSE 0 END) AS breached_tickets,
       ROUND(100 * SUM(CASE WHEN sla_breached = 1 THEN 1 ELSE 0 END)
                 / NULLIF(COUNT(sla_breached), 0), 2) AS sla_breach_percent
FROM helpdesk_ticket
WHERE duplicate_id_flag = 0 AND missing_id_flag = 0;

-- 6. Monthly ticket volume. TRUNC is an Oracle date/time function.
SELECT TRUNC(created_at, 'MM') AS ticket_month,
       COUNT(*) AS ticket_count
FROM helpdesk_ticket
WHERE created_at IS NOT NULL
  AND duplicate_id_flag = 0 AND missing_id_flag = 0
GROUP BY TRUNC(created_at, 'MM')
ORDER BY ticket_month;

-- 7. Reopened tickets and their percentage of valid unique-ID rows.
SELECT SUM(CASE WHEN reopened_flag = 1 THEN 1 ELSE 0 END) AS reopened_tickets,
       COUNT(*) AS ticket_count,
       ROUND(100 * SUM(CASE WHEN reopened_flag = 1 THEN 1 ELSE 0 END)
                 / NULLIF(COUNT(*), 0), 2) AS reopened_percent
FROM helpdesk_ticket
WHERE duplicate_id_flag = 0 AND missing_id_flag = 0;

-- 8. Unresolved tickets: status is not Resolved or no resolution time is present.
SELECT t.ticket_id, s.status_name, t.created_at, t.resolved_at,
       TRUNC(SYSTIMESTAMP AT TIME ZONE 'UTC') - CAST(t.created_at AS DATE) AS open_days
FROM helpdesk_ticket t
JOIN dim_status s ON s.status_id = t.status_id
WHERE (s.status_name <> 'Resolved' OR t.resolved_at IS NULL)
  AND t.duplicate_id_flag = 0 AND missing_id_flag = 0
ORDER BY t.created_at NULLS LAST;

-- 9. Resolved tickets by support agent. It returns no named agents if the source
-- did not include agent information.
SELECT NVL(a.agent_name, 'Agent not provided') AS support_agent,
       COUNT(*) AS resolved_tickets,
       ROUND(AVG(t.resolution_hours), 2) AS average_resolution_hours
FROM helpdesk_ticket t
LEFT JOIN dim_agent a ON a.agent_id = t.agent_id
JOIN dim_status s ON s.status_id = t.status_id
WHERE s.status_name = 'Resolved' AND t.resolved_at IS NOT NULL
  AND t.negative_duration_flag = 0
  AND t.duplicate_id_flag = 0 AND missing_id_flag = 0
GROUP BY NVL(a.agent_name, 'Agent not provided')
ORDER BY resolved_tickets DESC, support_agent;

-- 10. Weekend tickets, using the validated Python weekend flag.
SELECT CASE WHEN weekend_flag = 1 THEN 'Weekend' ELSE 'Weekday' END AS created_day_type,
       COUNT(*) AS ticket_count,
       ROUND(AVG(resolution_hours), 2) AS average_resolution_hours
FROM helpdesk_ticket
WHERE duplicate_id_flag = 0 AND missing_id_flag = 0
GROUP BY CASE WHEN weekend_flag = 1 THEN 'Weekend' ELSE 'Weekday' END
ORDER BY created_day_type;

-- Additional required concepts: CTE + window function. Rank categories by volume.
WITH category_counts AS (
    SELECT c.category_name, COUNT(*) AS ticket_count
    FROM helpdesk_ticket t
    JOIN dim_category c ON c.category_id = t.category_id
    WHERE t.duplicate_id_flag = 0 AND missing_id_flag = 0
    GROUP BY c.category_name
)
SELECT category_name, ticket_count,
       RANK() OVER (ORDER BY ticket_count DESC) AS volume_rank
FROM category_counts
ORDER BY volume_rank, category_name;

-- Subquery example: tickets whose duration exceeds the overall average.
SELECT ticket_id, resolution_hours
FROM helpdesk_ticket
WHERE resolution_hours > (
    SELECT AVG(resolution_hours)
    FROM helpdesk_ticket
    WHERE resolution_hours IS NOT NULL AND status_id = (SELECT status_id FROM dim_status WHERE status_name = 'Resolved')
      AND resolved_at IS NOT NULL AND negative_duration_flag = 0
      AND duplicate_id_flag = 0 AND missing_id_flag = 0
)
  AND duplicate_id_flag = 0 AND missing_id_flag = 0
ORDER BY resolution_hours DESC;

