CREATE DATABASE customer_service_analysis;

CREATE TABLE agents (
    id INTEGER PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    team VARCHAR(50),
    tenure_months INTEGER,
    speed_factor NUMERIC(4,2)
);

SELECT *
FROM agents
LIMIT 10;


SELECT COUNT(*) AS total_agents
FROM agents;

SELECT
    current_database() AS database_name,
    current_schema() AS schema_name;

    SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public';

SELECT current_user;

SELECT
    has_table_privilege(current_user, 'public.agents', 'INSERT')
    AS can_insert;

SELECT pg_backend_pid();

SELECT current_database(), current_schema();

SELECT COUNT(*) FROM information_schema.tables
WHERE table_name = 'agents';

SELECT
    current_database(),
    current_schema(),
    current_user,
    inet_server_addr(),
    inet_server_port();

SELECT current_database();

SELECT current_database();

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public';

CREATE TABLE public.agents (
    id INTEGER PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    team VARCHAR(50),
    tenure_months INTEGER,
    speed_factor NUMERIC(4,2)
);

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public';


CREATE TABLE public.callers (
    id INTEGER PRIMARY KEY,
    caller_ref VARCHAR(20),
    account_type VARCHAR(30),
    region VARCHAR(20)
);

CREATE TABLE public.calls (
    id INTEGER PRIMARY KEY,
    queue_id INTEGER,
    caller_id INTEGER,
    started_at TIMESTAMP,
    status VARCHAR(20),
    base_wait_seconds INTEGER,
    wait_seconds INTEGER,
    abandon_after_seconds INTEGER,
    agent_id INTEGER,
    base_handle_seconds INTEGER,
    queue_handle_seconds INTEGER,
    handle_seconds INTEGER,
    resolved_first_contact BOOLEAN
);

CREATE TABLE public.queues (
    id INTEGER PRIMARY KEY,
    queue_set INTEGER,
    queue_name VARCHAR(50),
    sla_seconds INTEGER,
    wait_factor NUMERIC(4,2),
    handle_factor NUMERIC(4,2)
);

SELECT 'agents' AS table_name, COUNT(*) AS records FROM public.agents
UNION ALL
SELECT 'callers', COUNT(*) FROM public.callers
UNION ALL
SELECT 'calls', COUNT(*) FROM public.calls
UNION ALL
SELECT 'queues', COUNT(*) FROM public.queues;

SELECT
    COUNT(*) FILTER (
        WHERE c.agent_id IS NOT NULL
        AND a.id IS NULL
    ) AS invalid_agents,

    COUNT(*) FILTER (
        WHERE cl.id IS NULL
    ) AS invalid_callers,

    COUNT(*) FILTER (
        WHERE q.id IS NULL
    ) AS invalid_queues

FROM public.calls c
LEFT JOIN public.agents a
    ON c.agent_id = a.id
LEFT JOIN public.callers cl
    ON c.caller_id = cl.id
LEFT JOIN public.queues q
    ON c.queue_id = q.id;

ALTER TABLE public.calls
ADD CONSTRAINT fk_calls_agents
FOREIGN KEY (agent_id)
REFERENCES public.agents(id);

ALTER TABLE public.calls
ADD CONSTRAINT fk_calls_callers
FOREIGN KEY (caller_id)
REFERENCES public.callers(id);

ALTER TABLE public.calls
ADD CONSTRAINT fk_calls_queues
FOREIGN KEY (queue_id)
REFERENCES public.queues(id);


SELECT
    tc.constraint_name,
    kcu.column_name,
    ccu.table_name AS referenced_table,
    ccu.column_name AS referenced_column
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.constraint_schema = kcu.constraint_schema
JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_name = ccu.constraint_name
    AND tc.constraint_schema = ccu.constraint_schema
WHERE tc.constraint_type = 'FOREIGN KEY'
AND tc.table_schema = 'public';

SELECT
    c.id AS call_id,
    a.first_name,
    a.last_name,
    cl.caller_ref,
    cl.region,
    q.queue_name,
    c.wait_seconds,
    c.handle_seconds
FROM public.calls c
JOIN public.agents a
    ON c.agent_id = a.id
JOIN public.callers cl
    ON c.caller_id = cl.id
JOIN public.queues q
    ON c.queue_id = q.id
LIMIT 10;