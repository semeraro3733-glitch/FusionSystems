#!/usr/bin/env python3
"""Scheduler for the slow Stage 2 groups (those in data/stage2_skip.txt).

The machine has few cores, and every group the pipeline detaches after
STAGE2_DETACH seconds keeps its own GAP process, so without a limit the slow
groups starve the Stage 1a sweep.  The slow Stage 2 processes are the
separate runs (scripts/run_stage2_separate.sh, cmdline with
"SmallGroup( 6561, <id> )") and the detached pipeline processes
(FS38_RunStage2All running longer than DETACH seconds; the group is the
logs/stage2_<id>.log they hold open); the pipeline's current group is left
alone.  Every INTERVAL seconds this script

  * keeps at most K slow processes running and pauses the others with
    SIGSTOP (nothing is lost: SIGCONT resumes a process where it was);
  * gives the cores to the jobs with least CPU time so far (least attained
    service, good when the running times vary over orders of magnitude, as
    here: from minutes to days), with a hysteresis of H seconds of CPU time,
    so that equal jobs take turns of about H;
  * counts as jobs, with CPU time 0, also the ids of the skip list with
    neither a result nor a process, starting a separate run for them, as long
    as fewer than MAXLIVE slow processes exist and the paused ones hold less
    than MAXRSS GB;
  * if the paused processes hold more than MAXRSS GB, kills the paused one
    with least CPU time (its id stays in the skip list and is rerun later);
  * never starts the ids of data/stage2_deferred.txt (they stay in the skip
    list, so the pipeline skips them too), and adds an id there itself when
    MAXSTARTS separate runs of it have ended without a result (killed for
    memory, e.g. 1395495 at 7 GB with 22 212 Borel subgroups), so that such
    a group is not restarted again and again.

After a container restart (all processes gone) it restarts the skip list.
    usage: nohup python3 -I scripts/slow_stage2_scheduler.py [K] [INTERVAL] [H] >> logs/slow_scheduler.log 2>&1 &
"""
import os, re, signal, subprocess, sys, time

K = int(sys.argv[1]) if len(sys.argv) > 1 else 1
INTERVAL = int(sys.argv[2]) if len(sys.argv) > 2 else 300
DETACH = 7300          # the pipeline detaches after STAGE2_DETACH = 7200 s
H = int(sys.argv[3]) if len(sys.argv) > 3 else 3600
MAXLIVE = 6
MAXRSS = 6.0
MAXSTARTS = 2
starts = {}
base = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
HZ = os.sysconf("SC_CLK_TCK")


def log(msg):
    print(time.strftime("%Y-%m-%d %H:%M:%S"), msg, flush=True)


def open_log_id(pid):
    """The id of the logs/stage2_<id>.log the process holds open."""
    try:
        for fd in os.listdir("/proc/%d/fd" % pid):
            m = re.search(r"/logs/stage2_(\d+)\.log$", os.readlink("/proc/%d/fd/%s" % (pid, fd)))
            if m:
                return int(m.group(1))
    except OSError:
        pass
    return None


def processes():
    """The slow Stage 2 GAP processes as dicts (pid, id, state, cpu, rss)."""
    res = []
    up = float(open("/proc/uptime").read().split()[0])
    for d in os.listdir("/proc"):
        if not d.isdigit():
            continue
        try:
            cmd = open("/proc/%s/cmdline" % d, "rb").read().replace(b"\0", b" ").decode(errors="replace")
            stat = open("/proc/%s/stat" % d).read()
            status = open("/proc/%s/status" % d).read()
        except OSError:
            continue
        if not cmd.split(" ")[0].endswith("/gap/gap"):
            continue
        f = stat[stat.rfind(")") + 2:].split()
        state, cpu, age = f[0], (int(f[11]) + int(f[12])) / HZ, up - int(f[19]) / HZ
        m = re.search(r"VmRSS:\s+(\d+)", status)
        rss = int(m.group(1)) / 2**20 if m else 0.0
        m = re.search(r"SmallGroup\( 6561, (\d+) \)", cmd)
        if m:
            gid = int(m.group(1))
        elif "FS38_RunStage2All" in cmd and age > DETACH:
            gid = open_log_id(int(d))
        else:
            continue
        res.append(dict(pid=int(d), id=gid, state=state, cpu=cpu, rss=rss))
    return res


