#!/usr/bin/env python3
"""Plays the game through a real terminal. Expects a running lab.

Expects the Gum prompts, or the plain ones with CKA_PLAIN=1.
"""
import fcntl
import glob
import os
import pty
import re
import select
import struct
import sys
import termios
import time

NODE = "root@controlplane:~#"
FIX = r"sed -i '/etcd-servers/s/2380/2379/' /etc/kubernetes/manifests/kube-apiserver.yaml"

GUM = not os.environ.get("CKA_PLAIN")
ASK = "" if GUM else " [y/n]"

# (text to wait for, input to send, seconds to wait)
GAME = [
    (NODE, FIX, 90),
    (NODE, "exit", 20),
    ("*** Solved! Your score: 1 of 49 ***", None, 150),
    # Anything but y or n asks again. Gum ignores other keys by itself.
    *([] if GUM else [("Start it? [y/n]", "maybe", 20)]),
    (f"Start it?{ASK}", "y", 20),
    (NODE, "exit", 600),  # fresh cluster and a random question
    (f"Go back and try again?{ASK}", "y", 300),
    (NODE, "exit", 20),
    (f"Go back and try again?{ASK}", "n", 300),
    (f"Start it?{ASK}", "n", 20),
    ("Bye!", None, 20),
]


# "up" starts an existing lab and goes straight into the game.
UP = [
    ("The lab is ready.", None, 180),
    (f"Start it?{ASK}", "n", 20),
]


def play(steps, *command):
    pid, fd = pty.fork()
    if pid == 0:
        os.execvp("./lab", ["./lab", *command])
    # Gum draws nothing in a terminal without a size.
    fcntl.ioctl(fd, termios.TIOCSWINSZ, struct.pack("HHHH", 40, 120, 0, 0))
    seen = ""
    for expected, answer, timeout in steps:
        end = time.time() + timeout
        while expected not in seen:
            if time.time() > end:
                sys.exit(f"\nERROR: timed out waiting for: {expected}")
            if select.select([fd], [], [], 1)[0]:
                try:
                    chunk = os.read(fd, 4096).decode(errors="replace")
                except OSError:
                    sys.exit(f"\nERROR: the lab ended before: {expected}")
                sys.stdout.write(chunk)
                sys.stdout.flush()
                seen = re.sub(r"\x1b\[[?0-9;]*[a-zA-Z]", "", seen + chunk)
        seen = seen.split(expected, 1)[1]
        if answer is not None:
            # Gum reacts to the key itself, an extra Enter would answer the next prompt.
            enter = "" if GUM and answer in ("y", "n") else "\n"
            os.write(fd, (answer + enter).encode())
    code = os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1])
    if code != 0:
        sys.exit(f"ERROR: the game ended with exit code {code}")


def load_gum():
    """Loads Gum before the game. Without it the lab would use plain text, for example after a network error."""
    for _ in range(10):
        # Loads Gum and then ends, because the question number is missing.
        pty.spawn(["./lab", "start"])
        if glob.glob(".bin/gum-*"):
            return
        time.sleep(20)
    sys.exit("ERROR: could not download Gum")


if GUM:
    load_gum()
play(GAME, "start", "15")
play(UP, "up")
