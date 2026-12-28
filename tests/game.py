#!/usr/bin/env python3
"""Plays the game through a real terminal. Expects a running lab."""
import os
import pty
import re
import select
import sys
import time

NODE = "root@controlplane:~#"
FIX = r"sed -i '/etcd-servers/s/2380/2379/' /etc/kubernetes/manifests/kube-apiserver.yaml"

# (text to wait for, input to send, seconds to wait)
GAME = [
    (NODE, FIX, 90),
    (NODE, "exit", 20),
    ("*** Solved! Your score: 1 of 17 ***", None, 150),
    ("Start it? [y/n]", "maybe", 20),  # anything but y or n asks again
    ("Start it? [y/n]", "y", 20),
    (NODE, "exit", 300),  # fresh cluster and a random question
    ("Go back and try again? [y/n]", "y", 120),
    (NODE, "exit", 20),
    ("Go back and try again? [y/n]", "n", 120),
    ("Start it? [y/n]", "n", 20),
    ("Bye!", None, 20),
]


# "up" starts an existing lab and goes straight into the game.
UP = [
    ("The lab is ready.", None, 180),
    ("Start it? [y/n]", "n", 20),
]


def play(steps, *command):
    pid, fd = pty.fork()
    if pid == 0:
        os.execvp("./lab", ["./lab", *command])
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
            os.write(fd, answer.encode() + b"\n")
    code = os.waitstatus_to_exitcode(os.waitpid(pid, 0)[1])
    if code != 0:
        sys.exit(f"ERROR: the game ended with exit code {code}")


play(GAME, "start", "15")
play(UP, "up")
