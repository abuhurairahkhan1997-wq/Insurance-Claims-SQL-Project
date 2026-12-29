-- ============================================================
-- INSURANCE CLAIMS LEAKAGE AND INVESTIGATION
-- 02_data_insertion.sql
-- Exactly 70 records across the nine tables, inserted in
-- parent-before-child order so every foreign key resolves.
--
-- Required record counts (Section 8):
-- Customers 8 | Policies 10 | Assessors 5 | Claims 12
-- Claim_Assessments 10 | Claim_Documents 10 | Fraud_Alerts 5
-- Investigations 4 | Claim_Payments 6  => TOTAL 70
--
-- Deliberately built-in scenarios (see comments at point of use):
--   - One assessor with NULL supervisor_name (Assessors)
--   - Two claims left without an assessment record (Claims 3, 12)
--   - One fraud alert left without an investigation (alert 5)
--   - Alert 2 initially left Open even though investigation 2
--     already exists; DML Task 6 corrects it to Investigating
--   - One duplicate payment_reference (payments 5 and 6)
--   - Several claims left with no payment at all
--   - One policy incorrectly still marked Active after its
--     end_date has passed (policy 4) - corrected later in
--     03_dml_tasks.sql
--   - One claim submitted after its policy's end_date (claim 12)
--   - One reopened claim with an Additional payment (claim 11)
-- ============================================================

USE insurance_claims;

-- ------------------------------------------------------------
-- Customers (8 records) - different cities, regions, risk categories
-- ------------------------------------------------------------
INSERT INTO Customers (customer_id, full_name, date_of_birth, email, phone_number, city, region, customer_since, risk_category) VALUES
(1, 'Alice Johnson',   '1985-03-14', 'alice.johnson@example.co.uk',   '07700900101', 'York',       'Yorkshire',      '2020-01-15', 'Low'),
(2, 'Bilal Ahmed',     '1990-07-22', 'bilal.ahmed@example.co.uk',     '07700900102', 'Manchester', 'North West',     '2019-06-10', 'Medium'),
(3, 'Grace Connolly',  '1978-11-02', 'grace.connolly@example.co.uk',  '07700900103', 'London',     'South East',     '2017-03-01', 'High'),
(4, 'David Smith',     '1995-02-18', 'david.smith@example.co.uk',     '07700900104', 'Bristol',    'South West',     '2021-09-05', 'Low'),
(5, 'Emma Wilson',     '1988-05-30', 'emma.wilson@example.co.uk',     '07700900105', 'Birmingham', 'West Midlands',  '2018-12-12', 'Medium'),
(6, 'Farah Khan',      '1992-09-09', 'farah.khan@example.co.uk',      '07700900106', 'Leeds',      'Yorkshire',      '2016-04-20', 'High'),
(7, 'George Brown',    '1983-01-25', 'george.brown@example.co.uk',    '07700900107', 'Edinburgh',  'Scotland',       '2022-02-14', 'Low'),
(8, 'Hannah Davies',   '1997-06-17', 'hannah.davies@example.co.uk',   '07700900108', 'Cardiff',    'Wales',          '2023-08-01', 'Medium');

-- ------------------------------------------------------------
-- Assessors (5 records) - different specialisations, regions,
-- employment statuses. Assessor 3 has a NULL supervisor_name
-- (an independently supervised / senior role).
-- ------------------------------------------------------------
INSERT INTO Assessors (assessor_id, assessor_name, specialisation, region, hire_date, experience_years, employment_status, supervisor_name) VALUES
(1, 'Robert Taylor',  'Motor',             'North West',    '2018-04-01', 8,  'Active',   'Diane Foster'),
(2, 'Sophie Clarke',  'Home',              'South East',    '2020-09-15', 5,  'Active',   'Diane Foster'),
(3, 'Michael Owusu',  'Travel',            'Scotland',      '2016-01-10', 10, 'Leave',    NULL),
(4, 'Priya Patel',    'Personal Accident', 'West Midlands', '2021-03-20', 3,  'Active',   'Robert Taylor'),
(5, 'Liam Sullivan',  'Motor',             'Yorkshire',     '2019-07-01', 6,  'Inactive', 'Diane Foster');

