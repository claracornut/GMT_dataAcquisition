# Notes
## AI use
The SQL queries in this section were made with the help of generative tools:
- debeugging the part that filters the valid runs
- the part that cropps the measure with the notes

## database command
```bash
psql -h localhost -p 9573 -U postgres -d green-coding -c "<copy paste sql request here>"
```

## database structure

### Structure de la DB complète

Commande : `\dt`
```
                   List of tables
 Schema |            Name             | Type  |  Owner
--------+-----------------------------+-------+----------
 public | carbon_intensity            | table | postgres
 public | carbondb_data               | table | postgres
 public | carbondb_data_raw           | table | postgres
 public | carbondb_machines           | table | postgres
 public | carbondb_projects           | table | postgres
 public | carbondb_sources            | table | postgres
 public | carbondb_tags               | table | postgres
 public | carbondb_types              | table | postgres
 public | categories                  | table | postgres
 public | ci_measurements             | table | postgres
 public | client_status               | table | postgres
 public | cluster_changelog           | table | postgres
 public | cluster_status_messages     | table | postgres
 public | hog_simplified_measurements | table | postgres
 public | hog_top_processes           | table | postgres
 public | ip_data                     | table | postgres
 public | jobs                        | table | postgres
 public | machines                    | table | postgres
 public | measurement_metrics         | table | postgres
 public | measurement_values          | table | postgres
 public | network_intercepts          | table | postgres
 public | notes                       | table | postgres
 public | optimizations               | table | postgres
 public | phase_stats                 | table | postgres
 public | runs                        | table | postgres
 public | users                       | table | postgres
 public | warnings                    | table | postgres
 public | watchlist                   | table | postgres
```

### Table `runs`

Commande : `\d runs`
```
                                       Table "public.runs"
          Column          |           Type           | Collation | Nullable |      Default       
--------------------------+--------------------------+-----------+----------+--------------------
 id                       | uuid                     |           | not null | uuid_generate_v4()
 job_id                   | integer                  |           |          | 
 name                     | text                     |           |          | 
 uri                      | text                     |           | not null | 
 branch                   | text                     |           | not null | 
 commit_hash              | text                     |           |          | 
 commit_timestamp         | timestamp with time zone |           |          | 
 category_ids             | integer[]                |           |          | 
 usage_scenario           | json                     |           |          | 
 usage_scenario_variables | jsonb                    |           | not null | '{}'::jsonb
 filename                 | text                     |           | not null | 
 relations                | jsonb                    |           |          | 
 machine_specs            | jsonb                    |           |          | 
 runner_arguments         | json                     |           |          | 
 machine_id               | integer                  |           | not null | 
 gmt_hash                 | text                     |           |          | 
 measurement_config       | jsonb                    |           |          | 
 start_measurement        | bigint                   |           |          | 
 end_measurement          | bigint                   |           |          | 
 containers               | jsonb                    |           |          | 
 container_dependencies   | jsonb                    |           |          | 
 phases                   | json                     |           |          | 
 logs                     | jsonb                    |           |          | 
 failed                   | boolean                  |           | not null | false
 archived                 | boolean                  |           | not null | false
 note                     | text                     |           | not null | ''::text
 public                   | boolean                  |           | not null | false
 user_id                  | integer                  |           | not null | 
 created_at               | timestamp with time zone |           | not null | now()
 updated_at               | timestamp with time zone |           |          | 
Indexes:
    "runs_pkey" PRIMARY KEY, btree (id)
    "runs_job_id_key" UNIQUE CONSTRAINT, btree (job_id)
Foreign-key constraints:
    "runs_job_id_fkey" FOREIGN KEY (job_id) REFERENCES jobs(id) ON UPDATE CASCADE ON DELETE SET NULL
    "runs_machine_id_fkey" FOREIGN KEY (machine_id) REFERENCES machines(id) ON UPDATE CASCADE ON DELETE RESTRICT
    "runs_user_id_fkey" FOREIGN KEY (user_id) REFERENCES users(id) ON UPDATE CASCADE ON DELETE RESTRICT
Referenced by:
    TABLE "client_status" CONSTRAINT "client_status_run_id_fkey" FOREIGN KEY (run_id) REFERENCES runs(id) ON UPDATE CASCADE ON DELETE CASCADE
    TABLE "jobs" CONSTRAINT "jobs_run_id_fkey" FOREIGN KEY (run_id) REFERENCES runs(id) ON UPDATE CASCADE ON DELETE SET NULL
    TABLE "measurement_metrics" CONSTRAINT "measurement_metrics_run_id_fkey" FOREIGN KEY (run_id) REFERENCES runs(id) ON UPDATE CASCADE ON DELETE CASCADE
    TABLE "network_intercepts" CONSTRAINT "network_intercepts_run_id_fkey" FOREIGN KEY (run_id) REFERENCES runs(id) ON UPDATE CASCADE ON DELETE CASCADE
    TABLE "notes" CONSTRAINT "notes_run_id_fkey" FOREIGN KEY (run_id) REFERENCES runs(id) ON UPDATE CASCADE ON DELETE CASCADE
    TABLE "optimizations" CONSTRAINT "optimizations_run_id_fkey" FOREIGN KEY (run_id) REFERENCES runs(id) ON UPDATE CASCADE ON DELETE CASCADE
    TABLE "phase_stats" CONSTRAINT "phase_stats_run_id_fkey" FOREIGN KEY (run_id) REFERENCES runs(id) ON UPDATE CASCADE ON DELETE CASCADE
    TABLE "warnings" CONSTRAINT "warnings_run_id_fkey" FOREIGN KEY (run_id) REFERENCES runs(id) ON UPDATE CASCADE ON DELETE CASCADE
Triggers:
    runs_moddatetime BEFORE UPDATE ON runs FOR EACH ROW EXECUTE FUNCTION moddatetime('updated_at')
    trg_validate_category_ids BEFORE INSERT OR UPDATE ON runs FOR EACH ROW EXECUTE FUNCTION validate_category_ids()
```

