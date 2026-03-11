# Linux Shell Automation Scripts

Bash scripts for automating file management and system monitoring on Linux environments, built as part of DevOps learning.

## Scripts

### `file_manager.sh` — File Organizer
Automatically sorts files in a target directory (default: `~/Downloads`) into categorized subfolders based on file extension.

**Categories organized:**
- `Documents/` → PDFs, Word, Text, Spreadsheets
- `Media/` → Images, Videos, Audio
- `Archives/` → zip, tar, gz
- `Scripts/` → .sh, .py

**Features:**
- Handles name collisions with timestamp prefix
- Removes empty directories after organizing
- Generates a timestamped log file in `~/logs/`

```bash
# Organize default ~/Downloads
bash file_manager.sh

# Organize a specific directory
bash file_manager.sh /path/to/folder
```

---

### `system_monitor.sh` — System Health Monitor
Reports CPU, memory, disk usage and top processes. Logs alerts when usage exceeds configured thresholds.

**Default thresholds:**
| Resource | Alert Threshold |
|----------|----------------|
| CPU      | > 80%          |
| Memory   | > 85%          |
| Disk     | > 90%          |

```bash
bash system_monitor.sh
```

**Sample output (in log):**
```
[2025-03-10 14:30:01] [INFO]  CPU Usage: 23%
[2025-03-10 14:30:01] [INFO]  Memory — Used: 3124MB / Total: 8192MB (38.1%)
[2025-03-10 14:30:01] [ALERT] Disk usage HIGH on /dev/sda1: 91%
```

---

### `setup_cron.sh` — Cron Job Setup
Registers `system_monitor.sh` to run every 5 minutes via cron.

```bash
bash setup_cron.sh
```

Adds the following cron entry:
```
*/5 * * * * /path/to/system_monitor.sh >> ~/logs/cron_monitor.log 2>&1
```

---

## Quick Start

```bash
git clone https://github.com/Loki-3103/linux-shell-automation-scripts.git
cd linux-shell-automation-scripts

# Make scripts executable
chmod +x *.sh

# Run file manager
bash file_manager.sh

# Run system monitor
bash system_monitor.sh

# Set up automatic monitoring every 5 minutes
bash setup_cron.sh
```

## Concepts Practiced
- Bash scripting (`set -euo pipefail`, functions, arrays)
- File permissions (`chmod`, `find`, `mv`)
- Process management (`ps`, `top`, `kill`)
- Cron job scheduling
- Logging with timestamps
- DevOps automation fundamentals

## Author
**Logesh T** – [GitHub](https://github.com/Loki-3103) | [LinkedIn](https://linkedin.com/in/logesh-t-/)
