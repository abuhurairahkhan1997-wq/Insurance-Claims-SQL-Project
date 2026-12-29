# Insurance Claims Leakage and Investigation - Insights Report

## Report scope

This report summarises the major findings produced by `04_clause_queries.sql`
and `05_join_queries.sql`. The results use the final database state after all
maintenance tasks in `03_dml_tasks.sql` have been completed.

**Validated final database state:** 9 related tables and exactly **70 records**.

**Central business question:** Where is avoidable claim cost occurring, what
operational conditions are associated with it, and which records require
further review?

---

## 1. Claim operations

The database contains 12 claims across ten distinct status-and-priority
combinations. After DML Task 1 moved the final Submitted claim into Under
Review, Settled, Approved and Under Review are tied as the largest status
groups at three claims each. Rejected contains two claims and Closed contains
one. No claim remains at the initial Submitted stage.

Four claims are High or Critical priority. Three claims are Under Review, but
two of them - CLM-1003 and CLM-1005 - require the most immediate operational
attention because they combine High/Critical priority with claim values above
GBP 9,000. CLM-1012 is also Under Review but is Medium priority.

Online is the dominant submission channel, accounting for half of the claims.
Claim value is highly concentrated: the five largest claims account for about
83% of total claimed value (GBP 70,200 of GBP 84,700). Values range from GBP
650 to GBP 22,000, so the database contains both minor claims and major losses
that require different handling approaches.

**Recommended action:** prioritise CLM-1003 and CLM-1005 for assessment and
review progress, while keeping CLM-1012 in the standard review queue.

---

## 2. Financial risk and value gaps

Ten of the twelve claims have a claimed amount above the estimated loss
recorded at registration. The largest gaps are:

| Claim | Incident | Claimed vs estimated gap |
|---|---|---:|
| CLM-1005 | Burglary | GBP 2,500 |
| CLM-1011 | Fire Damage | GBP 2,500 |
| CLM-1002 | Theft | GBP 1,500 |

All three claims are also high-value cases with fraud alerts. This does not
prove fraud, but it shows that the early claimed-versus-estimated gap is a
useful review indicator.

Every claimed amount remains below the relevant policy coverage limit. Home
claims have the highest average claimed value, driven by the burglary and
fire-damage cases. Travel claims have the lowest average value. Fire Damage
and Burglary are the only incident types with total claimed amounts above GBP
15,000, and each total is driven by one severe case rather than high frequency.

Following the risk reclassification in DML Task 3, three High-risk customers
account for six claims - half of the claim book. However, only one of those six
claims is among the three highest-value claims, suggesting that customer risk
classification tracks repeated activity more strongly than claim value in this
sample.

**Recommended action:** use a claimed-versus-estimated gap of around GBP 1,500
or more as a review trigger, while treating it as a risk indicator rather than
proof of fraud.

---

## 3. Documentation and evidence completeness

The final document set contains:

| Verification status | Documents |
|---|---:|
| Verified | 6 |
| Pending | 2 |
| Rejected | 1 |
| Missing | 1 |
| **Total** | **10** |

Four claims - CLM-1004, CLM-1007, CLM-1010 and CLM-1012 - have no document
record. CLM-1004 is the most significant exception because it is Closed despite
having neither a document record nor a payment record in the database.

Formal third-party reports generally verify successfully. The rejected item is
a customer-supplied valuation that was illegible and lacked itemised receipts.
This indicates that evidence type, not only evidence presence, can influence
verification quality.

The missing repair estimate belongs to the Settled and reopened fire-damage
claim CLM-1011. Payment activity occurred even though mandatory evidence was
still missing, which is a process-control concern rather than only a data-entry
issue.

**Recommended action:** investigate how CLM-1004 was closed without supporting
documents and review the approval control that allowed CLM-1011 to reach
settlement while a mandatory document remained missing.

---

## 4. Fraud alerts and investigations

Five claims have a fraud alert. Four alerts have a related investigation and
one alert - Alert 5, the low-severity Document Timing Anomaly on CLM-1001 - has
no investigation. The unmatched alert is intentionally retained so that the
outer-join analysis can identify incomplete follow-up.

The two largest claims, CLM-1011 at GBP 22,000 and CLM-1005 at GBP 18,500,
also carry the two highest risk scores, 78 and 85 respectively. This shows that
high financial exposure and fraud-control attention overlap in the sample.

The four investigation records contain the following outcomes:

- one Genuine outcome;
- one Inconclusive outcome;
- one Confirmed Fraud outcome;
- one investigation still In Progress with no final outcome.

Only CLM-1011 produced a Confirmed Fraud outcome. The confirmed fraud amount was
GBP 3,500, which was only part of the total GBP 22,000 claim. The fraud related
to fabricated additional repair costs added after reopening, not to the entire
original claim.

Investigation work also generated value when fraud was not confirmed. The
Genuine theft investigation prevented GBP 200 by removing an inflated item,
while the Confirmed Fraud case prevented GBP 3,500.

**Recommended action:** track the high-risk CLM-1005 investigation to closure
and record a documented triage decision for the unmatched Alert 5. Continue
recording prevented loss for all investigation outcomes, not only confirmed
fraud.

---

## 5. Payments and leakage

CLM-1009 is the clearest avoidable-cost case. Its payment of GBP 900 exceeds the
recommended settlement of GBP 650 by GBP 250. The related policy excess is also
GBP 250, yet the payment record shows GBP 0 excess deducted. These findings are
two views of the same control failure: the excess was missed and the resulting
overpayment should be reviewed for recovery.

Total excess deducted is GBP 1,000, while total third-party recovery is GBP
500. Excess collection therefore contributes twice as much cost offset as
recovery activity in this dataset.

Seven claims have no payment record. This group contains three Under Review
claims, two Rejected claims, one Approved claim and the Closed claim CLM-1004.
The Rejected claims are correctly unpaid, while the Approved unpaid claim may
represent a processing delay. CLM-1004 requires separate review because its
Closed status is not supported by either payment or document activity.

CLM-1011 demonstrates a control working correctly: its GBP 2,800 Additional
payment was Reversed after the investigation confirmed fabricated additional
costs.

The dataset also contains one intentionally repeated payment reference,
`PAY-20250912-005`, used by payments on CLM-1002 and CLM-1008. Because the
handbook requires this duplicate-analysis scenario, `payment_reference` is not
UNIQUE. The duplicate is detected analytically through grouping and HAVING.

**Recommended action:** recover or reconcile the GBP 250 overpayment on
CLM-1009, investigate the unsupported closure of CLM-1004, and monitor payment
references for duplication.

---

## Conclusion against the central business question

Avoidable cost is concentrated in identifiable exceptions rather than spread
evenly across the database:

- **CLM-1009** is the clearest leakage case because a GBP 250 excess was missed
  and the payment exceeds the recommendation by the same amount.
- **CLM-1004** is the clearest operational-data exception because it is Closed
  without documents or payment activity.
- **CLM-1011** shows a control successfully identifying and reversing an
  additional payment linked to confirmed fraud.
- **CLM-1005** is the highest-risk unresolved investigation and should remain a
  priority.
- **Alert 5** has no investigation and requires a documented triage decision.

The strongest recurring indicators are large claimed-versus-estimated value
gaps, incomplete mandatory evidence, missing excess deductions, payments above
recommended settlement and fraud alerts without completed follow-up.
