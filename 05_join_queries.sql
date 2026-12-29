-- ============================================================
-- INSURANCE CLAIMS LEAKAGE AND INVESTIGATION
-- 05_join_queries.sql
-- Section 11 business questions using INNER, LEFT, RIGHT and
-- CROSS JOIN. Run AFTER 01, 02 and 03 (post-DML database state).
-- Table aliases are used in every join; the join condition uses
-- only the relationships defined in Section 7 of the handbook.
-- ============================================================

USE insurance_claims;

-- ============================================================
-- 11.1 INNER JOIN
-- ============================================================

-- Q1. Display each policy with the related customer name, city and
-- risk category.
SELECT p.policy_id, p.policy_number, c.full_name, c.city, c.risk_category
FROM Policies p
INNER JOIN Customers c ON p.customer_id = c.customer_id
ORDER BY p.policy_id;
-- INSIGHT: All ten policies join cleanly to an owning customer. Policy
-- ownership spans the full risk spectrum in this single view - Low-risk
-- customers (Alice Johnson, David Smith, George Brown), Medium-risk
-- (Bilal Ahmed) and High-risk (Grace Connolly, Emma Wilson, Farah Khan)
-- all appear side by side, with no obvious link between region and risk
-- category.

-- Q2. Display each claim with its policy number, policy type and
-- coverage limit.
SELECT
    cl.claim_id,
    cl.claim_number,
    cl.claimed_amount_gbp,
    p.policy_number,
    p.policy_type,
    p.coverage_limit_gbp
FROM Claims cl
INNER JOIN Policies p ON cl.policy_id = p.policy_id
ORDER BY cl.claim_id;
-- INSIGHT: Every claim can be checked against its policy's coverage
-- limit; all twelve claimed amounts sit well within their policy's
-- coverage_limit_gbp, so no claim in this dataset breaches the policy
-- ceiling.

-- Q3. Display each assessment with the claim number, assessor name,
-- specialisation and assessment outcome.
SELECT
    ca.assessment_id,
    cl.claim_number,
    p.policy_type,
    a.assessor_name,
    a.specialisation,
    ca.assessment_outcome
FROM Claim_Assessments ca
INNER JOIN Claims cl ON ca.claim_id = cl.claim_id
INNER JOIN Policies p ON cl.policy_id = p.policy_id
INNER JOIN Assessors a ON ca.assessor_id = a.assessor_id
ORDER BY ca.assessment_id;
-- INSIGHT: Every assessment is handled by an assessor whose
-- specialisation matches the claim's underlying policy type (Motor
-- claims go to Motor specialists, and so on), confirming specialisation
-- routing is being followed consistently in this dataset.

-- Q4. Display each document with the claim number, claim status and
-- verification status.
SELECT d.document_id, cl.claim_number, cl.claim_status, d.verification_status
FROM Claim_Documents d
INNER JOIN Claims cl ON d.claim_id = cl.claim_id
ORDER BY d.document_id;
-- INSIGHT: The two still-outstanding documents (Missing/Rejected) sit on
-- claims that are Under Review and Settled respectively - the Settled
-- claim (CLM-1011) already has its payment made despite an unresolved
-- document, which is worth flagging as a process-control gap.

-- Q5. Display every fraud alert with the claim number, claimed amount,
-- alert severity and risk score.
SELECT fa.alert_id, cl.claim_number, cl.claimed_amount_gbp, fa.alert_severity, fa.risk_score
FROM Fraud_Alerts fa
INNER JOIN Claims cl ON fa.claim_id = cl.claim_id
ORDER BY fa.risk_score DESC;
-- INSIGHT: The two highest claimed amounts (CLM-1011 at GBP 22,000 and
-- CLM-1005 at GBP 18,500) also carry the two highest risk scores (78 and
-- 85), showing this dataset's highest-value claims are also its most
-- heavily scrutinised for fraud risk.

