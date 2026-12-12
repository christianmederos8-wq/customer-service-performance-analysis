# Customer Service Performance Analysis

## Overview

An end-to-end data analytics project focused on evaluating call center operations, customer service quality, and operational efficiency using SQL, Python, and Power BI.

## Main Research Question

**What factors influence customer waiting times and non-compliance with Service Level Agreements (SLAs) in a customer service center?**

## Project Objectives

The project investigates five main questions:

1. Which days and hours have the highest call demand?
2. During which time periods are customer waiting times the longest?
3. What percentage of customers exceed the established maximum waiting time?
4. Is there a relationship between call volume and waiting time?
5. How many agents would be required to improve service levels under different operational scenarios?

The fifth objective introduces a workforce modeling and simulation component.

## Database Structure

The project uses a relational PostgreSQL database with four tables:

- **calls:** Call records, timestamps, waiting times, handling times, and resolution status.
- **agents:** Agent information, team assignments, and operational characteristics.
- **callers:** Customer references, account types, and regions.
- **queues:** Service departments and their operational parameters, including SLA thresholds.

The database contains **800 call records**, distributed across five service departments.

## SQL Exploratory Analysis

Ten SQL analyses were developed to investigate call center performance.

| Query | Analysis |
|---|---|
| Q01 | Total Call Volume |
| Q02 | Department Performance |
| Q03 | Average and Median Waiting Time |
| Q04 | Demand by Hour and Day |
| Q05 | SLA Compliance |
| Q06 | Call Abandonment Rate |
| Q07 | Agent Performance |
| Q08 | First Contact Resolution |
| Q09 | Department Ranking |
| Q10 | Advanced Analysis Using CTEs and Window Functions |

## Key Findings

### 1. Overall Call Center Performance

- **800** calls were recorded.
- **695** calls were answered (86.88%).
- **105** calls were abandoned.
- The overall abandonment rate was **13.13%**.
- The average waiting time was **24.81 seconds**.
- The median waiting time was **20 seconds**.

### 2. Demand Patterns

- Monday recorded the highest daily call volume, with **179 calls**.
- Weekdays accounted for approximately **94.88%** of all calls.
- The highest hourly call volume occurred at **14:00**, with **92 calls**.
- The period between 10:00 and 16:00 accounted for **69.50%** of all calls.

### 3. SLA Compliance

The established SLA threshold is 30 seconds across all five departments.

Among the 695 answered calls with recorded waiting times:

- **509 calls (73.24%)** met the SLA.
- **186 calls (26.76%)** exceeded the maximum waiting time.

Department-level compliance varied considerably:

| Department | SLA Compliance |
|---|---:|
| Billing | 95.05% |
| Account Changes | 81.82% |
| Sales | 70.99% |
| Technical Support | 59.00% |
| Complaints | 48.61% |

Complaints recorded the lowest SLA compliance, while Billing achieved the highest.

### 4. Department Performance and Abandonment

- Technical Support received the highest number of calls (**223**).
- Complaints recorded the highest abandonment rate (**16.28%**).
- Sales had the second-highest abandonment rate (**16.03%**).
- Technical Support had the lowest abandonment rate (**10.31%**).

Call volume alone does not explain differences in service performance.

### 5. Agent Performance

Agent performance was examined using call volume, average handling time, and average customer waiting time.

- Polly Purdy handled the highest number of calls (**38**).
- Arvid Ondricka recorded the lowest average handling time (**163.28 seconds**).
- Arvid Ondricka also recorded the lowest average customer waiting time (**18.62 seconds**).

These indicators provide an initial performance overview but are not sufficient on their own to establish overall agent effectiveness.

### 6. First Contact Resolution

The overall First Contact Resolution (FCR) rate was **73.53%**, corresponding to 511 of the 695 answered calls.

Department-level results showed:

- Complaints achieved the highest FCR rate (**83.33%**).
- Billing recorded the lowest FCR rate (**69.78%**).

These results highlight that SLA compliance and first contact resolution measure different dimensions of service quality.

## Tools and Technologies

- **PostgreSQL:** Relational database design, data quality checks, exploratory SQL queries, aggregations, joins, CTEs, and window functions.
- **Python:** Statistical analysis, data visualization, and workforce simulation.
- **Power BI:** Interactive dashboard development and business performance reporting.

## Project Workflow

1. Database creation and relational structure.
2. Data quality assessment and validation.
3. Exploratory analysis using SQL.
4. Statistical analysis using Python.
5. Workforce scenario modeling and simulation.
6. Dashboard development using Power BI.

## Current Project Status

**Completed:**
- Database development and data import.
- Data quality assessment.
- Ten exploratory SQL analyses.
- Initial identification of call demand patterns, waiting times, SLA compliance, abandonment, agent performance, and first contact resolution.

**Next Steps:**
- Investigate waiting time patterns across days and hours in greater detail.
- Analyze the statistical relationship between call volume and waiting time using Python.
- Develop workforce capacity scenarios to estimate the number of agents required under different service-level targets.
- Build an interactive Power BI dashboard.

The project aims to move beyond descriptive reporting toward statistical analysis and operational decision support.