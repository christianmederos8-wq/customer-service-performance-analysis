-- ==========================================
-- CUSTOMER SERVICE PERFORMANCE ANALYSIS
-- EXPLORATORY DATA ANALYSIS
-- ==========================================

-- Q01. Total Call Volume

-- Q02. Department Performance

-- Q03. Average and Median Waiting Time

-- Q04. Demand by Hour and Day

-- Q05. SLA Compliance

-- Q06. Call Abandonment Rate

-- Q07. Agent Performance

-- Q08. First Contact Resolution

-- Q09. Department Ranking

-- Q10. Advanced Analysis: CTEs and Window Functions



-- Q01. Total Call Volume
-- Count the total number of calls recorded in the database.

SELECT COUNT(*) AS total_calls
FROM public.calls;

-- Count calls by status.

SELECT
    status,
    COUNT(*) AS total_calls
FROM public.calls
GROUP BY status
ORDER BY total_calls DESC;

-- Conclusion:
-- The dataset contains 800 calls.
-- 695 calls were answered (86.88%).
-- 105 calls were abandoned (13.12%).
-- The abandonment rate represents approximately 13 out of every 100 calls.
-- This metric establishes a baseline for evaluating service performance
-- and will be further investigated in the following analyses.

-- Q02. Department Performance
-- Identify the total number of calls received by each department.
-- Join calls with queues using the queue foreign key.

SELECT
    q.queue_name AS department,
    COUNT(*) AS total_calls
FROM public.calls AS c
JOIN public.queues AS q
    ON c.queue_id = q.id
GROUP BY q.queue_name
ORDER BY total_calls DESC;

SELECT
    q.queue_name AS department,
    COUNT(*) AS total_calls, 
    SUM(
        CASE
            WHEN c.status = 'answered' THEN 1
            ELSE 0
        END
    ) AS answered_calls,
    SUM(
        CASE
            WHEN c.status = 'abandoned' THEN 1
            ELSE 0
        END
    ) AS abandoned_calls
FROM public.calls AS c
JOIN public.queues AS q
    ON c.queue_id = q.id
GROUP BY q.queue_name
ORDER BY total_calls DESC;

-- Conclusion:
-- The dataset contains 800 calls across five service departments.
-- Technical Support received the highest call volume (223 calls).
-- Complaints had the highest abandonment rate (16.28%).
-- Technical Support had the lowest abandonment rate (10.31%).
-- Call volume alone does not explain service performance.
-- Further analysis of waiting times and demand patterns is required.


-- Q03. Average and Median Waiting Time
-- Calculate the average, median, minimum, and maximum customer waiting times.
-- Analyze waiting times to evaluate service efficiency.
-- Only calls with recorded waiting times are included in these calculations.

SELECT
    COUNT(wait_seconds) AS calls_with_wait_data,
    COUNT(*) AS total_calls
FROM public.calls;

-- Calculate average, median, minimum, and maximum waiting times.

SELECT
    AVG(wait_seconds) AS avg_wait_seconds,
    PERCENTILE_CONT(0.5) WITHIN GROUP (
        ORDER BY wait_seconds
    ) AS median_wait_seconds,
    MIN(wait_seconds) AS min_wait_seconds,
    MAX(wait_seconds) AS max_wait_seconds
FROM public.calls;

-- Conclusion:
-- The average waiting time was 24.81 seconds.
-- The median waiting time was 20 seconds.
-- Waiting times ranged from 2 to 129 seconds.
-- The average being higher than the median suggests a right-skewed distribution.
-- Further analysis is required to identify departments and time slots
-- with the longest waiting times.


-- Q04.1. Demand by Hour
-- Identify the hours with the highest call volume.

SELECT
    EXTRACT(HOUR FROM started_at) AS hour,
    COUNT(*) AS total_calls
FROM public.calls
GROUP BY hour
ORDER BY hour;

-- Q04.2. Demand by Day
-- Identify the total number of calls received on each day of the week.