-- Q6. Display each investigation with its fraud alert type and
-- investigation outcome.
SELECT i.investigation_id, fa.alert_type, i.investigation_outcome
FROM Investigations i
INNER JOIN Fraud_Alerts fa ON i.alert_id = fa.alert_id
ORDER BY i.investigation_id;
-- INSIGHT: Of the four investigations on record, only the Reopened
-- High-Value Claim alert produced a Confirmed Fraud outcome. The others
-- are Genuine, Inconclusive or still In Progress, showing that an alert
-- is a review indicator rather than proof of fraud.

-- Q7. Display each payment with the claim number, policy type and
-- payment status.
SELECT cp.payment_id, cl.claim_number, p.policy_type, cp.payment_status
FROM Claim_Payments cp
INNER JOIN Claims cl ON cp.claim_id = cl.claim_id
INNER JOIN Policies p ON cl.policy_id = p.policy_id
ORDER BY cp.payment_id;
-- INSIGHT: Motor claims account for three of the six payment records,
-- and the two Home payments are both linked to the single reopened
-- fire-damage claim (CLM-1011) - so while Motor generates the most
-- individual payments, the largest concentration of payment value on
-- any one claim sits with that single Home case.

-- Q8. Display claims with their assessments where recommended_settlement_gbp
-- is lower than claimed_amount_gbp.
SELECT cl.claim_id, cl.claim_number, cl.claimed_amount_gbp, ca.recommended_settlement_gbp
FROM Claims cl
INNER JOIN Claim_Assessments ca ON cl.claim_id = ca.claim_id
WHERE ca.recommended_settlement_gbp < cl.claimed_amount_gbp
ORDER BY cl.claim_id;
-- INSIGHT: Nine assessed claims show a recommended settlement below the
-- claimed amount. The difference may reflect assessed loss, coverage
-- decisions, depreciation, policy excess or rejection; the two GBP 0
-- recommendations are the Rejected claims and should be separated from
-- ordinary settlement reductions in management reporting.

-- Q9. Display paid claims with policy excess and actual excess deducted.
SELECT cl.claim_number, p.excess_amount_gbp AS policy_excess_gbp, cp.excess_deducted_gbp
FROM Claim_Payments cp
INNER JOIN Claims cl ON cp.claim_id = cl.claim_id
INNER JOIN Policies p ON cl.policy_id = p.policy_id
WHERE cp.payment_status = 'Paid';
-- INSIGHT: Four of the five Paid payments deducted exactly the policy
-- excess. The fifth, on CLM-1009, deducted GBP 0 against a GBP 250
-- policy excess - a clear missed-excess leakage case that should be
-- corrected or recovered.

-- Q10. Display investigations with claimed amount, confirmed fraud
-- amount and prevented loss.
SELECT i.investigation_id, cl.claim_number, cl.claimed_amount_gbp, i.confirmed_fraud_amount_gbp, i.prevented_loss_gbp
FROM Investigations i
INNER JOIN Claims cl ON i.claim_id = cl.claim_id
ORDER BY i.investigation_id;
-- INSIGHT: Only one investigation (on CLM-1011) recorded a confirmed
-- fraud amount, at GBP 3,500 against a GBP 22,000 claim - meaning the
-- fraud found was a fraction of the total claim, not the whole claim,
-- which is consistent with the "reopened, additional costs" narrative
-- rather than a wholly fabricated claim.

-- Q11. Display high-risk customers and their claim records.
SELECT c.customer_id, c.full_name, cl.claim_number, cl.claimed_amount_gbp
FROM Customers c
INNER JOIN Policies p ON c.customer_id = p.customer_id
INNER JOIN Claims cl ON p.policy_id = cl.policy_id
WHERE c.risk_category = 'High'
ORDER BY c.customer_id;
-- INSIGHT: After the Task 3 reclassification, three High-risk customers
-- (Grace Connolly, Emma Wilson, Farah Khan) now have six claims between
-- them - half of the entire twelve-claim book, from well under half of
-- the customer base. Only one of these six (Grace Connolly's GBP 18,500
-- burglary claim) also ranks among the book's three highest-value
-- claims overall, so high-risk classification tracks with claim
-- frequency here more strongly than with claim value.

