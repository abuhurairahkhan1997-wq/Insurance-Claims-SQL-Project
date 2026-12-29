-- ============================================================
-- INSURANCE CLAIMS LEAKAGE AND INVESTIGATION
-- 04_clause_queries.sql
-- Section 10 business questions using SQL clauses.
-- Run AFTER 01, 02 and 03 (i.e. against the post-DML database).
-- Every query returns only the columns needed to answer the
-- question and uses readable aliases for calculated output.
-- A business insight is written immediately below each query
-- as a comment, based on the actual result of running it
-- against the live database.
-- ============================================================

USE insurance_claims;

-- ============================================================
-- 10.1 WHERE, AND, OR and NOT
-- ============================================================

-- Q1. Display all claims with claim_status equal to Under Review.
SELECT claim_id, claim_number, claim_status
FROM Claims
WHERE claim_status = 'Under Review';
-- INSIGHT: Three claims (CLM-1003, CLM-1005 and CLM-1012) are Under
-- Review. CLM-1003 and CLM-1005 are the highest-priority cases because
-- they are High/Critical priority and each exceeds GBP 9,000; CLM-1012
-- is Medium priority and should follow through the normal review queue.

-- Q2. Display claims with claimed_amount_gbp greater than 10,000.
SELECT claim_id, claim_number, claimed_amount_gbp
FROM Claims
WHERE claimed_amount_gbp > 10000;
-- INSIGHT: Three claims exceed GBP 10,000 (CLM-1002, CLM-1005, CLM-1011),
-- together representing GBP 55,000 of exposure from only 12 claims.
-- These high-value cases warrant closer review before final settlement.

-- Q3. Find active policies with coverage_level equal to Comprehensive.
SELECT policy_id, policy_number, policy_type, coverage_level, policy_status
FROM Policies
WHERE policy_status = 'Active'
  AND coverage_level = 'Comprehensive';
-- INSIGHT: Two active Comprehensive policies remain (POL-00001, POL-00008),
-- both Motor. POL-00004 was Comprehensive but has since expired via the
-- Task 4 update, so the current comprehensive-cover book is entirely Motor.

-- Q4. Find high-risk customers located in any two selected regions.
SELECT customer_id, full_name, region, risk_category
FROM Customers
WHERE risk_category = 'High'
  AND region IN ('South East', 'Yorkshire');
-- INSIGHT: Two High-risk customers are based in South East and Yorkshire
-- (Grace Connolly, Farah Khan). A third High-risk customer (Emma Wilson,
-- reclassified in Task 3) sits in West Midlands, outside this two-region
-- filter - worth widening the region list if a full high-risk view is needed.

-- Q5. Display claims that are High or Critical priority.
SELECT claim_id, claim_number, claim_priority
FROM Claims
WHERE claim_priority IN ('High', 'Critical');
-- INSIGHT: Four of the twelve claims (a third of the book) are High or
-- Critical priority, indicating a meaningful share of claims requiring
-- faster operational attention rather than routine handling.

-- Q6. Find claims that are Approved but not yet Settled or Closed.
SELECT claim_id, claim_number, claim_status
FROM Claims
WHERE claim_status = 'Approved'
  AND claim_status NOT IN ('Settled', 'Closed');
-- (The NOT IN clause is logically redundant here, since claim_status can
-- only ever hold one value at a time - it is included deliberately to
-- demonstrate the NOT clause explicitly, matching the question's own
-- "but not yet" wording.)
-- INSIGHT: Three claims remain in Approved status (CLM-1002, CLM-1008
-- and CLM-1010). The first two already have Paid payment records, so their
-- claim status may need progression to Settled; CLM-1010 has no payment
-- record and may represent a genuine payment-processing backlog.

-- Q7. Display payment records that are Failed or Reversed.
SELECT payment_id, claim_id, payment_status, payment_amount_gbp
FROM Claim_Payments
WHERE payment_status IN ('Failed', 'Reversed');
-- INSIGHT: After the Task 7 correction, only the Reversed payment on
-- CLM-1011 remains in this category - the fraud-linked GBP 2,800
-- additional payment that was withdrawn once the investigation
-- confirmed fabricated costs. No Failed payments remain outstanding.

-- Q8. Find assessments where supervisor_review_required is Yes and
-- supervisor_approved is not Yes.
SELECT assessment_id, claim_id, supervisor_review_required, supervisor_approved
FROM Claim_Assessments
WHERE supervisor_review_required = 'Yes'
  AND supervisor_approved <> 'Yes';