-- ------------------------------------------------------------
-- Policies (10 records) - active, expired and cancelled,
-- across all four policy types. Customer 8 deliberately has
-- no policy at all (supports LEFT/RIGHT JOIN "no policy" checks).
-- Policy 4 is deliberately left as 'Active' even though its
-- end_date (2026-01-01) has already passed relative to this
-- dataset's reference date of 2026-02-01 - corrected in
-- 03_dml_tasks.sql (Task 4).
-- ------------------------------------------------------------
INSERT INTO Policies (policy_id, customer_id, policy_number, policy_type, coverage_level, start_date, end_date, annual_premium_gbp, coverage_limit_gbp, excess_amount_gbp, policy_status) VALUES
(1,  1, 'POL-00001', 'Motor',             'Comprehensive', '2025-03-01', '2026-03-01', 650.00, 20000.00,  250.00, 'Active'),
(2,  1, 'POL-00002', 'Home',              'Standard',      '2025-06-01', '2026-06-01', 420.00, 150000.00, 500.00, 'Active'),
(3,  2, 'POL-00003', 'Motor',             'Basic',         '2023-01-01', '2024-01-01', 380.00, 12000.00,  300.00, 'Expired'),
(4,  3, 'POL-00004', 'Home',              'Comprehensive', '2025-01-01', '2026-01-01', 900.00, 300000.00, 500.00, 'Active'),
(5,  3, 'POL-00005', 'Travel',            'Standard',      '2025-05-01', '2026-05-01', 150.00, 5000.00,   50.00,  'Active'),
(6,  4, 'POL-00006', 'Travel',            'Basic',         '2024-02-01', '2025-02-01', 90.00,  3000.00,   50.00,  'Cancelled'),
(7,  5, 'POL-00007', 'Personal Accident', 'Standard',      '2025-09-01', '2026-09-01', 210.00, 50000.00,  100.00, 'Active'),
(8,  6, 'POL-00008', 'Motor',             'Comprehensive', '2025-08-01', '2026-08-01', 780.00, 25000.00,  250.00, 'Active'),
(9,  6, 'POL-00009', 'Personal Accident', 'Basic',         '2023-06-01', '2024-06-01', 130.00, 20000.00,  100.00, 'Expired'),
(10, 7, 'POL-00010', 'Home',              'Standard',      '2025-11-01', '2026-11-01', 340.00, 120000.00, 400.00, 'Active');

