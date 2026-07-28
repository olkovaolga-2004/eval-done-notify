# eval-done-notify

Run a long evaluation, get a desktop notification the moment it exits.

```sh
bin/eval-done --label "sweep-14b" -- python eval.py --config runs/sweep-14b.toml
```

```
[sweep-14b] sweep-14b finished in 12m04s (exit 0)
```

## How it works

`bin/eval-done` wraps a command. It records a start timestamp, runs the
command with its own exit status captured, then dispatches one notification
through the first backend it can find.

- `notify-send` on Linux desktops with libnotify
- `osascript` on macOS
- a terminal bell plus one line of text when neither exists

The wrapper always prints a summary line to stdout and mirrors the wrapped
command's exit code, so it drops into `make` targets and CI shells unchanged.

## Configuration

Flat TOML, loaded from `config/eval-notify.toml` unless `--config` says
otherwise.

```toml
[notify]
backend = "auto"
urgency = "normal"
app_name = "eval-notify"
timeout_ms = 6000
```

| key | values | default |
| --- | --- | --- |
| `backend` | `auto`, `notify-send`, `osascript`, `terminal` | `auto` |
| `urgency` | `low`, `normal`, `critical` | `normal` |
| `app_name` | any string | `eval-notify` |
| `timeout_ms` | integer milliseconds | `6000` |

A missing config file is not an error; built-in defaults stay in place.

## Flags

| flag | effect |
| --- | --- |
| `--label NAME` | run name shown in the notification title |
| `--config FILE` | alternate TOML path |
| `--quiet` | suppress the notification, keep the summary line |
| `--` | end of wrapper flags; everything after is the command |

Exit codes: `0` on success, the wrapped command's status otherwise, and `64`
when no command was supplied.

## Tests

```sh
tests/run-tests.sh
```

The harness builds a throwaway config, runs the wrapper against `true` and
`false`, and checks summary text, mirrored exit codes, and quiet mode. No
network access and no third-party packages are involved.

## Layout

```
bin/eval-done        entrypoint and timing
lib/config.sh        flat TOML loader
lib/notify.sh        backend detection and dispatch
config/              sample configuration
tests/               shell harness
```

## Limits

Flat TOML only: sections are skipped and nested tables are not supported.
Inline comments are cut at the first `#`. The wrapper does not stream or
capture the wrapped command's output.