-- INSIGHT: Two assessments (claim 9 and claim 11) are flagged for
-- supervisor review but still show a Pending approval status, meaning
-- two decisions are stuck waiting for sign-off before they can progress.

-- Q9. Display fraud alerts with risk_score above 70 and alert_status
-- not equal to Cleared.
SELECT alert_id, claim_id, risk_score, alert_status
FROM Fraud_Alerts
WHERE risk_score > 70
  AND alert_status <> 'Cleared';
-- INSIGHT: Two alerts above risk score 70 are not Cleared: Alert 2 is
-- Investigating and Alert 4 is Confirmed. Alert 4 is supported by a
-- completed Confirmed Fraud investigation, while Alert 2 remains active
-- and should be tracked to closure.

-- Q10. Find policies that are not Active.
SELECT policy_id, policy_number, policy_status
FROM Policies
WHERE policy_status <> 'Active';
-- INSIGHT: Four policies are non-Active: three Expired and one Cancelled.
-- POL-00004 is now correctly included in the Expired group after Task 4,
-- confirming that the stale Active status was successfully corrected.

-- Q11. Display claims where claimed_amount_gbp is greater than
-- estimated_loss_gbp.
SELECT claim_id, claim_number, claimed_amount_gbp, estimated_loss_gbp
FROM Claims
WHERE claimed_amount_gbp > estimated_loss_gbp;
-- INSIGHT: Ten of the twelve claims show a claimed amount above the
-- estimated loss recorded at registration, confirming that an early gap
-- between claimed and estimated value is the norm rather than the
-- exception in this book and should be expected at assessment stage.

-- Q12. Find investigations that are Completed and have prevented_loss_gbp
-- greater than zero.
SELECT investigation_id, claim_id, investigation_status, prevented_loss_gbp
FROM Investigations
WHERE investigation_status = 'Completed'
  AND prevented_loss_gbp > 0;
-- INSIGHT: Two completed investigations produced a direct financial
-- benefit: GBP 200 prevented on the genuine theft claim (an inflated
-- item removed before payment) and GBP 3,500 prevented on the confirmed
-- fraud case, together showing investigation activity is recovering real
-- money even on claims ultimately found genuine.

-- ============================================================
-- 10.2 BETWEEN, IN and LIKE
-- ============================================================

-- Q1. Display claims with claimed_amount_gbp between 2,000 and 15,000.
SELECT claim_id, claim_number, claimed_amount_gbp
FROM Claims
WHERE claimed_amount_gbp BETWEEN 2000 AND 15000;
-- INSIGHT: Six claims fall in this mid-value band, forming the bulk of
-- routine claim volume outside the small number of very low or very
-- high-value outliers.

-- Q2. Find policies with annual_premium_gbp between 300 and 1,200.
SELECT policy_id, policy_number, annual_premium_gbp
FROM Policies
WHERE annual_premium_gbp BETWEEN 300 AND 1200;
-- INSIGHT: Six of the ten policies sit in this premium band, showing it
-- is the typical premium range for this book rather than an edge case.

-- Q3. Display fraud alerts with risk_score between 50 and 80.
SELECT alert_id, claim_id, risk_score
FROM Fraud_Alerts
WHERE risk_score BETWEEN 50 AND 80;
-- INSIGHT: Two alerts fall in the selected 50-80 risk-score band: one
-- was Cleared and one was Confirmed. The query identifies the risk band
-- and outcomes represented, but it does not measure resolution time, so
-- no conclusion about investigation speed should be drawn from it.

-- Q4. Find claims submitted between two selected dates
-- (reporting period: 1 September 2025 to 31 December 2025).
SELECT claim_id, claim_number, claim_date
FROM Claims
WHERE claim_date BETWEEN '2025-09-01' AND '2025-12-31';
-- INSIGHT: Five claims were submitted in this four-month reporting
-- window, showing a concentration of activity in the final quarter of
-- 2025 relative to the twelve-claim book as a whole.

-- Q5. Display policies where policy_type is in Motor, Home or Travel
-- (excluding Personal Accident).
SELECT policy_id, policy_number, policy_type
FROM Policies
WHERE policy_type IN ('Motor', 'Home', 'Travel');
-- INSIGHT: Eight of the ten policies fall into these three product
-- lines, leaving Personal Accident as a smaller two-policy segment of
-- the overall portfolio mix.