SELECT 
    EXTRACT(DOW FROM started_at) AS day_number,
    CASE
        WHEN EXTRACT(DOW FROM started_at) = 0 THEN 'Sunday'
        WHEN EXTRACT(DOW FROM started_at) = 1 THEN 'Monday'
        WHEN EXTRACT(DOW FROM started_at) = 2 THEN 'Tuesday'
        WHEN EXTRACT(DOW FROM started_at) = 3 THEN 'Wednesday'
        WHEN EXTRACT(DOW FROM started_at) = 4 THEN 'Thursday'
        WHEN EXTRACT(DOW FROM started_at) = 5 THEN 'Friday'
        ELSE 'Saturday'
    END AS day_name,
    COUNT(*) AS total_calls
FROM public.calls
GROUP BY day_number
ORDER BY day_number;

-- Conclusion:
-- Monday recorded the highest call volume (179 calls).
-- Weekdays accounted for approximately 94.88% of all calls.
-- Saturday and Sunday had the lowest call volumes.
-- The highest hourly demand occurred at 14:00 (92 calls).
-- Call volume was concentrated between 10:00 and 16:00.
-- These patterns can support workforce scheduling decisions.
-- Further analysis is needed to determine whether peak demand
-- periods are associated with longer waiting times.

-- Q05. SLA Analysis
-- Examine the Service Level Agreement (SLA) established for each department.
-- Identify the maximum allowed customer waiting time.
-- Compare waiting times against SLA thresholds to evaluate service compliance.

SELECT 
    queue_name,
    sla_seconds
FROM queues
GROUP BY queue_name,
    sla_seconds;


-- Q05.2. SLA Compliance
-- Calculate the number and percentage of answered calls
-- that met or exceeded the 30-second SLA threshold.

SELECT
    SUM(
        CASE
            WHEN c.wait_seconds <= 30 THEN 1
            ELSE 0
        END
    ) AS calls_within_sla,

    SUM(
        CASE
            WHEN c.wait_seconds > 30 THEN 1
            ELSE 0
        END
    ) AS calls_exceeding_sla,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN c.wait_seconds <= 30 THEN 1
                ELSE 0
            END
        ) / COUNT(c.wait_seconds),
        2
    ) AS sla_compliance_rate

FROM public.calls AS c;

-- Conclusion:
-- 695 calls had recorded waiting times and were included in the analysis.
-- 509 calls (73.24%) were answered within the 30-second SLA.
-- 186 calls (26.76%) exceeded the established waiting time.
-- The SLA compliance rate was 73.24%.
-- Approximately one in four answered calls exceeded the SLA threshold.

-- Q05.3. SLA Compliance by Department
-- Compare SLA compliance across departments.
-- Identify which departments have the highest percentage of calls
-- exceeding their established waiting time.

SELECT
    q.queue_name AS department,

    COUNT(c.wait_seconds) AS evaluated_calls,

    SUM(
        CASE
            WHEN c.wait_seconds <= q.sla_seconds THEN 1
            ELSE 0
        END
    ) AS calls_within_sla,

    SUM(
        CASE
            WHEN c.wait_seconds > q.sla_seconds THEN 1
            ELSE 0
        END
    ) AS calls_exceeding_sla,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN c.wait_seconds <= q.sla_seconds THEN 1
                ELSE 0
            END
        ) / COUNT(c.wait_seconds),
        2
    ) AS sla_compliance_rate

FROM public.calls AS c
JOIN public.queues AS q
    ON c.queue_id = q.id

GROUP BY
    q.queue_name

ORDER BY
    sla_compliance_rate ASC;

-- Conclusion:
-- Complaints had the lowest SLA compliance rate (48.61%).
-- Technical Support recorded the highest number of SLA breaches (82 calls).
-- Billing achieved the highest compliance rate (95.05%).
-- SLA performance varies considerably across departments.
-- Further analysis is needed to investigate the factors behind these differences.

-- Q06. Call Abandonment Rate
-- Calculate the percentage of calls abandoned before being answered.
-- Evaluate the overall call abandonment rate.

