-- Run after importing the CSV to STG_TICKETS and running 03_load_data.sql.

SET SERVEROUTPUT ON

-- PL/SQL block: print a clear pass/fail message for the import row-count check.
DECLARE
    v_staging_rows NUMBER;
    v_ticket_rows NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_staging_rows FROM stg_tickets;
    SELECT COUNT(*) INTO v_ticket_rows FROM helpdesk_ticket;
    DBMS_OUTPUT.PUT_LINE('Staging rows: ' || v_staging_rows);
    DBMS_OUTPUT.PUT_LINE('Ticket rows:  ' || v_ticket_rows);
    IF v_staging_rows = v_ticket_rows THEN
        DBMS_OUTPUT.PUT_LINE('PASS: row counts match.');
    ELSE
        DBMS_OUTPUT.PUT_LINE('CHECK: row counts do not match. Review the load and source_row_number values.');
    END IF;
END;
/

-- 1. Staging versus final row count. They should be equal after one successful load.
SELECT (SELECT COUNT(*) FROM stg_tickets) AS staging_rows,
       (SELECT COUNT(*) FROM helpdesk_ticket) AS database_rows,
       (SELECT COUNT(*) FROM stg_tickets) -
       (SELECT COUNT(*) FROM helpdesk_ticket) AS row_count_difference
FROM dual;

-- 2. Duplicate IDs in the imported staging rows (HAVING finds IDs that occur more than once).
SELECT ticket_id, COUNT(*) AS copies
FROM stg_tickets
WHERE NULLIF(TRIM(ticket_id), '') IS NOT NULL
GROUP BY ticket_id
HAVING COUNT(*) > 1
ORDER BY copies DESC, ticket_id;

-- 3. Missing close/resolution timestamps.
SELECT COUNT(*) AS missing_resolution_time
FROM helpdesk_ticket
WHERE resolved_at IS NULL;

-- 4. Invalid timestamps were flagged during Python cleaning and retained.
SELECT SUM(invalid_created_flag) AS invalid_created_timestamps,
       SUM(invalid_resolved_flag) AS invalid_resolution_timestamps
FROM helpdesk_ticket;

-- 5. Reopened tickets.
SELECT COUNT(*) AS reopened_tickets
FROM helpdesk_ticket
WHERE reopened_flag = 1 AND duplicate_id_flag = 0 AND missing_id_flag = 0;

-- 6. SLA check. Flags are based on assumed project targets unless a source
-- outcome was present; these targets are not official company policy.
SELECT COUNT(sla_breached) AS rows_with_sla_result,
       SUM(CASE WHEN sla_breached = 1 THEN 1 ELSE 0 END) AS breached_rows,
       ROUND(100 * SUM(CASE WHEN sla_breached = 1 THEN 1 ELSE 0 END)
                 / NULLIF(COUNT(sla_breached), 0), 2) AS breach_percent
FROM helpdesk_ticket
WHERE duplicate_id_flag = 0 AND missing_id_flag = 0;

-- 7. Invalid or impossible duration checks.
SELECT COUNT(*) AS negative_duration_rows
FROM helpdesk_ticket
WHERE duplicate_id_flag = 0 AND missing_id_flag = 0
  AND (negative_duration_flag = 1 OR resolution_hours < 0);

-- 8. Check all relationship lookups. Each result should be zero.
SELECT COUNT(*) AS tickets_missing_priority_lookup
FROM helpdesk_ticket WHERE priority_id IS NULL;
SELECT COUNT(*) AS tickets_missing_category_lookup
FROM helpdesk_ticket WHERE category_id IS NULL;
SELECT COUNT(*) AS tickets_missing_status_lookup
FROM helpdesk_ticket WHERE status_id IS NULL;

-- 9. Reconciliation worksheet: compare these values with the Python reports.
SELECT COUNT(*) AS ticket_rows,
       COUNT(DISTINCT ticket_id) AS unique_ticket_ids,
       SUM(CASE WHEN status_name = 'Resolved' AND resolved_at IS NOT NULL THEN 1 ELSE 0 END) AS resolved_tickets,
       SUM(CASE WHEN status_name <> 'Resolved' OR resolved_at IS NULL THEN 1 ELSE 0 END) AS unresolved_tickets,
       ROUND(AVG(CASE WHEN status_name = 'Resolved' AND resolved_at IS NOT NULL AND negative_duration_flag = 0 THEN resolution_hours END), 2) AS average_resolution_hours,
       SUM(reopened_flag) AS reopened_tickets,
       SUM(weekend_flag) AS weekend_tickets
FROM v_ticket_detail
WHERE duplicate_id_flag = 0 AND missing_id_flag = 0;
