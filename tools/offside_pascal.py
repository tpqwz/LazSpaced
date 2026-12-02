"""Spaced Pascal for the Lazarus fork.

Disk stays in the offside dialect. This module emits host Pascal for the real
compiler, and it can space a tree once. A file with a spaced header or a
block colon is spaced, even when a handler is written `do begin` on one
line. begin: is spaced. A bare begin with no spaced header and no block
colon is host and is copied through. Anything else is copied through:
emitting a host unit that has no begin (a class closed with end;) produces
illegal Pascal.
"""

import os
import re
import shutil
import subprocess
import sys
import concurrent.futures

PASCAL_EXT = {".pas", ".pp", ".inc", ".lpr", ".dpr"}
RESOURCE_EXT = {".res", ".lfm", ".dfm", ".rc", ".lrs"}
EXTRA_REL = (
    "components/compilers/c/examples/test.c",
    "components/codetools/examples/scanexamples/test.h",
    "examples/androidlcl/android/src/com/pascal/lcltest/LCLActivity.java",
)
_HEAD = re.compile(
    r"(?i)(?<![A-Za-z0-9_])(?:program|library|procedure|function|constructor|"
    r"destructor|operator|try|repeat|case|record|class|object|interface)"
    r"(?![A-Za-z0-9_])"
)
_TAIL = re.compile(
    r"(?i)(?<![A-Za-z0-9_])(?:then|do|else|of|finally|except)\s*:\s*$"
)
# A bare begin is host Pascal. begin: is the spaced form of a compound block.
_BEGIN_HOST = re.compile(r"(?i)(?<![A-Za-z0-9_])begin(?![A-Za-z0-9_])\s*(?!:)")
_BEGIN_COLON = re.compile(r"(?i)(?<![A-Za-z0-9_])begin\s*:$")
_HEADER = re.compile(r"(?im)^[ \t]*(?:unit|program|library|package)\b")
_MSG = re.compile(
    r"((?:/[^\s():]+)|(?:[^\s():/]+\.(?:pas|pp|inc|lpr|dpr)))\((\d+)(?:,(\d+))?\)",
    re.IGNORECASE,
)

_MAPS = {}
_INDEX = {}


def strip_pascal(text):
    out = []
    i = 0
    n = len(text)
    while i < n:
        c = text[i]
        if c == "'":
            out.append(" ")
            i += 1
            while i < n:
                if text[i] == "'":
                    if i + 1 < n and text[i + 1] == "'":
                        out.append("  ")
                        i += 2
                        continue
                    out.append(" ")
                    i += 1
                    break
                out.append("\n" if text[i] == "\n" else " ")
                i += 1
        elif c == "{":
            out.append(" ")
            i += 1
            while i < n and text[i] != "}":
                out.append("\n" if text[i] == "\n" else " ")
                i += 1
            if i < n:
                out.append(" ")
                i += 1
        elif c == "(" and i + 1 < n and text[i + 1] == "*":
            out.append("  ")
            i += 2
            while i + 1 < n and not (text[i] == "*" and text[i + 1] == ")"):
                out.append("\n" if text[i] == "\n" else " ")
                i += 1
            if i + 1 < n:
                out.append("  ")
                i += 2
            else:
                while i < n:
                    out.append("\n" if text[i] == "\n" else " ")
                    i += 1
        elif c == "/" and i + 1 < n and text[i + 1] == "/":
            out.append("  ")
            i += 2
            while i < n and text[i] != "\n":
                out.append(" ")
                i += 1
        else:
            out.append(c)
            i += 1
    return "".join(out)


def _header_spaced(stripped):
    """A unit/program line with no semicolon is spaced, even with no block."""
    for line in stripped.splitlines():
        trimmed = line.strip()
        if not trimmed or trimmed.startswith("{$") or trimmed.startswith("{"):
            continue
        if re.match(r"(?i)(?:unit|program|library|package)\b", trimmed):
            return not trimmed.endswith(";")
        return False
    return False


def _block_colon(stripped):
    for line in stripped.splitlines():
        trimmed = line.strip()
        if not trimmed.endswith(":"):
            continue
        # A parameter list wrapped after `Name:` is still host. The block colon
        # comes after the header's parentheses are closed.
        if trimmed.count("(") > trimmed.count(")"):
            continue
        if _TAIL.search(trimmed) or _HEAD.search(trimmed) or _BEGIN_COLON.search(trimmed):
            return True
    return False


