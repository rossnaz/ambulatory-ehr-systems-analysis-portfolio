# End-User Knowledge Base Guide: Resolving Outpatient Care Gap & No-Show Outreach Errors
**Audience:** Ambulatory Front-Desk Schedulers, Medical Assistants (MAs), Clinic Care Coordinators  
**Document ID:** KB-AMB-108  
**Last Updated:** December 2026  

---

### Issue 1: Patient Appears on Outreach List Despite Recent Outside Lab Result
**Symptom:** A patient flags as overdue for an HbA1c test on `AMB-RPT-042`, even though the patient brought paper results from an external lab.  
**Root Cause:** External lab results scanned into the Media/Documents tab without discrete flowsheet/result entry are not read by automated care-gap reporting queries.  
**Resolution Steps:**
1. Open the patient's chart and navigate to **Results Review / External Results**.
2. Enter the discrete numeric value (e.g., `6.9%`) and collection date into the external lab flowsheet field, attaching the scanned PDF as source verification.
3. Save and sign the encounter addendum; the patient will drop off the care-gap report during the next nightly refresh.

**System Prevention Recommendation (Analyst Action):**  
Configure an intake rooming prompt in the Ambulatory Navigator asking *"Outside chronic disease labs completed in the past 6 months?"* with a one-click jump link to discrete result entry so staff do not default to unstructured PDF scanning.

---

### Issue 2: Canceled Appointments Counting as "No-Shows" on Clinic Utilization Reports
**Symptom:** Clinic managers report inflated no-show counts for patients who called ahead to reschedule.  
**Root Cause:** Front-desk staff selected **No-Show** instead of **Canceled — Patient Initiated** with an accurate cancellation timestamp, or failed to cancel the old slot when booking a new date.  
**Resolution Steps:**
1. Open the patient's **Appointment Desk** and locate the historical encounter.
2. Select **Modify Status -> Canceled**, choose the appropriate cancellation reason, and verify the timestamp reflects when the patient contacted the clinic.
3. Confirm the replacement appointment is linked as an active `SCHEDULED` visit.

**System Prevention Recommendation (Analyst Action):**  
Enable a scheduling hard-stop warning when a scheduler books a new primary care follow-up within 7 days of an existing `SCHEDULED` visit with the same department, prompting them to cancel or reschedule the original slot immediately.
