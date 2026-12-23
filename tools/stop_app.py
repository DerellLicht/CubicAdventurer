"""Ask a running Windows program to close, but only if it is running.

usage: python tools/stop_app.py CubicAdventurer

Claude: this is a clean close, not a kill.  taskkill WITHOUT /F sends WM_CLOSE, the same message
File > Exit All uses, so the program saves its settings on the way out.  Running copies (one
process per window) are closed one at a time, so they do not write the same files at once.
A copy that does not close (for example, it is asking a question) is left running and the script
exits 1, which stops make.  Nothing is ever force-killed.
"""
import csv
import subprocess
import sys
import time

WAIT_SECONDS = 20


# Claude: the process ids running under this image name (for example dlGrep.exe).  Any problem
# running tasklist (not Windows, command missing) counts as "not running".
def running_pids(image):
    try:
        out = subprocess.run(
            ["tasklist", "/FI", "IMAGENAME eq " + image, "/FO", "CSV", "/NH"],
            capture_output=True, text=True, check=False).stdout
    except OSError:
        return []
    # when nothing matches, tasklist prints an "INFO:" line, which has no second column
    return [row[1] for row in csv.reader(out.splitlines())
            if len(row) > 1 and row[0].lower() == image.lower()]


# Claude: ask one process to close and wait for it to go; returns True if it did
def close_one(image, pid):
    subprocess.run(["taskkill", "/PID", pid], capture_output=True, text=True, check=False)
    deadline = time.monotonic() + WAIT_SECONDS
    while pid in running_pids(image):
        if time.monotonic() > deadline:
            return False
        time.sleep(0.25)
    return True


# Claude: argv[1] is the program name, with or without .exe.  Returns the exit code.
def main(argv):
    if len(argv) != 2:
        print(__doc__)
        return 0

    image = argv[1] if argv[1].lower().endswith(".exe") else argv[1] + ".exe"
    pids = running_pids(image)
    if not pids:
        print(image + " is not running")
        return 0

    for pid in pids:
        # closing one window can close others too (Manage Open Sessions as a Group)
        if pid in running_pids(image) and not close_one(image, pid):
            print("%s did not close - check it for a question on screen, or close it by hand" % image)
            return 1
    print("closed " + image)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
