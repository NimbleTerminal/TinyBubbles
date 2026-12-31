# Bubble Tea v2.4 display backend

This primary backend module runs the **actual `charm.land/bubbletea/v2` v2.4.2 Program**
with TinyBubbles' Displayer renderer. Bubble Tea owns the event loop, commands,
goroutines, timers, and message delivery. The rendering core and optional [TinyTea replacement](../RUNTIMES.md) remain
independent of Bubble Tea dependencies.

The adapter wraps a `tea.Model`, disables terminal I/O, and renders during the
wrapped model's `View` call. Bubble Tea's renderer interface is private, so this
uses `WithoutRenderer()` and public model/program APIs.

- Plain `tea.View.Content` becomes a clipped character grid. ANSI escapes,
  terminal cursor modes, mouse regions, and terminal graphics are unsupported.
- An optional `CellView() *tinybubbles.Buffer` supplies styled cells directly.
  This preserves custom fonts, large glyph tiles, and the enlarged hello counter.
- GPIO code sends `tea.KeyPressMsg` through `Program.Send`. Custom messages work
  the same way. The greeting uses real `tea.Tick` commands for animation.
- Display errors cancel the program and are returned by `Run` as
  `*tinybubbles.DisplayError`, which unwraps to the driver error. Both runtimes
  make Run fail-fast; cooperative apps can retry through a paced Step loop.

## Build and test

Use **TinyGo 0.45.0 and Go 1.27.x**.

TinyGo 0.45.0 cannot compile upstream Ultraviolet, which Bubble Tea imports, with
Go 1.27 ([tinygo#5684](https://github.com/tinygo-org/tinygo/issues/5684)). This module
replaces it with a fork that can. Go ignores a dependency's `replace`, so a TinyGo
program that imports this module needs the same line in its own `go.mod`:

```
replace github.com/charmbracelet/ultraviolet => github.com/neomantra/ultraviolet v0.0.0-20261231014519-868b075fce4e
```

From this directory:

```sh
make prepare       # vendor pinned dependencies and apply bare-metal changes
make test          # actual Bubble Tea loop, commands, timer, and display tests
make firmware      # build/bubbletea-feather.bin and build/bubbletea-feather-settings.bin
make settings      # build/bubbletea-feather-settings.bin only
```

To flash the Reverse TFT Feather from this directory after identifying its port:

```sh
GOROOT="$(GOTOOLCHAIN=go1.27.0 go env GOROOT)" tinygo flash \
  -target=../devices/feather-reverse-tft/target.json \
  -port=<current-serial-port> ./devices/feather
```

The Makefile selects `GOTOOLCHAIN=go1.27.0` and passes its `GOROOT` to TinyGo.
Go downloads that toolchain if needed. Override `GOTOOLCHAIN` to select another
Go 1.27 patch release, or `TINYGO` to select the compiler binary.

`./devices/feather` uses the same Reverse TFT Feather configuration and controls
as the [working demo](../devices/feather-reverse-tft/README.md): D0 pop, D1 color,
D2 pause. The top-left header reads **BUBBLE TEA 2.4**, identifying this runtime
on the physical screen. `./devices/feather-settings` runs the composed
[`settings`](settings/model.go) menu over `ButtonPoller`: D0 moves up/decreases
(with hold-to-repeat), D1 moves down/increases (with hold-to-repeat), and D2
selects/applies on a short tap or cancels on a 500 ms long press.
Building does not flash.

## Portability changes

Unmodified upstream Bubble Tea v2.4 does **not** currently compile for this
bare-metal target. `prepare.py` patches a disposable, ignored vendor directory;
module caches and the user's Bubble Tea checkout are untouched. Run `make prepare`
again after editing local dependencies. Third-party license files stay in vendor.

The patch selects non-terminal fallbacks for Bubble Tea, Ultraviolet, x/term,
and cancelreader when TinyGo supplies the `baremetal` build tag. It also:

1. Supplies no-op terminal initialization, resize watching, and suspension.
2. Substitutes the no-op renderer for the terminal renderer on bare metal.
3. Makes terminal input initialization return an explicit unsupported error;
   embedded applications must use `WithInput(nil)` and `Send`.
4. Skips reading terminal query replies during shutdown. Opening a reader
   there would pull the terminal input code back into firmware.

The adapter sets these options automatically. Host builds retain upstream
terminal implementations. `tea.Program.Run`, its event loop, command handling,
and the Model/Cmd/Msg contracts are unchanged. This is an experimental port,
not a claim that all Bubble Tea APIs or terminal libraries work on microcontrollers.
Process execution, OS signals, and terminal-only commands are outside its scope.

## Resource expectations

TinyGo 0.45.0 and Go 1.27.0 reported these sizes for the ESP32-S3 Feather.

| Firmware | Flash bytes | Static RAM bytes |
| --- | ---: | ---: |
| Greeting with ST7789 and custom fonts | 331,104 | 117,224 |
| Settings | 343,268 | 117,216 |

These figures exclude dynamic heap use and task stacks.

At 40x16 with 6x8 cells, the adapter fallback grid and renderer history cost
roughly 10 KiB. A model supplying its own cell grid adds another 5 KiB, alongside
driver buffers, fonts, and the Bubble Tea runtime. ESP32-S3 is the current compile target;
small nRF52/RP2040 targets need separate measurements. An earlier Feather build was flashed with MD5 verification and emitted its startup
message over USB serial. Screen/button behavior and long-running heap use still
need hardware validation before treating this as production-ready.