-- ------------------------------------------------------------
-- Claims (12 records) - open, approved, rejected, settled and
-- closed claims across varied priorities, channels and incident
-- types. Policy 3 is deliberately left with no claim at all
-- (supports "policies that have never generated a claim").
-- Claim 11 is reopened (reopened_flag = 'Yes'). Claim 12 is
-- submitted after policy 4's end_date (coverage-period exception).
-- ------------------------------------------------------------
INSERT INTO Claims (claim_id, policy_id, claim_number, incident_date, claim_date, incident_type, incident_location, claim_description, claimed_amount_gbp, estimated_loss_gbp, claim_status, claim_priority, submission_channel, closed_date, rejection_reason, reopened_flag) VALUES
(1,  1,  'CLM-1001', '2025-04-10', '2025-04-12', 'Collision',         'High Street, York',          'Rear-end collision at traffic lights causing bumper damage',              3200.00,  2800.00,  'Settled',      'Medium',   'Online', NULL,         NULL,                                                             'No'),
(2,  1,  'CLM-1002', '2025-09-02', '2025-09-03', 'Theft',             'Station Road, York',          'Vehicle stolen overnight from driveway, theft reported to police',        14500.00, 13000.00, 'Approved',     'High',     'Phone',  NULL,         NULL,                                                             'No'),
(3,  2,  'CLM-1003', '2025-11-20', '2025-11-25', 'Flood Damage',      'Riverside Avenue, York',      'Storm caused flooding damage to ground floor and carpets',                9800.00,  9000.00,  'Under Review', 'High',     'Broker', NULL,         NULL,                                                             'No'),
(4,  1,  'CLM-1004', '2025-04-25', '2025-04-26', 'Collision',         'Deansgate, Manchester',       'Minor collision damage to front wing panel while travelling',             1800.00,  1600.00,  'Closed',       'Low',      'Online', '2025-05-10', NULL,                                                             'No'),
(5,  4,  'CLM-1005', '2025-07-14', '2025-07-15', 'Burglary',          'Kings Road, London',          'Break-in with theft of electronics and jewellery, forced entry',          18500.00, 16000.00, 'Under Review', 'Critical', 'Phone',  NULL,         NULL,                                                             'No'),
(6,  5,  'CLM-1006', '2025-08-01', '2025-08-03', 'Trip Cancellation', 'Heathrow Airport, London',    'Flight cancelled due to airline strike, non-refundable costs claimed',    1200.00,  1200.00,  'Rejected',     'Low',      'Online', NULL,         'Event excluded under policy terms - industrial action not covered', 'No'),
(7,  6,  'CLM-1007', '2024-12-10', '2024-12-11', 'Baggage Loss',      'Bristol Airport',             'Checked baggage lost by airline, contents claim submitted',               650.00,   500.00,   'Rejected',     'Low',      'Branch', NULL,         'Claimed items fall below the policy minimum claim value threshold', 'No'),
(8,  7,  'CLM-1008', '2025-10-05', '2025-10-06', 'Personal Injury',   'Broad Street, Birmingham',    'Fall on icy pavement resulting in fractured wrist',                       5400.00,  5000.00,  'Approved',     'Medium',   'Online', NULL,         NULL,                                                             'No'),
(9,  8,  'CLM-1009', '2025-12-18', '2025-12-19', 'Vehicle Break-in',  'Elm Avenue, Leeds',           'Window smashed and satnav stolen from parked vehicle, theft incident',    950.00,   900.00,   'Settled',      'Medium',   'Online', NULL,         NULL,                                                             'No'),
(10, 9,  'CLM-1010', '2024-03-22', '2024-03-25', 'Personal Injury',   'Kirkgate, Leeds',             'Sports injury sustained during covered activity, ligament damage',        2600.00,  2600.00,  'Approved',     'Low',      'Phone',  NULL,         NULL,                                                             'No'),
(11, 10, 'CLM-1011', '2025-12-05', '2025-12-07', 'Fire Damage',       'Princes Street, Edinburgh',   'Kitchen fire caused smoke damage throughout ground floor',                22000.00, 19500.00, 'Settled',      'Critical', 'Broker', NULL,         NULL,                                                             'Yes'),
(12, 4,  'CLM-1012', '2026-03-15', '2026-03-20', 'Accidental Damage', 'Kings Road, London',          'Accidental damage to garden fence and greenhouse during a storm',         4100.00,  3800.00,  'Submitted',    'Medium',   'Online', NULL,         NULL,                                                             'No');

