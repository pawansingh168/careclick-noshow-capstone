-- ==========================================
-- Task 2.1: Database Setup Verification
-- ==========================================
USE noshow_guard;
SELECT COUNT(*) AS total_clinics FROM clinics;
SELECT COUNT(*) AS total_appointments FROM appointments;
EXEC sp_help 'clinics';
EXEC sp_help 'appointments';

-- ==========================================
-- Task 2.2: No-Show Rate by Clinic (>=95 Appointments)
-- ==========================================
SELECT 
  c.name AS clinic_name,
  COUNT(a.appointment_id) AS total_appointments,
  SUM(CASE WHEN a.status = 'No-Show' THEN 1 ELSE 0 END) AS no_shows,
  (SUM(CASE WHEN a.status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(a.appointment_id)) * 100 AS no_show_pct
FROM appointments a
JOIN clinics c ON a.clinic_id = c.id
GROUP BY c.name
HAVING COUNT(a.appointment_id) >= 95
ORDER BY no_show_pct DESC;

-- ==========================================
-- Task 2.3: Does Booking Far Ahead Matter?
-- ==========================================
SELECT 
    CASE 
        WHEN lead_days BETWEEN 0 AND 3 
            THEN '0-3 Days (Last Minute)'
        WHEN lead_days BETWEEN 4 AND 10 
            THEN '4-10 Days (Medium)'
        ELSE '11+ Days (Advance)'
    END AS lead_time_category,

    COUNT(*) AS total_appointments,

    SUM(CASE 
        WHEN status = 'No-Show' THEN 1 
        ELSE 0 
    END) AS no_shows,

    CAST(
        SUM(CASE 
            WHEN status = 'No-Show' THEN 1.0 
            ELSE 0 
        END) * 100.0 / COUNT(*) 
        AS DECIMAL(5,2)
    ) AS no_show_pct

FROM appointments

GROUP BY 
    CASE 
        WHEN lead_days BETWEEN 0 AND 3 
            THEN '0-3 Days (Last Minute)'
        WHEN lead_days BETWEEN 4 AND 10 
            THEN '4-10 Days (Medium)'
        ELSE '11+ Days (Advance)'
    END

ORDER BY no_show_pct DESC;

-- ==========================================
-- Task 2.4: Monthly Trend Analysis
-- ==========================================
SELECT 
    FORMAT(appointment_date, 'yyyy-MM') AS appointment_month,

    COUNT(*) AS total_appointments,

    SUM(CASE 
        WHEN status = 'No-Show' THEN 1 
        ELSE 0 
    END) AS no_shows,

    CAST(
        SUM(CASE 
            WHEN status = 'No-Show' THEN 1.0 
            ELSE 0 
        END) * 100.0 / COUNT(*) 
        AS DECIMAL(5,2)
    ) AS no_show_pct

FROM appointments

GROUP BY FORMAT(appointment_date, 'yyyy-MM')

ORDER BY appointment_month ASC;

-- ==========================================
-- Task 2.5: Rank Clinics Within City
-- ==========================================
WITH ClinicNoShow AS (
  SELECT 
    c.name AS clinic_name,
    c.CTTR AS city,
    COUNT(a.appointment_id) AS total_appointments,
    (SUM(CASE WHEN a.status = 'No-Show' THEN 1 ELSE 0 END) / COUNT(a.appointment_id)) * 100 AS no_show_pct
  FROM appointments a
  JOIN clinics c ON a.clinic_id = c.id
  GROUP BY c.name, c.CTTR
)
SELECT 
  city,
  clinic_name,
  total_appointments,
  ROUND(no_show_pct, 2) AS no_show_pct,
  RANK() OVER (PARTITION BY city ORDER BY no_show_pct DESC) AS city_rank
FROM ClinicNoShow;