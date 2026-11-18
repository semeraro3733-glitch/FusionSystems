#!/bin/sh
# (Re)start the jobs of the campaign which are not finished and not running.
# Every job is resumable, so this can be called at any time (after a restart
# of the machine or of the session).  The list is edited as the campaign
# moves on.
DIR=$(cd "$(dirname "$0")/.." && pwd)
cd "$DIR"
mkdir -p logs data
# (the patterns are regular expressions matched against the command lines of the GAP processes)
running() { pgrep -f -- "$1" > /dev/null 2>&1; }
start() { name=$1; shift; echo "starting $name"; (setsid nohup "$@" > "logs/job_$name.out" 2>&1 &); }

# Stage 1a, first pass (all groups, without the tables)
if [ ! -s logs/stage1a_pass1_done.txt ] && ! running "stage1a_pass1/part_"; then
  start stage1a_pass1 sh scripts/run_stage1a.sh 2 "$DIR/data/stage1a_pass1"
fi
# the table of t-closures of GL_4(5)
if ! grep -q "^DONE" logs/gl4_c5_closures.log 2>/dev/null && ! running "FS76_MakeClosureTable. 4,"; then
  start gl4_c5 sh scripts/run_closure_tables.sh 4
fi
# the table for T = 5^2 in GL_5(5)
if [ ! -s data/gl5_5x5_table.g ] && ! running "FS57_MakeNoncyclicTable. 5 "; then
  start gl5_5x5 gap -q -b -o 3g -l ";$DIR/../gap" scripts/common.g scripts/noncyclic_tables.g -c 'FS57_MakeNoncyclicTable( 5 ); QUIT;'
fi