-- Q12. Display claim payments where payment_amount_gbp is greater than
-- recommended_settlement_gbp.
SELECT cp.payment_id, cl.claim_number, cp.payment_amount_gbp, ca.recommended_settlement_gbp
FROM Claim_Payments cp
INNER JOIN Claims cl ON cp.claim_id = cl.claim_id
INNER JOIN Claim_Assessments ca ON cl.claim_id = ca.claim_id
WHERE cp.payment_amount_gbp > ca.recommended_settlement_gbp;
-- INSIGHT: Exactly one payment (on CLM-1009) exceeds its recommended
-- settlement - GBP 900 paid against a GBP 650 recommendation, the same
-- claim identified in Q9 as having a missed excess deduction. Both
-- anomalies point to the same claim, reinforcing it as the clearest
-- overpayment case in this dataset and a strong candidate for recovery.

-- Q13. Display claims submitted after the related policy end_date.
SELECT cl.claim_id, cl.claim_number, cl.claim_date, p.end_date AS policy_end_date
FROM Claims cl
INNER JOIN Policies p ON cl.policy_id = p.policy_id
WHERE cl.claim_date > p.end_date;
-- INSIGHT: One claim (CLM-1012) was submitted more than two months
-- after its policy's end_date had passed, a coverage-period exception
-- that should be queried with the policyholder before any payment is
-- authorised.

-- Q14. Display rejected claims with related assessment outcome and
-- rejection reason.
SELECT cl.claim_number, ca.assessment_outcome, cl.rejection_reason
FROM Claims cl
INNER JOIN Claim_Assessments ca ON cl.claim_id = ca.claim_id
WHERE cl.claim_status = 'Rejected';
-- INSIGHT: Both Rejected claims have an assessment outcome of Reject and
-- a documented rejection reason, showing full consistency between the
-- assessment recommendation and the final claim decision for these two
-- cases.

-- Q15. Display reopened claims with any Additional payment records.
SELECT cl.claim_number, cp.payment_type, cp.payment_amount_gbp
FROM Claims cl
INNER JOIN Claim_Payments cp ON cl.claim_id = cp.claim_id
WHERE cl.reopened_flag = 'Yes'
  AND cp.payment_type = 'Additional';
-- INSIGHT: The single reopened claim in this dataset (CLM-1011) has one
-- Additional payment of GBP 2,800 attached to it - and that payment was
-- later Reversed once the investigation confirmed the additional costs
-- were fabricated, so reopening this claim directly created the
-- confirmed-fraud finding.

-- ============================================================
-- 11.2 LEFT JOIN
-- ============================================================

-- Q1. Display all customers and any policies they own.
SELECT c.customer_id, c.full_name, p.policy_id, p.policy_number
FROM Customers c
LEFT JOIN Policies p ON c.customer_id = p.customer_id
ORDER BY c.customer_id;
-- INSIGHT: One customer (Hannah Davies) has no policy at all, while
-- three customers own two policies each - the customer base is a mix of
-- unconverted leads, single-policy holders and multi-policy holders.

