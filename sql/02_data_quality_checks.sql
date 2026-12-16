-- 1. NULL Value Analysis
-- Identify missing values across all tables to assess data completeness.

SELECT *
FROM public.agents
WHERE first_name IS NULL
   OR last_name IS NULL
   OR team IS NULL
   OR tenure_months IS NULL
   OR speed_factor IS NULL;

-- Check for missing values across all caller attributes.

SELECT *
FROM public.callers
WHERE id IS NULL
    OR caller_ref IS NULL
    OR account_type IS NULL
    OR region IS NULL

-- Check for missing values across all queue attributes.

SELECT *
FROM public.queues
WHERE id IS NULL
    OR queue_set IS NULL
    OR queue_name IS NULL
    OR sla_seconds IS NULL
    OR wait_factor IS NULL
    OR handle_factor IS NULL;

-- Check for missing values across all call attributes.

SELECT *
FROM public.calls
WHERE id IS NULL
    OR queue_id IS NULL
    OR caller_id IS NULL
    OR started_at IS NULL
    OR status IS NULL
    OR base_wait_seconds IS NULL
    OR wait_seconds IS NULL
    OR abandon_after_seconds IS NULL
    OR agent_id IS NULL
    OR base_handle_seconds IS NULL
    OR queue_handle_seconds IS NULL
    OR handle_seconds IS NULL
    OR resolved_first_contact IS NULL;


-- Count NULL values in each call attribute.

SELECT
    COUNT(*) FILTER (WHERE queue_id IS NULL) AS null_queue_id,
    COUNT(*) FILTER (WHERE caller_id IS NULL) AS null_caller_id,
    COUNT(*) FILTER (WHERE started_at IS NULL) AS null_started_at,
    COUNT(*) FILTER (WHERE status IS NULL) AS null_status,
    COUNT(*) FILTER (WHERE base_wait_seconds IS NULL) AS null_base_wait,
    COUNT(*) FILTER (WHERE wait_seconds IS NULL) AS null_wait,
    COUNT(*) FILTER (WHERE abandon_after_seconds IS NULL) AS null_abandon,
    COUNT(*) FILTER (WHERE agent_id IS NULL) AS null_agent_id,
    COUNT(*) FILTER (WHERE base_handle_seconds IS NULL) AS null_base_handle,
    COUNT(*) FILTER (WHERE queue_handle_seconds IS NULL) AS null_queue_handle,
    COUNT(*) FILTER (WHERE handle_seconds IS NULL) AS null_handle,
    COUNT(*) FILTER (WHERE resolved_first_contact IS NULL) AS null_first_contact
FROM public.calls;

-- Investigate calls with missing handling information by status.

SELECT
    status,
    COUNT(*) AS total_calls
FROM public.calls
WHERE handle_seconds IS NULL
GROUP BY status;

-- Check missing waiting time information in abandoned calls.

SELECT
    COUNT(*) AS total_abandoned,
    COUNT(*) FILTER (
        WHERE base_wait_seconds IS NULL
    ) AS missing_base_wait,
    COUNT(*) FILTER (
        WHERE wait_seconds IS NULL
    ) AS missing_wait
FROM public.calls
WHERE status = 'abandoned';

-- Check missing agent assignments in abandoned calls.

SELECT
    COUNT(*) FILTER (
        WHERE status = 'abandoned'
        AND agent_id IS NULL
    ) AS abandoned_without_agent
FROM public.calls;

-- Conclusion:
-- No NULL values were found in agents or callers.
-- Queue table validation is pending.
-- In calls, 105 records have missing waiting and handling information.
-- These records correspond to abandoned calls and have no assigned agent.
-- The 695 NULL values in abandon_after_seconds require further investigation.
-- NULL values were not replaced with zero because they may represent non-applicable information.

-- 2. Duplicate Records Analysis
-- Identify duplicate primary keys and repeated records.

-- Check for duplicate agent IDs.

SELECT
    id,
    COUNT(*) AS occurrences
FROM public.agents
GROUP BY id
HAVING COUNT(*) > 1;

-- Check for duplicate caller IDs.

SELECT
    caller_ref,
    COUNT (*)
FROM public.callers
GROUP BY caller_ref
HAVING COUNT(*) > 1;

-- Check for duplicate queue names.
SELECT
    queue_name,
    COUNT(*) AS occurrences
FROM public.queues
GROUP BY queue_name
HAVING COUNT(*) > 1;

-- Check for potential duplicate call records.
SELECT
    caller_id,
    queue_id,
    started_at,
    COUNT(*) AS occurrences
FROM public.calls
GROUP BY
    caller_id,
    queue_id,
    started_at
HAVING COUNT(*) > 1;

-- Conclusion:
-- No duplicate agent IDs, caller references, or queue names were found.
-- No potential duplicate call records were identified based on
-- the combination of caller_id, queue_id, and started_at.