# Restore Validation Checklist

After restoring a backup, verify that the system behaves normally.

Recommended validation period:

5 to 10 minutes.

## Core Checks

### Home Assistant

- [ ] Home Assistant is accessible
- [ ] Login works correctly
- [ ] Dashboard loads

### Integrations

- [ ] MQTT operational
- [ ] ESPHome devices visible
- [ ] Devices detected
- [ ] Sensors updating

### Configuration

- [ ] Automations present
- [ ] Scripts present
- [ ] Helpers present
- [ ] Areas present

### User Experience

- [ ] History available
- [ ] Energy dashboard available
- [ ] No unexpected errors

## Validation Result

If all checks pass:

✅ Backup verified successfully.
