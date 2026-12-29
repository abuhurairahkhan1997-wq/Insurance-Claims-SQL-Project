-- ============================================================
-- INSURANCE CLAIMS LEAKAGE AND INVESTIGATION
-- 01_database_creation.sql
-- Database and table creation statements.
--
-- Run this file first. It rebuilds the project database from a
-- clean state and creates the nine required tables in dependency
-- order so that every FOREIGN KEY can reference an existing parent.
-- ============================================================

DROP DATABASE IF EXISTS insurance_claims;
CREATE DATABASE insurance_claims;
USE insurance_claims;

-- ------------------------------------------------------------
-- 1. Customers (parent table - no dependencies)
-- ------------------------------------------------------------
CREATE TABLE Customers (
    customer_id     INT PRIMARY KEY,
    full_name       VARCHAR(100) NOT NULL,
    date_of_birth   DATE NOT NULL,
    email           VARCHAR(120) NOT NULL,
    phone_number    VARCHAR(20) NOT NULL,
    city            VARCHAR(50) NOT NULL,
    region          VARCHAR(50) NOT NULL,
    customer_since  DATE NOT NULL,
    risk_category   VARCHAR(10) NOT NULL,

    CONSTRAINT uq_customers_email
        UNIQUE (email),
    CONSTRAINT uq_customers_phone
        UNIQUE (phone_number),
    CONSTRAINT chk_customers_id_positive
        CHECK (customer_id > 0),
    CONSTRAINT chk_customers_risk_category
        CHECK (risk_category IN ('Low', 'Medium', 'High'))
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- 2. Assessors (parent table - no dependencies)
-- ------------------------------------------------------------
CREATE TABLE Assessors (
    assessor_id         INT PRIMARY KEY,
    assessor_name       VARCHAR(100) NOT NULL,
    specialisation      VARCHAR(30) NOT NULL,
    region              VARCHAR(50) NOT NULL,
    hire_date           DATE NOT NULL,
    experience_years    INT NOT NULL,
    employment_status   VARCHAR(15) NOT NULL DEFAULT 'Active',
    supervisor_name     VARCHAR(100) NULL,

    CONSTRAINT chk_assessors_specialisation
        CHECK (specialisation IN (
            'Motor', 'Home', 'Travel', 'Personal Accident'
        )),
    CONSTRAINT chk_assessors_experience
        CHECK (experience_years >= 0),
    CONSTRAINT chk_assessors_employment_status
        CHECK (employment_status IN ('Active', 'Leave', 'Inactive'))
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- 3. Policies (child of Customers)
-- ------------------------------------------------------------
CREATE TABLE Policies (
    policy_id            INT PRIMARY KEY,
    customer_id          INT NOT NULL,
    policy_number        VARCHAR(25) NOT NULL,
    policy_type          VARCHAR(30) NOT NULL,
    coverage_level       VARCHAR(20) NOT NULL,
    start_date           DATE NOT NULL,
    end_date             DATE NOT NULL,
    annual_premium_gbp   DECIMAL(10,2) NOT NULL,
    coverage_limit_gbp   DECIMAL(12,2) NOT NULL,
    excess_amount_gbp    DECIMAL(10,2) NOT NULL DEFAULT 0,
    policy_status        VARCHAR(15) NOT NULL DEFAULT 'Active',

    CONSTRAINT uq_policies_policy_number
        UNIQUE (policy_number),
    CONSTRAINT fk_policies_customer
        FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id),
    CONSTRAINT chk_policies_type
        CHECK (policy_type IN (
            'Motor', 'Home', 'Travel', 'Personal Accident'
        )),
    CONSTRAINT chk_policies_coverage_level
        CHECK (coverage_level IN (
            'Basic', 'Standard', 'Comprehensive'
        )),
    CONSTRAINT chk_policies_premium_positive
        CHECK (annual_premium_gbp > 0),
    CONSTRAINT chk_policies_coverage_limit_positive
        CHECK (coverage_limit_gbp > 0),
    CONSTRAINT chk_policies_excess_nonnegative
        CHECK (excess_amount_gbp >= 0),
    CONSTRAINT chk_policies_status
        CHECK (policy_status IN (
            'Active', 'Expired', 'Cancelled', 'Suspended'
        )),
    CONSTRAINT chk_policies_dates
        CHECK (end_date > start_date),
    CONSTRAINT chk_policies_limit_above_premium
        CHECK (coverage_limit_gbp > annual_premium_gbp)
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- 4. Claims (child of Policies)
-- ------------------------------------------------------------
CREATE TABLE Claims (
    claim_id             INT PRIMARY KEY,
    policy_id            INT NOT NULL,
    claim_number         VARCHAR(25) NOT NULL,
    incident_date        DATE NOT NULL,
    claim_date           DATE NOT NULL,
    incident_type        VARCHAR(40) NOT NULL,
    incident_location    VARCHAR(100) NOT NULL,
    claim_description    VARCHAR(250) NOT NULL,
    claimed_amount_gbp   DECIMAL(12,2) NOT NULL,
    estimated_loss_gbp   DECIMAL(12,2) NOT NULL,
    claim_status         VARCHAR(20) NOT NULL DEFAULT 'Submitted',
    claim_priority       VARCHAR(10) NOT NULL,
    submission_channel   VARCHAR(15) NOT NULL,
    closed_date          DATE NULL,
    rejection_reason     VARCHAR(150) NULL,
    reopened_flag        VARCHAR(3) NOT NULL DEFAULT 'No',

    CONSTRAINT uq_claims_claim_number
        UNIQUE (claim_number),
    CONSTRAINT fk_claims_policy
        FOREIGN KEY (policy_id)
        REFERENCES Policies(policy_id),
    CONSTRAINT chk_claims_amount_positive
        CHECK (claimed_amount_gbp > 0),
    CONSTRAINT chk_claims_estimated_nonnegative
        CHECK (estimated_loss_gbp >= 0),
    CONSTRAINT chk_claims_status
        CHECK (claim_status IN (
            'Submitted', 'Under Review', 'Approved',
            'Rejected', 'Settled', 'Closed'
        )),
    CONSTRAINT chk_claims_priority
        CHECK (claim_priority IN ('Low', 'Medium', 'High', 'Critical')),
    CONSTRAINT chk_claims_channel
        CHECK (submission_channel IN ('Online', 'Phone', 'Branch', 'Broker')),
    CONSTRAINT chk_claims_reopened_flag
        CHECK (reopened_flag IN ('Yes', 'No')),
    CONSTRAINT chk_claims_dates
        CHECK (claim_date >= incident_date),
    CONSTRAINT chk_claims_closed_date_order
        CHECK (closed_date IS NULL OR closed_date >= claim_date),
    CONSTRAINT chk_claims_closed_date_required
        CHECK (claim_status <> 'Closed' OR closed_date IS NOT NULL),
    CONSTRAINT chk_claims_rejection_reason
        CHECK (claim_status <> 'Rejected' OR rejection_reason IS NOT NULL)
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- 5. Claim_Assessments (child of Claims and Assessors)
-- ------------------------------------------------------------
CREATE TABLE Claim_Assessments (
    assessment_id                INT PRIMARY KEY,
    claim_id                     INT NOT NULL,
    assessor_id                  INT NOT NULL,
    assigned_date                DATE NOT NULL,
    assessment_date              DATE NULL,
    assessed_loss_gbp            DECIMAL(12,2) NULL,
    recommended_settlement_gbp   DECIMAL(12,2) NULL,
    assessment_outcome           VARCHAR(25) NOT NULL DEFAULT 'Pending',
    supervisor_review_required   VARCHAR(3) NOT NULL DEFAULT 'No',
    supervisor_approved          VARCHAR(10) NOT NULL DEFAULT 'Pending',

    CONSTRAINT fk_assessments_claim
        FOREIGN KEY (claim_id)
        REFERENCES Claims(claim_id),
    CONSTRAINT fk_assessments_assessor
        FOREIGN KEY (assessor_id)
        REFERENCES Assessors(assessor_id),
    CONSTRAINT chk_assessments_loss_nonnegative
        CHECK (assessed_loss_gbp IS NULL OR assessed_loss_gbp >= 0),
    CONSTRAINT chk_assessments_settlement_nonnegative
        CHECK (
            recommended_settlement_gbp IS NULL
            OR recommended_settlement_gbp >= 0
        ),
    CONSTRAINT chk_assessments_outcome
        CHECK (assessment_outcome IN (
            'Pending', 'Approve', 'Reject',
            'Investigate', 'Request Documents'
        )),
    CONSTRAINT chk_assessments_review_required
        CHECK (supervisor_review_required IN ('Yes', 'No')),
    CONSTRAINT chk_assessments_supervisor_approved
        CHECK (supervisor_approved IN ('Yes', 'No', 'Pending')),
    CONSTRAINT chk_assessments_date_required
        CHECK (
            assessment_outcome = 'Pending'
            OR assessment_date IS NOT NULL
        ),
    CONSTRAINT chk_assessments_settlement_outcome
        CHECK (
            recommended_settlement_gbp IS NOT NULL
            OR assessment_outcome IN (
                'Pending', 'Investigate', 'Request Documents'
            )
        )
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- 6. Claim_Documents (child of Claims)
-- ------------------------------------------------------------
CREATE TABLE Claim_Documents (
    document_id          INT PRIMARY KEY,
    claim_id             INT NOT NULL,
    document_type        VARCHAR(50) NOT NULL,
    mandatory_flag       VARCHAR(3) NOT NULL DEFAULT 'No',
    requested_date       DATE NOT NULL,
    received_date        DATE NULL,
    verification_status  VARCHAR(15) NOT NULL DEFAULT 'Pending',
    rejection_reason     VARCHAR(150) NULL,

    CONSTRAINT fk_documents_claim
        FOREIGN KEY (claim_id)
        REFERENCES Claims(claim_id),
    CONSTRAINT chk_documents_mandatory_flag
        CHECK (mandatory_flag IN ('Yes', 'No')),
    CONSTRAINT chk_documents_verification_status
        CHECK (verification_status IN (
            'Pending', 'Verified', 'Rejected', 'Missing'
        )),
    CONSTRAINT chk_documents_received_date_order
        CHECK (received_date IS NULL OR received_date >= requested_date),
    CONSTRAINT chk_documents_received_date_status
        CHECK (
            verification_status IN ('Pending', 'Missing')
            OR received_date IS NOT NULL
        ),
    CONSTRAINT chk_documents_rejection_reason
        CHECK (
            verification_status <> 'Rejected'
            OR rejection_reason IS NOT NULL
        )
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- 7. Fraud_Alerts (child of Claims)
-- ------------------------------------------------------------
CREATE TABLE Fraud_Alerts (
    alert_id           INT PRIMARY KEY,
    claim_id           INT NOT NULL,
    alert_date         DATE NOT NULL,
    alert_type         VARCHAR(60) NOT NULL,
    alert_source       VARCHAR(20) NOT NULL,
    risk_score         INT NOT NULL,
    alert_severity     VARCHAR(10) NOT NULL,
    alert_status       VARCHAR(15) NOT NULL DEFAULT 'Open',
    alert_description  VARCHAR(250) NOT NULL,

    CONSTRAINT fk_alerts_claim
        FOREIGN KEY (claim_id)
        REFERENCES Claims(claim_id),
    CONSTRAINT chk_alerts_source
        CHECK (alert_source IN ('System', 'Assessor', 'External')),
    CONSTRAINT chk_alerts_risk_score
        CHECK (risk_score BETWEEN 0 AND 100),
    CONSTRAINT chk_alerts_severity
        CHECK (alert_severity IN ('Low', 'Medium', 'High', 'Critical')),
    CONSTRAINT chk_alerts_status
        CHECK (alert_status IN (
            'Open', 'Investigating', 'Cleared', 'Confirmed'
        ))
) ENGINE = InnoDB;

-- A CHECK constraint cannot validate a relationship across two tables.
-- The rule that a Confirmed alert must be supported by a completed
-- investigation is therefore enforced by the inserted data and checked
-- again through the join queries in 05_join_queries.sql.

-- ------------------------------------------------------------
-- 8. Investigations (child of Claims and Fraud_Alerts)
-- ------------------------------------------------------------
CREATE TABLE Investigations (
    investigation_id             INT PRIMARY KEY,
    claim_id                     INT NOT NULL,
    alert_id                     INT NOT NULL,
    investigator_name            VARCHAR(100) NOT NULL,
    investigation_start_date     DATE NOT NULL,
    investigation_end_date       DATE NULL,
    investigation_status         VARCHAR(15) NOT NULL DEFAULT 'Open',
    investigation_outcome        VARCHAR(20) NULL,
    confirmed_fraud_amount_gbp   DECIMAL(12,2) NOT NULL DEFAULT 0,
    prevented_loss_gbp           DECIMAL(12,2) NOT NULL DEFAULT 0,
    action_taken                 VARCHAR(150) NULL,

    CONSTRAINT fk_investigations_claim
        FOREIGN KEY (claim_id)
        REFERENCES Claims(claim_id),
    CONSTRAINT fk_investigations_alert
        FOREIGN KEY (alert_id)
        REFERENCES Fraud_Alerts(alert_id),
    CONSTRAINT chk_investigations_status
        CHECK (investigation_status IN (
            'Open', 'In Progress', 'Completed', 'Escalated'
        )),
    CONSTRAINT chk_investigations_outcome
        CHECK (
            investigation_outcome IS NULL
            OR investigation_outcome IN (
                'Genuine', 'Suspected Fraud',
                'Confirmed Fraud', 'Inconclusive'
            )
        ),
    CONSTRAINT chk_investigations_fraud_amount
        CHECK (confirmed_fraud_amount_gbp >= 0),
    CONSTRAINT chk_investigations_prevented_loss
        CHECK (prevented_loss_gbp >= 0),
    CONSTRAINT chk_investigations_end_date_order
        CHECK (
            investigation_end_date IS NULL
            OR investigation_end_date >= investigation_start_date
        ),
    CONSTRAINT chk_investigations_completed_fields
        CHECK (
            investigation_status <> 'Completed'
            OR (
                investigation_end_date IS NOT NULL
                AND investigation_outcome IS NOT NULL
            )
        ),
    CONSTRAINT chk_investigations_fraud_consistency
        CHECK (
            (
                investigation_outcome = 'Confirmed Fraud'
                AND confirmed_fraud_amount_gbp > 0
            )
            OR
            (
                (
                    investigation_outcome IS NULL
                    OR investigation_outcome <> 'Confirmed Fraud'
                )
                AND confirmed_fraud_amount_gbp = 0
            )
        )
) ENGINE = InnoDB;

-- ------------------------------------------------------------
-- 9. Claim_Payments (child of Claims)
-- payment_reference is deliberately not UNIQUE because the
-- dataset must contain one repeated reference for duplicate-
-- payment analysis.
-- ------------------------------------------------------------
CREATE TABLE Claim_Payments (
    payment_id             INT PRIMARY KEY,
    claim_id               INT NOT NULL,
    payment_date           DATE NOT NULL,
    payment_type           VARCHAR(15) NOT NULL,
    payment_amount_gbp     DECIMAL(12,2) NOT NULL,
    payee_type             VARCHAR(20) NOT NULL,
    payment_method         VARCHAR(20) NOT NULL,
    payment_status         VARCHAR(15) NOT NULL DEFAULT 'Pending',
    excess_deducted_gbp    DECIMAL(10,2) NOT NULL DEFAULT 0,
    recovery_amount_gbp    DECIMAL(12,2) NOT NULL DEFAULT 0,
    payment_reference      VARCHAR(40) NOT NULL,
    authorised_by          VARCHAR(100) NOT NULL,

    CONSTRAINT fk_payments_claim
        FOREIGN KEY (claim_id)
        REFERENCES Claims(claim_id),
    CONSTRAINT chk_payments_type
        CHECK (payment_type IN (
            'Initial', 'Final', 'Additional', 'Recovery', 'Refund'
        )),
    CONSTRAINT chk_payments_amount_positive
        CHECK (payment_amount_gbp > 0),
    CONSTRAINT chk_payments_payee_type
        CHECK (payee_type IN (
            'Customer', 'Garage', 'Hospital', 'Contractor', 'Solicitor'
        )),
    CONSTRAINT chk_payments_method
        CHECK (payment_method IN (
            'Bank Transfer', 'Cheque', 'Direct Payment'
        )),
    CONSTRAINT chk_payments_status
        CHECK (payment_status IN (
            'Pending', 'Paid', 'Failed', 'Reversed', 'Cancelled'
        )),
    CONSTRAINT chk_payments_excess_nonnegative
        CHECK (excess_deducted_gbp >= 0),
    CONSTRAINT chk_payments_recovery_nonnegative
        CHECK (recovery_amount_gbp >= 0)
) ENGINE = InnoDB;

-- ============================================================
-- End of schema creation.
-- ============================================================
