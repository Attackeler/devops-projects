# Automated Backup

A bash script that automatically backs up directories, with crontab scheduling, old file rotation, and logging.

---

## Requirements

| Tool | Description |
|------|-------------|
| `bash` | Shell used to run the script |
| `tar` | File archiving |
| `cron` | Automated scheduling |

---

## Project Structure

```
01-bash-automation/
├── backup-output/
│   └── backup_2026-04-25_15-22.tar.xz
├── logs/
│   └── backup.log
├── backup.sh
└── README.md
```

---

## Features

### Manual Backup

Run the script with the source and destination directories as arguments:

```bash
./backup.sh ~/Projects/devops-projects ./backup-output
```

**Output:**
```
[2026-04-25 15:18:01] [INFO] Backing up /home/teo/Projects/devops-projects into ./backup-output
[2026-04-25 15:18:01] [INFO] Rotation: deleted 0 old backups
[2026-04-25 15:18:01] [INFO] Backup complete!
```

### Automated Backup with Crontab

> Replace `/home/teo/...` with your own absolute path in the commands below.

Add the following line to crontab (`crontab -e`) for a daily backup at 15:00:

```
0 15 * * * /home/teo/Projects/devops-projects/01-bash-automation/backup.sh /home/teo/Poze_Documente /home/teo/Projects/devops-projects/01-bash-automation/backup-output
```

| Parameter | Value | Description |
|-----------|-------|-------------|
| `0 15 * * *` | schedule | Daily at 15:00 |
| arg 1 | `/home/teo/Poze_Documente` | Source directory |
| arg 2 | `.../backup-output` | Destination directory |

### Automatic Rotation

Backup files older than **7 days** are deleted automatically.

**Why age-based rotation instead of count-based?**  
With count-based rotation (e.g. "keep last 7"), if the script runs multiple times in one day
you quickly exhaust the limit and lose older backups. Age-based rotation guarantees recent
history regardless of run frequency. **Trade-off**: disk usage can grow if backups run very
often. For a daily cron, this is acceptable.

### Logging

All events are written to `logs/backup.log` and printed to the terminal.

**Format:**
```
[YYYY-MM-DD HH:MM:SS] [LEVEL] message
```

**Levels:**
- `INFO` — normal operations (start, completion, rotation); written to **stdout**
- `ERROR` — failures (missing source, empty backup); written to **stderr**

Splitting stdout/stderr allows independent redirection in automated runs
(e.g. send only errors by email).

---

## Quick Testing

```bash
# Test 1: normal backup
./backup.sh ~/Documents ./backup-output

# Test 2: non-existent source (should produce an ERROR)
./backup.sh /nonexistent/folder ./backup-output

# Test 3: rotation (simulate an old backup)
touch -d "10 days ago" ./backup-output/backup_2026-04-14_10-00.tar.xz
./backup.sh ~/Documents ./backup-output
# Verify the old backup was deleted
```

---

## Known Limitations

- **Minute-level precision** — running the script twice in the same minute overwrites the first backup
- **Disk space** — the script does not check available disk space before backing up
- **Machine off** — crontab won't run if the machine is off at the scheduled time; for automatic recovery, see `systemd timer` with `Persistent=true`