-- Q6. Find claims where claim_status is in Approved, Settled or Closed.
SELECT claim_id, claim_number, claim_status
FROM Claims
WHERE claim_status IN ('Approved', 'Settled', 'Closed');
-- INSIGHT: Seven of the twelve claims are Approved, Settled or Closed.
-- The five excluded claims are three Under Review and two Rejected; no
-- claim remains in Submitted status after DML Task 1.

-- Q7. Display documents where verification_status is in Missing or
-- Rejected.
SELECT document_id, claim_id, document_type, verification_status
FROM Claim_Documents
WHERE verification_status IN ('Missing', 'Rejected');
-- INSIGHT: Two documents remain problematic after the Task 2 correction:
-- a Missing repair estimate on the fire-damage claim and a Rejected
-- valuation on the burglary claim. Both sit on claims that are already
-- flagged elsewhere (reopened/fraud-alerted), reinforcing that
-- documentation gaps and risk indicators tend to cluster on the same
-- claims.

-- Q8. Find assessors whose specialisation is in Motor or Home.
SELECT assessor_id, assessor_name, specialisation
FROM Assessors
WHERE specialisation IN ('Motor', 'Home');
-- INSIGHT: Three of the five assessors specialise in Motor or Home,
-- leaving only one assessor each for Travel and Personal Accident -
-- a potential capacity risk if Travel or Personal Accident claim
-- volume increases.

-- Q9. Display customers whose full_name starts with a selected letter (G).
SELECT customer_id, full_name
FROM Customers
WHERE full_name LIKE 'G%';
-- INSIGHT: Two customers match (Grace Connolly, George Brown), simply
-- demonstrating the pattern-matching mechanism rather than revealing a
-- business finding in this small dataset.

-- Q10. Find incident locations containing the word Road, Street or Avenue.
SELECT claim_id, incident_location
FROM Claims
WHERE incident_location LIKE '%Road%'
   OR incident_location LIKE '%Street%'
   OR incident_location LIKE '%Avenue%';
-- INSIGHT: Eight of the twelve incidents occurred on a named road, street
-- or avenue, consistent with a claims book dominated by urban motor and
-- property incidents rather than at named landmarks or airports.

-- Q11. Find document types containing the word Report.
SELECT document_id, claim_id, document_type
FROM Claim_Documents
WHERE document_type LIKE '%Report%';
-- INSIGHT: Five remaining documents are formal third-party reports
-- (police and fire brigade reports). Four of the five are Verified;
-- the fifth (the non-mandatory police report reinstated in DML Task 10)
-- is still Pending. Formal reports otherwise clear verification without
-- issue, unlike the customer-supplied valuation that was rejected.

-- Q12. Display claim descriptions containing a selected risk-related
-- word (damage).
SELECT claim_id, claim_description
FROM Claims
WHERE claim_description LIKE '%damage%';
-- INSIGHT: Six claim descriptions explicitly reference damage, spanning
-- Collision, Flood Damage, Personal Injury, Fire Damage and Accidental
-- Damage incident types, showing the word is used consistently across
-- different products rather than being tied to one incident type.

-- ============================================================
-- 10.3 DISTINCT, IS NULL and IS NOT NULL
-- ============================================================

-- Q1. Display the distinct policy types available.
SELECT DISTINCT policy_type FROM Policies;
-- INSIGHT: All four product lines defined in the schema (Motor, Home,
-- Travel, Personal Accident) are represented in the live portfolio.

-- Q2. Display the distinct claim statuses and priorities.
SELECT DISTINCT claim_status, claim_priority FROM Claims;
-- INSIGHT: Ten distinct status/priority combinations appear across the
-- twelve claims, showing the claim book is spread thinly across the
-- available operational categories rather than concentrated in one.

-- Q3. Display the distinct regions represented by customers.
SELECT DISTINCT region FROM Customers;
-- INSIGHT: Seven distinct UK regions are represented across eight
-- customers (Yorkshire appears twice), giving reasonably broad
-- geographic coverage for such a small customer base.

-- Q4. Find claims where closed_date is NULL.
SELECT claim_id, claim_number, claim_status, closed_date
FROM Claims
WHERE closed_date IS NULL;
-- INSIGHT: Eleven of the twelve claims have no closed_date, including
-- three Settled claims - closed_date is only being populated for claims
-- explicitly marked Closed, so Settled claims remain technically open
-- in the workflow even after payment, which may be worth reviewing.

