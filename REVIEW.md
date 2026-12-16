# Review instructions

Failure in this repo means the daemon crashes or stalls and kills the agent sessions running in its panes, or a permission request is answered for an agent that the user did not approve. That's always Important.

- A claim about behavior needs a file and a line as evidence.
- If a bug is part of a pattern, say so, so every case gets fixed.
- Skip lockfiles, generated code, and anything CI already checks.
- Style and naming are a Nit. Report five of those at most.
- When code writes to a pane's pty, check it goes through the writer thread: waiting on a pane's write under the session lock once stalled the whole daemon (CLAUDE.md:155-167).