-- Q2. Display all policies and any related claims.
SELECT p.policy_id, p.policy_number, cl.claim_id, cl.claim_number
FROM Policies p
LEFT JOIN Claims cl ON p.policy_id = cl.policy_id
ORDER BY p.policy_id;
-- INSIGHT: One policy (POL-00003, Bilal Ahmed's expired Motor policy)
-- has never generated a claim across its lifetime, while POL-00001 and
-- POL-00004 have generated multiple claims each.

-- Q3. Display all claims and any related assessment records.
SELECT cl.claim_id, cl.claim_number, ca.assessment_id, ca.assessment_outcome
FROM Claims cl
LEFT JOIN Claim_Assessments ca ON cl.claim_id = ca.claim_id
ORDER BY cl.claim_id;
-- INSIGHT: Two claims (CLM-1003, CLM-1012) have no assessment record at
-- all - both are recent, still-open claims, so this reflects a genuine
-- assignment backlog rather than a data gap.

-- Q4. Display all claims and any related document records.
SELECT cl.claim_id, cl.claim_number, d.document_id, d.document_type
FROM Claims cl
LEFT JOIN Claim_Documents d ON cl.claim_id = d.claim_id
ORDER BY cl.claim_id;
-- INSIGHT: Four claims (CLM-1004, CLM-1007, CLM-1010, CLM-1012) have no
-- document record at all, including one Closed claim (CLM-1004) that
-- reached its final status without any evidence being logged in this
-- system - worth checking whether documents were handled outside this
-- database for that case.

-- Q5. Display all claims and any related fraud alerts.
SELECT cl.claim_id, cl.claim_number, fa.alert_id, fa.alert_type
FROM Claims cl
LEFT JOIN Fraud_Alerts fa ON cl.claim_id = fa.claim_id
ORDER BY cl.claim_id;
-- INSIGHT: Five of the twelve claims carry a fraud alert, meaning just
-- over half the claim book has not been flagged by any fraud control -
-- the alerting process is selective rather than blanket screening, and
-- notably it has touched almost half the book, more than the raw
-- Confirmed/Investigating alert counts alone would suggest.

-- Q6. Display all fraud alerts and any related investigations.
SELECT fa.alert_id, fa.alert_type, i.investigation_id, i.investigation_status
FROM Fraud_Alerts fa
LEFT JOIN Investigations i ON fa.alert_id = i.alert_id
ORDER BY fa.alert_id;
-- INSIGHT: Four of the five fraud alerts have an investigation record.
-- Alert 5, the low-severity Document Timing Anomaly, remains unmatched
-- and should be triaged to decide whether investigation is required.

-- Q7. Display all claims and any related payment records.
SELECT cl.claim_id, cl.claim_number, cp.payment_id, cp.payment_amount_gbp
FROM Claims cl
LEFT JOIN Claim_Payments cp ON cl.claim_id = cp.claim_id
ORDER BY cl.claim_id;
-- INSIGHT: Seven of the twelve claims have no payment activity at all,
-- confirming that most of the claim book - including both Rejected
-- claims and several still-open ones - has not reached the payment
-- stage.

-- Q8. Display all assessors and any assessments assigned to them.
SELECT a.assessor_id, a.assessor_name, ca.assessment_id, ca.claim_id
FROM Assessors a
LEFT JOIN Claim_Assessments ca ON a.assessor_id = ca.assessor_id
ORDER BY a.assessor_id;
-- INSIGHT: Every assessor has at least one assessment assigned, so there
-- is no fully idle assessor in this dataset - the workload is uneven
-- (see Section 10.5) but not entirely one-sided.

-- Q9. Display all customers, policies and claims in a three-table
-- left join.
SELECT c.customer_id, c.full_name, p.policy_id, cl.claim_id
FROM Customers c
LEFT JOIN Policies p ON c.customer_id = p.customer_id
LEFT JOIN Claims cl ON p.policy_id = cl.policy_id
ORDER BY c.customer_id, p.policy_id;
-- INSIGHT: This three-table view shows the full chain in one result:
-- Hannah Davies has no policy and therefore no claim, Bilal Ahmed has a
-- policy but no claim, and every other customer has at least one policy
-- with at least one claim attached.

-- Q10. Display all claims with assessment and payment information
-- where available.
SELECT cl.claim_id, cl.claim_number, ca.assessment_outcome, cp.payment_status
FROM Claims cl
LEFT JOIN Claim_Assessments ca ON cl.claim_id = ca.claim_id
LEFT JOIN Claim_Payments cp ON cl.claim_id = cp.claim_id
ORDER BY cl.claim_id;
-- INSIGHT: CLM-1011 appears twice in this result because it has two
-- payment records - a reminder that outer joins across a one-to-many
-- relationship legitimately multiply rows, and any claim-level count
-- taken from this view would need to be de-duplicated first.

-- Q11. Find claims with no assessment by checking for a NULL
-- assessment_id after the left join.
SELECT cl.claim_id, cl.claim_number
FROM Claims cl
LEFT JOIN Claim_Assessments ca ON cl.claim_id = ca.claim_id
WHERE ca.assessment_id IS NULL;
-- INSIGHT: CLM-1003 and CLM-1012 form the unassessed-claim backlog. Both
-- are Under Review, but they were submitted in different periods, so the
-- common issue is missing assessment assignment rather than timing alone.

-- Q12. Find fraud alerts with no investigation by checking for a NULL
-- investigation_id.
SELECT fa.alert_id, fa.alert_type
FROM Fraud_Alerts fa
LEFT JOIN Investigations i ON fa.alert_id = i.alert_id
WHERE i.investigation_id IS NULL;
-- INSIGHT: Alert 5 is the single fraud alert with no investigation. Its
-- low risk score does not remove the need for a documented triage decision
-- because the outer join exposes an incomplete follow-up relationship.

-- Q13. Find policies with no claims by checking for a NULL claim_id.
SELECT p.policy_id, p.policy_number
FROM Policies p
LEFT JOIN Claims cl ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL;
-- INSIGHT: POL-00003 is the only policy with no claim history, an
-- expired Motor policy that lapsed without ever being used - a
-- low-risk, low-value record from a claims perspective.

-- Q14. Find claims with no payments by checking for a NULL payment_id.
SELECT cl.claim_id, cl.claim_number, cl.claim_status
FROM Claims cl
LEFT JOIN Claim_Payments cp ON cl.claim_id = cp.claim_id
WHERE cp.payment_id IS NULL;
-- INSIGHT: Seven claims remain unpaid: both Rejected claims (correctly
-- unpaid), four still Under Review or Approved and awaiting payment
-- processing, and one Closed claim (CLM-1004) that reached its final
-- status without any payment ever being recorded - that last case is
-- worth checking, since a genuinely closed claim would normally be
-- expected to have completed payment first.

-- Q15. Find claims with no document records by checking for a NULL
-- document_id.
SELECT cl.claim_id, cl.claim_number
FROM Claims cl
LEFT JOIN Claim_Documents d ON cl.claim_id = d.claim_id
WHERE d.document_id IS NULL;
-- INSIGHT: The same four claims identified in Q4 above (CLM-1004,
-- CLM-1007, CLM-1010, CLM-1012) have no document trail whatsoever -
-- this is a genuine evidence-completeness gap worth investigating,
-- particularly for the Closed claim among them.

-- ============================================================
-- 11.3 RIGHT JOIN
-- ============================================================

-- Q1. Join Claim_Payments to Claims using RIGHT JOIN so that every
-- claim is retained.
SELECT cl.claim_id, cl.claim_number, cp.payment_id
FROM Claim_Payments cp
RIGHT JOIN Claims cl ON cp.claim_id = cl.claim_id
ORDER BY cl.claim_id;
-- INSIGHT: The RIGHT JOIN retains all twelve claims but returns 13 rows
-- because CLM-1011 has two payment records. This demonstrates both
-- right-table preservation and the row multiplication created by a
-- one-to-many relationship.

-- Q2. Join Claim_Assessments to Claims using RIGHT JOIN so that every
-- claim is retained.
SELECT cl.claim_id, cl.claim_number, ca.assessment_id
FROM Claim_Assessments ca
RIGHT JOIN Claims cl ON ca.claim_id = cl.claim_id
ORDER BY cl.claim_id;
-- INSIGHT: Confirms the same two unassessed claims (CLM-1003,
-- CLM-1012) found earlier, this time preserved via the right-hand side
-- of the join rather than the left.

-- Q3. Join Claim_Documents to Claims using RIGHT JOIN so that every
-- claim is retained.
SELECT cl.claim_id, cl.claim_number, d.document_id
FROM Claim_Documents d
RIGHT JOIN Claims cl ON d.claim_id = cl.claim_id
ORDER BY cl.claim_id;
-- INSIGHT: All twelve claims are retained regardless of document
-- status, with the same four documentless claims appearing with NULL
-- document_id as in Section 11.2.

-- Q4. Join Investigations to Fraud_Alerts using RIGHT JOIN so that
-- every alert is retained.
SELECT fa.alert_id, fa.alert_type, i.investigation_id
FROM Investigations i
RIGHT JOIN Fraud_Alerts fa ON i.alert_id = fa.alert_id
ORDER BY fa.alert_id;
-- INSIGHT: All five alerts are retained and Alert 5 has a NULL
-- investigation_id. The RIGHT JOIN therefore exposes the one alert that
-- has not received investigation follow-up.

-- Q5. Join Claims to Policies using RIGHT JOIN so that every policy
-- is retained.
SELECT p.policy_id, p.policy_number, cl.claim_id
FROM Claims cl
RIGHT JOIN Policies p ON cl.policy_id = p.policy_id
ORDER BY p.policy_id;
-- INSIGHT: POL-00003 again appears with a NULL claim_id, the only
-- policy in the book with no claim history, consistent with Section
-- 11.2 Q13.

-- Q6. Join Policies to Customers using RIGHT JOIN so that every
-- customer is retained.
SELECT c.customer_id, c.full_name, p.policy_id
FROM Policies p
RIGHT JOIN Customers c ON p.customer_id = c.customer_id
ORDER BY c.customer_id;
-- INSIGHT: Hannah Davies is the only customer with a NULL policy_id,
-- confirming from the customer side that she holds no policy at all.

-- Q7. Join Claim_Assessments to Assessors using RIGHT JOIN so that
-- every assessor is retained.
SELECT a.assessor_id, a.assessor_name, ca.assessment_id
FROM Claim_Assessments ca
RIGHT JOIN Assessors a ON ca.assessor_id = a.assessor_id
ORDER BY a.assessor_id;
-- INSIGHT: Every assessor returns at least one non-NULL assessment_id,
-- confirming again that no assessor in this dataset is completely
-- without assigned work.

-- Q8. Rewrite one left-join query as an equivalent right join by
-- reversing table order.
-- (Rewriting Section 11.2 Q13 - "policies with no claims" - as a RIGHT JOIN.)
SELECT p.policy_id, p.policy_number
FROM Claims cl
RIGHT JOIN Policies p ON cl.policy_id = p.policy_id
WHERE cl.claim_id IS NULL;
-- INSIGHT: This returns exactly the same single row (POL-00003) as the
-- LEFT JOIN version in Section 11.2 Q13, proving the two phrasings -
-- "Policies LEFT JOIN Claims" and "Claims RIGHT JOIN Policies" - are
-- logically identical once the table order is reversed to match.

-- Q9. Use RIGHT JOIN to return all fraud alerts and display NULL
-- investigation outcomes where no investigation exists.
SELECT
    fa.alert_id,
    fa.alert_type,
    i.investigation_id,
    i.investigation_status,
    i.investigation_outcome
FROM Investigations i
RIGHT JOIN Fraud_Alerts fa ON i.alert_id = fa.alert_id
ORDER BY fa.alert_id;
-- INSIGHT: Two rows have a NULL investigation_outcome, but for different
-- reasons. Alert 2 has a non-NULL investigation_id and In Progress status,
-- while Alert 5 has no investigation record at all. Including the ID and
-- status prevents unresolved work from being confused with missing
-- follow-up.

-- Q10. Use RIGHT JOIN to return all claims and identify NULL payment
-- references.
SELECT cl.claim_id, cl.claim_number, cp.payment_reference
FROM Claim_Payments cp
RIGHT JOIN Claims cl ON cp.claim_id = cl.claim_id
ORDER BY cl.claim_id;
-- INSIGHT: Seven claims show a NULL payment_reference because they have
-- never had a payment attempted, distinct from a payment that exists
-- but has failed - a report built only on payment_reference should not
-- conflate "never paid" with "payment failed."

-- ============================================================
-- 11.4 CROSS JOIN
-- ============================================================

-- Q1. Create every possible combination of assessor and open claim.
SELECT a.assessor_id, a.assessor_name, cl.claim_id, cl.claim_number
FROM Assessors a
CROSS JOIN Claims cl
WHERE cl.claim_status IN ('Submitted', 'Under Review', 'Approved')
ORDER BY a.assessor_id, cl.claim_id;
-- INSIGHT: With 5 assessors and 6 open claims (3 Under Review, 3
-- Approved), this produces 30 theoretical assessor-to-claim pairings -
-- far more than the handful of pairings that would actually make sense
-- once specialisation and workload rules are applied.

-- Q2. Create every possible combination of assessor and policy.
SELECT a.assessor_id, a.assessor_name, p.policy_id, p.policy_number
FROM Assessors a
CROSS JOIN Policies p
ORDER BY a.assessor_id, p.policy_id;
-- INSIGHT: 5 assessors and 10 policies produce exactly 50 combinations,
-- illustrating the size of an unrestricted review-coverage grid before
-- any specialisation or region filter is applied.

-- Q3. Create every possible combination of active policy and fraud
-- alert.
SELECT p.policy_id, p.policy_number, fa.alert_id, fa.alert_type
FROM Policies p
CROSS JOIN Fraud_Alerts fa
WHERE p.policy_status = 'Active'
ORDER BY p.policy_id, fa.alert_id;
-- INSIGHT: 6 active policies against 5 fraud alerts produce 30
-- combinations - a clear demonstration that a Cartesian product must be
-- filtered to a defined business purpose (e.g. matching alerts to their
-- actual policy) rather than left as a raw combination set.

-- Q4. Create every possible combination of customer and assessor,
-- then limit the output to the first twenty rows.
SELECT c.customer_id, c.full_name, a.assessor_id, a.assessor_name
FROM Customers c
CROSS JOIN Assessors a
ORDER BY c.customer_id, a.assessor_id
LIMIT 20;
-- INSIGHT: The full customer-by-assessor grid would contain 8 x 5 = 40
-- combinations; limiting to the first 20 shows exactly customers 1 to 4
-- paired with all five assessors, useful for building a contact-
-- allocation worksheet in controlled batches.

-- Q5. Cross join assessors and claims, then filter where assessor
-- specialisation equals the related policy type.
SELECT a.assessor_id, a.assessor_name, cl.claim_id, cl.claim_number, p.policy_type
FROM Assessors a
CROSS JOIN Claims cl
INNER JOIN Policies p ON cl.policy_id = p.policy_id
WHERE a.specialisation = p.policy_type
ORDER BY a.assessor_id, cl.claim_id;
-- INSIGHT: Filtering the cross join down to matching specialisation
-- reduces 5 x 12 = 60 raw combinations to 16 genuinely useful
-- assessor-to-claim pairings, giving a specialisation-appropriate
-- shortlist for reassignment without relying on the existing
-- assignment already recorded in Claim_Assessments.

-- Q6. Cross join assessors and Critical-priority claims.
SELECT a.assessor_id, a.assessor_name, cl.claim_id, cl.claim_number
FROM Assessors a
CROSS JOIN Claims cl
WHERE cl.claim_priority = 'Critical'
ORDER BY a.assessor_id, cl.claim_id;
-- INSIGHT: With only 2 Critical-priority claims, this produces just 10
-- assessor-claim pairings - small enough that, unlike Q1-Q3 above, a
-- manager could realistically review every combination by eye when
-- deciding emergency allocation.

-- Q7. Compare the CROSS JOIN row count with the multiplication of the
-- two source-table row counts.
SELECT
    COUNT(DISTINCT a.assessor_id) AS assessor_count,
    COUNT(DISTINCT cl.claim_id) AS claim_count,
    COUNT(DISTINCT a.assessor_id)
        * COUNT(DISTINCT cl.claim_id) AS expected_row_count,
    COUNT(*) AS actual_cross_join_row_count
FROM Assessors a
CROSS JOIN Claims cl;
-- INSIGHT: 5 assessors multiplied by 12 claims gives an expected 60
-- rows, and the actual CROSS JOIN row count matches exactly - confirming
-- the Cartesian-product size can always be predicted in advance by
-- simple multiplication, which is exactly why row counts must be
-- estimated before running one on larger tables.

-- Q8. Explain why a cross join between all nine tables would be
-- unsuitable.
-- No query is run for this question - it is a reasoning answer.
-- INSIGHT: Multiplying the final row counts of all nine tables
-- (8 x 10 x 5 x 12 x 10 x 10 x 5 x 4 x 6) gives 57,600,000 rows from a
-- database containing only 70 meaningful records. Most combinations would
-- join unrelated customers, claims, alerts and payments, creating severe
-- performance cost without business meaning. CROSS JOIN should therefore
-- be limited to targeted two-table combination questions such as Q1-Q6.
