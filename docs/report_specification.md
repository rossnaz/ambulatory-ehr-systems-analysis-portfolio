# Functional & Technical Report Specification
**Report Name:** Ambulatory Care Gap & No-Show Recovery Summary (`AMB-RPT-042`)  
**Requesting Stakeholder:** Clinic Operations Manager, Ambulatory Primary Care  
**Author:** Ross Pitts, Systems Analyst Associate Candidate  
**Target Environment:** Outpatient EHR / Clarity-Style Relational Reporting Layer  
**Version / Status:** v1.0 — Ready for Build & QA Validation  

---

### 1. Business Purpose & ROI Objective
Primary care clinics lose reimbursable visit capacity from late cancellations and no-shows while simultaneously falling behind on preventive quality measures (specifically HbA1c monitoring for diabetic patients and follow-up blood pressure checks for hypertensive patients). This report identifies active ambulatory patients with overdue preventive screenings who also have upcoming scheduled visits or recent missed appointments so clinic care coordinators can conduct targeted outreach and backfill open slots.

### 2. Report Parameters (User Prompts)
| Parameter Name | Prompt Type | Default Value | Required | Behavior / Logic |
| :--- | :--- | :--- | :--- | :--- |
| `p_StartDate` | Date Picker | Current Date − 90 Days | Yes | Filters encounter and lab lookback window |
| `p_EndDate` | Date Picker | Current Date | Yes | Upper bound for historical encounter evaluation |
| `p_DepartmentID` | Multi-Select List | All Active Primary Care Clinics | Yes | Filters by outpatient clinic location (`Departments.dept_id`) |
| `p_CareGapType` | Single-Select | `ALL` (`ALL`, `HBA1C_OVERDUE`, `BP_UNCONTROLLED`) | Yes | Filters output to specific clinical quality measure |
| `p_IncludeNoShowsOnly` | Boolean Flag | `FALSE` | No | When `TRUE`, restricts list to patients with >=1 No-Show in lookback window |

### 3. Inclusion & Exclusion Criteria
**Inclusion Logic:**
* Patient status is `ACTIVE` and age is >= 18 years as of `p_EndDate`.
* Patient has an assigned Primary Care Provider (`PCP_ID` is not null) within the selected `p_DepartmentID`.
* Patient carries an active problem-list diagnosis of Type 2 Diabetes (`ICD-10: E11.9`) **OR** Essential Hypertension (`ICD-10: I10`).
* **HbA1c Gap:** Diagnosis `E11.9` with no completed HbA1c lab result in the past 180 days, or most recent HbA1c > 8.0%.
* **BP Gap:** Diagnosis `I10` with most recent outpatient systolic BP >= 140 mmHg or diastolic BP >= 90 mmHg, and no follow-up visit scheduled within 30 days.

**Exclusion Logic:**
* Exclude patients flagged as `DECEASED` or `TEST_PATIENT`.
* Exclude encounters with visit type `TELEHEALTH_AUDIO_ONLY` when evaluating vital-sign blood pressure gaps.
* Exclude canceled appointments where cancellation occurred > 24 hours in advance (`CANCEL_LEAD_HOURS > 24`) from the no-show outreach count.

### 4. Output Column Definitions
| Column Header | Source Table.Field | Data Type | Transformation / Business Rule |
| :--- | :--- | :--- | :--- |
| `Patient_MRN` | `Patients.mrn` | `VARCHAR(12)` | Unique medical record number |
| `Patient_Name` | `Patients.last_name, first_name` | `VARCHAR(100)` | Formatted as `Last, First` |
| `Primary_Clinic` | `Departments.dept_name` | `VARCHAR(80)` | Clinic name tied to assigned PCP |
| `PCP_Name` | `Providers.provider_name` | `VARCHAR(80)` | Assigned primary care provider |
| `Active_Condition` | `Diagnoses.icd10_code` | `VARCHAR(20)` | Displays `Diabetes (E11.9)`, `Hypertension (I10)`, or `Both` |
| `Care_Gap_Detail` | Derived (`Clinical_Metrics`) | `VARCHAR(120)` | Concatenates last metric value and days since last test/reading |
| `No_Show_Count_90D` | Derived (`Appointments`) | `INTEGER` | Count of `NO_SHOW` statuses between `p_StartDate` and `p_EndDate` |
| `Next_Scheduled_Appt` | Derived (`Appointments`) | `DATE` | Earliest future `SCHEDULED` appointment date, or `NONE` |
| `Outreach_Priority` | Derived Case Statement | `VARCHAR(15)` | `HIGH` (No-Show >= 1 & No Future Appt), `MEDIUM` (Gap + No Future Appt), `LOW` (Future Appt Booked) |

### 5. Sorting, Grouping & Delivery Schedule
* **Primary Grouping:** `Primary_Clinic`
* **Sort Order:** `Outreach_Priority` (`HIGH` -> `MEDIUM` -> `LOW`), then `No_Show_Count_90D` descending, then `Patient_Name` ascending.
* **Delivery Cadence:** Automated batch run every Monday at 06:00 AM MT exported to CSV/PDF for clinic care coordinators.