-- Q5. Find rejected claims where rejection_reason is NOT NULL.
SELECT claim_id, claim_number, rejection_reason
FROM Claims
WHERE claim_status = 'Rejected'
  AND rejection_reason IS NOT NULL;
-- INSIGHT: Both Rejected claims carry a documented rejection reason,
-- confirming the rejection-reason business rule is being followed
-- consistently across the book.

-- Q6. Display assessors where supervisor_name is NULL.
SELECT assessor_id, assessor_name, supervisor_name
FROM Assessors
WHERE supervisor_name IS NULL;
-- INSIGHT: One assessor (Michael Owusu, Travel specialist) has no
-- recorded supervisor, consistent with a senior or independently
-- supervised role rather than a data-entry gap.

-- Q7. Find documents where received_date is NULL.
SELECT document_id, claim_id, document_type, received_date
FROM Claim_Documents
WHERE received_date IS NULL;
-- INSIGHT: Three documents have no received date: pending photographic
-- evidence, a missing repair estimate on the Settled fire-damage claim,
-- and the non-mandatory pending police report restored in Task 10. The
-- fire-damage record is the most important control concern because the
-- claim reached settlement while mandatory evidence remained missing.

-- Q8. Find investigations where investigation_end_date is NULL.
SELECT investigation_id, claim_id, investigation_status, investigation_end_date
FROM Investigations
WHERE investigation_end_date IS NULL;
-- INSIGHT: One investigation remains without an end date: the In Progress
-- burglary investigation linked to CLM-1005. It is the only active
-- investigation record and should be monitored to completion.

-- Q9. Find assessments where assessment_date is NULL.
SELECT assessment_id, claim_id, assessment_outcome, assessment_date
FROM Claim_Assessments
WHERE assessment_date IS NULL;
-- INSIGHT: No existing assessment record has a NULL assessment_date after
-- Task 5. However, CLM-1003 and CLM-1012 still have no assessment record
-- at all, so an assignment backlog remains even though all recorded
-- assessments are dated.

-- Q10. Display investigations where action_taken is NOT NULL.
SELECT investigation_id, claim_id, action_taken
FROM Investigations
WHERE action_taken IS NOT NULL;
-- INSIGHT: All four investigation records contain an action_taken value.
-- This provides a complete audit trail for the current investigation set,
-- including the one case that remains In Progress.

-- ============================================================
-- 10.4 ORDER BY, LIMIT, OFFSET and aliases
-- ============================================================

-- Q1. Display claims from highest to lowest claimed_amount_gbp.
SELECT claim_id, claim_number, claimed_amount_gbp
FROM Claims
ORDER BY claimed_amount_gbp DESC;
-- INSIGHT: The fire-damage claim (CLM-1011, GBP 22,000) is the single
-- largest financial exposure in the book, ahead of the burglary claim at
-- GBP 18,500 - both already carry fraud alerts, so the two largest
-- exposures are also the two most heavily scrutinised claims.

-- Q2. Display the five highest-value claims.
SELECT claim_id, claim_number, claimed_amount_gbp
FROM Claims
ORDER BY claimed_amount_gbp DESC, claim_id ASC
LIMIT 5;
-- INSIGHT: The top five claims by value account for around 83% of total
-- claimed amount across the whole book (GBP 70,200 of GBP 84,700),
-- showing claim value is heavily concentrated in a small number of
-- cases rather than spread evenly.

-- Q3. Display the three highest risk_score alerts.
SELECT alert_id, claim_id, risk_score, alert_severity
FROM Fraud_Alerts
ORDER BY risk_score DESC, alert_id ASC
LIMIT 3;
-- INSIGHT: The three highest-risk alerts (85, 78 and 72) are now
-- Investigating, Confirmed and Cleared respectively. This shows that the
-- highest-risk alerts have received action, while the only unmatched Open
-- alert is the lower-risk score of 30.

-- Q4. Display policies ordered by end_date from earliest to latest.
SELECT policy_id, policy_number, end_date, policy_status
FROM Policies
ORDER BY end_date ASC;
-- INSIGHT: The two originally-expired policies sort to the top by end
-- date, with the cancelled policy next and POL-00004 - the policy
-- corrected from Active to Expired in Task 4 - immediately after that,
-- confirming it genuinely was the next policy due to lapse.

