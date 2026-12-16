---
name: verify
description: Verify a tutti change by building the real binaries and driving them against a throwaway daemon.
---

# Verify a change

Tutti is a daemon (`tutti-server`) plus a CLI/TUI (`tutti`). With no screen, drive it through the CLI against a private session, not the TUI.

## Build

```sh
cargo build --workspace
```

The binaries are `target/debug/tutti` and `target/debug/tutti-server`. Put `target/debug` first on `PATH` so the CLI finds the daemon you just built, not an installed one:

```sh
export PATH="$PWD/target/debug:$PATH"
```

Never run `just install` or `cargo install`: they overwrite the installed binaries and kill running daemons.

## Run

Use a session name of your own on every command (`-s verify`) so nothing touches a real session, and a throwaway HOME so no config or layout is read or written:

```sh
export HOME="$(mktemp -d)"
tutti -s verify server start
PANE=$(tutti -s verify run --dir "$HOME" -- sh -c 'echo hello; sleep 60')
tutti -s verify pane read "$PANE" --lines 5
tutti -s verify pane read 99
tutti -s verify pane list
tutti -s verify server stop
```

`run` prints the pane id (`1`). `pane read` should print `hello`; `pane read 99` should exit 1 with `error: no pane 99`. `docs/cli.md` lists every verb.

Test data: panes run any command, so use `sh -c` one-liners as stand-in agents. Workspaces need `jj` on PATH and a repo made with `jj git init` in a temp directory. Skip those flows when `jj` is missing and say so.

## For every change

1. Find the CLI verb or daemon behavior the change touches in `docs/cli.md` and drive it through the commands above.
2. Try something that should fail (a missing pane id, a bad flag, a stale `--expect`) and confirm the exit code and message.
3. Check outcomes with `pane list`, `workspace list` and the files on disk, not only the command's own output.
4. Show the commands and their output in your answer.

TUI-only changes cannot be seen here: run the TUI tests (`cargo test -p tutti`) and say that the rendering was not looked at.

## Gate

```sh
bash scripts/check.sh
```

Stop the daemon with `tutti -s verify server stop` when done.