def classify(text):
    """Return 'host', 'spaced', or 'copy'.

    A spaced unit can still contain `do begin` on one line. That begin does
    not make the file host. A host file is one with a bare begin and no
    spaced header or block colon.
    """
    stripped = strip_pascal(text)
    if _header_spaced(stripped) or _block_colon(stripped):
        return "spaced"
    if _BEGIN_HOST.search(stripped):
        return "host"
    return "copy"


def should_space(text):
    kind = classify(text)
    if kind == "spaced":
        return False
    if kind == "host":
        return True
    return _HEADER.search(strip_pascal(text)) is not None


def cache_root():
    env = os.environ.get("OFFSIDE_CACHE")
    if env:
        return env
    return os.path.join(os.path.expanduser("~"), ".cache", "offside-lazspaced")


def shadow_of(abs_path):
    rel = os.path.realpath(abs_path).lstrip(os.sep)
    return os.path.join(cache_root(), "tree", rel)


def lazarus_root(wrapper):
    return os.path.realpath(os.path.join(os.path.dirname(wrapper), ".."))


def find_offside(wrapper):
    env = os.environ.get("OFFSIDE")
    if env and os.path.isfile(env) and os.access(env, os.X_OK):
        return env
    tools = os.path.dirname(os.path.realpath(wrapper))
    candidates = [
        os.path.join(tools, "offside"),
        os.path.normpath(os.path.join(tools, "..", "..", "offside", "c", "build", "offside")),
    ]
    for candidate in candidates:
        if os.path.isfile(candidate) and os.access(candidate, os.X_OK):
            return candidate
    return shutil.which("offside")


def find_fpc(wrapper):
    for key in ("OFFSIDE_FPC", "REAL_FPC"):
        value = os.environ.get(key)
        if value and os.path.isfile(value):
            chosen = value
            break
    else:
        beside = os.path.join(os.path.dirname(os.path.realpath(wrapper)), "ppcx64")
        if os.path.isfile(beside) and os.access(beside, os.X_OK):
            chosen = beside
        else:
            chosen = shutil.which("ppcx64") or ""
    if not chosen:
        return ""
    try:
        if os.path.samefile(chosen, wrapper):
            return ""
    except OSError:
        pass
    return chosen


def _fpcres_dir(compiler):
    """Directory that holds fpcres.

    On Linux the compiler resolves itself through /proc/self/exe, so it looks
    beside the real ppcx64 and then on PATH. The tarball keeps fpcres next to
    the bin/ppcx64 symlink, three levels above that real binary.
    """
    direct = os.path.dirname(compiler)
    resolved = os.path.dirname(os.path.realpath(compiler))
    candidates = [direct]
    if resolved != direct:
        candidates.append(resolved)
        candidates.append(os.path.normpath(os.path.join(resolved, "..", "..", "..", "bin")))
    for directory in candidates:
        if os.path.isfile(os.path.join(directory, "fpcres")) and os.access(os.path.join(directory, "fpcres"), os.X_OK):
            return directory
    return ""


def _with_hostlibs(args):
    """-Fl for unversioned GTK sonames. The runtime libs are .so.0; ld wants .so."""
    directory = os.path.join(os.path.dirname(os.path.realpath(__file__)), "hostlibs")
    if not os.path.isdir(directory):
        return args
    flag = "-Fl" + directory
    if flag in args:
        return args
    return list(args) + [flag]


def _compiler_env(compiler):
    env = os.environ.copy()
    directory = _fpcres_dir(compiler)
    if not directory:
        return env
    current = env.get("PATH", "")
    parts = [part for part in current.split(os.pathsep) if part]
    if directory not in parts:
        env["PATH"] = directory + (os.pathsep + current if current else "")
    return env


def expand_args(args):
    out = []
    for arg in args:
        if arg.startswith("@") and len(arg) > 1 and os.path.isfile(arg[1:]):
            with open(arg[1:], "r", encoding="utf-8", errors="replace") as handle:
                out.extend(handle.read().split())
        else:
            out.append(arg)
    return out


def _split_flag(arg):
    for prefix in ("-FU", "-FE", "-Fl", "-Fo", "-Fu", "-Fi", "-Fr", "-I", "-o", "-e"):
        if arg.startswith(prefix) and len(arg) > len(prefix):
            return prefix, arg[len(prefix):]
    return None, None


