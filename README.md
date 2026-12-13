# Home Assistant Backup & Restore Validation
This recovery strategy is designed for Home Assistant running as a Docker container.
The Home Assistant application itself is isolated inside the container, while configuration, integrations, dashboards, automations and historical data are stored in a persistent host directory mounted into the container.
This separation makes backup and recovery operations straightforward, as the complete Home Assistant state can be restored by recovering the persistent data directory from a known backup archive.

 

                                    Docker
                                       │
                                       ▼
                                 Home Assistant
                                       │
                                       ▼
                                 Create Backup
                                       │
                                       ▼
                                  .tar.gz File
                                       │
                                       ▼
                                  Restore Test
                                       │
                                  ┌────┴────┐
                                  ▼         ▼
                                  OK       FAIL
                                  │         │
                                  ▼         ▼
                               Verified  Rollback


Home Assistant Backup Restore Validation
A practical guide for restoring and validating Docker-based Home Assistant installations from automatically generated backup archives.
This project documents a repeatable recovery procedure that allows Home Assistant to be restored to a known working state using archived backups and a controlled validation process.

## Features

- Backup using tar.gz
- Fast restore procedure
- Rollback mechanism
- Recovery validation checklist
- Disaster recovery documentation

## Environment

- Home Assistant in Docker
- Persistent storage outside container
- Linux host

## Included Script

The repository includes an automated backup script featuring:

- Docker integration
- Automatic backup generation
- Retention policy
- Monthly archives
- Yearly archives
- Home Assistant webhook notifications
- Backup validation-ready workflow

## Status

✅ Tested and validated


Home Assistant running in Docker benefits from a clear separation between the application container and its persistent data.
Over time, the persistent storage accumulates automations, dashboards, integrations, device configurations and other customizations that become increasingly valuable.
Because all operational data resides outside the container, restoring a backup of the persistent directory allows Home Assistant to be recovered to a previously known working state while keeping the deployment architecture simple and reproducible.


Why this project exists
Home Assistant installations tend to grow over time.
What often starts as a small home automation platform gradually evolves into a system that may contain:

- Complex automations
- Dashboards
- MQTT integrations
- ESPHome devices
- Scripts and helpers
- Custom configurations
As the platform grows, recovering a known working state becomes increasingly important.
This repository documents a simple and reliable strategy for restoring Home Assistant from a specific backup generated and stored automatically through scheduled backup jobs.
The objective is to provide a documented and repeatable recovery process that allows the system to be restored to a previously known state whenever required.


- Backup creation
- Restore testing
- Validation checklist
- Safe rollback procedure
The objective is simple:
A backup is only valid after a successful restore test.


## Backup Automation Script
The repository includes an automated backup script designed for Home Assistant running in Docker.
The script performs the complete backup workflow without manual intervention:

1. Stops the Home Assistant container.
2. Creates a compressed backup archive of the persistent data directory.
3. Restarts the container.
4. Verifies that Home Assistant starts correctly.
5. Applies an automatic retention policy.
6. Optionally sends notifications through Home Assistant webhooks.
Backup Archive
Backups are stored as compressed archives:
homeassistant-YYYY-MM-DD_HH-MM.tar.gz
This naming convention simplifies identification and recovery of a specific system state.
Retention Policy
To balance storage usage and recovery flexibility, the script automatically preserves:

- The latest 10 backups
- The most recent backup of each month
- The most recent backup of each year
This approach provides short-term recovery points while maintaining historical snapshots with minimal storage requirements.
Docker-Aware Backups
Home Assistant runs inside a Docker container while all operational data is stored in a persistent host directory.
Before creating a backup, the container is stopped to ensure data consistency. Once the archive has been created, the container is automatically restarted and its status verified.
Automated Execution
The script is intended to run unattended through a scheduled cron job, ensuring regular backups without user intervention.
Recovery Validation
The backup archives generated by this script are compatible with the restore and validation procedures documented in this repository, allowing a complete recovery workflow from backup creation to restore verification.



## Environment

- Home Assistant running in Docker
- Linux host
- Persistent configuration stored outside the container
- Backup archives stored as compressed tar.gz files
- cron job task scheduled 

## Documentation
- Document	               - Description
  backup-procedure.md	        Backup creation procedure
  restore-procedure.md	       Backup restoration procedure
  validation-checklist.md	    Validation after restore
  rollback-procedure.md	      Recovery of original installation



## Recovery Workflow
Backup → Restore Test → Validation → Production Ready
If validation fails:
Backup → Restore Test → Rollback → Original System Restored


## Benefits
- Fast disaster recovery
- Backup integrity verification
- Reproducible restore process
- Minimal downtime
- Documentation for future maintenance

## Disclaimer

This repository documents a backup and recovery strategy that has been tested in the author's environment.

Before applying any restore procedure in production environments, users should validate the process on their own systems and maintain independent backups.

## License

This project is licensed under the MIT License.
