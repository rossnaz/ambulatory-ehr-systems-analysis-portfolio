# Ambulatory EHR Reporting, QA & Workflow Optimization Portfolio
**Author:** Ross Pitts | Lakewood, CO  
**Certifications & Education:** B.S. Computer Science (In Progress, WGU) • CompTIA A+ • Lean Six Sigma Green Belt  

## Overview
This repository models the core responsibilities of an **Epic Ambulatory Systems Analyst Associate**: translating outpatient clinic bottlenecks into formal technical specifications, building and validating relational SQL queries, executing structured QA test scripts, and writing end-user troubleshooting documentation to prevent recurring operational errors.

## Repository Structure
* **[`docs/workflow_optimization_case_study.md`](docs/workflow_optimization_case_study.md):** Lean Six Sigma root-cause analysis and future-state Mermaid workflow diagram for outpatient intake and scheduling error prevention.
* **[`docs/report_specification.md`](docs/report_specification.md):** Complete functional and technical specification (`AMB-RPT-042`) for an outpatient chronic care-gap and no-show recovery report, including parameter prompts, ICD-10 inclusion/exclusion rules, and column transformations.
* **[`sql/01_schema_and_seed.sql`](sql/01_schema_and_seed.sql) & [`sql/02_report_queries.sql`](sql/02_report_queries.sql):** Normalized 6-table SQLite database schema (`Departments`, `Providers`, `Patients`, `Diagnoses`, `Appointments`, `Clinical_Metrics`) and production queries calculating patient outreach priority and recoverable clinic revenue.
* **[`qa/test_script_matrix.md`](qa/test_script_matrix.md):** End-to-end QA validation matrix verifying edge-case exclusions (`TEST_PATIENT`, advance cancellations) and clinical threshold logic.
* **[`kb/end_user_troubleshooting_guide.md`](kb/end_user_troubleshooting_guide.md):** Clinic-facing Knowledge Base troubleshooting guides paired with system-level root-cause prevention recommendations.

---

## Validated Query Outputs (`AMB-RPT-042`)

### 1. Patient Care Gap & Outreach Priority Report
| Patient_MRN | Patient_Name | Primary_Clinic | PCP_Name | Active_Condition | Care_Gap_Detail | No_Show_Count_90D | Next_Scheduled_Appt | Outreach_Priority |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :---: | :---: |
| `MRN100451` | Vance, Marcus | Aurora North Family Medicine | Patel, Anita (MD) | Both (E11.9, I10) | HbA1c: 9.2% (219d ago); SBP: 148 mmHg (105d ago) | 2 | `NONE` | **HIGH** |
| `MRN100452` | Rostova, Elena | Aurora North Family Medicine | Patel, Anita (MD) | Hypertension (I10) | SBP: 146 mmHg (40d ago) | 0 | `2027-01-10` | **LOW** |
| `MRN100454` | Jenkins, Sarah | Lakewood Internal Medicine | Chen, Evelyn (NP) | Hypertension (I10) | SBP: 152 mmHg (56d ago) | 1 | `NONE` | **HIGH** |

### 2. Clinic ROI & Recoverable Capacity Summary
| Clinic_Name | Total_No_Shows | Late_Cancels_Under_24H | Recoverable_Slots | Est_Recoverable_Revenue |
| :--- | :---: | :---: | :---: | :---: |
| Aurora North Family Medicine | 2 | 0 | 2 | **$290** |
| Lakewood Internal Medicine | 1 | 0 | 1 | **$145** |
