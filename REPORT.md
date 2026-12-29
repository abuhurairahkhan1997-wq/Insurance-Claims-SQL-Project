# Automated Validation Report

The final SQL package was checked as one continuous workflow using a local
SQL execution harness with foreign-key enforcement enabled.

## Results

- Schema creation: **passed**
- Initial data insertion: **passed**
- Initial record distribution: **8, 10, 5, 12, 10, 10, 5, 4, 6**
- Initial total: **70**
- DML maintenance tasks: **passed**
- Final record distribution: **8, 10, 5, 12, 10, 10, 5, 4, 6**
- Final total: **70**
- Clause queries executed: **67 of 67**
- Join queries executed: **47 executable queries with 0 errors**
- CROSS JOIN reasoning question: included as a written explanation
- Scalar subqueries: **none**
- `SELECT *` in analytical queries: **none**

## Second check: MySQL 8.0.46

On 27 December 2026 the five SQL files were run in order on an empty MySQL 8.0.46 server. All five finished
without errors, and the final total was 70 records.