def _is_source(arg):
    if not arg or arg.startswith("-") or arg.startswith("@"):
        return False
    return os.path.splitext(arg)[1].lower() in PASCAL_EXT


def _passthrough(args):
    if not args:
        return True
    if any(arg.startswith("@") for arg in args):
        return False
    if any(_is_source(arg) for arg in args):
        return False
    return all(arg.startswith("-") for arg in args)


def _collect_roots(args, laz):
    roots = []
    under_laz = False
    pending = None
    rewrite_next = {"-Fu", "-Fi", "-Fr", "-I"}
    keep_next = {"-FU", "-FE", "-Fl", "-Fo", "-o", "-e"}

    def consider(path, is_dir):
        nonlocal under_laz
        if not path:
            return
        abs_path = os.path.realpath(path)
        if not is_dir:
            if not os.path.exists(abs_path):
                abs_path = os.path.realpath(os.path.abspath(path))
        base = abs_path if is_dir else os.path.dirname(abs_path)
        if abs_path == laz or abs_path.startswith(laz + os.sep):
            under_laz = True
            return
        if base and base not in roots:
            roots.append(base)

    for arg in args:
        if pending == "rewrite":
            consider(arg, True)
            pending = None
            continue
        if pending == "keep":
            pending = None
            continue
        if arg in rewrite_next:
            pending = "rewrite"
            continue
        if arg in keep_next:
            pending = "keep"
            continue
        prefix, value = _split_flag(arg)
        if prefix in ("-Fu", "-Fi", "-Fr", "-I"):
            consider(value, True)
            continue
        if prefix:
            continue
        if _is_source(arg):
            consider(arg, False)
    if under_laz:
        roots.insert(0, laz)
    return roots


_INCLUDE = re.compile(r"(?i)\{\$(?:I|INCLUDE)\s+([^}]+)\}")


def _iter_pascal(root):
    for dirpath, dirnames, filenames in os.walk(root):
        if ".git" in dirnames:
            dirnames.remove(".git")
        for name in filenames:
            if os.path.splitext(name)[1].lower() in PASCAL_EXT:
                yield os.path.join(dirpath, name)


def _files_in_dir(directory):
    if not os.path.isdir(directory):
        return []
    found = []
    try:
        names = os.listdir(directory)
    except OSError:
        return []
    for name in names:
        if os.path.splitext(name)[1].lower() not in PASCAL_EXT:
            continue
        path = os.path.join(directory, name)
        if os.path.isfile(path):
            found.append(path)
    return found


def _include_paths(text, src_dir, fi_dirs):
    found = []
    for match in _INCLUDE.finditer(text):
        raw = match.group(1).strip().strip("'\"")
        if (not raw) or ("*" in raw) or raw.startswith("%") or raw.startswith("$"):
            continue
        # keep only the path token; a comment may follow inside the brace
        raw = raw.split()[0].strip("'\"")
        candidates = [os.path.normpath(os.path.join(src_dir, raw))]
        for extra in fi_dirs:
            candidates.append(os.path.normpath(os.path.join(extra, raw)))
        for candidate in candidates:
            if os.path.isfile(candidate):
                found.append(os.path.realpath(candidate))
                break
    return found


def _stamp_path(dest):
    return dest + ".ns"


def _is_fresh(dest, st):
    if not os.path.exists(dest):
        return False
    try:
        with open(_stamp_path(dest), "r", encoding="utf-8") as handle:
            return int(handle.read().strip()) == st.st_mtime_ns
    except (OSError, ValueError):
        return False


def _write_stamp(dest, st):
    with open(_stamp_path(dest), "w", encoding="utf-8") as handle:
        handle.write(str(st.st_mtime_ns))


def _load_map(path):
    cached = _MAPS.get(path)
    if cached is not None:
        return cached
    found = {}
    try:
        with open(path + ".map", "r", encoding="utf-8", errors="replace") as handle:
            for line in handle:
                parts = line.split()
                if len(parts) >= 2:
                    found[int(parts[0])] = int(parts[1])
    except (OSError, ValueError):
        found = {}
    _MAPS[path] = found
    return found