-- Q5. Display assessors ordered by experience_years from highest to
-- lowest.
SELECT assessor_id, assessor_name, experience_years
FROM Assessors
ORDER BY experience_years DESC;
-- INSIGHT: The most experienced assessor (Michael Owusu, 10 years) is
-- also the one currently on Leave, meaning the most experienced resource
-- in the team is temporarily unavailable.

-- Q6. Display payments ordered by payment_date and then
-- payment_amount_gbp.
SELECT payment_id, claim_id, payment_date, payment_amount_gbp
FROM Claim_Payments
ORDER BY payment_date ASC, payment_amount_gbp ASC;
-- INSIGHT: Four of the six payment records fall in December 2025 or
-- January 2026, showing a year-end concentration in processing activity.
-- The largest payment is GBP 15,000 on CLM-1011 and the second largest is
-- GBP 12,750 on CLM-1002.

-- Q7. Use LIMIT and OFFSET to display the second set of five claims
-- after sorting by claim_date.
SELECT claim_id, claim_number, claim_date
FROM Claims
ORDER BY claim_date ASC
LIMIT 5 OFFSET 5;
-- INSIGHT: This pagination pattern returns the sixth-to-tenth claims by
-- date order (August 2025 to December 2025), demonstrating how a claims
-- list could be paged for a management dashboard without loading all
-- twelve rows at once.

-- Q8. Display claimed_amount_gbp using the alias Claimed Amount and
-- estimated_loss_gbp using the alias Estimated Loss.
SELECT
    claim_id,
    claimed_amount_gbp AS `Claimed Amount`,
    estimated_loss_gbp AS `Estimated Loss`
FROM Claims;
-- INSIGHT: This is a formatting demonstration rather than a new finding
-- - it produces the same twelve rows as Q1 of this section with
-- management-readable column headings instead of raw column names.

-- Q9. Display the difference between claimed_amount_gbp and
-- estimated_loss_gbp using an appropriate alias.
SELECT
    claim_id,
    claim_number,
    claimed_amount_gbp - estimated_loss_gbp AS `Value Gap (GBP)`
FROM Claims
ORDER BY `Value Gap (GBP)` DESC;
-- INSIGHT: Two claims tie for the largest value gap at GBP 2,500 each -
-- the burglary claim (CLM-1005) and the fire-damage claim (CLM-1011) -
-- followed by the theft claim (CLM-1002) at GBP 1,500. All three are
-- also among the highest-value claims in the book and already carry
-- fraud alerts, reinforcing that a large early value gap is a useful
-- indicator worth flagging automatically.

-- Q10. Display customers ordered by region and then full_name.
SELECT customer_id, full_name, region
FROM Customers
ORDER BY region ASC, full_name ASC;
-- INSIGHT: This produces a clean regional contact list, useful for a
-- regionally organised sales or claims-handling team, with Yorkshire
-- the only region containing more than one customer.

-- ============================================================
-- 10.5 GROUP BY, HAVING and aggregate functions
-- ============================================================

-- Q1. Count the total number of claims.
SELECT COUNT(*) AS total_claims FROM Claims;
-- INSIGHT: The claim book contains 12 claims in total, matching the
-- required data-design volume for this dataset.

-- Q2. Count claims by claim_status.
SELECT claim_status, COUNT(*) AS claim_count
FROM Claims
GROUP BY claim_status
ORDER BY claim_count DESC;
-- INSIGHT: Settled, Approved and Under Review are now tied as the
-- largest categories at three claims each, after the Task 1 update
-- moved the last Submitted claim into Under Review - no claim now sits
-- in the earliest Submitted stage, meaning every claim has entered the
-- operational pipeline.

-- Q3. Count policies by policy_type.
SELECT policy_type, COUNT(*) AS policy_count
FROM Policies
GROUP BY policy_type
ORDER BY policy_count DESC;
-- INSIGHT: Motor and Home are the two largest product lines with three
-- policies each, together making up 60% of the ten-policy book.

-- Q4. Calculate total claimed_amount_gbp by incident_type.
SELECT incident_type, SUM(claimed_amount_gbp) AS total_claimed_gbp
FROM Claims
GROUP BY incident_type
ORDER BY total_claimed_gbp DESC;
-- INSIGHT: Fire Damage and Burglary are the two highest-cost incident
-- types by total claimed value, each driven by a single large claim
-- rather than by high claim frequency.

