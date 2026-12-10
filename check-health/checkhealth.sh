#!/bin/bash

echo "===== Linux Health Report ====="
echo "Date: $(date)"
echo "Hostname: $(hostname)"
echo "User: $(whoami)"
echo
echo "--- Uptime ---"
uptime
echo
echo "--- Disk Usage ---"
df -h /
echo
echo "--- Memory Usage ---"
free -h
echo
echo "--- Top Processes by Memory ---"
ps aux --sort=-%mem | head -5
echo
echo "--- ERROR Count in app.log ---"
grep -c "server" logs/app.log
echo
echo "--- Recent Errors ---"
grep "server" logs/app.log