def _convert_one(src, dest, offside):
    try:
        st = os.stat(src)
    except OSError as exc:
        return "miss", str(exc)
    if _is_fresh(dest, st):
        return "fresh", ""
    with open(src, "rb") as handle:
        data = handle.read()
    ext = os.path.splitext(src)[1].lower()
    if ext not in PASCAL_EXT or b"\0" in data[:8192]:
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        shutil.copy2(src, dest)
        _write_stamp(dest, st)
        return "copy", ""
    try:
        text = data.decode("utf-8")
    except UnicodeError:
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        shutil.copy2(src, dest)
        _write_stamp(dest, st)
        return "copy", ""
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    if classify(text) != "spaced":
        shutil.copy2(src, dest)
        _write_stamp(dest, st)
        map_path = dest + ".map"
        if os.path.exists(map_path):
            os.remove(map_path)
        return "copy", ""
    if not offside:
        shutil.copy2(src, dest)
        return "fail", "offside is missing"
    map_path = dest + ".map"
    proc = subprocess.run(
        [offside, "emit", "--spaced", "--plain", "--map", map_path, src],
        capture_output=True,
    )
    if proc.returncode != 0 or not proc.stdout:
        err = proc.stderr.decode("utf-8", errors="replace").strip().splitlines()
        stamp = _stamp_path(dest)
        if os.path.exists(stamp):
            os.remove(stamp)
        return "fail", err[0] if err else "emit failed"
    with open(dest, "wb") as handle:
        handle.write(proc.stdout)
    _write_stamp(dest, st)
    return "emit", ""


def _gather_files(args):
    """Pascal files the compiler can actually open: search dirs, sources, includes."""
    dirs = []
    fi_dirs = []
    sources = []
    pending = None
    rewrite_next = {"-Fu", "-Fi", "-Fr", "-I"}
    keep_next = {"-FU", "-FE", "-Fl", "-Fo", "-o", "-e"}

    def add_dir(path, includes):
        if not path:
            return
        abs_path = path if os.path.isabs(path) or os.path.exists(path) else os.path.abspath(path)
        abs_path = os.path.realpath(abs_path) if os.path.exists(abs_path) else os.path.abspath(path)
        if not os.path.isdir(abs_path):
            return
        if abs_path not in dirs:
            dirs.append(abs_path)
        if includes and abs_path not in fi_dirs:
            fi_dirs.append(abs_path)

    for arg in args:
        if pending == "unit":
            add_dir(arg, False)
            pending = None
            continue
        if pending == "inc":
            add_dir(arg, True)
            pending = None
            continue
        if pending == "keep":
            pending = None
            continue
        if arg in ("-Fu", "-Fr"):
            pending = "unit"
            continue
        if arg in ("-Fi", "-I"):
            pending = "inc"
            continue
        if arg in keep_next:
            pending = "keep"
            continue
        prefix, value = _split_flag(arg)
        if prefix in ("-Fu", "-Fr"):
            for part in value.split(";") if ";" in value else [value]:
                add_dir(part, False)
            continue
        if prefix in ("-Fi", "-I"):
            for part in value.split(";") if ";" in value else [value]:
                add_dir(part, True)
            continue
        if prefix:
            continue
        if _is_source(arg):
            sources.append(os.path.abspath(arg))
            add_dir(os.path.dirname(os.path.abspath(arg)), False)
    files = []
    for directory in dirs:
        files.extend(_files_in_dir(directory))
    for source in sources:
        if os.path.isfile(source):
            files.append(source)
    seen = set()
    queue = [os.path.realpath(path) for path in files if os.path.isfile(path)]
    while queue:
        path = queue.pop()
        if path in seen:
            continue
        seen.add(path)
        try:
            with open(path, "r", encoding="utf-8", errors="replace") as handle:
                text = handle.read()
        except OSError:
            continue
        for inc in _include_paths(text, os.path.dirname(path), fi_dirs):
            if inc not in seen:
                queue.append(inc)
    return dirs, seen


def _link_one(src):
    """A {$R} file is opened beside the unit. The unit lives in the shadow."""
    src = os.path.realpath(src)
    if not os.path.isfile(src):
        return
    dest = shadow_of(src)
    if os.path.lexists(dest):
        return
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    try:
        os.symlink(src, dest)
    except FileExistsError:
        return