### Différentes metrics

Commande : `select distinct(metric) from phase_stats;`
```
                 metric                  
-----------------------------------------
 gpu_carbon_powermetrics_component
 energy_impact_powermetrics_vm
 cores_power_powermetrics_component
 disk_total_byteswritten_powermetrics_vm
 disk_io_byteswritten_powermetrics_vm
 cpu_time_powermetrics_vm
 ane_energy_powermetrics_component --> 0
 embodied_carbon_share_machine
 disk_total_bytesread_powermetrics_vm
 phase_time_syscall_system
 ane_power_powermetrics_component --> 0
 gpu_power_powermetrics_component
 cpu_utilization_mach_system
 disk_io_bytesread_powermetrics_vm
 cores_carbon_powermetrics_component
 gpu_energy_powermetrics_component
 ane_carbon_powermetrics_component --> 0
 cores_energy_powermetrics_component
(18 rows)
```
Commande: select distinct(metric) from phase_stats order by metric;
```
                 metric                  
-----------------------------------------
 ane_carbon_powermetrics_component
 ane_energy_powermetrics_component
 ane_power_powermetrics_component
 cores_carbon_powermetrics_component
 cores_energy_powermetrics_component
 cores_power_powermetrics_component
 cpu_time_powermetrics_vm
 cpu_utilization_mach_system
 disk_io_bytesread_powermetrics_vm
 disk_io_byteswritten_powermetrics_vm
 disk_total_bytesread_powermetrics_vm
 disk_total_byteswritten_powermetrics_vm
 embodied_carbon_share_machine
 energy_impact_powermetrics_vm
 gpu_carbon_powermetrics_component
 gpu_energy_powermetrics_component
 gpu_power_powermetrics_component
 phase_time_syscall_system
(18 rows)
```

### Table `phase_stats`

Commande : `\d phase_stats`
```
                                          Table "public.phase_stats"
      Column       |           Type           | Collation | Nullable |                 Default                 
-------------------+--------------------------+-----------+----------+-----------------------------------------
 id                | integer                  |           | not null | nextval('phase_stats_id_seq'::regclass)
 run_id            | uuid                     |           | not null | 
 metric            | text                     |           | not null | 
 detail_name       | text                     |           | not null | 
 phase             | text                     |           | not null | 
 value             | bigint                   |           | not null | 
 type              | text                     |           | not null | 
 max_value         | bigint                   |           |          | 
 min_value         | bigint                   |           |          | 
 sampling_rate_avg | integer                  |           |          | 
 sampling_rate_max | integer                  |           |          | 
 sampling_rate_95p | integer                  |           |          | 
 unit              | text                     |           | not null | 
 hidden            | boolean                  |           | not null | false
 created_at        | timestamp with time zone |           | not null | now()
 updated_at        | timestamp with time zone |           |          | 
Indexes:
    "phase_stats_pkey" PRIMARY KEY, btree (id)
    "phase_stats_run_id" hash (run_id)
Foreign-key constraints:
    "phase_stats_run_id_fkey" FOREIGN KEY (run_id) REFERENCES runs(id) ON UPDATE CASCADE ON DELETE CASCADE
Triggers:
    phase_stats_moddatetime BEFORE UPDATE ON phase_stats FOR EACH ROW EXECUTE FUNCTION moddatetime('updated_at')
```