-- ------------------------------------------------------------
-- Claim_Assessments (10 records) - claims 3 and 12 are
-- deliberately left without any assessment record.
-- Assessment 4 (claim 5) is left Pending - the target for
-- DML Task 5.
-- ------------------------------------------------------------
INSERT INTO Claim_Assessments (assessment_id, claim_id, assessor_id, assigned_date, assessment_date, assessed_loss_gbp, recommended_settlement_gbp, assessment_outcome, supervisor_review_required, supervisor_approved) VALUES
(1,  1,  1, '2025-04-13', '2025-04-18', 2800.00,  2550.00, 'Approve',     'No',  'Yes'),
(2,  2,  1, '2025-09-04', '2025-09-10', 13000.00, 12750.00,'Approve',     'Yes', 'Yes'),
(3,  4,  5, '2025-04-27', '2025-05-03', 1600.00,  1350.00, 'Approve',     'No',  'Yes'),
(4,  5,  2, '2025-07-16', NULL,         NULL,     NULL,    'Pending',     'No',  'Pending'),
(5,  6,  3, '2025-08-04', '2025-08-08', 1200.00,  0.00,    'Reject',      'No',  'Yes'),
(6,  7,  3, '2024-12-12', '2024-12-15', 500.00,   0.00,    'Reject',      'No',  'Yes'),
(7,  8,  4, '2025-10-07', '2025-10-12', 5000.00,  4900.00, 'Approve',     'No',  'Yes'),
(8,  9,  1, '2025-12-20', '2025-12-22', 900.00,   650.00,  'Approve',     'Yes', 'Pending'),
(9,  10, 4, '2024-03-26', '2024-04-01', 2600.00,  2500.00, 'Approve',     'No',  'Yes'),
(10, 11, 2, '2025-12-08', '2025-12-12', 19500.00, NULL,    'Investigate', 'Yes', 'Pending');

-- ------------------------------------------------------------
-- Claim_Documents (10 records) - verified, pending, missing and
-- rejected statuses. Claims 4, 7, 10 and 12 deliberately have no
-- document record at all.
-- ------------------------------------------------------------
INSERT INTO Claim_Documents (document_id, claim_id, document_type, mandatory_flag, requested_date, received_date, verification_status, rejection_reason) VALUES
(1,  1,  'Repair Invoice',              'Yes', '2025-04-13', '2025-04-16', 'Verified', NULL),
(2,  2,  'Police Report',               'Yes', '2025-09-04', '2025-09-06', 'Verified', NULL),
(3,  3,  'Photographic Evidence',       'Yes', '2025-11-26', NULL,         'Pending',  NULL),
(4,  5,  'Police Report',               'Yes', '2025-07-16', NULL,         'Missing',  NULL),
(5,  5,  'Itemised Valuation',          'Yes', '2025-07-16', '2025-07-22', 'Rejected', 'Valuation document illegible and missing itemised receipts'),
(6,  6,  'Airline Confirmation Letter', 'Yes', '2025-08-04', '2025-08-06', 'Verified', NULL),
(7,  8,  'Medical Report',              'Yes', '2025-10-07', '2025-10-11', 'Verified', NULL),
(8,  9,  'Police Report',               'No',  '2025-12-20', NULL,         'Pending',  NULL),
(9,  11, 'Fire Brigade Report',         'Yes', '2025-12-08', '2025-12-11', 'Verified', NULL),
(10, 11, 'Repair Estimate',             'Yes', '2025-12-08', NULL,         'Missing',  NULL);

-- ------------------------------------------------------------
-- Fraud_Alerts (5 records) - different risk scores, severities,
-- sources and statuses. Alert 2 is deliberately entered as Open
-- even though investigation 2 already exists; DML Task 6 corrects
-- that status inconsistency. Alert 5 is deliberately left without
-- an investigation record for LEFT/RIGHT JOIN analysis.
-- ------------------------------------------------------------
INSERT INTO Fraud_Alerts (alert_id, claim_id, alert_date, alert_type, alert_source, risk_score, alert_severity, alert_status, alert_description) VALUES
(1, 2,  '2025-09-05', 'High Value Theft Claim',        'System',   72, 'High',     'Cleared',      'Automated flag for a theft claim valued above the regional threshold'),
(2, 5,  '2025-07-17', 'Inconsistent Incident Details', 'Assessor', 85, 'Critical', 'Open',         'Assessor noted inconsistencies between the incident description and forced-entry evidence'),
(3, 9,  '2025-12-21', 'Repeat Claim Pattern',          'System',   45, 'Medium',   'Cleared',      'Customer has submitted a prior claim within the last twelve months'),
(4, 11, '2025-12-09', 'Reopened High-Value Claim',     'Assessor', 78, 'High',     'Confirmed',    'Claim reopened shortly after settlement with additional cost items added'),
(5, 1,  '2025-04-14', 'Document Timing Anomaly',       'External', 30, 'Low',      'Open',         'Third-party data check flagged a minor timing anomaly in the repair invoice date');

