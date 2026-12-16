# Ambulatory Clinic Workflow Optimization & Error Prevention Case Study
**Author:** Ross Pitts, Lean Six Sigma Green Belt  
**Target Scope:** Outpatient Primary Care Check-In, Rooming & Referral Intake  

---

### 1. Problem Statement & Root-Cause Analysis (DMAIC)
Outpatient clinics experience two recurring system-driven bottlenecks:
1. **Unstructured External Lab Scanning:** Medical Assistants (MAs) scan outside paper lab results into the Media tab without entering discrete values, causing false-positive care-gap alerts on `AMB-RPT-042`.
2. **Duplicate Follow-Up Bookings:** Front-desk schedulers book replacement visits without canceling the original slot, inflating clinic no-show metrics.

### 2. Future-State Outpatient Intake & Scheduling Workflow
```mermaid
flowchart TD
    A[Patient Arrives / Calls Clinic] --> B{Existing Appt Within 7 Days?}
    B -- Yes --> C[System Hard-Stop Prompt: Cancel or Reschedule Original Slot]
    B -- No --> D[Book / Check-In Visit]
    C --> D
    D --> E[MA Rooming Navigator]
    E --> F{Outside Chronic Labs in Last 6 Mos?}
    F -- Yes --> G[One-Click Jump to Discrete Result Entry + Attach PDF]
    F -- No --> H[Standard Vitals & Problem List Review]
    G --> H
    H --> I[Provider Encounter & After-Visit Summary]
```

### 3. Projected Operational Impact
* **Reduces False Care-Gap Outreach:** Care coordinators spend outreach calls on patients who genuinely lack recent HbA1c or BP follow-ups.
* **Protects Clinic Utilization Metrics:** Prevents false no-shows caused by unlinked reschedules, improving template capacity forecasting.
