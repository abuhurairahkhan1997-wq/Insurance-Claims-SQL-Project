-- ============================================================
-- INSURANCE CLAIMS LEAKAGE AND INVESTIGATION
-- 03_dml_tasks.sql
-- Controlled UPDATE and DELETE maintenance tasks.
--
-- Run this file after 02_data_insertion.sql. The database begins
-- with 70 records and finishes with exactly 70 records. Tasks 1-7
-- update existing rows. Task 8 deletes one document and Task 10
-- restores the same document, so their net record-count effect is 0.
-- ============================================================

USE insurance_claims;

-- ------------------------------------------------------------
-- Task 1: Update one Submitted claim to Under Review.
-- Claim 12 is the only claim initially in Submitted status.
-- ------------------------------------------------------------
UPDATE Claims
SET claim_status = 'Under Review'
WHERE claim_id = 12
  AND claim_status = 'Submitted';
SELECT ROW_COUNT() AS task1_affected_rows;

-- ------------------------------------------------------------
-- Task 2: Update a missing document by entering a received_date
-- and changing verification_status to Verified.
-- Document 4 (Police Report, claim 5) was Missing.
-- ------------------------------------------------------------
UPDATE Claim_Documents
SET received_date = '2026-01-08',
    verification_status = 'Verified'
WHERE document_id = 4
  AND verification_status = 'Missing';
SELECT ROW_COUNT() AS task2_affected_rows;

-- ------------------------------------------------------------
-- Task 3: Update one customer risk_category from Medium to High
-- after repeated claim activity is identified.
-- ------------------------------------------------------------
UPDATE Customers
SET risk_category = 'High'
WHERE customer_id = 5
  AND risk_category = 'Medium';
SELECT ROW_COUNT() AS task3_affected_rows;

-- ------------------------------------------------------------
-- Task 4: Update one policy_status from Active to Expired where
-- the end_date has passed.
-- ------------------------------------------------------------
UPDATE Policies
SET policy_status = 'Expired'
WHERE policy_id = 4
  AND policy_status = 'Active'
  AND end_date < '2026-02-01';
SELECT ROW_COUNT() AS task4_affected_rows;

-- ------------------------------------------------------------
-- Task 5: Complete one pending assessment by entering the
-- assessment date, assessed loss, recommended settlement and
-- assessment outcome.
-- ------------------------------------------------------------
UPDATE Claim_Assessments
SET assessment_date = '2026-01-20',
    assessed_loss_gbp = 15500.00,
    recommended_settlement_gbp = 15000.00,
    assessment_outcome = 'Approve',
    supervisor_approved = 'Yes'
WHERE assessment_id = 4
  AND assessment_outcome = 'Pending';
SELECT ROW_COUNT() AS task5_affected_rows;

-- ------------------------------------------------------------
-- Task 6: Update one fraud alert from Open to Investigating after
-- an investigation record has been created.
--
-- Investigation 2 already exists for Alert 2 and is In Progress.
-- The initial Open status was deliberately inconsistent; this
-- update aligns the alert with its related investigation while
-- keeping the required final database total at exactly 70 records.
-- Alert 5 remains the deliberately unmatched alert required for
-- LEFT JOIN and RIGHT JOIN analysis.
-- ------------------------------------------------------------
UPDATE Fraud_Alerts
SET alert_status = 'Investigating'
WHERE alert_id = 2
  AND alert_status = 'Open';
SELECT ROW_COUNT() AS task6_affected_rows;

-- ------------------------------------------------------------
-- Task 7: Update one payment from Failed to Paid and provide a
-- valid payment_date.
-- ------------------------------------------------------------
UPDATE Claim_Payments
SET payment_status = 'Paid',
    payment_date = '2026-01-15'
WHERE payment_id = 5
  AND payment_status = 'Failed';
SELECT ROW_COUNT() AS task7_affected_rows;

-- ------------------------------------------------------------
-- Task 8: Delete one incorrectly inserted document record that
-- is not required for the business scenarios.
-- ------------------------------------------------------------
DELETE FROM Claim_Documents
WHERE document_id = 8;
SELECT ROW_COUNT() AS task8_affected_rows;

-- ------------------------------------------------------------
-- Task 9: Attempt to delete a customer who still has policies.
--
-- IMPORTANT EXECUTION NOTE:
-- Run the DELETE statement below separately in MySQL Workbench and
-- capture the error message as evidence. It is commented here so
-- the full submission script can continue to Task 10 and complete
-- without stopping.
--
-- Expected MySQL response:
-- ERROR 1451 (23000): Cannot delete or update a parent row because
-- Policies.customer_id still references Customers.customer_id.
-- ------------------------------------------------------------
-- DELETE FROM Customers
-- WHERE customer_id = 1;

-- Validation after the rejected delete attempt: Customer 1 should
-- still be present. This SELECT should return one row.
SELECT customer_id, full_name
FROM Customers
WHERE customer_id = 1;

-- ------------------------------------------------------------
-- Task 10: Reinsert the valid document record so the final database
-- returns to exactly 70 records.
-- ------------------------------------------------------------
INSERT INTO Claim_Documents (
    document_id,
    claim_id,
    document_type,
    mandatory_flag,
    requested_date,
    received_date,
    verification_status,
    rejection_reason
)
VALUES (
    8,
    9,
    'Police Report',
    'No',
    '2025-12-20',
    NULL,
    'Pending',
    NULL
);
SELECT ROW_COUNT() AS task10_affected_rows;

-- ============================================================
-- Final record-count validation.
-- The nine COUNT results must remain 8, 10, 5, 12, 10, 10, 5, 4
-- and 6 respectively, giving a final total of exactly 70 records.
-- No scalar subqueries are used because subqueries are outside the
-- project scope.
-- ============================================================
SELECT 'Customers' AS table_name, COUNT(*) AS record_count FROM Customers
UNION ALL SELECT 'Policies', COUNT(*) FROM Policies
UNION ALL SELECT 'Assessors', COUNT(*) FROM Assessors
UNION ALL SELECT 'Claims', COUNT(*) FROM Claims
UNION ALL SELECT 'Claim_Assessments', COUNT(*) FROM Claim_Assessments
UNION ALL SELECT 'Claim_Documents', COUNT(*) FROM Claim_Documents
UNION ALL SELECT 'Fraud_Alerts', COUNT(*) FROM Fraud_Alerts
UNION ALL SELECT 'Investigations', COUNT(*) FROM Investigations
UNION ALL SELECT 'Claim_Payments', COUNT(*) FROM Claim_Payments;

-- Expected final total:
-- 8 + 10 + 5 + 12 + 10 + 10 + 5 + 4 + 6 = 70 records.
