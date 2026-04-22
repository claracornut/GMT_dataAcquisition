\COPY (
WITH video_windows AS (
  SELECT
    n.run_id,
    MIN(n.time) FILTER (WHERE n.note LIKE 'START%') AS t_start,
    MAX(n.time) FILTER (WHERE n.note LIKE 'END%')   AS t_end
  FROM notes n
  JOIN runs r ON r.id = n.run_id
  WHERE r.name IN (
    'ytb-Ublock-v3', 'ytb-AdGuard_V3', 'ytb-AdBlockPlus-v3',
    'ytb-noAddBlock-v3', 'ytb-premium-v3'
  )
  GROUP BY n.run_id
),
per_run AS (
  SELECT
    r.id, r.name, r.created_at,
    (vw.t_end - vw.t_start) / 1e6 AS duration_video_s,
    COALESCE(SUM(mv.value) FILTER (WHERE m.metric = 'energy_impact_powermetrics_vm'), 0)            AS energy_impact_powermetrics_vm,
    COALESCE(SUM(mv.value) FILTER (WHERE m.metric = 'cpu_time_powermetrics_vm'), 0)                 AS cpu_time_powermetrics_vm,
    COALESCE(SUM(mv.value) FILTER (WHERE m.metric = 'cpu_utilization_mach_system'), 0)              AS cpu_utilization_mach_system,
    COALESCE(SUM(mv.value) FILTER (WHERE m.metric = 'disk_io_bytesread_powermetrics_vm'), 0)        AS disk_io_bytesread_powermetrics_vm,
    COALESCE(SUM(mv.value) FILTER (WHERE m.metric = 'gpu_energy_powermetrics_component'), 0)        AS gpu_energy_powermetrics_component,
    COALESCE(SUM(mv.value) FILTER (WHERE m.metric = 'cores_energy_powermetrics_component'), 0)      AS cores_energy_powermetrics_component
  FROM runs r
  JOIN video_windows vw ON vw.run_id = r.id
  JOIN measurement_metrics m ON m.run_id = r.id
  JOIN measurement_values mv ON mv.measurement_metric_id = m.id
                        AND mv.time >= vw.t_start
                        AND mv.time <= vw.t_end
  GROUP BY r.id, r.name, r.created_at, vw.t_start, vw.t_end
),
valid_runs AS (
  SELECT * FROM per_run
  WHERE cpu_time_powermetrics_vm > 0
    AND cores_energy_powermetrics_component > 0
    AND energy_impact_powermetrics_vm > 0
)
SELECT
  name AS categorie,
  COUNT(*) AS n_runs_valides,
  STDDEV(duration_video_s)/AVG(duration_video_s)                                        AS cv_duration_video_s,
  STDDEV(energy_impact_powermetrics_vm)/AVG(energy_impact_powermetrics_vm)              AS cv_energy_impact_powermetrics_vm,
  STDDEV(cpu_time_powermetrics_vm)/AVG(cpu_time_powermetrics_vm)                        AS cv_cpu_time_powermetrics_vm,
  STDDEV(cpu_utilization_mach_system)/AVG(cpu_utilization_mach_system)                  AS cv_cpu_utilization_mach_system,
  STDDEV(disk_io_bytesread_powermetrics_vm)/AVG(disk_io_bytesread_powermetrics_vm)      AS cv_disk_io_bytesread_powermetrics_vm,
  STDDEV(gpu_energy_powermetrics_component)/AVG(gpu_energy_powermetrics_component)      AS cv_gpu_energy_powermetrics_component,
  STDDEV(cores_energy_powermetrics_component)/AVG(cores_energy_powermetrics_component)  AS cv_cores_energy_powermetrics_component
FROM valid_runs
GROUP BY name
ORDER BY name
) TO '/Users/claracornut/PROJH415/GMT_dataAcquisition/macOS/csv files/video only/cv_video_only.csv'
WITH CSV HEADER;