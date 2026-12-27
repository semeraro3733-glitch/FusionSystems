# stamp.py (15 December 2026): copy stdin to the file argv[1] (appending), each line prefixed with the UTC time HH:MM:SS.
import sys, time
out = open(sys.argv[1], 'a', buffering=1)
for line in sys.stdin:
    out.write(time.strftime('%H:%M:%S', time.gmtime()) + ' ' + line)