def _link_resources(dirs):
    for directory in dirs:
        try:
            names = os.listdir(directory)
        except OSError:
            continue
        for name in names:
            if os.path.splitext(name)[1].lower() not in RESOURCE_EXT:
                continue
            _link_one(os.path.join(directory, name))


def _mirror(files, offside):
    jobs = []
    for src in files:
        real = os.path.realpath(src)
        dest = shadow_of(real)
        jobs.append((real, dest))
        _INDEX.setdefault(os.path.basename(dest), [])
        if dest not in _INDEX[os.path.basename(dest)]:
            _INDEX[os.path.basename(dest)].append(dest)
    if not jobs:
        return 0, 0
    emitted = 0
    failed = []
    workers = min(4, os.cpu_count() or 2)
    with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as pool:
        futures = {
            pool.submit(_convert_one, src, dest, offside): src for src, dest in jobs
        }
        for future in concurrent.futures.as_completed(futures):
            src = futures[future]
            status, detail = future.result()
            if status == "emit":
                emitted += 1
            elif status == "fail":
                failed.append((src, detail))
    for src, detail in failed:
        sys.stderr.write("offside: %s: %s\n" % (src, detail or "emit failed"))
    return emitted, len(failed)


def _rewrite_path(path, roots):
    if not path:
        return path
    abs_path = os.path.realpath(path) if os.path.isabs(path) or os.path.exists(path) else os.path.abspath(path)
    for root in roots:
        root = os.path.realpath(root)
        if abs_path == root or abs_path.startswith(root + os.sep):
            return shadow_of(abs_path)
    return path


def _freeze_outputs(args, cwd):
    """Output paths stay on the original tree when the compiler cwd moves."""
    out = []
    pending = None
    keep_next = {"-FU", "-FE", "-Fl", "-Fo", "-o", "-e"}
    keep_prefix = {"-FU", "-FE", "-Fl", "-Fo", "-o", "-e"}

    def absolute(path):
        if not path or os.path.isabs(path):
            return path
        return os.path.abspath(os.path.join(cwd, path))

    for arg in args:
        if pending:
            out.append(absolute(arg))
            pending = None
            continue
        if arg in keep_next:
            out.append(arg)
            pending = arg
            continue
        prefix, value = _split_flag(arg)
        if prefix in keep_prefix:
            out.append(prefix + absolute(value))
            continue
        out.append(arg)
    return out


def _search_paths(flag, path, roots):
    """Shadow first. -Fu also keeps the original directory so a .ppu is found."""
    rewritten = _rewrite_path(path, roots)
    if flag != "-Fu":
        return [rewritten]
    original = path if os.path.isabs(path) else os.path.abspath(path)
    if os.path.normpath(rewritten) == os.path.normpath(original):
        return [rewritten]
    return [rewritten, original]


def _rewrite_args(args, roots):
    out = []
    pending = None
    rewrite_next = {"-Fu", "-Fi", "-Fr", "-I"}
    keep_next = {"-FU", "-FE", "-Fl", "-Fo", "-o", "-e"}
    for arg in args:
        if pending in rewrite_next:
            paths = _search_paths(pending, arg, roots)
            out.append(paths[0])
            for extra in paths[1:]:
                out.append(pending)
                out.append(extra)
            pending = None
            continue
        if pending == "keep":
            out.append(arg)
            pending = None
            continue
        if arg in rewrite_next:
            out.append(arg)
            pending = arg
            continue
        if arg in keep_next:
            out.append(arg)
            pending = "keep"
            continue
        prefix, value = _split_flag(arg)
        if prefix in ("-Fu", "-Fi", "-Fr", "-I"):
            paths = _search_paths(prefix, value, roots)
            out.append(prefix + paths[0])
            for extra in paths[1:]:
                out.append(prefix + extra)
            continue
        if _is_source(arg):
            out.append(_rewrite_path(arg, roots))
            continue
        out.append(arg)
    return out


def _to_original(path, cache):
    prefix = os.path.join(cache, "tree")
    if path.startswith(prefix + os.sep):
        return os.sep + os.path.relpath(path, prefix)
    return path


def _map_line(path, line):
    mapped = _load_map(path)
    if line in mapped and mapped[line]:
        return mapped[line]
    return line


