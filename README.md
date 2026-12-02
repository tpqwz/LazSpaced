# LazSpaced

LazSpaced 0.1.0-alpha.1 is Lazarus with the sources, the editor, the examples, and the new-unit templates written in spaced Pascal. The compiler is still Free Pascal. [Offside](https://github.com/tpqwz/offside) turns the spaced text into host Pascal before `ppcx64` runs.

![Source editor showing spaced Pascal](docs/screenshots/editor.png)

A routine body is a colon and an indent. `begin` and `end` come back when the file is emitted. Extensions stay `.pas`, `.pp`, `.inc`, `.lpr`, and `.dpr`. Form files (`.lfm`) and package files (`.lpi`, `.lpk`) are unchanged. Qt C++ bindings stay host C++. One C file, one header, and one Java file that Lazarus ships as samples are spaced too.

This tree starts from Lazarus 5.0 RC1, commit `fd75cedfd95e600a842565503fb6e124a4f77900`. Upstream is [gitlab.com/freepascal.org/lazarus/lazarus](https://gitlab.com/freepascal.org/lazarus/lazarus).

The IDE is GPL-2.0. The LCL is the modified LGPL. SynEdit is MPL. `COPYING.txt` is the map. The license texts are `COPYING.GPL.txt`, `COPYING.LGPL.txt`, and `COPYING.modifiedLGPL.txt`.

## Build

You need Free Pascal 3.2.2 (`ppcx64` on `PATH`) and a built Offside binary.

```bash
git clone https://github.com/tpqwz/offside.git ../offside
make -C ../offside/c

make bigide
./lazarus
```

`make` reads `GNUmakefile`, which points `FPC` at `tools/fpc` before the generated `Makefile`. That driver emits a shadow tree under `~/.cache/offside-lazspaced` and compiles the shadow with `ppcx64`. Set `OFFSIDE_FPC` or `REAL_FPC`, or point `tools/ppcx64` at the compiler, when `ppcx64` is not on `PATH`. Set `OFFSIDE` when the Offside binary is not `tools/offside` and not `../offside/c/build/offside`.

`tools/space-tree` converts a tree once. It leaves a file alone when that file is already spaced.

Layout and the compile driver are described in [SPACED.md](SPACED.md).

## What Lazarus is

Lazarus is a rapid application development tool for Free Pascal. The LCL is the Lazarus Component Library: buttons, windows, and the rest of the visual set, written so one program can be compiled for more than one widgetset.

The LCL widgetsets in this tree include Gtk2 and Gtk3, Qt4, Qt5, and Qt6, the Windows widgetset, and Cocoa. Gtk1 is still in the tree and is obsolete.

Build notes above replace the upstream `make clean bigide` line. Installation notes for Free Pascal itself are on the [Lazarus wiki](https://wiki.freepascal.org/Category:Install). The upstream site is [lazarus-ide.org](https://www.lazarus-ide.org/). The forum is [forum.lazarus.freepascal.org](https://forum.lazarus.freepascal.org/).
