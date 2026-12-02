# LazSpaced

Lazarus 5.0 RC1 (`lazarus_5_0_RC1`, `fd75cedfd95e600a842565503fb6e124a4f77900`). Layout only. The compiler is still Free Pascal 3.2.2.

Source on disk is spaced Pascal: a colon and an indent where the host dialect wants `begin`/`end`. Extensions stay `.pas`, `.pp`, `.inc`, `.lpr`, `.dpr`, so `{$I}` and the package files keep working. `.lfm`, `.lpi`, and `.lpk` stay as they are.

`tools/fpc` is the driver the IDE and the makefiles call. For each compile it emits the Pascal files on the unit and include path (and the `{$I}` files they name) with `offside emit --spaced`, runs `ppcx64` on that shadow, and maps `file(line,col)` back onto the spaced line. The shadow lives in `~/.cache/offside-lazspaced` (`$OFFSIDE_CACHE` overrides it). When the compile's working directory is one of those search paths, the compiler runs there in the shadow, because Free Pascal searches the working directory before `-Fu`. Each `-Fu` is the shadow and then the original directory, so a `.ppu` built earlier is still found. A bare `begin` in a file with no spaced header and no block colon is host and is copied through. `begin:` is spaced. A unit, program, library, or package header with no semicolon is spaced, and so is a file that already has a block colon, even when a handler is written `do begin` on one line. A declaration-only include, with no block colon and no such header, is copied through.

```bash
make lazbuild
tools/fpc path/to/program.lpr
```

`GNUmakefile` sets `FPC` before the generated `Makefile`, so `fpc -PB` does not replace the driver with the real `ppcx64`. The real compiler is `$OFFSIDE_FPC` or `$REAL_FPC`, otherwise `tools/ppcx64` beside the driver, otherwise `ppcx64` on `PATH`. Offside is `$OFFSIDE`, `tools/offside`, or the sibling checkout `../offside/c/build/offside`.

The editor shows the spaced text. CodeTools reads host Pascal from `offside emit`, and caret lines go through the emit map. New units and new projects are spaced after the host template is built. Code templates insert colons, not `begin`/`end`.

Qt C++ bindings are still host C++. Offside has no C++. `components/compilers/c/examples/test.c`, `components/codetools/examples/scanexamples/test.h`, and `examples/androidlcl/android/src/com/pascal/lcltest/LCLActivity.java` are spaced in place.

The IDE is GPL. The LCL is LGPL. Same as upstream.

`tools/space-tree` is the conversion. It refuses to space a file that is already spaced.
