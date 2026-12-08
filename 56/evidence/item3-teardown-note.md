# #56 item 3 — standalone boot run (env -u OPENCODE -u OPENCODE_SESSION_ID), teardown note

Run: launcher pid 3054034 (child 3054034 = ./launch.sh). Log:
- "Godot MCP service reachable at http://127.0.0.1:9080 (editor pid 3054040)."
- "Godot MCP server running (PID 3054040)."
- "Starting OpenCode..." — the bundled client launch proceeded (markers absent).

SC-2's mid-flight assertion (tree at observation time): the launcher's direct
children were the xvfb-run→engine wrapper (3054040) AND the bundled client
(snap/opencode/331/bin/opencode, pid 3054399) — the client-child presence gate.

Teardown sequence and observations:
1. Client TUI (3054399) killed; its spawned `opencode serve --service` child
   (3054434) outlived it, orphaned at ppid 1.
2. Launcher SIGTERM'd: the corrected trap fired — no launcher, no xvfb-run
   wrapper, no engine, no Xvfb remained (the wrapper-reach correction holds).
3. The orphaned client-side serve child (3054434) was killed by the
   instrument — the delivered client-behavior class (#9/#56 problem
   statement's orphan tree), explicitly out of this record's scope
   (client-kill machinery excluded; the fence removes the in-session spawn
   class at source).
Final sweep: no opencode serve, no Godot, no Xvfb, no launcher — clean.
