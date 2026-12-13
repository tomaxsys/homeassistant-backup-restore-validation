# Backup Procedure

## Configuration Directory

Home Assistant data is stored in:

```bash
/mnt/sda1/homeassistant
```

## Create Backup

Generate a compressed archive:

```bash
tar -czf homeassistant-$(date +%F_%H-%M).tar.gz /mnt/sda1/homeassistant
```

Example output:

```text
homeassistant-2026-12-12_19-12.tar.gz
```

## Recommended Backup Location

```bash
/mnt/sda2/_Backups-homeassistant
```

## Verify Archive

Check that the archive can be read:

```bash
tar -tzf homeassistant-2026-12-12_19-12.tar.gz | head
```

This confirms the backup file is not corrupted.
