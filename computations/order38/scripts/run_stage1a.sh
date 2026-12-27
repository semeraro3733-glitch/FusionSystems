#!/bin/sh
# Stage 1a over the groups of order 3^8 with library numbers FIRST..LAST in
# NPROC parallel GAP processes (process r takes FIRST+r, FIRST+r+NPROC, ...).
# Resumable: each process appends to data/stage1a/part_<PREFIX><r>.txt and
# continues after the last id it has written.
#   usage: [MEM=4g] [FIRST=1] [PREFIX=] sh run_stage1a.sh [NPROC] [LAST]
#   (MEM: GAP memory limit, default 2g; NICE: niceness, default 10, so that
#   Stage 1b/2 come first)
#   main sweep:  MEM=4g sh scripts/run_stage1a.sh 4 1350000
#   tail:        MEM=4g FIRST=1350001 PREFIX=t sh scripts/run_stage1a.sh 4 1396077
# After a loss of the part files, scripts/archive_stage1a.py --restore
# rebuilds them from the archived blocks in data/archive.
NPROC=${1:-4}
LAST=${2:-1396077}
FIRST=${FIRST:-1}
PREFIX=${PREFIX:-}
DIR=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$DIR/data/stage1a" "$DIR/logs"
r=0
while [ $r -lt $NPROC ]; do
  out="$DIR/data/stage1a/part_$PREFIX$r.txt"
  prog="$DIR/data/stage1a/progress_$PREFIX$r.txt"
  start=$((FIRST+r))
  if [ -s "$out" ]; then
    last=$(python3 "$DIR/scripts/analyze.py" --lastid "$out")
    start=$((last+NPROC))
  fi
  pidfile="$DIR/data/stage1a/pid_$PREFIX$r.txt"
  # alive only if the pid still belongs to a Stage 1a process (after a
  # reboot the stale pid may have been reused by another process)
  if [ -s "$pidfile" ] && kill -0 "$(cat "$pidfile")" 2>/dev/null && grep -aq "FS38_Run" "/proc/$(cat "$pidfile")/cmdline" 2>/dev/null; then
    echo "process $PREFIX$r: still running (pid $(cat "$pidfile"))"
  elif [ $start -le $LAST ]; then
    nohup nice -n ${NICE:-10} gap -q -b -o ${MEM:-2g} -l ";$DIR/../../gap" -c "Read(\"$DIR/scripts/reduce.g\"); FS38_Run($start, $NPROC, $LAST, \"$out\", \"$prog\"); QUIT;" \
      > "$DIR/logs/stage1a_$PREFIX$r.log" 2>&1 < /dev/null &
    echo $! > "$pidfile"
    echo "process $PREFIX$r: ids $start, $((start+NPROC)), ... <= $LAST (pid $!)"
  else
    echo "process $PREFIX$r: done"
  fi
  r=$((r+1))
done