-- Q5. Calculate average claimed_amount_gbp by policy_type.
SELECT policy_type, ROUND(AVG(cl.claimed_amount_gbp), 2) AS avg_claimed_gbp
FROM Claims cl
INNER JOIN Policies p ON cl.policy_id = p.policy_id
GROUP BY policy_type
ORDER BY avg_claimed_gbp DESC;
-- INSIGHT: Home claims carry the highest average claimed value by a
-- wide margin, driven by the burglary and fire-damage claims, while
-- Travel claims are consistently the lowest-value category.

-- Q6. Find the minimum and maximum claimed amount.
SELECT MIN(claimed_amount_gbp) AS min_claimed_gbp, MAX(claimed_amount_gbp) AS max_claimed_gbp
FROM Claims;
-- INSIGHT: Claimed amounts range from GBP 650 to GBP 22,000, a more than
-- thirtyfold spread, confirming the book contains both minor incidents
-- and major losses that need very different handling approaches.

-- Q7. Calculate total payment_amount_gbp by payment_status.
SELECT payment_status, SUM(payment_amount_gbp) AS total_amount_gbp
FROM Claim_Payments
GROUP BY payment_status
ORDER BY total_amount_gbp DESC;
-- INSIGHT: After the Task 7 correction, Paid payments now total the
-- large majority of processed payment value, with only the Reversed
-- fraud-linked payment sitting outside genuine outgoing cash - no value
-- remains stuck in Failed status.

-- Q8. Calculate average risk_score by alert_severity.
SELECT alert_severity, ROUND(AVG(risk_score), 1) AS avg_risk_score
FROM Fraud_Alerts
GROUP BY alert_severity
ORDER BY avg_risk_score DESC;
-- INSIGHT: Average risk_score rises consistently from Low through to
-- Critical severity, showing the severity label and the numeric risk
-- score are labelled consistently rather than contradicting each other.

-- Q9. Count assessments handled by each assessor_id.
SELECT assessor_id, COUNT(*) AS assessment_count
FROM Claim_Assessments
GROUP BY assessor_id
ORDER BY assessment_count DESC;
-- INSIGHT: Assessor 1 (Robert Taylor) handles the largest workload with
-- three assessments. Assessor 5, currently Inactive, has only one
-- assessment on record, while assessor 3 - currently on Leave - still
-- carries two assessments completed before their leave began, a
-- reminder that "current status" and "assigned workload" are two
-- different things worth tracking separately.

-- Q10. Calculate total recommended_settlement_gbp by assessment_outcome.
SELECT assessment_outcome, SUM(recommended_settlement_gbp) AS total_recommended_gbp
FROM Claim_Assessments
GROUP BY assessment_outcome
ORDER BY total_recommended_gbp DESC;
-- INSIGHT: Approved outcomes account for all recommended settlement
-- value (GBP 39,700), Reject outcomes correctly total GBP 0, and the
-- sole Investigate-outcome assessment (the reopened fire-damage claim)
-- has no recommended settlement at all - appropriately reflecting that
-- a figure cannot be recommended until the investigation concludes.
-- The assessment data is internally consistent with its own outcome
-- labels.

-- Q11. Count documents by verification_status.
SELECT verification_status, COUNT(*) AS document_count
FROM Claim_Documents
GROUP BY verification_status
ORDER BY document_count DESC;
-- INSIGHT: Verified documents make up the majority of the current
-- document set (6 of 10), with two still Pending and one each Missing
-- and Rejected - a small but real evidence-completeness gap remains.

-- Q12. Calculate total prevented_loss_gbp by investigation_outcome.
SELECT investigation_outcome, SUM(prevented_loss_gbp) AS total_prevented_loss_gbp
FROM Investigations
GROUP BY investigation_outcome;
-- INSIGHT: Confirmed Fraud investigations prevent the largest amount of
-- loss (GBP 3,500), while the Genuine outcome also prevented GBP 200.
-- The Inconclusive and unresolved investigation groups currently show
-- zero prevented loss, so completed outcomes carry all recorded value.

-- Q13. Count claims by submission_channel.
SELECT submission_channel, COUNT(*) AS claim_count
FROM Claims
GROUP BY submission_channel
ORDER BY claim_count DESC;
-- INSIGHT: Online is the dominant submission channel with half of all
-- claims, well ahead of Phone, Broker and Branch - any digital-channel
-- outage would disproportionately affect claim intake.

