# Check Health — Linux Health Report Script

A small Bash project built on Ubuntu (in Windows) while learning Linux for DevOps.

Think of this script as a **doctor for a Linux system**. With one command it checks uptime, disk space, memory, running processes, and searches an app log file.

![Health report output](health-report.png)

## Project structure

```text
check-health/
├── checkhealth.sh      # the Bash script
├── health-report.png   # real terminal screenshot
├── logs/
│   └── app.log         # sample app log (diary of the app)
└── reports/            # saved report files go here
```

## Real output from my system (10 Dec 2026)

| Check | Result | Meaning |
|-------|--------|---------|
| Hostname | `Parthdeshmukh` | Computer name |
| User | `root` | I was in `sudo su` (super-admin) |
| Uptime | up 49 min | Ubuntu running for 49 minutes |
| Load average | 0.52, 0.58, 0.59 | System not heavily busy |
| Disk | 233G total, 176G used, 57G available, **76% used** | Disk getting full |
| RAM | 3.9Gi total, 3.4Gi used, **568Mi available** | RAM is tight |
| Swap | 12Gi total, 1.6Gi used | Extra emergency memory being used |

## Every step we did, with every command explained

### Step 1: Go to home folder

```bash
cd ~
```

- `cd` = change directory (move to another folder)
- `~` = my home folder

### Step 2: Create project folders

```bash
mkdir -p linux-health-monitor/{logs,reports}
cd linux-health-monitor
pwd
ls -la
```

- `mkdir` = make directory (create folder)
- `-p` = create parent folders too, and do not error if folder already exists
- `{logs,reports}` = create both `logs` and `reports` folders in one command
- `pwd` = print working directory (show where I am right now)
- `ls -la` = list all files/folders here, including hidden ones, in long format

> Note: my local folder was later called **check health**. In this repo the folder is `check-health` because GitHub folder names work better without spaces.

### Step 3: Create a sample app log

A log file is like a **diary of an application**.

```bash
cat > logs/app.log <<'EOF'
INFO server started
INFO user logged in
ERROR database connection failed
INFO request completed
ERROR disk almost full
EOF
```

- `cat` = write/read text
- `>` = put the text into a file (create/overwrite the file)
- `logs/app.log` = file named `app.log` inside the `logs` folder
- `<<'EOF'` = heredoc: keep taking lines until I type `EOF`
- The 5 `INFO`/`ERROR` lines are not commands; they are diary lines written into the file
- `INFO` = normal information, `ERROR` = something went wrong
- Final `EOF` = End Of File, stop writing

### Step 4: Read the log and search a keyword

```bash
cat logs/app.log
grep -c "server" logs/app.log
```

- `cat logs/app.log` = open the diary and show everything inside
- `grep` = search for a word/pattern in a file
- `-c` = count matching lines
- `"server"` = keyword I searched (I used `server`, not `ERROR`)
- Expected count for `server` in the sample log: `1` (line: `INFO server started`)

### Step 5: Create the health-check script

```bash
cat > checkhealth.sh <<'EOF'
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
EOF
```

What each line/command does:

| Command | What it does |
|---------|--------------|
| `#!/bin/bash` | Shebang: run this file using Bash |
| `echo "..."` | Print text on screen |
| `$(date)` | Run `date` and put its output inside the text |
| `$(hostname)` | Show computer name |
| `$(whoami)` | Show current username |
| `uptime` | How long system is running + load average |
| `df -h /` | Disk space of root `/`; `-h` = human-readable (GB/MB) |
| `free -h` | RAM and swap usage in human-readable form |
| `ps aux` | Show running programs (processes) with user, PID, CPU, memory |
| `--sort=-%mem` | Sort processes by memory use, highest first |
| `\| head -5` | Pipe: send output to `head`, show only first 5 lines |
| `grep -c "server" logs/app.log` | Count lines containing `server` in the log |
| `grep "server" logs/app.log` | Show the matching lines |

### Step 6: Make the script executable and run it

```bash
chmod +x checkhealth.sh
ls -l checkhealth.sh
./checkhealth.sh
```

- `chmod` = change file permissions
- `+x` = add execute permission (allow running it as a program)
- `ls -l` = long listing; check `x` appears in permissions, e.g. `-rwxr-xr-x`
- `./checkhealth.sh` = run the script in the current folder (`.` = current folder)

### Step 7: Save the report to a file

```bash
./checkhealth.sh > reports/health-report.txt
cat reports/health-report.txt
```

- `>` = redirect output into a file instead of screen
- `cat reports/health-report.txt` = read the saved report

## Other commands learned during this project

| Command | Meaning |
|---------|---------|
| `ls` | Show files/folders here; empty output = empty folder, not an error |
| `cd ..` | Go one folder up; at `/` you cannot go higher |
| `cd /etc` | Go to `/etc` folder (system configuration files) |
| `cd` / `cd ~` | Go to home folder |
| `ping google.com` | Check internet/DNS connectivity |
| `tail -n 20 logs/app.log` | Show last 20 log lines (newest problems are at the end) |
| `tail -f logs/app.log` | Watch log live; Ctrl+C stops watching |
| `grep -i "error" logs/app.log` | Search `error` ignoring capital/small letters |
| `ls /var/log` | List system log files |
| `journalctl -n 50` | Last 50 system/service log lines |
| `journalctl -f` | Watch system logs live |
| `journalctl -u ssh -n 50` | Logs of one service (`-u` = unit/service) |
| `export PS1='\u@\h:\w\$ '` | Fix prompt to show `username@hostname:current-folder$` |

Terminal shortcuts learned:

- **Ctrl + Shift + V** = paste in terminal (`Ctrl + V` shows `^V`, it is not paste)
- **Ctrl + Shift + C** = copy
- **Ctrl + C** = stop/cancel running command
- **Ctrl + Z** = pause/suspend command (does not kill it)

## Known issue (honest status)

In my screenshot, the log section shows:

```text
--- ERROR Count in app.log ---
0

--- Recent Errors ---
```

Two problems to fix:
1. The heading says `ERROR`, but the keyword searched was `server` — label and keyword do not match.
2. Count showed `0` even though `server` appears once in the sample log, which means the script likely read an empty `logs/app.log` or ran from a different folder than where the log was created. The path `logs/app.log` is relative to the folder you run the script from.

Debug commands for this:

```bash
pwd
ls -la
ls -la logs
cat logs/app.log
grep "grep" checkhealth.sh
```

## Next improvements (not done yet)

- [ ] Fix log keyword/heading: search `ERROR` for a health check
- [ ] Warning thresholds: disk above 80%, low available RAM, errors found
- [ ] Timestamped report files, e.g. `reports/health-2026-12-10-1550.txt`
- [ ] CPU check with load average + `nproc`
- [ ] Port/service check with `ss -tlnp`
- [ ] Run automatically every hour with `cron` (`crontab -e`)
- [ ] Backup old reports with `tar -czf backup.tar.gz reports/`

## Interview explanation

> I built a Bash script on Ubuntu that collects system health in one report: uptime and load with `uptime`, disk with `df -h`, memory with `free -h`, top processes with `ps aux`, and log keyword search with `grep`. I made it executable with `chmod +x` and saved output using redirection. While building it I learned folder navigation, heredoc file creation, permissions, processes/PIDs, and log checking with `tail`, `grep`, and `journalctl`.

---

Built by Parth Deshmukh while learning Linux for DevOps.