SELECT
    ROUND(
        SUM(
            CASE
                WHEN status = 'abandoned' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(*),
        2
    ) AS abandonment_rate
FROM public.calls;

-- Conclusion:
-- The dataset contains 800 calls.
-- 105 calls were abandoned before being answered.
-- The overall call abandonment rate was 13.13%.
-- Approximately 13 out of every 100 calls were abandoned.
-- Further analysis is needed to identify the departments
-- and time periods with the highest abandonment rates.

-- Q06.2. Abandonment Rate by Department
-- Calculate the percentage of abandoned calls for each department.
-- Compare abandonment rates to identify departments with the highest
-- proportion of customers who left before being answered.

SELECT
    q.queue_name AS department,
    COUNT(*) AS total_calls,
    SUM(
        CASE
            WHEN c.status = 'abandoned' THEN 1
            ELSE 0
        END
    ) AS abandoned_calls,
    ROUND(
        100.0 * SUM(
            CASE
                WHEN c.status = 'abandoned' THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        2
    ) AS abandonment_rate

FROM public.calls AS c
JOIN public.queues AS q
    ON c.queue_id = q.id
GROUP BY
    q.queue_name
ORDER BY
    abandonment_rate DESC;

-- Conclusion:
-- Complaints had the highest abandonment rate (16.28%).
-- Sales recorded the second-highest rate (16.03%).
-- Technical Support had the lowest abandonment rate (10.31%),
-- despite receiving the highest call volume.
-- Call abandonment rates vary considerably across departments.
-- Further analysis is needed to investigate the factors
-- influencing customer abandonment.


-- Q07. Agent Performance
-- Evaluate agent performance based on handled calls,
-- average handling time, and average customer waiting time.

SELECT
    a.id AS agent_id,
    a.first_name || ' ' || a.last_name AS agent_name,
    a.team,

    COUNT(c.id) AS calls_handled,

    ROUND(AVG(c.handle_seconds), 2) AS avg_handle_seconds,

    ROUND(AVG(c.wait_seconds), 2) AS avg_wait_seconds

FROM public.agents AS a

JOIN public.calls AS c
    ON a.id = c.agent_id

WHERE c.status = 'answered'

GROUP BY
    a.id,
    a.first_name,
    a.last_name,
    a.team

ORDER BY
    calls_handled DESC;

-- Conclusion:
-- Polly Purdy handled the highest number of calls (38).
-- Arvid Ondricka recorded the lowest average handling time (163.28 seconds).
-- Arvid Ondricka also had the lowest average customer waiting time (18.62 seconds).
-- Edyth Lockman recorded the highest average waiting time (35.85 seconds).
-- Agent performance varied across call volume and time-based metrics.
-- These indicators alone are not sufficient to determine overall agent performance.
-- First contact resolution should also be considered.


-- Q08.1. Overall First Contact Resolution
-- Calculate the percentage of answered calls resolved
-- during the first customer interaction.

SELECT
    COUNT(c.resolved_first_contact) AS evaluated_calls,

    SUM(
        CASE
            WHEN c.resolved_first_contact = TRUE THEN 1
            ELSE 0
        END
    ) AS first_contact_resolutions,

    SUM(
        CASE
            WHEN c.resolved_first_contact = FALSE THEN 1
            ELSE 0
        END
    ) AS unresolved_first_contact,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN c.resolved_first_contact = TRUE THEN 1
                ELSE 0
            END
        ) / COUNT(c.resolved_first_contact),
        2
    ) AS fcr_rate

FROM public.calls AS c

WHERE c.status = 'answered';

-- Conclusion:
-- 695 answered calls were included in the analysis.
-- 511 calls were resolved during the first contact.
-- 184 calls were not resolved during the first contact.
-- The overall First Contact Resolution (FCR) rate was 73.53%.
-- Approximately 74% of answered calls achieved first contact resolution.
-- Department-level analysis is needed to identify differences in FCR performance.

-- Q08.2. First Contact Resolution by Department
-- Compare first contact resolution rates across departments.
-- Identify which departments resolve the highest proportion
-- of customer inquiries during the first interaction.

SELECT
    q.queue_name AS department,

    COUNT(c.resolved_first_contact) AS evaluated_calls,

    SUM(
        CASE
            WHEN c.resolved_first_contact = TRUE THEN 1
            ELSE 0
        END
    ) AS first_contact_resolutions,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN c.resolved_first_contact = TRUE THEN 1
                ELSE 0
            END
        ) / COUNT(c.resolved_first_contact),
        2
    ) AS fcr_rate

