# QA Validation & Test Script Matrix — Report AMB-RPT-042
**Tester:** Ross Pitts  
**Build Version:** v1.0 (SQLite Prototype)  
**Test Execution Date:** 2026-12-15  

| Test ID | Scenario / Requirement Tested | Preconditions / Seed Record | Execution Steps | Expected Result | Actual Result | Status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **TC-01** | Exclude Test Patients | `MRN999999` has `status = 'TEST_PATIENT'` and active Diabetes (`E11.9`). | Execute `02_report_queries.sql` Query 1. | `MRN999999` is excluded from report output. | Excluded as expected. | **PASS** |
| **TC-02** | High Priority Outreach Flag | `MRN100451` (Marcus Vance) has 2 `NO_SHOW` visits in 90 days, HbA1c 9.2%, and no future appointment. | Execute Query 1 and inspect `Outreach_Priority` and `No_Show_Count_90D`. | `No_Show_Count_90D = 2`, `Next_Scheduled_Appt = NONE`, `Outreach_Priority = HIGH`. | Returned `2`, `NONE`, and `HIGH`. | **PASS** |
| **TC-03** | Low Priority When Future Appt Exists | `MRN100452` (Elena Rostova) has SBP 146 mmHg (`>=140`) and a future `SCHEDULED` visit on `2027-01-10`. | Execute Query 1 and inspect `Outreach_Priority`. | Patient appears in list with `Outreach_Priority = LOW`. | Returned `2027-01-10` and `LOW`. | **PASS** |
| **TC-04** | Exclude Controlled Chronic Patients | `MRN100453` (David Kowalski) has Diabetes (`E11.9`), recent HbA1c `6.8%` (`<=8.0%`, `<180` days), and an advance cancellation (`48h`). | Execute Query 1 and check for `MRN100453`. | Patient is excluded because care gap criteria are not met. | Excluded as expected. | **PASS** |
| **TC-05** | Advance Cancellation Exclusion in ROI | `MRN100453` canceled `48` hours prior (`>24h` threshold). | Execute Query 2 (Clinic ROI Rollup). | `48h` cancellation is not counted in `Late_Cancels_Under_24H`. | Counted `0` late cancels. | **PASS** |
| **TC-06** | Multi-Clinic Grouping & Sorting | Active gaps exist in both `Aurora North Family Medicine` and `Lakewood Internal Medicine`. | Inspect row ordering in Query 1 output. | Results group alphabetically by `Primary_Clinic`, then sort `HIGH` before `LOW`. | Grouped and sorted accurately. | **PASS** |