def skip_list():
    try:
        return [int(x) for x in re.findall(r"^\d+", open(os.path.join(base, "data", "stage2_skip.txt")).read(), re.M)]
    except OSError:
        return []


def deferred():
    try:
        return {int(x) for x in re.findall(r"^\d+", open(os.path.join(base, "data", "stage2_deferred.txt")).read(), re.M)}
    except OSError:
        return set()


def defer(gid, why):
    with open(os.path.join(base, "data", "stage2_deferred.txt"), "a") as f:
        f.write("%d\n" % gid)
    log("deferred %d: %s" % (gid, why))


def has_result(gid):
    f = os.path.join(base, "logs", "stage2_%d_result.log" % gid)
    if os.path.exists(f) and os.path.getsize(f) > 0:
        return True
    try:
        return any(l.startswith("%d;" % gid) for l in open(os.path.join(base, "data", "stage2.txt")))
    except OSError:
        return False


def pause(p):
    os.kill(p["pid"], signal.SIGSTOP)
    log("paused %s (pid %d, %.1f h CPU)" % (p["id"], p["pid"], p["cpu"] / 3600))


def run(p):
    if "pid" in p:
        os.kill(p["pid"], signal.SIGCONT)
        log("resumed %s (pid %d, %.1f h CPU)" % (p["id"], p["pid"], p["cpu"] / 3600))
    else:
        starts[p["id"]] = starts.get(p["id"], 0) + 1
        subprocess.Popen(["sh", os.path.join(base, "scripts", "run_stage2_separate.sh"), str(p["id"])],
                         cwd=base, stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL,
                         stderr=subprocess.DEVNULL, start_new_session=True)
        log("started a separate run for %d" % p["id"])


def step():
    ps = processes()
    running = sorted([p for p in ps if p["state"] != "T"], key=lambda p: p["cpu"])
    waiting = [p for p in ps if p["state"] == "T"]
    live = {p["id"] for p in ps}
    room = MAXLIVE - len(ps)
    if sum(p["rss"] for p in waiting) < MAXRSS:
        dfr = deferred()
        for gid in skip_list():
            if room <= 0:
                break
            if gid in dfr or gid in live or has_result(gid):
                continue
            if starts.get(gid, 0) >= MAXSTARTS:
                defer(gid, "%d separate runs ended without a result" % starts[gid])
                continue
            waiting.append(dict(id=gid, cpu=0.0))
            live.add(gid)
            room -= 1
    waiting.sort(key=lambda p: p["cpu"])
    while len(running) > K:
        pause(running.pop())
    while len(running) < K and waiting:
        p = waiting.pop(0)
        run(p)
        running.append(p)
        running.sort(key=lambda p: p["cpu"])
    while waiting and running and waiting[0]["cpu"] < running[-1]["cpu"] - H:
        q = running.pop()
        pause(q)
        p = waiting.pop(0)
        run(p)
        running.append(p)
        running.sort(key=lambda p: p["cpu"])
    # memory: the paused processes with least CPU time go first
    paused = sorted([p for p in processes() if p["state"] == "T"], key=lambda p: p["cpu"])
    while paused and sum(p["rss"] for p in paused) > MAXRSS:
        p = paused.pop(0)
        os.kill(p["pid"], signal.SIGKILL)
        log("killed paused %s (pid %d, %.1f h CPU, %.1f GB) for memory; it stays in the skip list"
            % (p["id"], p["pid"], p["cpu"] / 3600, p["rss"]))


if __name__ == "__main__":
    log("scheduler started: at most %d slow Stage 2 processes running, every %d s, turns of %d s CPU" % (K, INTERVAL, H))
    while True:
        try:
            step()
        except Exception as e:  # keep going; the next round retries
            log("error: %r" % (e,))
        time.sleep(INTERVAL)