def _rewrite_output(text, cache):
    prefix = os.path.join(cache, "tree")

    def repl(match):
        raw = match.group(1)
        line = int(match.group(2))
        col = match.group(3)
        shadow = raw
        if not raw.startswith("/"):
            hits = _INDEX.get(raw, [])
            if len(hits) == 1:
                shadow = hits[0]
            else:
                shadow = ""
        if shadow:
            line = _map_line(shadow, line)
            shown = _to_original(shadow, cache) if shadow.startswith("/") else raw
        else:
            shown = _to_original(raw, cache) if raw.startswith("/") else raw
        if col is None:
            return "%s(%d)" % (shown, line)
        return "%s(%d,%s)" % (shown, line, col)

    text = _MSG.sub(repl, text)
    needle = prefix + os.sep
    if needle in text:
        text = text.replace(needle, os.sep)
    return text


def main(argv, wrapper):
    args = expand_args(list(argv))
    if "-PB" in args and not any(_is_source(arg) for arg in args):
        sys.stdout.write(os.path.realpath(wrapper) + "\n")
        return 0
    real = find_fpc(wrapper)
    if not real:
        sys.stderr.write("offside: real Free Pascal compiler not found\n")
        return 127
    if _passthrough(args):
        proc = subprocess.run([real] + _with_hostlibs(args), env=_compiler_env(real))
        return proc.returncode
    offside = find_offside(wrapper)
    _MAPS.clear()
    _INDEX.clear()
    dirs, files = _gather_files(args)
    cache = cache_root()
    os.makedirs(cache, exist_ok=True)
    lock_path = os.path.join(cache, ".lock")
    import fcntl
    lock = open(lock_path, "a")
    try:
        fcntl.flock(lock, fcntl.LOCK_EX)
        emitted, failed = _mirror(files, offside)
        _link_resources(dirs)
    finally:
        fcntl.flock(lock, fcntl.LOCK_UN)
        lock.close()
    if emitted:
        # stdout: the IDE treats every other stderr line as an error
        sys.stdout.write("offside: emitted %d\n" % emitted)
        sys.stdout.flush()
    if failed:
        sys.stderr.write("offside: %d emit(s) failed\n" % failed)
        return 1
    rewritten = _freeze_outputs(_rewrite_args(args, dirs), os.getcwd())
    run_cwd = os.getcwd()
    here = os.path.realpath(run_cwd)
    if any(os.path.realpath(directory) == here for directory in dirs):
        run_cwd = shadow_of(here)
        os.makedirs(run_cwd, exist_ok=True)
    proc = subprocess.run(
        [real] + _with_hostlibs(rewritten),
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        cwd=run_cwd,
        env=_compiler_env(real),
    )
    sys.stdout.write(_rewrite_output(proc.stdout.decode("utf-8", errors="replace"), cache))
    sys.stderr.write(_rewrite_output(proc.stderr.decode("utf-8", errors="replace"), cache))
    return proc.returncode


def _space_file(path, offside):
    proc = subprocess.run([offside, "space", path], capture_output=True)
    if proc.returncode != 0 or not proc.stdout:
        err = proc.stderr.decode("utf-8", errors="replace").strip().splitlines()
        return False, err[0] if err else "space failed"
    with open(path, "wb") as handle:
        handle.write(proc.stdout)
    return True, ""


def space_tree(root):
    root = os.path.realpath(root)
    wrapper = os.path.join(root, "tools", "fpc")
    offside = find_offside(wrapper)
    if not offside:
        sys.stderr.write("offside: binary not found\n")
        return 1
    jobs = []
    for path in _iter_pascal(root):
        if os.path.realpath(path).startswith(os.path.realpath(cache_root()) + os.sep):
            continue
        jobs.append(path)
    ok = 0
    skipped = 0
    failed = 0
    workers = min(8, os.cpu_count() or 2)

    def work(path):
        try:
            with open(path, "rb") as handle:
                data = handle.read()
        except OSError as exc:
            return "fail", path, str(exc)
        if b"\0" in data[:8192]:
            return "skip", path, ""
        try:
            text = data.decode("utf-8")
        except UnicodeError:
            return "skip", path, ""
        if not should_space(text):
            return "skip", path, ""
        good, detail = _space_file(path, offside)
        if not good:
            return "fail", path, detail
        return "ok", path, ""

    with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as pool:
        futures = [pool.submit(work, path) for path in jobs]
        for future in concurrent.futures.as_completed(futures):
            status, path, detail = future.result()
            if status == "ok":
                ok += 1
            elif status == "fail":
                failed += 1
                sys.stderr.write("fail %s %s\n" % (path, detail))
            else:
                skipped += 1
    stamp = os.path.join(root, "tools", "spaced-extra.stamp")
    done = set()
    if os.path.isfile(stamp):
        with open(stamp, "r", encoding="utf-8") as handle:
            done = {line.strip() for line in handle if line.strip()}
    extra_ok = 0
    with open(stamp, "a", encoding="utf-8") as handle:
        for rel in EXTRA_REL:
            path = os.path.join(root, rel)
            if rel in done or not os.path.isfile(path):
                continue
            with open(path, "r", encoding="utf-8", errors="replace") as src:
                body = src.read()
            if "{" not in body:
                continue
            good, detail = _space_file(path, offside)
            if not good:
                failed += 1
                sys.stderr.write("fail %s %s\n" % (path, detail))
                continue
            handle.write(rel + "\n")
            extra_ok += 1
    sys.stderr.write("spaced %d, skipped %d, extra %d, failed %d\n" % (ok, skipped, extra_ok, failed))
    return 1 if failed else 0


