-- QUERY 1: Ambulatory Care Gap & No-Show Recovery Summary (AMB-RPT-042)
WITH ReportParams AS (
    SELECT DATE('2026-09-16') AS start_date, DATE('2026-12-15') AS end_date
),
LatestMetrics AS (
    SELECT
        patient_id,
        MAX(CASE WHEN metric_type = 'HBA1C' THEN metric_value END) AS last_hba1c,
        MAX(CASE WHEN metric_type = 'HBA1C' THEN recorded_date END) AS last_hba1c_date,
        MAX(CASE WHEN metric_type = 'BP_SYSTOLIC' THEN metric_value END) AS last_sbp,
        MAX(CASE WHEN metric_type = 'BP_SYSTOLIC' THEN recorded_date END) AS last_bp_date
    FROM Clinical_Metrics
    GROUP BY patient_id
),
ApptSummary AS (
    SELECT
        a.patient_id,
        COUNT(CASE WHEN a.appt_status = 'NO_SHOW' AND a.appt_date BETWEEN rp.start_date AND rp.end_date THEN 1 END) AS no_show_count_90d,
        MIN(CASE WHEN a.appt_status = 'SCHEDULED' AND a.appt_date > rp.end_date THEN a.appt_date END) AS next_scheduled_appt
    FROM Appointments a
    CROSS JOIN ReportParams rp
    GROUP BY a.patient_id
),
PatientConditions AS (
    SELECT
        patient_id,
        MAX(CASE WHEN icd10_code = 'E11.9' AND is_active = 1 THEN 1 ELSE 0 END) AS has_diabetes,
        MAX(CASE WHEN icd10_code = 'I10' AND is_active = 1 THEN 1 ELSE 0 END) AS has_htn
    FROM Diagnoses
    GROUP BY patient_id
)
SELECT
    p.mrn AS Patient_MRN,
    p.last_name || ', ' || p.first_name AS Patient_Name,
    d.dept_name AS Primary_Clinic,
    pr.provider_name || ' (' || pr.credentials || ')' AS PCP_Name,
    CASE
        WHEN pc.has_diabetes = 1 AND pc.has_htn = 1 THEN 'Both (E11.9, I10)'
        WHEN pc.has_diabetes = 1 THEN 'Diabetes (E11.9)'
        WHEN pc.has_htn = 1 THEN 'Hypertension (I10)'
    END AS Active_Condition,
    TRIM(
        COALESCE(CASE WHEN pc.has_diabetes = 1 AND (lm.last_hba1c > 8.0 OR JULIANDAY(rp.end_date) - JULIANDAY(lm.last_hba1c_date) > 180)
            THEN 'HbA1c: ' || lm.last_hba1c || '% (' || CAST(JULIANDAY(rp.end_date) - JULIANDAY(lm.last_hba1c_date) AS INTEGER) || 'd ago); ' END, '') ||
        COALESCE(CASE WHEN pc.has_htn = 1 AND lm.last_sbp >= 140
            THEN 'SBP: ' || CAST(lm.last_sbp AS INTEGER) || ' mmHg (' || CAST(JULIANDAY(rp.end_date) - JULIANDAY(lm.last_bp_date) AS INTEGER) || 'd ago)' END, '')
    ) AS Care_Gap_Detail,
    COALESCE(aps.no_show_count_90d, 0) AS No_Show_Count_90D,
    COALESCE(aps.next_scheduled_appt, 'NONE') AS Next_Scheduled_Appt,
    CASE
        WHEN COALESCE(aps.no_show_count_90d, 0) >= 1 AND aps.next_scheduled_appt IS NULL THEN 'HIGH'
        WHEN aps.next_scheduled_appt IS NULL THEN 'MEDIUM'
        ELSE 'LOW'
    END AS Outreach_Priority
FROM Patients p
CROSS JOIN ReportParams rp
JOIN Providers pr ON p.pcp_id = pr.provider_id
JOIN Departments d ON pr.dept_id = d.dept_id
JOIN PatientConditions pc ON p.patient_id = pc.patient_id
LEFT JOIN LatestMetrics lm ON p.patient_id = lm.patient_id
LEFT JOIN ApptSummary aps ON p.patient_id = aps.patient_id
WHERE p.status = 'ACTIVE'
  AND (pc.has_diabetes = 1 OR pc.has_htn = 1)
  AND (
      (pc.has_diabetes = 1 AND (lm.last_hba1c > 8.0 OR lm.last_hba1c_date IS NULL OR JULIANDAY(rp.end_date) - JULIANDAY(lm.last_hba1c_date) > 180))
      OR (pc.has_htn = 1 AND (lm.last_sbp >= 140 OR lm.last_bp_date IS NULL))
  )
ORDER BY Primary_Clinic ASC, CASE Outreach_Priority WHEN 'HIGH' THEN 1 WHEN 'MEDIUM' THEN 2 ELSE 3 END ASC, No_Show_Count_90D DESC, Patient_Name ASC;

-- QUERY 2: Clinic ROI & Recoverable Capacity Summary
SELECT
    d.dept_name AS Clinic_Name,
    COUNT(CASE WHEN a.appt_status = 'NO_SHOW' THEN 1 END) AS Total_No_Shows,
    COUNT(CASE WHEN a.appt_status = 'CANCELED' AND a.cancel_lead_hours <= 24 THEN 1 END) AS Late_Cancels_Under_24H,
    COUNT(CASE WHEN a.appt_status = 'NO_SHOW' OR (a.appt_status = 'CANCELED' AND a.cancel_lead_hours <= 24) THEN 1 END) AS Recoverable_Slots,
    '$' || (COUNT(CASE WHEN a.appt_status = 'NO_SHOW' OR (a.appt_status = 'CANCELED' AND a.cancel_lead_hours <= 24) THEN 1 END) * 145) AS Est_Recoverable_Revenue
FROM Appointments a
JOIN Departments d ON a.dept_id = d.dept_id
JOIN Patients p ON a.patient_id = p.patient_id
WHERE p.status = 'ACTIVE'
GROUP BY d.dept_name
ORDER BY Recoverable_Slots DESC;
