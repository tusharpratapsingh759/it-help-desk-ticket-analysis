-- Load the cleaned CSV through STG_TICKETS, then copy it into the reporting tables.
-- This script uses MERGE / NOT EXISTS so re-running does not duplicate lookup rows
-- or ticket rows. It never deletes existing rows.

MERGE INTO dim_priority target
USING (SELECT DISTINCT NVL(NULLIF(TRIM(priority), ''), 'Unknown') AS priority_name FROM stg_tickets) source
ON (target.priority_name = source.priority_name)
WHEN NOT MATCHED THEN INSERT (priority_name) VALUES (source.priority_name);

MERGE INTO dim_category target
USING (SELECT DISTINCT NVL(NULLIF(TRIM(category), ''), 'Unknown') AS category_name FROM stg_tickets) source
ON (target.category_name = source.category_name)
WHEN NOT MATCHED THEN INSERT (category_name) VALUES (source.category_name);

MERGE INTO dim_status target
USING (SELECT DISTINCT NVL(NULLIF(TRIM(status), ''), 'Unknown') AS status_name FROM stg_tickets) source
ON (target.status_name = source.status_name)
WHEN NOT MATCHED THEN INSERT (status_name) VALUES (source.status_name);

MERGE INTO dim_agent target
USING (SELECT DISTINCT TRIM(support_agent) AS agent_name FROM stg_tickets WHERE TRIM(support_agent) IS NOT NULL) source
ON (target.agent_name = source.agent_name)
WHEN NOT MATCHED THEN INSERT (agent_name) VALUES (source.agent_name);

INSERT INTO helpdesk_ticket (
    source_row_number, ticket_id, created_at, resolved_at, resolution_hours,
    priority_id, category_id, status_id, agent_id,
    reopened_flag, weekend_flag, sla_breached, sla_target_hours, sla_policy,
    duplicate_id_flag, missing_id_flag, invalid_created_flag,
    invalid_resolved_flag, negative_duration_flag
)
SELECT
    stg.source_row_number,
    NULLIF(TRIM(stg.ticket_id), ''),
    TO_TIMESTAMP(NULLIF(TRIM(stg.created_at), ''), 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
    TO_TIMESTAMP(NULLIF(TRIM(stg.resolved_at), ''), 'YYYY-MM-DD"T"HH24:MI:SS"Z"'),
    CASE WHEN stg.resolution_hours >= 0 THEN stg.resolution_hours END,
    p.priority_id,
    c.category_id,
    s.status_id,
    a.agent_id,
    CASE WHEN UPPER(TRIM(stg.is_reopened)) IN ('TRUE','YES','1','Y') THEN 1 ELSE 0 END,
    CASE WHEN UPPER(TRIM(stg.is_weekend_ticket)) IN ('TRUE','YES','1','Y') THEN 1 ELSE 0 END,
    CASE WHEN UPPER(TRIM(stg.sla_breached)) IN ('TRUE','YES','1','Y') THEN 1
         WHEN UPPER(TRIM(stg.sla_breached)) IN ('FALSE','NO','0','N') THEN 0 END,
    TO_NUMBER(NULLIF(TRIM(stg.sla_target_hours), '')),
    NULLIF(TRIM(stg.sla_policy), ''),
    CASE WHEN UPPER(TRIM(stg.is_duplicate_ticket_id)) IN ('TRUE','YES','1','Y') THEN 1 ELSE 0 END,
    CASE WHEN UPPER(TRIM(stg.is_missing_ticket_id)) IN ('TRUE','YES','1','Y') THEN 1 ELSE 0 END,
    CASE WHEN UPPER(TRIM(stg.is_invalid_created_at)) IN ('TRUE','YES','1','Y') THEN 1 ELSE 0 END,
    CASE WHEN UPPER(TRIM(stg.is_invalid_resolved_at)) IN ('TRUE','YES','1','Y') THEN 1 ELSE 0 END,
    CASE WHEN UPPER(TRIM(stg.is_negative_resolution_time)) IN ('TRUE','YES','1','Y') THEN 1 ELSE 0 END
FROM stg_tickets stg
LEFT JOIN dim_priority p ON p.priority_name = NVL(NULLIF(TRIM(stg.priority), ''), 'Unknown')
LEFT JOIN dim_category c ON c.category_name = NVL(NULLIF(TRIM(stg.category), ''), 'Unknown')
LEFT JOIN dim_status s ON s.status_name = NVL(NULLIF(TRIM(stg.status), ''), 'Unknown')
LEFT JOIN dim_agent a ON a.agent_name = TRIM(stg.support_agent)
WHERE stg.source_row_number IS NOT NULL
  AND NOT EXISTS (
      SELECT 1 FROM helpdesk_ticket existing
      WHERE existing.source_row_number = stg.source_row_number
  );

COMMIT;

-- Quick load check: these counts should match after the load.
SELECT 'CSV staging rows' AS row_type, COUNT(*) AS row_count FROM stg_tickets
UNION ALL
SELECT 'Database ticket rows', COUNT(*) FROM helpdesk_ticket;
