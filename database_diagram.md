# Insurance Claims Leakage and Investigation - Database Diagram

This diagram contains all nine required tables and every foreign-key
relationship from Section 7 of the project handbook.

## Entity-relationship diagram

```mermaid
erDiagram
    CUSTOMERS ||--o{ POLICIES : owns
    POLICIES ||--o{ CLAIMS : covers
    CLAIMS ||--o{ CLAIM_ASSESSMENTS : receives
    ASSESSORS ||--o{ CLAIM_ASSESSMENTS : handles
    CLAIMS ||--o{ CLAIM_DOCUMENTS : has
    CLAIMS ||--o{ FRAUD_ALERTS : triggers
    CLAIMS ||--o{ INVESTIGATIONS : investigated_in
    FRAUD_ALERTS ||--o{ INVESTIGATIONS : leads_to
    CLAIMS ||--o{ CLAIM_PAYMENTS : receives

    CUSTOMERS {
        INT customer_id PK
    }
    POLICIES {
        INT policy_id PK
        INT customer_id FK
    }
    ASSESSORS {
        INT assessor_id PK
    }
    CLAIMS {
        INT claim_id PK
        INT policy_id FK
    }
    CLAIM_ASSESSMENTS {
        INT assessment_id PK
        INT claim_id FK
        INT assessor_id FK
    }
    CLAIM_DOCUMENTS {
        INT document_id PK
        INT claim_id FK
    }
    FRAUD_ALERTS {
        INT alert_id PK
        INT claim_id FK
    }
    INVESTIGATIONS {
        INT investigation_id PK
        INT claim_id FK
        INT alert_id FK
    }
    CLAIM_PAYMENTS {
        INT payment_id PK
        INT claim_id FK
    }
```

A rendered version is supplied as `database_diagram.png` and
`database_diagram.pdf` for reliable viewing and submission.

## Relationship summary

| Parent table | Child table | Foreign-key relationship | Cardinality | Business meaning |
|---|---|---|---|---|
| Customers | Policies | `Policies.customer_id -> Customers.customer_id` | 1 : N | A customer may own several policies or none. |
| Policies | Claims | `Claims.policy_id -> Policies.policy_id` | 1 : N | A policy may have several claims or none. |
| Claims | Claim_Assessments | `Claim_Assessments.claim_id -> Claims.claim_id` | 1 : N | A claim may have assessment activity or no assessment. |
| Assessors | Claim_Assessments | `Claim_Assessments.assessor_id -> Assessors.assessor_id` | 1 : N | An assessor may handle several assessments. |
| Claims | Claim_Documents | `Claim_Documents.claim_id -> Claims.claim_id` | 1 : N | A claim may have several documents or none. |
| Claims | Fraud_Alerts | `Fraud_Alerts.claim_id -> Claims.claim_id` | 1 : N | A claim may have alerts or no alert. |
| Claims | Investigations | `Investigations.claim_id -> Claims.claim_id` | 1 : N | Only selected claims are investigated. |
| Fraud_Alerts | Investigations | `Investigations.alert_id -> Fraud_Alerts.alert_id` | 1 : N | An alert may have investigation follow-up or remain unmatched. |
| Claims | Claim_Payments | `Claim_Payments.claim_id -> Claims.claim_id` | 1 : N | A claim may have several payments or no payment. |

## Required table creation order

1. Customers
2. Assessors
3. Policies
4. Claims
5. Claim_Assessments
6. Claim_Documents
7. Fraud_Alerts
8. Investigations
9. Claim_Payments

## Referential-integrity notes

- Every foreign key references the primary key of its parent table.
- Parent records are inserted before child records.
- `Investigations` is the only table with two foreign keys: `claim_id` and
  `alert_id`.
- No `ON DELETE CASCADE` is used. A parent row with dependent children cannot
  be deleted, which is demonstrated by DML Task 9.
