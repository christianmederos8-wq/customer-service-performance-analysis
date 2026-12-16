# Customer Service Performance Analysis

## Overview

An end-to-end data analytics project focused on evaluating call center performance, customer waiting times, Service Level Agreement (SLA) compliance, and call abandonment using PostgreSQL, Python, and Power BI.

The project combines SQL-based exploratory analysis, statistical analysis, and interactive data visualization to identify operational patterns and areas of poor service performance.

## Research Question

**What factors influence customer waiting times and non-compliance with Service Level Agreements (SLAs) in a customer service center?**

## Project Objectives

The analysis focuses on five objectives:

1. Examine call demand patterns across days of the week and operating hours.
2. Evaluate customer waiting times and identify periods of poor waiting-time performance.
3. Measure SLA compliance and identify departments with the highest non-compliance.
4. Examine differences in waiting times, SLA compliance, and abandonment across service departments.
5. Explore the relationship between call volume and average waiting time.

## Database Structure

The project uses a relational PostgreSQL database with four tables:

- **calls:** Call records, timestamps, waiting times, handling times, and resolution status.
- **agents:** Agent information, team assignments, and operational characteristics.
- **callers:** Customer references, account types, and regions.
- **queues:** Service departments and their operational parameters, including SLA thresholds.

The database contains **800 call records** distributed across five service departments. All departments have an SLA threshold of **30 seconds**.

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
| Q10 | Day-Hour Analysis Using CTEs and Window Functions |

## Python Statistical Analysis

Python was used to examine waiting-time distributions, compare descriptive performance indicators, and investigate time-based patterns.

The analysis included:

- Waiting-time distribution, descriptive statistics, skewness, and potential outliers using the IQR method.
- Exploratory correlation analysis between call volume and average waiting time at the day-hour level.
- Descriptive comparison of waiting times and SLA performance across departments.
- Waiting-time and SLA breach analysis by day of the week and hour of the day.
- Assessment of analytical limitations, including repeated calls from the same customers.

## Power BI Dashboard

An interactive Power BI dashboard was developed to communicate the main findings and provide an overview of call center performance.

The dashboard contains two pages:

### Page 1 — Call Center Performance Overview

Provides an overview of overall call center performance through four key performance indicators:

- Total Calls
- Abandonment Rate
- SLA Compliance
- Average Waiting Time

It also compares SLA compliance and customer abandonment rates across service departments.

![Call Center Performance Overview](power_bi/screenshots/01_dashboard_overview.PNG)

### Page 2 — Waiting Time & Operational Analysis

Focuses on waiting-time performance and operational patterns through:

- Average and median waiting time by department, with the 30-second SLA threshold as a reference.
- SLA breach rate by day of the week and hour of the day, displayed as a heatmap.
- Call volume versus average waiting time, using a scatter plot to explore their relationship.

![Waiting Time and Operational Analysis](power_bi/screenshots/02_waiting_time_analysis.PNG)

## Key Findings

### 1. Overall Call Center Performance

- **800** calls were recorded.
- **695** calls were answered (86.88%).
- **105** calls were abandoned.
- The overall abandonment rate was **13.13%**.
- Among answered calls, the average waiting time was **24.81 seconds**, and the median was **20 seconds**.

### 2. Demand Patterns

- Monday recorded the highest daily call volume, with **179 calls**.
- Weekdays accounted for approximately **94.88%** of all calls.
- The highest hourly call volume occurred at **14:00**, with **92 calls**.
- The period between 10:00 and 16:00 accounted for **69.50%** of all calls.

### 3. SLA Compliance

Among the 695 answered calls with recorded waiting times:

- **509 calls (73.24%)** met the 30-second SLA.
- **186 calls (26.76%)** exceeded the SLA threshold.

Department-level compliance varied considerably:

| Department | SLA Compliance |
|---|---:|
| Billing | 95.05% |
| Account Changes | 81.82% |
| Sales | 70.99% |
| Technical Support | 59.00% |
| Complaints | 48.61% |

Complaints recorded the lowest SLA compliance, while Billing achieved the highest.

### 4. Department Waiting-Time Performance

Average waiting times also differed across departments:

| Department | Average Waiting Time |
|---|---:|
| Billing | 13.36 seconds |
| Account Changes | 21.17 seconds |
| Sales | 25.62 seconds |
| Technical Support | 32.27 seconds |
| Complaints | 37.12 seconds |

Complaints and Technical Support showed the most concerning waiting-time indicators. Technical Support also recorded the highest absolute number of SLA breaches (**82**), while Complaints had the highest breach rate.

### 5. Time-Based Waiting-Time Performance

The analysis identified variations across days and operating hours:

- Thursday recorded the highest average waiting time among weekdays (**27.26 seconds**).
- Wednesday had the highest weekday SLA breach rate (**32.77%**).
- At 15:00, the SLA breach rate was **33.85%**, the highest among the main operating hours.
- 10:00 recorded the highest absolute number of hourly SLA breaches (**24**).

Some periods had relatively few observations, so their performance estimates should be interpreted cautiously.

### 6. Call Volume and Waiting Time

The correlation analysis did not identify a statistically significant relationship between call volume and average waiting time at the day-hour level:

| Test | Correlation | p-value |
|---|---:|---:|
| Pearson | -0.099 | 0.316 |
| Spearman | -0.015 | 0.878 |

Both coefficients indicate negligible associations in the analyzed sample. Therefore, call volume alone does not explain the observed variation in waiting times.

### 7. Customer Abandonment

Abandonment rates varied across departments:

- Complaints recorded the highest abandonment rate (**16.28%**).
- Sales had the second-highest rate (**16.03%**).
- Technical Support recorded the lowest rate (**10.31%**).

These results show that customer abandonment is another important dimension of service performance.

### 8. Agent Performance

Agent performance was examined using call volume, average handling time, and average customer waiting time.

- Polly Purdy handled the highest number of calls (**38**).
- Arvid Ondricka recorded the lowest average handling time (**163.28 seconds**).
- Arvid Ondricka also recorded the lowest average customer waiting time (**18.62 seconds**).

These indicators provide an initial performance overview but are not sufficient on their own to establish overall agent effectiveness.

### 9. First Contact Resolution

The overall First Contact Resolution (FCR) rate was **73.53%**, corresponding to 511 of the 695 answered calls.

- Complaints achieved the highest FCR rate (**83.33%**).
- Billing recorded the lowest FCR rate (**69.78%**).

SLA compliance and first contact resolution measure different dimensions of service quality.

## Analytical Limitations

- The analysis is primarily descriptive and exploratory; it does not establish causal relationships.
- The correlation analysis is based on day-hour observations and should be interpreted as exploratory.
- Repeated calls from the same customers may introduce dependence between observations. The Kruskal-Wallis test was therefore not performed to compare departments.
- Waiting-time and SLA analyses include answered calls with recorded waiting times. Abandoned calls are excluded from these calculations.
- Some days and hours have relatively few observations, limiting the reliability of individual estimates.

## Tools and Technologies

- **PostgreSQL:** Relational database design, data validation, exploratory SQL queries, joins, aggregations, CTEs, and window functions.
- **Python:** Data analysis, descriptive statistics, exploratory correlation analysis, and statistical investigation using pandas, NumPy, SciPy, and SQLAlchemy.
- **Power BI:** Data modeling, DAX measures, interactive dashboards, KPI reporting, and operational performance visualization.

## Project Workflow

1. Database creation and relational structure.
2. Data import and validation.
3. Exploratory analysis using SQL.
4. Statistical and descriptive analysis using Python.
5. Interactive dashboard development using Power BI.
6. Documentation and presentation of findings.

## Project Status

**Completed**

- PostgreSQL database development and data import.
- Data validation and exploratory SQL analysis (10 queries).
- Statistical analysis of waiting-time distributions.
- Department-level waiting-time and SLA performance analysis.
- Day-of-week and hourly waiting-time analysis.
- Exploratory correlation analysis between call volume and average waiting time.
- Power BI data model and DAX measures.
- Two-page interactive Power BI dashboard.
- Documentation of key findings and analytical limitations.

## Conclusion

This project demonstrates an end-to-end analytical workflow, from relational database development and SQL exploration to statistical analysis in Python and interactive reporting in Power BI.

The findings highlight substantial differences in service performance across departments and time periods. They also show that call volume alone does not explain the variation in customer waiting times, suggesting that additional operational factors may need to be investigated.