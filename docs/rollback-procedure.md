# Rollback Procedure

If the validation process reveals problems, revert immediately to the original installation.

## Stop Home Assistant

```bash
docker stop homeassistant2
```

## Remove Restored Installation

```bash
rm -rf /mnt/sda1/homeassistant
```

## Restore Original Version

```bash
mv /mnt/sda1/homeassistant.ORI \
   /mnt/sda1/homeassistant
```

## Start Home Assistant

```bash
docker start homeassistant2
```

## Result

The original verified installation is restored and operational again.