FROM public.calls AS c

JOIN public.queues AS q
    ON c.queue_id = q.id

WHERE c.status = 'answered'

GROUP BY
    q.queue_name

ORDER BY
    fcr_rate DESC;

-- Conclusion:
-- Complaints achieved the highest FCR rate (83.33%).
-- Billing recorded the lowest FCR rate (69.78%).
-- Technical Support handled the highest number of evaluated calls (200).
-- FCR performance varied across departments.
-- High SLA compliance does not necessarily indicate high first contact resolution.
-- Service performance should be evaluated using multiple indicators.

-- Q09. Department Ranking
-- Rank departments by total call volume.
-- Include SLA compliance and abandonment rates
-- to provide additional context about department performance.

SELECT
    q.queue_name AS department,

    COUNT(c.id) AS total_calls,

    SUM(
        CASE
            WHEN c.status = 'answered' THEN 1
            ELSE 0
        END
    ) AS answered_calls,

    SUM(
        CASE
            WHEN c.status = 'abandoned' THEN 1
            ELSE 0
        END
    ) AS abandoned_calls,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN c.wait_seconds <= q.sla_seconds THEN 1
                ELSE 0
            END
        ) / COUNT(c.wait_seconds),
        2
    ) AS sla_compliance_rate,

    ROUND(
        100.0 * SUM(
            CASE
                WHEN c.status = 'abandoned' THEN 1
                ELSE 0
            END
        ) / COUNT(c.id),
        2
    ) AS abandonment_rate,

    DENSE_RANK() OVER (
        ORDER BY COUNT(c.id) DESC
    ) AS volume_rank

FROM public.calls AS c

JOIN public.queues AS q
    ON c.queue_id = q.id

GROUP BY
    q.queue_name

ORDER BY
    volume_rank;

-- Conclusion:
-- Technical Support ranked first in call volume with 223 calls.
-- Billing ranked second in volume and achieved the highest SLA compliance rate (95.05%).
-- Complaints had the lowest SLA compliance rate (48.61%)
-- and the highest abandonment rate (16.28%).
-- Technical Support had the lowest abandonment rate (10.31%).
-- Call volume rankings do not necessarily reflect overall service performance.
-- Multiple KPIs are required to evaluate departmental performance.

-- Q10. Advanced Analysis: CTEs and Window Functions
-- Analyze hourly call volume and abandonment rates by day of the week.
-- Rank the hours with the highest call volume within each day.

WITH hourly_metrics AS (

    SELECT
        EXTRACT(DOW FROM c.started_at)::INTEGER AS day_of_week,

        EXTRACT(HOUR FROM c.started_at)::INTEGER AS hour_of_day,

        COUNT(*) AS total_calls,

        SUM(
            CASE
                WHEN c.status = 'answered' THEN 1
                ELSE 0
            END
        ) AS answered_calls,

        SUM(
            CASE
                WHEN c.status = 'abandoned' THEN 1
                ELSE 0
            END
        ) AS abandoned_calls,

        ROUND(
            AVG(c.wait_seconds),
            2
        ) AS avg_wait_seconds,

        ROUND(
            100.0 * SUM(
                CASE
                    WHEN c.status = 'abandoned' THEN 1
                    ELSE 0
                END
            ) / COUNT(*),
            2
        ) AS abandonment_rate

    FROM public.calls AS c

    GROUP BY
        day_of_week,
        hour_of_day
)

SELECT
    day_of_week,
    hour_of_day,
    total_calls,
    answered_calls,
    abandoned_calls,
    avg_wait_seconds,
    abandonment_rate,

    RANK() OVER (
        PARTITION BY day_of_week
        ORDER BY total_calls DESC
    ) AS demand_rank_within_day

FROM hourly_metrics

ORDER BY
    day_of_week,
    demand_rank_within_day;

-- Conclusion:
-- Monday and Friday recorded the highest hourly call volumes (22 calls).
-- Peak demand occurred at different hours depending on the weekday.
-- Some periods with moderate or low call volumes showed high abandonment rates.
-- High call volume does not necessarily correspond to high abandonment.
-- Further analysis is needed to understand the relationship
-- between demand, waiting times, and customer abandonment.