#!/usr/bin/env python3
"""Apply the experimental bare-metal port to freshly generated vendored sources.

Run through make prepare. Only the ignored vendor tree is mutated. Keep the
upstream event loop unchanged; all replacements are terminal/platform plumbing.
"""
from pathlib import Path
v=Path(__file__).resolve().parent/'vendor'
modules=(v/'modules.txt').read_text()
assert '# charm.land/bubbletea/v2 v2.3.0' in modules, 'port requires Bubble Tea v2.3.0'
exclude={
'charm.land/bubbletea/v2':['tty_unix.go','signals_unix.go','termios_unix.go'],
'github.com/charmbracelet/ultraviolet':['terminal_unix.go','tty_unix.go','winch_unix.go','terminal_tabdly.go','terminal_bsdly.go','poll_linux.go'],
'github.com/charmbracelet/x/term':['term_unix.go','term_unix_other.go'],
'github.com/muesli/cancelreader':['cancelreader_linux.go'],
}
fallback={
'charm.land/bubbletea/v2':['tty_other.go','signals_other.go','termios_other.go'],
'github.com/charmbracelet/ultraviolet':['terminal_other.go','tty_other.go','winch_other.go','terminal_tabdly_other.go','terminal_bsdly_other.go','poll_default.go'],
'github.com/charmbracelet/x/term':['term_other.go'],
'github.com/muesli/cancelreader':['cancelreader_default.go'],
}
for table,op in [(exclude,'!baremetal &&'),(fallback,'baremetal ||')]:
 for folder,names in table.items():
  for name in names:
   p=v/folder/name
   lines=p.read_text().splitlines()
   assert lines[0].startswith('//go:build ')
   lines[0]='//go:build '+op+' ('+lines[0][11:]+')'
   lines=[l for l in lines if not l.startswith('// +build')]
   p.write_text('\n'.join(lines)+'\n')
# Keep upstream image sizing and capabilities without the terminal renderer.
p=v/'charm.land/bubbletea/v2/image_render.go'
images=p.read_text()
p.write_text('//go:build !baremetal\n\n'+images)
def declaration(source, signature):
 start=source.index(signature)
 return source[start:source.index('\n}\n',start)+3]
p=v/'charm.land/bubbletea/v2/cursed_renderer.go'
p.write_text('//go:build !baremetal\n\n'+p.read_text())
(v/'charm.land/bubbletea/v2/cursed_renderer_baremetal.go').write_text('''//go:build baremetal

package tea

import (
 "io"
 "math"
 uv "github.com/charmbracelet/ultraviolet"
)

type cursedRenderer struct {
 nilRenderer
 onQuery func()
}
func newCursedRenderer(io.Writer, []string, int, int) *cursedRenderer { return &cursedRenderer{} }
func (*cursedRenderer) setLogger(uv.Logger) {}
func (*cursedRenderer) setNoInput(bool) {}
func (*cursedRenderer) setOptimizations(bool, bool, bool) {}
''' + images[images.index('const ('):images.index('type imageCaps struct {')]
    + declaration(images, 'type imageCaps struct {')
    + declaration(images, 'func imageBox(')
    + declaration(images, 'func roundDiv('))
# Terminal readers are unavailable on bare metal: input arrives through Send.
p=v/'charm.land/bubbletea/v2/tty.go'
s=p.read_text()
# Shutdown can also open a terminal reader to drain pending query replies.
reader=declaration(s, '// initInputReader (re)commences reading inputs.')
drain=declaration(s, '// drainQueryReplies reads')
s=s.replace(reader, '', 1).replace(drain, '', 1)
p.write_text(s.replace('\t"github.com/charmbracelet/x/ansi"\n', ''))
(v/'charm.land/bubbletea/v2/input_terminal.go').write_text('//go:build !baremetal\n\npackage tea\n\nimport ("context"; "fmt"; "time"; uv "github.com/charmbracelet/ultraviolet"; "github.com/charmbracelet/x/ansi")\n\n'+reader+drain)
(v/'charm.land/bubbletea/v2/input_baremetal.go').write_text('''//go:build baremetal

package tea

import ("context"; "errors")
func (*Program) drainQueryReplies(context.Context) []Msg { return nil }
func (*Program) initInputReader(bool) error { return errors.New("bubbletea: bare metal requires WithInput(nil); inject messages with Send") }
''')
