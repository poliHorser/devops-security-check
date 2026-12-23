
#!/bin/bash

# 1. Check if the log file path was provided
if [ -z "$1" ]; then
    echo "Usage: $0 /path/to/logfile"
    exit 1
fi

LOG_FILE="$1"

# 2. Check if the file exists
if [ ! -f "$LOG_FILE" ]; then
    echo "Error: Log file does not exist."
    exit 1
fi

# Check if the file is readable
if [ ! -r "$LOG_FILE" ]; then
    echo "Error: No permission to read the file."
    exit 1
fi

# 3. Count lines containing Failed or Error (case-insensitive)
ERROR_COUNT=$(grep -ciE 'Failed|Error' "$LOG_FILE" || true)

echo "Number of errors: $ERROR_COUNT"

# 4. Find the last 10 unique IP addresses
echo "Last 10 unique IP addresses:"

grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' "$LOG_FILE" \
    | awk '{last[$0]=NR} END {for (ip in last) print last[ip], ip}' \
    | sort -n \
    | tail -n 10 \
    | awk '{print $2}' \
    | sort -u \
    | uniq

# 5. Display a warning if the number of errors exceeds 20
if [ "$ERROR_COUNT" -gt 20 ]; then
    echo "Warning: High error rate detected"
fi
