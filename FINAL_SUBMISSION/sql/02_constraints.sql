-- Add key and quality constraints after all tables have been created.
-- Run once. If an object already exists, check it before changing the script.

ALTER TABLE dim_priority ADD CONSTRAINT pk_dim_priority PRIMARY KEY (priority_id);
ALTER TABLE dim_priority ADD CONSTRAINT uq_priority_name UNIQUE (priority_name);

ALTER TABLE dim_category ADD CONSTRAINT pk_dim_category PRIMARY KEY (category_id);
ALTER TABLE dim_category ADD CONSTRAINT uq_category_name UNIQUE (category_name);

ALTER TABLE dim_status ADD CONSTRAINT pk_dim_status PRIMARY KEY (status_id);
ALTER TABLE dim_status ADD CONSTRAINT uq_status_name UNIQUE (status_name);

ALTER TABLE dim_agent ADD CONSTRAINT pk_dim_agent PRIMARY KEY (agent_id);
ALTER TABLE dim_agent ADD CONSTRAINT uq_agent_name UNIQUE (agent_name);

ALTER TABLE helpdesk_ticket ADD CONSTRAINT pk_helpdesk_ticket PRIMARY KEY (ticket_sk);
ALTER TABLE helpdesk_ticket ADD CONSTRAINT uq_ticket_source_row UNIQUE (source_row_number);
ALTER TABLE helpdesk_ticket ADD CONSTRAINT fk_ticket_priority FOREIGN KEY (priority_id) REFERENCES dim_priority(priority_id);
ALTER TABLE helpdesk_ticket ADD CONSTRAINT fk_ticket_category FOREIGN KEY (category_id) REFERENCES dim_category(category_id);
ALTER TABLE helpdesk_ticket ADD CONSTRAINT fk_ticket_status FOREIGN KEY (status_id) REFERENCES dim_status(status_id);
ALTER TABLE helpdesk_ticket ADD CONSTRAINT fk_ticket_agent FOREIGN KEY (agent_id) REFERENCES dim_agent(agent_id);

ALTER TABLE helpdesk_ticket ADD CONSTRAINT ck_ticket_flags CHECK (
    reopened_flag IN (0,1) AND weekend_flag IN (0,1) AND
    duplicate_id_flag IN (0,1) AND missing_id_flag IN (0,1) AND
    invalid_created_flag IN (0,1) AND invalid_resolved_flag IN (0,1) AND
    negative_duration_flag IN (0,1) AND (sla_breached IN (0,1) OR sla_breached IS NULL)
);
ALTER TABLE helpdesk_ticket ADD CONSTRAINT ck_ticket_duration CHECK (resolution_hours IS NULL OR resolution_hours >= 0);
ALTER TABLE helpdesk_ticket ADD CONSTRAINT ck_ticket_sla_target CHECK (sla_target_hours IS NULL OR sla_target_hours > 0);
ALTER TABLE helpdesk_ticket ADD CONSTRAINT ck_ticket_time_order CHECK (resolved_at IS NULL OR created_at IS NULL OR resolved_at >= created_at);
