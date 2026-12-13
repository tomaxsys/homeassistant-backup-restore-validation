# Home Assistant Backup Restore Validation
A practical backup, recovery and validation strategy for Home Assistant running in Docker.

---

## Purpose

This repository does not provide a solution for recovering data that has already been lost.

Instead, it documents a backup and recovery strategy that must be implemented before an incident occurs.

When backups have been generated and preserved according to this strategy, Home Assistant can be restored to a previously known operational state following the procedures described in this repository.

---

## Why This Project Exists

Home Assistant installations naturally grow over time.

What may start as a simple home automation platform often evolves into a critical service containing:

- Automations
- Dashboards
- MQTT integrations
- ESPHome devices
- Scripts and helpers
- Custom configurations
- Device entities and historical data

As the platform grows, the ability to recover a known operational state becomes increasingly important.

This repository documents a practical recovery strategy based on restoring backups of the Home Assistant persistent data directory.

---

## Recovery Scenarios

A Home Assistant restore may be required in situations such as:

- Storage device failure.
- Operating system corruption.
- Failed Home Assistant upgrades.
- Configuration changes that are difficult to revert.
- Migration to new hardware.
- Recovery of a previously known working state.
- Validation of backup integrity through restore testing.

The purpose of this repository is to provide a documented and repeatable recovery procedure for all these scenarios.

---

## Docker Architecture

This strategy is designed for Home Assistant deployed in Docker.

The application runs inside a container while all operational data is stored in a persistent directory on the host system.

```text
┌─────────────────────┐
│ Docker Container    │
│ Home Assistant      │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│ Persistent Storage  │
│ /mnt/sda1/          │
│ homeassistant       │
└──────────┬──────────┘
           │
           ▼
┌─────────────────────┐
│ Backup Archives     │
│ homeassistant-      │
│ YYYY-MM-DD_HH-MM    │
└─────────────────────┘
```

This separation allows Home Assistant to be recovered by restoring the persistent data directory without rebuilding the application configuration.

---

## Backup Strategy

Home Assistant includes native backup capabilities.

This repository documents an alternative approach that backs up the persistent Docker data directory directly from the host operating system.

This method integrates naturally with:

- Scheduled cron jobs.
- Host-level backup policies.
- Custom retention policies.
- Existing disaster recovery procedures.

Each backup archive represents a recoverable snapshot of Home Assistant at a specific point in time.

---

## Backup Automation

Backups are generated automatically through scheduled cron jobs running on the host system.

 [Script Backup](scripts/backup-homeassistant-auto.sh)

The automated process:

1. Stops the Home Assistant container.
2. Creates a compressed archive of the persistent data directory.
3. Restarts the container.
4. Verifies successful container startup.
5. Applies the configured retention policy.

Backups are stored using the following format:

```text
homeassistant-YYYY-MM-DD_HH-MM.tar.gz
```

### Retention Policy

The current backup strategy preserves:

- The latest 10 backups.
- The most recent backup of each month.
- The most recent backup of each year.

This policy provides short-term recovery points while maintaining long-term historical snapshots with minimal storage requirements.

---

## Recovery Workflow

```text
Stop Container
       │
       ▼
Preserve Current Installation
       │
       ▼
Restore Backup Archive
       │
       ▼
Start Container
       │
       ▼
Validate Operation
```

A successful validation confirms that the selected backup can recover the system to an operational state.

---

## Validation

After a restore operation, the recovered environment should be verified by checking:

- Home Assistant accessibility.
- Dashboards.
- Automations.
- MQTT functionality.
- ESPHome integration.
- Device availability.
- Entity updates.
- User access.

Validation confirms both the integrity of the backup and the effectiveness of the recovery procedure.

---

## Rollback Procedure

Rollback is primarily intended for backup validation exercises.

When testing a backup against a currently operational installation, the original system can be preserved and restored immediately if unexpected behaviour is detected.

In genuine disaster recovery scenarios, rollback is generally unnecessary because the goal is to replace a failed or corrupted environment with a previously known working state.

---

## Documentation

- [Backup Procedure](docs/backup-procedure.md)
- [Restore Procedure](docs/restore-procedure.md)
- [Validation Checklist](docs/validation-checklist.md)
- [Rollback Procedure](docs/rollback-procedure.md)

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

---

## Disclaimer

This repository documents a backup, restore and validation strategy intended to be implemented before recovery is needed.

This repository documents a backup and recovery strategy that has been tested in the author's environment.

Before applying any restore procedure in production environments, users should validate the process on their own systems and maintain independent backups.

---

## License

This project is licensed under the MIT License.
