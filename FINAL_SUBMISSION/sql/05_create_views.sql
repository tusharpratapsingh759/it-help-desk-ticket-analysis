-- Views are saved SELECT queries. Power BI can connect to these later.

CREATE OR REPLACE VIEW v_ticket_detail AS
SELECT t.ticket_sk, t.source_row_number, t.ticket_id,
       t.created_at, t.resolved_at, t.resolution_hours,
       p.priority_name, c.category_name, s.status_name,
       a.agent_name AS support_agent,
       t.reopened_flag, t.weekend_flag, t.sla_breached,
       t.sla_target_hours, t.sla_policy,
       t.duplicate_id_flag, t.missing_id_flag,
       t.invalid_created_flag, t.invalid_resolved_flag,
       t.negative_duration_flag
FROM helpdesk_ticket t
LEFT JOIN dim_priority p ON p.priority_id = t.priority_id
LEFT JOIN dim_category c ON c.category_id = t.category_id
LEFT JOIN dim_status s ON s.status_id = t.status_id
LEFT JOIN dim_agent a ON a.agent_id = t.agent_id;

CREATE OR REPLACE VIEW v_monthly_ticket_kpis AS
SELECT TRUNC(created_at, 'MM') AS ticket_month,
       COUNT(*) AS ticket_count,
       SUM(CASE WHEN status_name = 'Resolved' AND resolved_at IS NOT NULL THEN 1 ELSE 0 END) AS resolved_count,
       SUM(CASE WHEN status_name <> 'Resolved' OR resolved_at IS NULL THEN 1 ELSE 0 END) AS unresolved_count,
       ROUND(AVG(CASE WHEN status_name = 'Resolved' AND resolved_at IS NOT NULL AND negative_duration_flag = 0 THEN resolution_hours END), 2) AS average_resolution_hours,
       SUM(CASE WHEN reopened_flag = 1 THEN 1 ELSE 0 END) AS reopened_count,
       SUM(CASE WHEN weekend_flag = 1 THEN 1 ELSE 0 END) AS weekend_count,
       SUM(CASE WHEN sla_breached = 1 THEN 1 ELSE 0 END) AS sla_breach_count,
       COUNT(sla_breached) AS tickets_with_sla_result,
       MIN(sla_policy) AS sla_policy
FROM v_ticket_detail
WHERE created_at IS NOT NULL AND duplicate_id_flag = 0 AND missing_id_flag = 0
GROUP BY TRUNC(created_at, 'MM');

CREATE OR REPLACE VIEW v_priority_kpis AS
SELECT priority_name, COUNT(*) AS ticket_count,
       ROUND(AVG(CASE WHEN status_name = 'Resolved' AND resolved_at IS NOT NULL AND negative_duration_flag = 0 THEN resolution_hours END), 2) AS average_resolution_hours,
       SUM(CASE WHEN status_name = 'Resolved' AND resolved_at IS NOT NULL THEN 1 ELSE 0 END) AS resolved_count,
       SUM(CASE WHEN reopened_flag = 1 THEN 1 ELSE 0 END) AS reopened_count
FROM v_ticket_detail
WHERE duplicate_id_flag = 0 AND missing_id_flag = 0
GROUP BY priority_name;

CREATE OR REPLACE VIEW v_unresolved_tickets AS
SELECT ticket_sk, ticket_id, created_at, priority_name, category_name,
       status_name, support_agent, reopened_flag,
       TRUNC(SYSTIMESTAMP AT TIME ZONE 'UTC') - CAST(created_at AS DATE) AS open_days
FROM v_ticket_detail
WHERE (status_name <> 'Resolved' OR resolved_at IS NULL)
  AND duplicate_id_flag = 0 AND missing_id_flag = 0;