-- ------------------------------------------------------------
-- Investigations (4 records) - alert 5 has no matching
-- investigation record. Investigation 2 already supports alert 2,
-- whose status is corrected from Open to Investigating in DML Task 6.
-- Investigation 4 supports the Confirmed status of alert 4.
-- ------------------------------------------------------------
INSERT INTO Investigations (investigation_id, claim_id, alert_id, investigator_name, investigation_start_date, investigation_end_date, investigation_status, investigation_outcome, confirmed_fraud_amount_gbp, prevented_loss_gbp, action_taken) VALUES
(1, 2,  1, 'Karen Mitchell', '2025-09-08', '2025-09-15', 'Completed',   'Genuine',         0.00,    200.00,  'Claim confirmed genuine after review of purchase receipts and the police crime reference; a small inflated item was removed before settlement'),
(2, 5,  2, 'Karen Mitchell', '2025-07-18', NULL,         'In Progress', NULL,              0.00,    0.00,    'Additional evidence requested from the policyholder; a locksmith has been asked to verify the forced-entry evidence'),
(3, 9,  3, 'Thomas Reid',    '2025-12-22', '2025-12-29', 'Completed',   'Inconclusive',    0.00,    0.00,    'Repeat claim pattern noted but there is insufficient evidence to confirm or clear the claim'),
(4, 11, 4, 'Thomas Reid',    '2025-12-10', '2025-12-20', 'Completed',   'Confirmed Fraud', 3500.00, 3500.00, 'Reopened claim found to include fabricated additional repair costs; settlement adjusted and case referred to the SIU');

-- ------------------------------------------------------------
-- Claim_Payments (6 records) - several claims are deliberately
-- left with no payment at all. Payments 5 and 6 intentionally
-- share the same payment_reference (duplicate-reference scenario;
-- payment_reference is NOT unique by design, see Section 6.9).
-- Payment 2 deliberately omits the policy excess (missed-excess
-- leakage). Payment 5 is deliberately left Failed (DML Task 7).
-- ------------------------------------------------------------
INSERT INTO Claim_Payments (payment_id, claim_id, payment_date, payment_type, payment_amount_gbp, payee_type, payment_method, payment_status, excess_deducted_gbp, recovery_amount_gbp, payment_reference, authorised_by) VALUES
(1, 1,  '2025-04-20', 'Final',      2550.00, 'Garage',     'Bank Transfer',  'Paid',     250.00, 500.00, 'PAY-20250420-001', 'Robert Taylor'),
(2, 9,  '2025-12-23', 'Final',      900.00,  'Customer',   'Bank Transfer',  'Paid',     0.00,   0.00,   'PAY-20251223-002', 'Robert Taylor'),
(3, 11, '2025-12-15', 'Initial',    15000.00,'Contractor', 'Bank Transfer',  'Paid',     400.00, 0.00,   'PAY-20250318-003', 'Sophie Clarke'),
(4, 11, '2025-12-22', 'Additional', 2800.00, 'Contractor', 'Bank Transfer',  'Reversed', 0.00,   0.00,   'PAY-20250402-004', 'Sophie Clarke'),
(5, 2,  '2025-09-12', 'Initial',    12750.00,'Customer',   'Bank Transfer',  'Failed',   250.00, 0.00,   'PAY-20250912-005', 'Sophie Clarke'),
(6, 8,  '2025-10-15', 'Final',      4900.00, 'Hospital',   'Direct Payment', 'Paid',     100.00, 0.00,   'PAY-20250912-005', 'Priya Patel');

-- ============================================================
-- Record-count validation (Section 8, question 10)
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

-- Expected distribution from the COUNT result above:
-- 8 + 10 + 5 + 12 + 10 + 10 + 5 + 4 + 6 = 70 records.
-- This keeps the validation within the handbook scope and avoids
-- prohibited scalar subqueries.
