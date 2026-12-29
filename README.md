# Insurance Claims Leakage and Investigation (MySQL)

A nine-table insurance database that looks for avoidable claim costs and records needing review.

**Business question:** where is avoidable claim cost occurring, and which records need another look?

## Main findings

- **Overpayment:** claim CLM-1009 was paid £900 against a recommended £650. The £250 policy excess was missed.
- **Unsupported closure:** CLM-1004 is closed, but has no documents and no payment.
- **Fraud control:** an investigation of CLM-1011 confirmed £3,500 of made-up repair costs, and a £2,800 payment was reversed.
- **Missing follow-up:** one of five fraud alerts has no investigation.
- **Concentration:** the five largest claims make up about 83% of the £84,700 claimed.

The full findings are in [06_insights_report.md](06_insights_report.md).

## Database

Nine related tables and 70 records:

| Table | Records | Table | Records |
|---|---|---|---|
| Customers | 8 | Claim_Documents | 10 |
| Policies | 10 | Fraud_Alerts | 5 |
| Assessors | 5 | Investigations | 4 |
| Claims | 12 | Claim_Payments | 6 |
| Claim_Assessments | 10 | | |

![Database diagram](database_diagram.png)

## SQL used

Primary, foreign and check constraints, INSERT, UPDATE and DELETE, filtering, GROUP BY, HAVING, and INNER, LEFT, RIGHT and CROSS JOIN. There are 67 clause queries and a full set of join queries.

## How to run

Run these files in MySQL Workbench, in order:

1. `01_database_creation.sql` (this deletes and rebuilds the `insurance_claims` database)
2. `02_data_insertion.sql`
3. `03_dml_tasks.sql`
4. `04_clause_queries.sql`
5. `05_join_queries.sql`

In file 3, the attempt to delete Customer 1 is commented out on purpose. Run it separately to see the foreign key block it.

## Limitations

- The data is a small training sample, not real claims, so the figures show the method and not the insurance market.
- Some gaps are deliberate, to test the queries: a repeated payment reference, a policy with no claim, and claims with no assessment.

## Files

| File | Contents |
|---|---|
| `01` to `05` `.sql` | Database, data and queries |
| `06_insights_report.md` | Business findings |
| `REPORT.md` | Validation results |
| `record_count_evidence.md` / `.pdf` | Record counts |
| `database_diagram.md` / `.png` / `.pdf` | Table relationships |

## Author

**Pathan Abu Hurairah Rahman**
[LinkedIn](https://www.linkedin.com/in/pathan-abuhurairah-rahman-1997-khan)
