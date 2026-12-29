# Insurance Claims Leakage and Investigation - Record-Count Evidence

## Validation method

The SQL validation blocks at the end of `02_data_insertion.sql` and
`03_dml_tasks.sql` use `COUNT(*)` with `UNION ALL` to display the record count
for each of the nine tables. This stays within the handbook scope because no
subqueries, common table expressions, views or advanced SQL are used.

## Checkpoint 1 - after `02_data_insertion.sql`

| Table | Record count |
|---|---:|
| Customers | 8 |
| Policies | 10 |
| Assessors | 5 |
| Claims | 12 |
| Claim_Assessments | 10 |
| Claim_Documents | 10 |
| Fraud_Alerts | 5 |
| Investigations | 4 |
| Claim_Payments | 6 |
| **TOTAL** | **70** |

This exactly matches the mandatory distribution in Section 8 of the project
handbook.

## Checkpoint 2 - after `03_dml_tasks.sql`

| Table | Record count |
|---|---:|
| Customers | 8 |
| Policies | 10 |
| Assessors | 5 |
| Claims | 12 |
| Claim_Assessments | 10 |
| Claim_Documents | 10 |
| Fraud_Alerts | 5 |
| Investigations | 4 |
| Claim_Payments | 6 |
| **TOTAL** | **70** |

The final count remains 70 because Tasks 1-7 update existing records, Task 8
deletes one document and Task 10 restores the same document. Task 6 corrects
an existing fraud-alert status and does not insert a fifth investigation.

## Final validation statement

**The completed database contains exactly 70 meaningful records across all
nine required tables after final validation.**

## MySQL Workbench evidence to capture

For the final submission, run the files in numerical order and capture one
screenshot of the result grid produced by the final `UNION ALL` count query in
`03_dml_tasks.sql`. The screenshot should show all nine table counts above.

For DML Task 9, run the commented customer-delete statement separately and
capture the MySQL foreign-key error showing that Customer 1 cannot be deleted
while related policy records exist.
