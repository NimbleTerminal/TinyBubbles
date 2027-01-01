module nimbleterminal.dev/tinybubbles/web/hello

go 1.27.0

require (
	charm.land/lipgloss/v2 v2.1.2 // indirect
	github.com/bits-and-blooms/bitset v1.30.1 // indirect
	github.com/charmbracelet/colorprofile v0.4.3 // indirect
	github.com/charmbracelet/x/ansi v0.12.3 // indirect
	github.com/charmbracelet/x/term v0.2.2 // indirect
	github.com/charmbracelet/x/termios v0.1.1 // indirect
	github.com/charmbracelet/x/windows v0.2.2 // indirect
	github.com/clipperhouse/displaywidth v0.11.0 // indirect
	github.com/clipperhouse/uax29/v2 v2.7.0 // indirect
	github.com/google/shlex v0.0.0-20191202100458-e7afc7fbc510 // indirect
	github.com/lucasb-eyer/go-colorful v1.5.0 // indirect
	github.com/mattn/go-runewidth v0.0.34 // indirect
	github.com/muesli/cancelreader v0.2.2 // indirect
	github.com/rivo/uniseg v0.4.8-0.20261110175422-3a370411ca06 // indirect
	github.com/spf13/pflag v1.1.0 // indirect
	github.com/xo/terminfo v1.3.1 // indirect
	golang.org/x/sync v0.25.0 // indirect
	golang.org/x/sys v0.51.0 // indirect
	nimbleterminal.dev/tinybubbles/tinyghostty v0.3.0 // indirect
	tinygo.org/x/tinyfont v0.7.0 // indirect
)

replace nimbleterminal.dev/tinybubbles => ../..

replace nimbleterminal.dev/tinybubbles/bubbletea => ../../bubbletea

tool nimbleterminal.dev/booba/cmd/booba-assets

require (
	charm.land/bubbles/v2 v2.2.2
	charm.land/bubbletea/v2 v2.4.2
	github.com/charmbracelet/ultraviolet v0.0.0-20261229074204-f495e02b24d4
	nimbleterminal.dev/booba v0.16.1
	nimbleterminal.dev/tinybubbles v0.3.0
	nimbleterminal.dev/tinybubbles/bubbletea v0.3.0
	nimbleterminal.dev/tinybubbles/tinyghostty/web v0.3.0
	nimbleterminal.dev/tinybubbles/web v0.3.0
	tinygo.org/x/drivers v0.37.0
)

replace nimbleterminal.dev/tinybubbles/web => ..

tool nimbleterminal.dev/tinybubbles/web/cmd/tinybubbles-web

replace nimbleterminal.dev/tinybubbles/tinyghostty => ../../tinyghostty

replace nimbleterminal.dev/tinybubbles/tinyghostty/web => ../../tinyghostty/web

// TinyGo cannot compile upstream Ultraviolet with Go 1.27 (tinygo-org/tinygo#5684).
replace github.com/charmbracelet/ultraviolet => github.com/neomantra/ultraviolet v0.0.0-20261231014519-868b075fce4e
