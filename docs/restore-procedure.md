# Restore Procedure

## Stop Home Assistant

```bash
docker stop homeassistant2
```

## Preserve Existing Installation

```bash
mv /mnt/sda1/homeassistant \
   /mnt/sda1/homeassistant.ORI
```

## Restore Backup

```bash
tar -xzf homeassistant-YYYY-MM-DD_HH-MM.tar.gz \
    -C /mnt/sda1
```

Example:

```bash
tar -xzf homeassistant-2026-12-12_19-12.tar.gz \
    -C /mnt/sda1
```

## Start Home Assistant

```bash
docker start homeassistant2
```