-- Q14. Calculate average annual_premium_gbp by coverage_level.
SELECT coverage_level, ROUND(AVG(annual_premium_gbp), 2) AS avg_premium_gbp
FROM Policies
GROUP BY coverage_level
ORDER BY avg_premium_gbp DESC;
-- INSIGHT: Comprehensive cover carries a materially higher average
-- premium than Standard or Basic, confirming the coverage tiers are
-- priced in the expected order.

-- Q15. Display policy types with more than two policy records using
-- HAVING.
SELECT policy_type, COUNT(*) AS policy_count
FROM Policies
GROUP BY policy_type
HAVING COUNT(*) > 2;
-- INSIGHT: Motor and Home are the only product lines with more than two
-- policies, confirming they are the two most represented products in
-- this portfolio.

-- Q16. Display claim statuses with more than one claim using HAVING.
SELECT claim_status, COUNT(*) AS claim_count
FROM Claims
GROUP BY claim_status
HAVING COUNT(*) > 1;
-- INSIGHT: Under Review, Approved and Settled (three claims each) and
-- Rejected (two claims) all exceed a single claim; only Closed currently
-- holds just one isolated case.

-- Q17. Display assessors handling more than one assessment using HAVING.
SELECT assessor_id, COUNT(*) AS assessment_count
FROM Claim_Assessments
GROUP BY assessor_id
HAVING COUNT(*) > 1;
-- INSIGHT: Four of the five assessors carry more than one assessment
-- each; only assessor 5, with a single assessment, falls below this
-- threshold - workload is broadly shared but not perfectly even.

-- Q18. Display incident types where total claimed amount exceeds
-- 15,000.
SELECT incident_type, SUM(claimed_amount_gbp) AS total_claimed_gbp
FROM Claims
GROUP BY incident_type
HAVING SUM(claimed_amount_gbp) > 15000;
-- INSIGHT: Only Fire Damage and Burglary exceed GBP 15,000 in total
-- claimed value, and in both cases that total comes from a single claim
-- - these are high-cost categories driven by severity, not frequency.

-- Q19. Display payment methods with an average payment above 3,000.
SELECT payment_method, ROUND(AVG(payment_amount_gbp), 2) AS avg_payment_gbp
FROM Claim_Payments
GROUP BY payment_method
HAVING AVG(payment_amount_gbp) > 3000;
-- INSIGHT: Both payment methods actually used in this dataset average
-- above GBP 3,000 per transaction - Bank Transfer (GBP 6,800, pulled up
-- by the two large payments on the reopened fire-damage claim) and
-- Direct Payment (GBP 4,900, from a single hospital payment). Cheque is
-- not used at all in this book, so no comparison is available for it.

-- Q20. Display customers with more than one policy by grouping
-- Policies.customer_id.
SELECT customer_id, COUNT(*) AS policy_count
FROM Policies
GROUP BY customer_id
HAVING COUNT(*) > 1;
-- INSIGHT: Three customers (1, 3 and 6) hold more than one policy. Four
-- customers hold exactly one policy and one customer holds none, so the
-- portfolio contains a balanced mix of multi-policy, single-policy and
-- unconverted customer records.

-- Q21. Calculate total excess_deducted_gbp and total recovery_amount_gbp.
SELECT
    SUM(excess_deducted_gbp) AS total_excess_deducted_gbp,
    SUM(recovery_amount_gbp) AS total_recovery_amount_gbp
FROM Claim_Payments;
-- INSIGHT: Total excess deducted (GBP 1,000) is double the total
-- recovered from third parties (GBP 500), showing excess collection is
-- currently a larger cost offset than third-party recovery activity in
-- this dataset.

-- Q22. Count open fraud alerts by alert_source.
SELECT alert_source, COUNT(*) AS open_alert_count
FROM Fraud_Alerts
WHERE alert_status IN ('Open', 'Investigating')
GROUP BY alert_source;
-- INSIGHT: Two unresolved alerts remain: one Assessor-sourced alert is
-- Investigating and one External alert is still Open without an
-- investigation. System-sourced alerts are fully resolved, while the
-- External alert requires triage and follow-up.

-- Q23. Calculate the average number of experience years by assessor
-- specialisation.
SELECT specialisation, ROUND(AVG(experience_years), 1) AS avg_experience_years
FROM Assessors
GROUP BY specialisation;
-- INSIGHT: Travel has the single most experienced assessor on paper (10
-- years) but, as noted in 10.4 Q5, that assessor is currently on Leave -
-- so average experience alone does not reflect actual current capacity.