def self_test():
    host = "program P;\nbegin\nend.\n"
    spaced = "program P:\n    X := 1\n"
    begin_colon = "procedure P:\n    begin:\n        X := 1\n"
    const = "const\n  A = 1;\n"
    commented = "// begin\nconst\n  A = 1;\n"
    unit_host = "unit U;\ninterface\ntype\n  T = class\n  end;\nimplementation\nend.\n"
    unit_spaced = "unit U\n\ninterface\n\nresourcestring\n    S = 'a'\n\nimplementation\n\nend.\n"
    inline_begin = (
        "unit U\n\ninterface\n\nimplementation\n\nprocedure P:\n"
        "    try:\n    except:\n        on E : Exception do begin Boom\nend.\n"
    )
    assert classify(host) == "host", classify(host)
    assert classify(spaced) == "spaced", classify(spaced)
    assert classify(begin_colon) == "spaced", classify(begin_colon)
    assert classify(const) == "copy", classify(const)
    assert classify(commented) == "copy", classify(commented)
    assert classify(unit_host) == "copy"
    assert classify(unit_spaced) == "spaced", classify(unit_spaced)
    assert classify(inline_begin) == "spaced", classify(inline_begin)
    wrapped = (
        "unit ImgList;\ninterface\n"
        "procedure DrawOverlay(ACanvas: TCanvas; ADrawingStyle:\n"
        "  TDrawingStyle);\n"
        "implementation\nbegin\nend.\n"
    )
    assert classify(wrapped) == "host", classify(wrapped)
    balanced = "procedure DrawOverlay ( ADrawingStyle : TDrawingStyle ) :\n    X := 1\n"
    assert classify(balanced) == "spaced", classify(balanced)
    import tempfile
    res_dir = tempfile.mkdtemp(prefix="offside-res-")
    res_file = os.path.join(res_dir, "cursors.res")
    with open(res_file, "wb") as handle:
        handle.write(b"res")
    _link_one(res_file)
    linked = shadow_of(res_file)
    assert os.path.islink(linked), linked
    assert os.path.realpath(linked) == os.path.realpath(res_file)
    os.remove(linked)
    os.remove(res_file)
    os.rmdir(res_dir)
    assert should_space(host)
    assert should_space(unit_host)
    assert not should_space(spaced)
    assert not should_space(const)
    compiler = find_fpc(os.path.join(os.path.dirname(os.path.realpath(__file__)), "fpc"))
    if compiler:
        found = _fpcres_dir(compiler)
        assert found and os.path.isfile(os.path.join(found, "fpcres")), found
    print("self-test ok")
    return 0


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "--self-test":
        raise SystemExit(self_test())
    if len(sys.argv) > 1 and sys.argv[1] == "--space-tree":
        target = sys.argv[2] if len(sys.argv) > 2 else lazarus_root(os.path.join(os.getcwd(), "tools", "fpc"))
        raise SystemExit(space_tree(target))
    wrapper = os.environ.get("OFFSIDE_WRAPPER") or os.path.join(
        os.path.dirname(os.path.realpath(__file__)), "fpc"
    )
    raise SystemExit(main(sys.argv[1:], wrapper))
