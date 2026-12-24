r"""tb958mo.py: write the Modelica wrapper package of an IEEE/CIGRE DLL (CIGRE TB 958, API V2) from the DLL's own
Model_Info, for the OpenIPSL adapter (OpenIPSL.Electrical.Controls.IEEE_CIGRE).

  python tb958mo.py <library> --out <folder> [options]       write the package
  python tb958mo.py <library> --check <package> [options]    compare a package on disk with what would be written
  python tb958mo.py <library> --dump-info <file>             write Model_Info as JSON (- for the standard output)

<library> is a TB 958 model library that also exports the OpenIPSL adapter (<prefix>_oipsl_create, _step, _free,
_sampleTime, _count, _status; and, since the adapter of 2026-12-18, _getStates, _setStates, _createWithStates): a DLL or shared object built from the model's source with the adapter, as
OpenIPSL/Resources/C-Sources/IEEE_CIGRE does, or a bridge library in front of a binary-only DLL. Model_GetInfo is
read with ctypes in a child process of this script (the library must be loadable by the Python that runs it: same
operating system and bitness), or from a JSON file written earlier with --dump-info on a machine where the library
loads (--info-json; the way for static archives and for libraries of another platform). The model is never run.
The adapter prefix is read from the library's export names (--prefix overrides).

Output: a Modelica package <out>/<Package>/ with
  package.mo, package.order   documentation of the model from Model_Info (name, version, description, dates, authors,
                              history, sample time, mode, counts, exports, the library, the single-instance
                              question, what Model_Info cannot tell)
  Instance.mo                 the external object (constructor: parameters, initial inputs and outputs, mode;
                              destructor), bound to the library with a literal Library annotation
  Functions/                  step, sampleTime, count (the adapter's API as external functions); getStates and
                              stepStates when the library exports the state snapshot (see below)
  Parameters.mo               one record parameter per DLL parameter: type, default, limits, unit and description
                              from ParametersInfo, in ParametersInfo order
  <Block>.mo                  the sampled block: one typed input and output connector per port (names, widths,
                              units and descriptions from Model_Info), the parameter record, the initial inputs and
                              outputs and the mode as parameters, the count checks at initialization, one DLL call
                              per base sample in when sample(0, Ts), outputs held between samples
  Examples/OpenLoop.mo        a smoke test: the block with constant inputs for a few samples
  Resources/Library/<platform>/  (--copy-library) the library file, and its import library when one sits beside it
--single-file writes the package as one <Package>.mo instead.

State snapshot: when the library exports <prefix>_oipsl_getStates and _createWithStates and the model declares
states, the constructor takes the states to continue from (createWithStates), Functions has getStates and stepStates,
and the block has the parameters x_start (empty: start from Model_Initialize) and statesOutput (true: the discrete
vector x holds the DLL states after every call). With their defaults the block is the block without them.
--no-states writes the package without the snapshot.

Every generated class is stamped with the generator's version and the Model_Info fingerprint: the SHA-256 of the
canonical JSON of Model_Info (names, types, widths, units, defaults, limits, counts, sample time). The fingerprint
and the generated text are the same on every platform (one exception: a char_T or int8_T value above 127, which C
reads differently where plain char is unsigned). A library is identified by its counts and its fingerprint,
never by ModelName and ModelVersion: two different models may carry the same name and version.

Standard library only, Python 3.8 or newer.
Luigi Vanfretti, ALSETLab, 2026. BSD 3-Clause License, as OpenIPSL.
"""
import argparse
import difflib
import hashlib
import json
import math
import os
import re
import shutil
import struct
import subprocess
import sys

VERSION = "0.5.0 (2026-12-18)"

# TB 958 data types (IEEE_Cigre_DLLInterface_types.h): code -> (C name, Modelica type for a parameter)
TYPES = {1: ("char_T", "Integer"), 2: ("int8_T", "Integer"), 3: ("uint8_T", "Integer"), 4: ("int16_T", "Integer"),
         5: ("uint16_T", "Integer"), 6: ("int32_T", "Integer"), 7: ("uint32_T", "Integer"), 8: ("real32_T", "Real"),
         9: ("real64_T", "Real"), 10: ("c_string_T", "String")}

# TB 958 Unit strings are free text. Known spellings are mapped to Modelica unit syntax (--units modelica, the
# default); "pu" becomes "1"; anything else gets no unit attribute. The TB 958 text always stays in the description.
UNIT_MAP = {"s": "s", "sec": "s", "second": "s", "seconds": "s", "ms": "ms", "A": "A", "Amps": "A", "amps": "A",
            "kA": "kA", "V": "V", "Volts": "V", "volts": "V", "kV": "kV", "W": "W", "kW": "kW", "MW": "MW",
            "VAr": "var", "var": "var", "Var": "var", "kvar": "kvar", "Mvar": "Mvar", "VA": "V.A", "MVA": "MV.A",
            "Hz": "Hz", "rad": "rad", "rad/s": "rad/s", "deg": "deg", "Ohm": "Ohm", "ohm": "Ohm", "H": "H", "F": "F",
            "pu": "1", "p.u.": "1", "pu/pu": "1", "1": "1"}

KEYWORDS = set("""algorithm and annotation block break class connect connector constant constrainedby der discrete
each else elseif elsewhen encapsulated end enumeration equation expandable extends external false final flow for
function if import impure in initial inner input loop model not operator or outer output package parameter partial
protected public pure record redeclare replaceable return stream then true type when while within""".split())
# predefined types, built-in functions and top-level libraries of Modelica: a component of the same name would hide
# them inside the generated classes
BUILTINS = set("""Real Integer Boolean String Clock ExternalObject StateSelect AssertionLevel Connections Modelica
ModelicaServices Complex abs sign sqrt div mod rem ceil floor integer sin cos tan asin acos atan atan2 sinh cosh tanh
exp log log10 delay cardinality homotopy semiLinear inStream actualStream spatialDistribution getInstanceName initial
terminal noEvent smooth sample pre edge change reinit assert terminate ndims size scalar vector matrix identity
diagonal zeros ones fill linspace min max sum product transpose outerProduct symmetric cross skew cat
promote""".split())
# the classes of the generated package
CLASSES = {"Instance", "Functions", "Parameters", "Examples"}
# names a port or a parameter cannot keep: those the block itself uses, the package's classes, and Modelica's own
RESERVED = {"u", "y_k", "Ts", "dll", "status", "par", "u_start", "y_start", "simToolMode", "parameterVector", "time",
            "nu", "ny", "np", "raw", "zero", "x", "x_start", "statesOutput", "nx"} | CLASSES | BUILTINS
IDENTIFIER = re.compile(r"^[A-Za-z_][A-Za-z0-9_]*$")
ADAPTER = ("_oipsl_create", "_oipsl_free", "_oipsl_step", "_oipsl_sampleTime", "_oipsl_count", "_oipsl_status")
CORE = {s[len("_oipsl_"):] for s in ADAPTER}
# the state snapshot of the adapter of 2026-12-18: what a package needs of it (setStates is for other hosts)
SNAPSHOT = {"getStates", "createWithStates"}
# entry points of the standard, in the order of IEEE_Cigre_DLLInterface.h (Model_FirstCall, Model_Iterate optional)
ENTRY_POINTS = ("Model_GetInfo", "Model_FirstCall", "Model_CheckParameters", "Model_Initialize", "Model_Outputs",
                "Model_Iterate", "Model_Terminate", "Model_PrintInfo")
INFO_TEXTS = ("ModelName", "ModelVersion", "ModelDescription", "GeneralInformation", "ModelCreated", "ModelCreator",
              "ModelLastModifiedDate", "ModelLastModifiedBy", "ModelModifiedComment", "ModelModifiedHistory")


class GenError(Exception):
    pass


def warn(msg):
    sys.stderr.write("tb958mo: warning: %s\n" % msg)


# ------------------------------------------------------------------ reading the library

def platform_of(path):
    """Modelica Resources/Library platform folder of a library file, from its PE or ELF header."""
    with open(path, "rb") as f:
        head = f.read(0x40)
        if head[:2] == b"MZ":
            off = struct.unpack_from("<I", head, 0x3C)[0]
            f.seek(off)
            sig = f.read(6)
            if sig[:4] != b"PE\0\0":
                raise GenError("%s: no PE header" % path)
            m = struct.unpack_from("<H", sig, 4)[0]
            return {0x8664: "win64", 0x14C: "win32", 0xAA64: "aarch64-windows"}.get(m, "pe-0x%x" % m)
        if head[:4] == b"\x7fELF":
            bits = 64 if head[4] == 2 else 32
            m = struct.unpack_from("<H", head, 18)[0]
            if m == 0x3E:
                return "linux64" if bits == 64 else "linux32"
            if m == 0xB7:
                return "aarch64-linux"
            return "elf-0x%x" % m
        if head[:4] in (b"\xcf\xfa\xed\xfe", b"\xca\xfe\xba\xbe") or head[:8] == b"!<arch>\n":
            return "arm64-darwin"
    raise GenError("%s: not a PE, ELF or Mach-O library" % path)


def adapter_prefix(path, given=None, mach_o=False):
    """The adapter prefix exported by the library (the <P> of <P>_oipsl_create), found in its symbol strings, and the
    set of adapter functions exported with it (the six of CORE, and the optional ones of the state snapshot).
    A Mach-O symbol carries one leading underscore that is not part of the C name (mach_o)."""
    data = open(path, "rb").read()
    found = {}
    for m in re.finditer(rb"([A-Za-z_][A-Za-z0-9_]*)_oipsl_(createWithStates|create|free|step|sampleTime|count|status"
                         rb"|getStates|setStates)\0", data):
        name = m.group(1).decode("ascii")
        if mach_o and name.startswith("_"):
            name = name[1:]
        if name:
            found.setdefault(name, set()).add(m.group(2).decode("ascii"))
    if given:
        missing = [s for s in ADAPTER if s[len("_oipsl_"):] not in found.get(given, set())]
        if missing:
            warn("%s does not export %s for prefix %s; the external functions will bind to nothing until the "
                 "adapter library exists" % (os.path.basename(path), ", ".join(given + s for s in missing), given))
        return given, found.get(given, set())
    complete = [p for p, s in found.items() if CORE <= s]
    if len(complete) == 1:
        return complete[0], found[complete[0]]
    if not found:
        raise GenError("%s exports no OpenIPSL adapter (<prefix>_oipsl_create ...): build the model with the adapter "
                       "of OpenIPSL (Resources/C-Sources/IEEE_CIGRE), or a bridge library, or give --prefix for a "
                       "library built later"
                       % os.path.basename(path))
    raise GenError("%s: adapter prefixes found: %s; choose one with --prefix"
                   % (os.path.basename(path), ", ".join("%s (%d of 6)" % (p, len(s & CORE)) for p, s in found.items())))


def shortest_real32(x):
    """The shortest decimal text that gives the same real32_T, as a float (0.1f is reported as 0.1)."""
    if x != x or x in (float("inf"), float("-inf")):
        return x
    want = struct.pack("<f", x)
    for digits in range(1, 10):
        y = float("%.*g" % (digits, x))
        if struct.pack("<f", y) == want:
            return y
    return x


def info_from_library(path):
    """Model_Info of a loadable TB 958 library as a dictionary, read with ctypes; the model is never run.

    The structures are those of IEEE_Cigre_DLLInterface.h (API V2; natural alignment, no packing pragma)."""
    import ctypes as C

    class Signal(C.Structure):
        _fields_ = [("Name", C.c_char_p), ("Description", C.c_char_p), ("Unit", C.c_char_p),
                    ("DataType", C.c_int), ("Width", C.c_int32)]

    # char_T and int8_T of IEEE_Cigre_DLLInterface_types.h are both C's plain char, whose signedness the platform
    # decides: unsigned on ARM Linux, signed on x86, on macOS and on Windows. The adapter converts them the same way.
    import platform
    arm_linux = sys.platform.startswith("linux") and platform.machine().lower().startswith(("aarch64", "arm"))
    plain_char = C.c_ubyte if arm_linux else C.c_byte

    class Value(C.Union):
        _fields_ = [("Char_Val", plain_char), ("Char_Ptr", C.c_char_p), ("Int8_Val", plain_char),
                    ("Uint8_Val", C.c_uint8), ("Int16_Val", C.c_int16), ("Uint16_Val", C.c_uint16),
                    ("Int32_Val", C.c_int32), ("Uint32_Val", C.c_uint32), ("Real32_Val", C.c_float),
                    ("Real64_Val", C.c_double)]

    class Parameter(C.Structure):
        _fields_ = [("Name", C.c_char_p), ("GroupName", C.c_char_p), ("Description", C.c_char_p),
                    ("Unit", C.c_char_p), ("DataType", C.c_int), ("FixedValue", C.c_int32),
                    ("DefaultValue", Value), ("MinValue", Value), ("MaxValue", Value)]

    class Info(C.Structure):
        _fields_ = ([("DLLInterfaceVersion", C.c_uint8 * 4)] + [(k, C.c_char_p) for k in INFO_TEXTS]
                    + [("FixedStepBaseSampleTime", C.c_double), ("EMT_RMS_Mode", C.c_uint8),
                       ("NumInputPorts", C.c_int32), ("InputPortsInfo", C.POINTER(Signal)),
                       ("NumOutputPorts", C.c_int32), ("OutputPortsInfo", C.POINTER(Signal)),
                       ("NumParameters", C.c_int32), ("ParametersInfo", C.POINTER(Parameter)),
                       ("NumIntStates", C.c_int32), ("NumFloatStates", C.c_int32), ("NumDoubleStates", C.c_int32)])

    field = {1: "Char_Val", 2: "Int8_Val", 3: "Uint8_Val", 4: "Int16_Val", 5: "Uint16_Val", 6: "Int32_Val",
             7: "Uint32_Val", 8: "Real32_Val", 9: "Real64_Val"}

    def text(b):
        return b.decode("latin-1") if b is not None else ""

    def value(u, dtype):
        if dtype == 8:
            return shortest_real32(u.Real32_Val)
        if dtype not in field:
            raise GenError("unknown TB 958 data type %d" % dtype)
        return getattr(u, field[dtype])

    def signals(ptr, count):
        if count < 0 or (count > 0 and not ptr):
            raise GenError("Model_Info gives %d ports%s" % (count, " and no port table" if count > 0 else ""))
        return [{"Name": text(ptr[k].Name), "Description": text(ptr[k].Description), "Unit": text(ptr[k].Unit),
                 "DataType": int(ptr[k].DataType), "Width": int(ptr[k].Width)} for k in range(count)]

    try:
        lib = C.CDLL(os.path.abspath(path))
    except OSError as e:
        raise GenError("%s cannot be loaded by this Python (%s, %d bit): %s. Run --dump-info with a Python of the "
                       "library's operating system and bitness and pass the file as --info-json"
                       % (path, sys.platform, 8 * struct.calcsize("P"), e))
    if not hasattr(lib, "Model_GetInfo"):
        raise GenError("%s does not export Model_GetInfo: not an IEEE/CIGRE DLL (TB 958)" % path)
    lib.Model_GetInfo.restype = C.POINTER(Info)
    lib.Model_GetInfo.argtypes = []
    ptr = lib.Model_GetInfo()
    if not ptr:
        raise GenError("Model_GetInfo of %s returned NULL" % path)
    i = ptr.contents
    info = {"DLLInterfaceVersion": [int(v) for v in i.DLLInterfaceVersion]}
    for k in INFO_TEXTS:
        info[k] = text(getattr(i, k))
    info["FixedStepBaseSampleTime"] = float(i.FixedStepBaseSampleTime)
    info["EMT_RMS_Mode"] = int(i.EMT_RMS_Mode)
    info["InputPortsInfo"] = signals(i.InputPortsInfo, i.NumInputPorts)
    info["OutputPortsInfo"] = signals(i.OutputPortsInfo, i.NumOutputPorts)
    params = []
    if i.NumParameters < 0 or (i.NumParameters > 0 and not i.ParametersInfo):
        raise GenError("Model_Info gives %d parameters%s"
                       % (i.NumParameters, " and no parameter table" if i.NumParameters > 0 else ""))
    for k in range(i.NumParameters):
        p = i.ParametersInfo[k]
        d = {"Name": text(p.Name), "GroupName": text(p.GroupName), "Description": text(p.Description),
             "Unit": text(p.Unit), "DataType": int(p.DataType), "FixedValue": int(p.FixedValue)}
        if d["DataType"] == 10:
            d["Default"], d["Min"], d["Max"] = text(p.DefaultValue.Char_Ptr), None, None
        else:
            d["Default"] = value(p.DefaultValue, d["DataType"])
            d["Min"] = value(p.MinValue, d["DataType"])
            d["Max"] = value(p.MaxValue, d["DataType"])
        params.append(d)
    info["ParametersInfo"] = params
    info["NumIntStates"] = int(i.NumIntStates)
    info["NumFloatStates"] = int(i.NumFloatStates)
    info["NumDoubleStates"] = int(i.NumDoubleStates)
    info["Exports"] = [e for e in ENTRY_POINTS if hasattr(lib, e)]
    return info


def info_json(info):
    return json.dumps(info, indent=1, ensure_ascii=True) + "\n"


def read_info(library, opts):
    """Model_Info as a dictionary: from --info-json, or from the library in a child process of this script, so that
    a library that crashes on load cannot take the generator with it."""
    if opts.info_json:
        return json.load(open(opts.info_json, encoding="utf-8-sig"))
    flags = ["-I"] if sys.flags.isolated else (["-E"] if sys.flags.ignore_environment else [])
    r = subprocess.run([sys.executable] + flags + [os.path.abspath(__file__), os.path.abspath(library),
                                                   "--dump-info", "-"], capture_output=True)
    if r.returncode != 0:
        msg = r.stderr.decode("latin-1").strip()
        if msg.startswith("tb958mo: error: "):
            raise GenError(msg[len("tb958mo: error: "):])
        raise GenError("reading Model_GetInfo of %s failed (exit code %d): %s" % (library, r.returncode, msg))
    return json.loads(r.stdout.decode("ascii"))


def fingerprint(info):
    """SHA-256 of the canonical JSON of Model_Info: the same for every platform's build of one model."""
    def number(x):
        return None if x is None else float(x)

    def signal(p):
        return [p["Name"], p.get("Description") or "", p.get("Unit") or "", int(p["DataType"]), int(p["Width"])]

    def parameter(p):
        string = int(p["DataType"]) == 10
        return [p["Name"], p.get("GroupName") or "", p.get("Description") or "", p.get("Unit") or "",
                int(p["DataType"]), int(p.get("FixedValue") or 0),
                (p.get("Default") or "") if string else number(p.get("Default")),
                None if string else number(p.get("Min")), None if string else number(p.get("Max"))]

    canon = {"DLLInterfaceVersion": [int(v) for v in info.get("DLLInterfaceVersion", [])],
             "Texts": [info.get(k) or "" for k in INFO_TEXTS],
             "FixedStepBaseSampleTime": float(info["FixedStepBaseSampleTime"]),
             "EMT_RMS_Mode": int(info.get("EMT_RMS_Mode") or 0),
             "InputPortsInfo": [signal(p) for p in info["InputPortsInfo"]],
             "OutputPortsInfo": [signal(p) for p in info["OutputPortsInfo"]],
             "ParametersInfo": [parameter(p) for p in info["ParametersInfo"]],
             "States": [int(info.get("NumIntStates") or 0), int(info.get("NumFloatStates") or 0),
                        int(info.get("NumDoubleStates") or 0)]}
    text = json.dumps(canon, sort_keys=True, separators=(",", ":"), ensure_ascii=True, allow_nan=True)
    return hashlib.sha256(text.encode("ascii")).hexdigest()


# ------------------------------------------------------------------ text helpers

def mstr(s):
    """Text inside a Modelica string literal."""
    s = (s or "").replace("\\", "\\\\").replace('"', '\\"')
    return " ".join(s.split())


def html(s):
    """Text inside the HTML of a Documentation annotation (which is itself a Modelica string)."""
    s = (s or "").replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
    return mstr(s)


def num(x):
    x = float(x)
    if x.is_integer() and abs(x) < 1e15:
        return "%d" % int(x)
    return repr(x)


def sanitize(name, used):
    n = re.sub(r"[^A-Za-z0-9_]", "_", name or "")
    n = re.sub(r"_+", "_", n).strip("_")
    if not n:
        n = "signal"
    if n[0].isdigit():
        n = "x" + n
    if n in KEYWORDS or n in RESERVED:
        n = n + "_"
    base, k = n, 1
    while n in used:
        k += 1
        n = "%s_%d" % (base, k)
    used.add(n)
    return n


def unit_attr(text, mode):
    if mode == "none" or not text:
        return None
    if mode == "raw":
        return mstr(text)
    return UNIT_MAP.get(text.strip())


def unit_tag(text):
    return " [%s]" % text.strip() if text and text.strip() else ""


# ------------------------------------------------------------------ the model as the generator sees it

class Port:
    def __init__(self, kind, p, used, mode):
        self.kind = kind
        self.dll = p["Name"]
        if p["DataType"] not in TYPES:
            raise GenError("port %s: unknown TB 958 data type %s" % (self.dll, p["DataType"]))
        if int(p["Width"]) < 1:
            raise GenError("port %s: width %s; the adapter needs a width of one or more" % (self.dll, p["Width"]))
        self.name = sanitize(p["Name"], used)
        self.desc = p.get("Description") or ""
        self.unit = p.get("Unit") or ""
        self.uattr = unit_attr(self.unit, mode) if p["DataType"] in (8, 9) else None
        self.type = p["DataType"]
        self.width = int(p["Width"])
        self.first = 0  # 1-based index in the scalar vector, set later


class Param:
    def __init__(self, p, used, mode, limits):
        self.dll = p["Name"]
        self.name = sanitize(p["Name"], used)
        self.desc = p.get("Description") or ""
        self.group = p.get("GroupName") or ""
        self.unit = p.get("Unit") or ""
        self.type = p["DataType"]
        if self.type not in TYPES:
            raise GenError("parameter %s: unknown TB 958 data type %s" % (self.dll, self.type))
        self.mtype = TYPES[self.type][1]
        self.uattr = unit_attr(self.unit, mode) if self.type in (8, 9) else None
        self.fixed = int(p.get("FixedValue") or 0)
        self.default = p.get("Default")
        if self.type != 10:
            try:
                finite = math.isfinite(float(self.default))
            except (TypeError, ValueError):
                finite = False
            if not finite:
                raise GenError("parameter %s: the default %r is not a finite number, so a Modelica parameter cannot "
                               "carry it" % (self.dll, self.default))
        self.lo = self.hi = None
        if limits and self.type != 10 and p.get("Min") is not None and p.get("Max") is not None:
            lo, hi, d = float(p["Min"]), float(p["Max"]), float(self.default)
            whole = self.mtype != "Integer" or (math.isfinite(lo) and math.isfinite(hi) and lo.is_integer() and hi.is_integer())
            if math.isfinite(lo) and math.isfinite(hi) and whole and lo < hi and lo <= d <= hi:
                self.lo, self.hi = lo, hi
            else:
                warn("parameter %s: Min %r, Max %r, Default %r are not written as limits" % (self.dll, lo, hi, d))
        self.min_text = p.get("Min")
        self.max_text = p.get("Max")


class Model:
    def __init__(self, info, library, opts):
        self.info = info
        self.library_file = os.path.abspath(library)
        self.library_sha = hashlib.sha256(open(library, "rb").read()).hexdigest()
        self.fingerprint = fingerprint(info)
        self.copy_library = bool(getattr(opts, "copy_library", False))
        self.platform = platform_of(library)
        self.prefix, self.adapter_exports = adapter_prefix(library, opts.prefix, self.platform.endswith("darwin"))
        stem = os.path.splitext(os.path.basename(library))[0]
        if stem.startswith("lib") and self.platform.startswith(("linux", "aarch64-linux", "arm64")):
            stem = stem[3:]
        self.library = opts.libname or stem
        self.name = info["ModelName"] or stem
        self.package = opts.package or sanitize(self.name, set())
        self.block = opts.block or sanitize(self.name, set())
        self.within = opts.within
        self.root = (self.within.split(".")[0] if self.within else self.package)
        self.full = (self.within + "." if self.within else "") + self.package
        self.libdir = opts.library_directory or "modelica://%s/Resources/Library" % self.root
        for what, value in (("--package", self.package), ("--block", self.block)):
            if not IDENTIFIER.match(value) or value in KEYWORDS or value in BUILTINS:
                raise GenError("%s %s: not a name a Modelica class can have here (a plain identifier that is neither "
                               "a keyword nor a predefined type, function or library of Modelica)" % (what, value))
        if self.block in CLASSES:
            raise GenError("--block %s: the generated package already has a class of that name (%s)"
                           % (self.block, ", ".join(sorted(CLASSES))))
        for part in (self.within.split(".") if self.within else []):
            if not IDENTIFIER.match(part) or part in KEYWORDS:
                raise GenError("--within %s: not a Modelica class name" % self.within)
        used = {self.root, self.package, self.block}
        self.inputs = [Port("input", p, used, opts.units) for p in info["InputPortsInfo"]]
        self.outputs = []
        for p in info["OutputPortsInfo"]:
            q = dict(p)
            if sanitize(p["Name"], set()) in {i.name for i in self.inputs}:
                q["Name"] = p["Name"] + "_out"
            self.outputs.append(Port("output", q, used, opts.units))
        for p in self.inputs + self.outputs:
            if p.type == 10:
                raise GenError("port %s is a c_string_T: the adapter cannot carry string ports" % p.dll)
        k = 1
        for p in self.inputs:
            p.first, k = k, k + p.width
        self.nu = k - 1
        k = 1
        for p in self.outputs:
            p.first, k = k, k + p.width
        self.ny = k - 1
        pused = set()
        self.params = [Param(p, pused, opts.units, not opts.no_limits) for p in info["ParametersInfo"]]
        self.np = len(self.params)
        self.Ts = float(info["FixedStepBaseSampleTime"])
        if not (math.isfinite(self.Ts) and self.Ts > 0):
            raise GenError("FixedStepBaseSampleTime is %r: the sampled block needs a finite sample time above zero"
                           % info["FixedStepBaseSampleTime"])
        self.mode = int(info.get("EMT_RMS_Mode") or 0)
        self.simToolMode = {1: 1, 2: 2, 3: 1}.get(self.mode, 1)
        if opts.mode:
            self.simToolMode = {"emt": 1, "rms": 2}[opts.mode]
        self.states = (int(info.get("NumIntStates") or 0), int(info.get("NumFloatStates") or 0),
                       int(info.get("NumDoubleStates") or 0))
        self.exports = info.get("Exports") or []
        self.nx = sum(self.states)
        if getattr(opts, "no_states", False):
            self.snapshot, self.snapshot_why = False, "no: written with --no-states"
        elif not SNAPSHOT <= self.adapter_exports:
            self.snapshot, self.snapshot_why = False, ("no: the library does not export %s_oipsl_getStates and "
                                                       "_createWithStates (an adapter older than 2026-12-18)" % self.prefix)
        elif self.nx == 0:
            self.snapshot, self.snapshot_why = False, "no: the model declares no states in the TB 958 state arrays"
        else:
            self.snapshot, self.snapshot_why = True, ("yes: <code>getStates</code>, and <code>createWithStates</code> "
                                                      "in the constructor; parameters <code>x_start</code> and "
                                                      "<code>statesOutput</code> of the block")
        self.units_mode = opts.units
        self.units_hidden = bool(getattr(opts, "units_hidden", False))

    def lib_annotation(self):
        return 'annotation (Library="%s", LibraryDirectory="%s")' % (self.library, self.libdir)

    def port_list(self, ports):
        return ", ".join("%s%s" % (p.dll, " (%s)" % p.unit if p.unit.strip() else "") for p in ports)

    def single_instance_note(self):
        gi = self.info.get("GeneralInformation") or ""
        text = ("The standard has no Model_Info field that says whether a DLL may be instantiated more than once in "
                "one process; the adapter creates one independent instance per <code>Instance</code> as long as the "
                "model keeps its state in the TB 958 state arrays of the instance. ")
        if sum(self.states) == 0:
            text += ("This model declares no state in those arrays (NumIntStates, NumFloatStates and NumDoubleStates "
                     "are 0), so whatever state it has lives in the library's own memory: use one instance per "
                     "simulation unless the model's documentation says otherwise. ")
        else:
            text += ("This model declares %d int, %d float and %d double states in those arrays. " % self.states)
        if re.search(r"single.instance|one instance", gi, re.I):
            text += "Its GeneralInformation text says: &quot;%s&quot;." % html(gi)
        else:
            text += "Its GeneralInformation text says nothing about instances."
        return text


# ------------------------------------------------------------------ the generated classes

def head(m, sub=None):
    w = m.full + ("." + sub if sub else "")
    return "within %s;\n" % w


def doc_generated(m):
    return ("<p>\nGenerated by <code>tb958mo.py</code> %s from <code>Model_GetInfo()</code> of the library "
            "<code>%s</code> (Model_Info fingerprint <code>%s</code>). Regenerate rather than edit.\n</p>"
            % (VERSION, html(m.library), m.fingerprint))


def gen_package(m):
    i = m.info
    rows = [("Model name", i.get("ModelName")), ("Model version", i.get("ModelVersion")),
            ("Description", i.get("ModelDescription")), ("General information", i.get("GeneralInformation")),
            ("Created", "%s by %s" % (i.get("ModelCreated") or "?", i.get("ModelCreator") or "?")),
            ("Last modified", "%s by %s" % (i.get("ModelLastModifiedDate") or "?", i.get("ModelLastModifiedBy") or "?")),
            ("Modification comment", i.get("ModelModifiedComment")), ("Modification history", i.get("ModelModifiedHistory")),
            ("DLL interface version", ".".join(str(v) for v in i.get("DLLInterfaceVersion", []))),
            ("Base sample time", "%s s (FixedStepBaseSampleTime)" % num(m.Ts)),
            ("EMT_RMS_Mode", "%d (%s)" % (m.mode, {0: "unspecified", 1: "EMT", 2: "RMS", 3: "EMT and RMS"}.get(m.mode, "?"))),
            ("Ports", "%d input ports (%d scalars), %d output ports (%d scalars)" % (len(m.inputs), m.nu, len(m.outputs), m.ny)),
            ("Parameters", str(m.np)), ("States", "%d int, %d float, %d double" % m.states),
            ("Entry points exported", ", ".join(m.exports) or "not read"),
            ("Model_Info fingerprint", "<code>%s</code>" % m.fingerprint),
            ("Library", "<code>%s</code>, adapter prefix <code>%s_oipsl_</code>" % (html(m.library), m.prefix)),
            ("State snapshot", m.snapshot_why)]
    if m.copy_library:
        rows.append(("Library file copied", "%s (%s), SHA-256 <code>%s</code>"
                     % (html(os.path.basename(m.library_file)), m.platform, m.library_sha)))
    verbatim = ("Model_Info fingerprint", "Library", "Library file copied", "State snapshot")
    table = "\n".join("<tr><td>%s</td><td>%s</td></tr>" % (html(a), b if a in verbatim else html(str(b or ""))) for a, b in rows)
    optional = [e for e in ("Model_FirstCall", "Model_Iterate") if e in m.exports]
    opt_note = ""
    if optional:
        opt_note = ("<p>\nThe library exports %s; the OpenIPSL adapter never calls them (both are optional in "
                    "the standard).\n</p>\n" % " and ".join("<code>%s</code>" % e for e in optional))
    uses = "" if m.within else ",\n    uses(Modelica(version=\"4.0.0\"))"
    return ("within %s;\n" % m.within if m.within else "") + (
        'package %s "%s %s (IEEE/CIGRE DLL %s) wrapped for the OpenIPSL adapter"\n'
        "  extends Modelica.Icons.Package;\n\n"
        '  annotation (Documentation(info="<html>\n'
        "<p>\nThe IEEE/CIGRE DLL model <strong>%s</strong> %s hosted in Modelica through the OpenIPSL adapter "
        "(<code>OpenIPSL.Electrical.Controls.IEEE_CIGRE</code>): <a href=\\\"modelica://%s.Instance\\\">Instance</a> holds one DLL instance, "
        "<a href=\\\"modelica://%s.Functions\\\">Functions</a> are the adapter's entry points, "
        "<a href=\\\"modelica://%s.Parameters\\\">Parameters</a> is the record of the DLL's parameters with its defaults, "
        "and <a href=\\\"modelica://%s.%s\\\">%s</a> is the sampled block with one connector per port. "
        "<a href=\\\"modelica://%s.Examples.OpenLoop\\\">Examples.OpenLoop</a> runs it with constant inputs.\n</p>\n"
        "<h4>Model_Info of the library</h4>\n"
        '<table cellspacing=\\"0\\" cellpadding=\\"2\\" border=\\"1\\">\n%s\n</table>\n%s'
        "<h4>Instances</h4>\n<p>\n%s\n</p>\n"
        "<h4>What Model_Info cannot tell (the user's part)</h4>\n<ol>\n"
        "<li>The initial inputs and outputs handed to <code>Model_Initialize</code> (<code>u_start</code>, "
        "<code>y_start</code> of the block): zero by default; a steady start needs the values of the operating point "
        "(for example from a power flow), as the hand-written OpenIPSL models derive them.</li>\n"
        "<li>The conversion between the units of the Modelica circuit and the DLL's units (the connectors carry the "
        "DLL's units as written in Model_Info).</li>\n"
        "<li>Which signals of the application feed which ports, and parameter sets of a study (make records that "
        "extend <code>Parameters</code>).</li>\n"
        "<li>The simulation-tool mode handed to the DLL (<code>simToolMode</code>: 1 EMT, 2 RMS; the default %d "
        "follows EMT_RMS_Mode = %d).</li>\n"
        "<li>Whether more than one instance may live in one process (above).</li>\n</ol>\n"
        "<h4>Which library this package belongs to</h4>\n<p>\n"
        "A library is identified by its counts (%d scalar inputs, %d scalar outputs, %d parameters, %d double states) "
        "and by the fingerprint of its Model_Info, not by its model name and version: two different models may carry "
        "the same name and version. The block checks the four counts at initialization; "
        "<code>tb958mo.py --check</code> compares a library's Model_Info with this package.\n</p>\n"
        "%s\n</html>\")%s);\nend %s;\n"
        % (m.package, mstr(m.name), mstr(i.get("ModelVersion")), mstr(i.get("ModelDescription")),
           html(m.name), html(i.get("ModelVersion")), m.full, m.full, m.full, m.full, m.block, m.block, m.full,
           table, opt_note, m.single_instance_note(), m.simToolMode, m.mode, m.nu, m.ny, m.np, m.states[2],
           doc_generated(m), uses, m.package))


def gen_instance(m):
    if m.snapshot:
        states_in = ('    input Real initialStates[:] = fill(0.0, 0) "DLL states to continue from (%d values: double, then '
                     'float, then int states, as Functions.getStates returns them), written after Model_Initialize; '
                     'empty (the default): start from Model_Initialize";\n' % m.nx)
        create = "createWithStates"
        states_in += ('    input Integer nParameters = size(parameters, 1) "Number of parameters, passed to C as int (leave the default)";\n'
                      '    input Integer nInputs = size(initialInputs, 1) "Number of initial inputs, passed to C as int (leave the default)";\n'
                      '    input Integer nOutputs = size(initialOutputs, 1) "Number of initial outputs, passed to C as int (leave the default)";\n')
        counts = ("parameters, nParameters, initialInputs, nInputs, initialOutputs, nOutputs, simToolMode, initialStates, "
                  "size(initialStates, 1)")
        states_args = ""
        states_doc = ("<p>\nIf <code>initialStates</code> is not empty, the adapter then writes it into the state arrays, "
                      "before the first <code>Model_Outputs</code>, so that the instance continues an earlier run instead "
                      "of starting from <code>Model_Initialize</code> (a state snapshot, see the block). A vector of "
                      "another length than the %d states makes the adapter refuse the instance: it returns NULL and "
                      "writes the reason to the standard error stream.\n</p>\n"
                      "<p>\nThe counts of the three fixed-size arrays are <code>Integer</code> inputs whose defaults are the "
                      "sizes of the arrays. The Modelica Language Specification 3.6, section 12.9.1.1, passes an "
                      "<code>Integer</code> to C as <code>int</code>, the type the adapter declares for them, while an "
                      "argument written as <code>size(&hellip;)</code> is passed as <code>size_t</code>. System Modeler "
                      "15.0 passes the <code>size(&hellip;)</code> of an array declared with a fixed size as "
                      "<code>int</code> instead; on Windows x64 the later of the nine arguments are 8-byte stack slots, "
                      "and a <code>size_t</code> count would read an undefined upper half. <code>Integer</code> counts "
                      "are <code>int</code> in every tool. The count of <code>initialStates</code>, declared "
                      "<code>[:]</code>, is passed as <code>size(initialStates, 1)</code>, which every tool passes as "
                      "<code>size_t</code>, the type the adapter declares for it: it is taken from the vector itself, so "
                      "that no call can pass another count.\n</p>\n"
                      % m.nx)
        title = ", optionally write the DLL states of an earlier run"
    else:
        states_in, create, states_args, states_doc, title = "", "create", "", "", ""
        counts = ("parameters, size(parameters, 1), initialInputs, size(initialInputs, 1), initialOutputs, "
                  "size(initialOutputs, 1), simToolMode")
    return head(m) + (
        'class Instance "Handle to one instance of the IEEE/CIGRE DLL model %s"\n'
        "  extends ExternalObject;\n\n"
        '  function constructor "Create one DLL instance: write parameters, initial inputs and initial outputs, run Model_CheckParameters and Model_Initialize%s"\n'
        '    input Real parameters[%d] "The %d DLL parameters in the order of ParametersInfo (see Parameters)";\n'
        '    input Real initialInputs[%d] "The %d scalar inputs at time zero in the DLL\'s order and units: %s";\n'
        '    input Real initialOutputs[%d] "The %d scalar outputs at time zero in the DLL\'s order and units: %s";\n'
        '    input Integer simToolMode "SimTool_EMT_RMS_Mode of the standard: 1 for EMT, 2 for RMS";\n'
        "%s"
        '    output Instance dll "Opaque handle; NULL when the DLL refuses the data, the reason is written to the standard error stream";\n'
        '    external "C" dll = %s_oipsl_%s(%s%s)\n'
        "      %s;\n"
        '    annotation (Documentation(info="<html>\n'
        "<p>\nCalls <code>%s_oipsl_%s</code> of the OpenIPSL adapter compiled into the library. The adapter allocates the "
        "instance and its signal blocks laid out from <code>Model_GetInfo()</code>, converts the parameters to the data "
        "types of <code>ParametersInfo</code>, writes the initial inputs and outputs, sets <code>SimTool_EMT_RMS_Mode</code> "
        "and calls <code>Model_CheckParameters</code> and <code>Model_Initialize</code> of the IEEE/CIGRE model.\n</p>\n%s"
        '</html>"));\n'
        "  end constructor;\n\n"
        '  function destructor "Release the DLL instance (Model_Terminate, then free)"\n'
        '    input Instance dll "DLL instance";\n'
        '    external "C" %s_oipsl_free(dll)\n'
        "      %s;\n"
        '    annotation (Documentation(info="<html>\n'
        "<p>\nCalls <code>%s_oipsl_free</code>, which runs <code>Model_Terminate</code> and frees every block the constructor "
        "allocated. A NULL handle is a no-op.\n</p>\n"
        '</html>"));\n'
        "  end destructor;\n\n"
        "  annotation (\n"
        "    Icon(graphics={\n"
        "        Rectangle(\n          extent={{-100,100},{100,-100}},\n          lineColor={28,108,200},\n"
        "          fillColor={255,255,255},\n          fillPattern=FillPattern.Solid),\n"
        "        Text(\n          extent={{-90,40},{90,-40}},\n          textColor={28,108,200},\n          textString=\"DLL\"),\n"
        "        Text(\n          extent={{-100,-50},{100,-90}},\n          textColor={0,0,0},\n          textString=\"%s\")}),\n"
        '    Documentation(info="<html>\n'
        "<p>\nExternal object holding one instance of the IEEE/CIGRE DLL model <strong>%s</strong> (version %s, "
        "DLL interface %s). Every external function of this package binds to the library <code>%s</code> in "
        "<code>%s/&lt;platform&gt;/</code> through <code>annotation(Library=&quot;%s&quot;, LibraryDirectory=&quot;%s&quot;)</code>.\n</p>\n"
        "<p>\nThe standard's own entry points (<code>Model_GetInfo</code>, <code>Model_Outputs</code>, ...) are never called "
        "from Modelica, because every IEEE/CIGRE DLL exports the same names; the library also exports the OpenIPSL adapter "
        "with the prefix <code>%s_oipsl_</code>, which drives the model through the standard API. %s\n</p>\n%s\n"
        '</html>"));\n'
        "end Instance;\n"
        % (mstr(m.name), title, m.np, m.np, m.nu, m.nu, mstr(m.port_list(m.inputs)), m.ny, m.ny,
           mstr(m.port_list(m.outputs)), states_in, m.prefix, create, counts, states_args, m.lib_annotation(), m.prefix, create,
           states_doc, m.prefix, m.lib_annotation(), m.prefix, mstr(m.library[:16]),
           html(m.name), html(m.info.get("ModelVersion")), ".".join(str(v) for v in m.info.get("DLLInterfaceVersion", [])),
           m.library, m.libdir.replace("modelica://", ""), m.library, m.libdir, m.prefix, m.single_instance_note(),
           doc_generated(m)))


def gen_functions(m):
    pkg = head(m) + (
        'package Functions "External functions of the %s DLL adapter"\n'
        "  extends Modelica.Icons.FunctionsPackage;\n\n"
        '  annotation (Documentation(info="<html>\n'
        "<p>\nThe %s external functions of the OpenIPSL adapter exported by the library <code>%s</code>: "
        "<code>step</code> advances one instance by one base sample and returns the step's status code, %s"
        "<code>sampleTime</code> returns the DLL's fixed base sample time, and <code>count</code> returns the scalar "
        "signal, parameter and state counts of the model.%s The instance itself is created and freed by "
        "<a href=\\\"modelica://%s.Instance\\\">Instance</a>.\n</p>\n"
        "<p>\nThe adapter never calls Modelica runtime functions (a Windows DLL cannot import symbols from its future "
        "host), so errors are reported as return codes and as messages on the standard error stream, and the calling "
        "block asserts on the code.\n</p>\n%s\n"
        '</html>"));\n'
        "end Functions;\n" % (mstr(m.name), "four" if m.snapshot else "three", m.library,
                               "<code>getStates</code> reads the DLL states of an instance (for a state snapshot), "
                               if m.snapshot else "",
                               " <code>stepStates</code> is a Modelica function of this package, not exported by the library: it calls "
                               "<code>step</code> and then <code>getStates</code>."
                               if m.snapshot else "", m.full, doc_generated(m)))
    step = head(m, "Functions") + (
        'impure function step "Advance the DLL instance by one base sample: write the inputs, call Model_Outputs once, read the outputs"\n'
        '  input Instance dll "DLL instance";\n'
        '  input Modelica.Units.SI.Time t "Simulation time handed to the DLL";\n'
        '  input Real u[:] "The %d scalar inputs in the DLL\'s order and units: %s";\n'
        '  input Integer ny "Number of scalar outputs to read (%d)";\n'
        '  output Real y[ny] "The %d scalar outputs in the DLL\'s order and units: %s";\n'
        '  output Integer status "0 ok, 1 message written to stderr, 2 error, -1 NULL instance, -2 size mismatch";\n'
        '  external "C" status = %s_oipsl_step(dll, t, u, size(u, 1), y, size(y, 1))\n'
        "    %s;\n"
        '  annotation (Documentation(info="<html>\n'
        "<p>\nOne call is one base sample of the IEEE/CIGRE model: the adapter copies <code>u</code> into the input block, sets "
        "the instance time to <code>t</code>, calls <code>Model_Outputs</code> exactly once and copies the output block into "
        "<code>y</code>. The function is <code>impure</code> because it changes the state of the instance; call it from a "
        "<code>when sample(0, Ts)</code> clause with <code>Ts = sampleTime()</code>, so that the DLL clock equals the "
        "simulation time, as <a href=\\\"modelica://%s.%s\\\">%s</a> does.\n</p>\n"
        "<p>\nThe sizes of <code>u</code> and <code>y</code> must equal the DLL's scalar input and output counts (%d and %d, see "
        "<code>count</code>); otherwise the adapter writes a message to the standard error stream and returns -2 without "
        "stepping the model.\n</p>\n"
        '</html>"));\n'
        "end step;\n" % (m.nu, mstr(m.port_list(m.inputs)), m.ny, m.ny, mstr(m.port_list(m.outputs)), m.prefix,
                         m.lib_annotation(), m.full, m.block, m.block, m.nu, m.ny))
    sample = head(m, "Functions") + (
        'function sampleTime "Fixed base sample time of the DLL (Model_Info.FixedStepBaseSampleTime)"\n'
        '  output Modelica.Units.SI.Time Ts "Base sample time of the DLL";\n'
        '  external "C" Ts = %s_oipsl_sampleTime()\n'
        "    %s;\n"
        '  annotation (Documentation(info="<html>\n'
        "<p>\nReturns <code>FixedStepBaseSampleTime</code> of the model information structure, %s s for the library this "
        "package was generated from. The value is a compile-time constant of the DLL, so it is read rather than declared: "
        "the block binds <code>final parameter Ts = Functions.sampleTime()</code> and samples the DLL with that period.\n</p>\n"
        '</html>"));\n'
        "end sampleTime;\n" % (m.prefix, m.lib_annotation(), num(m.Ts)))
    count = head(m, "Functions") + (
        'function count "Scalar counts of the DLL model: 0 inputs, 1 outputs, 2 parameters, 3 double states"\n'
        '  input Integer what "0 scalar inputs, 1 scalar outputs, 2 scalar parameters, 3 double states (the adapter header lists the other requests)";\n'
        '  output Integer n "Count, or -1 for an unknown selector";\n'
        '  external "C" n = %s_oipsl_count(what)\n'
        "    %s;\n"
        '  annotation (Documentation(info="<html>\n'
        "<p>\nReads the counts from <code>Model_GetInfo()</code>: %d scalar inputs, %d scalar outputs, %d parameters and "
        "%d double states for the library this package was generated from. The block asserts on these four counts "
        "in an <code>initial algorithm</code>, so that a library built from another model, or from another version of "
        "this one, is caught before the first step.\n</p>\n"
        '</html>"));\n'
        "end count;\n" % (m.prefix, m.lib_annotation(), m.nu, m.ny, m.np, m.states[2]))
    files = {"package.mo": pkg, "package.order": "step\nsampleTime\ncount\n", "step.mo": step,
             "sampleTime.mo": sample, "count.mo": count}
    if m.snapshot:
        files["package.order"] = "step\nstepStates\ngetStates\nsampleTime\ncount\n"
        files["getStates.mo"] = head(m, "Functions") + (
            'impure function getStates "Read the DLL states of an instance: the states its next step starts from"\n'
            '  input Instance dll "DLL instance";\n'
            '  input Integer n "Number of states to read (%d)";\n'
            '  output Real x[n] "The %d double, %d float and %d int states, as Real, in this order";\n'
            '  output Integer status "0 ok, -1 NULL instance, -2 size mismatch (x is then zero)";\n'
            '  external "C" status = %s_oipsl_getStates(dll, x, n)\n'
            "    %s;\n"
            '  annotation (Documentation(info="<html>\n'
            "<p>\nCopies the state arrays of the instance into <code>x</code>: the <code>NumDoubleStates</code> double "
            "states, then the <code>NumFloatStates</code> float states, then the <code>NumIntStates</code> int states "
            "(%d, %d and %d for the library this package was generated from). Called after "
            "<a href=\\\"modelica://%s.Functions.step\\\">step</a>, these are the states the next step starts from. "
            "Handed to the constructor of <a href=\\\"modelica://%s.Instance\\\">Instance</a> as "
            "<code>initialStates</code>, they make a new instance continue from here. The function is <code>impure</code> "
            "because its result depends on when it is called; it does not change the instance. The count is passed as the "
            "<code>Integer</code> input <code>n</code>, which the Modelica Language Specification 3.6, section 12.9.1.1, "
            "passes to C as <code>int</code>, the type the adapter declares for it.\n</p>\n"
            '</html>"));\n'
            "end getStates;\n" % (m.nx, m.states[2], m.states[1], m.states[0], m.prefix, m.lib_annotation(),
                                    m.states[2], m.states[1], m.states[0], m.full, m.full))
        files["stepStates.mo"] = head(m, "Functions") + (
            'impure function stepStates "Advance the DLL instance by one base sample, then read its states"\n'
            '  input Instance dll "DLL instance";\n'
            '  input Modelica.Units.SI.Time t "Simulation time handed to the DLL";\n'
            '  input Real u[:] "The %d scalar inputs in the DLL\'s order and units, as for step";\n'
            '  input Integer ny "Number of scalar outputs to read (%d)";\n'
            '  input Integer nx "Number of states to read after the step (%d, or 0 to read none)";\n'
            '  output Real y[ny] "The %d scalar outputs in the DLL\'s order and units, as for step";\n'
            '  output Integer status "Status of step; if it is 0 or 1 and reading the states fails, the status of getStates";\n'
            '  output Real x[nx] "States after the step: the states the next step starts from";\n'
            "protected\n"
            '  Integer statusStates "Status of getStates";\n'
            "algorithm\n"
            "  x := zeros(nx);\n"
            "  (y, status) := step(dll, t, u, ny);\n"
            "  if nx > 0 then\n"
            "    (x, statusStates) := getStates(dll, nx);\n"
            "    if statusStates <> 0 and (status == 0 or status == 1) then\n"
            "      status := statusStates;\n"
            "    end if;\n"
            "  end if;\n"
            '  annotation (Documentation(info="<html>\n'
            "<p>\n<a href=\\\"modelica://%s.Functions.step\\\">step</a>, then "
            "<a href=\\\"modelica://%s.Functions.getStates\\\">getStates</a>, in this order. Two function calls in one "
            "<code>when</code>-equation, one for the step and one for the states, would share no variable, so a tool could "
            "evaluate them in either order and record the states before the step; one algorithm fixes the order. With "
            "<code>nx = 0</code> it is <code>step</code>.\n</p>\n"
            '</html>"));\n'
            "end stepStates;\n" % (m.nu, m.ny, m.nx, m.ny, m.full, m.full))
    return files


def param_decl(p):
    attrs = []
    if p.lo is not None:
        attrs.append("min=%s" % num(p.lo))
        attrs.append("max=%s" % num(p.hi))
    if p.uattr:
        attrs.append('unit="%s"' % p.uattr)
    a = "(%s)" % ", ".join(attrs) if attrs else ""
    if p.mtype == "String":
        default = '"%s"' % mstr(p.default if isinstance(p.default, str) else "")
    elif p.mtype == "Integer":
        default = "%d" % int(round(float(p.default)))
    else:
        default = num(p.default)
    desc = p.desc + unit_tag(p.unit)
    extra = []
    if p.group:
        extra.append("group %s" % p.group)
    if p.fixed:
        extra.append("fixed at time zero")
    if p.mtype == "String":
        extra.append("a c_string_T parameter: the adapter hands the DLL its ParametersInfo default, this value is not used")
    if p.lo is None and p.type != 10 and p.min_text is not None:
        extra.append("declared range %s to %s not usable as limits" % (num(p.min_text), num(p.max_text)))
    if extra:
        desc += " (%s)" % "; ".join(extra)
    return '  parameter %s %s%s=%s "%s";\n' % (p.mtype, p.name, a, default, mstr(desc))


def gen_parameters(m):
    rows = "\n".join('<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>'
                     % (html(p.dll), html(p.desc), html(p.unit), TYPES[p.type][0],
                        html(str(p.default)) if p.type == 10 else num(p.default),
                        "" if p.type == 10 else num(p.min_text), "" if p.type == 10 else num(p.max_text),
                        "%d%s" % (p.fixed, "; group " + html(p.group) if p.group else "")) for p in m.params)
    renamed = [p for p in m.params if p.name != p.dll]
    rn = ""
    if renamed:
        rn = "<p>\nRenamed to valid Modelica identifiers: %s.\n</p>\n" % ", ".join(
            "<code>%s</code> for <code>%s</code>" % (p.name, html(p.dll)) for p in renamed)
    return head(m) + (
        'record Parameters "The %d parameters of %s in ParametersInfo order, in the DLL\'s own units, with the DLL\'s defaults"\n'
        "  extends Modelica.Icons.Record;\n%s"
        '  annotation (Documentation(info="<html>\n'
        "<p>\nOne record parameter per entry of <code>ParametersInfo</code>, with the DLL's default value, limits, unit and "
        "description, so that the record reads like the model's own parameter table. The block hands the record to the "
        "DLL as a vector in this order (an integer parameter is rounded by the adapter to the DLL's integer type; a "
        "<code>c_string_T</code> parameter keeps its DLL default). Extend this record for the parameter sets of a study.\n</p>\n"
        '<table cellspacing=\\"0\\" cellpadding=\\"2\\" border=\\"1\\">\n'
        "<tr><th>Name</th><th>Description</th><th>Unit</th><th>Type</th><th>Default</th><th>Min</th><th>Max</th><th>Fixed; group</th></tr>\n"
        "%s\n</table>\n%s%s\n"
        '</html>"));\n'
        "end Parameters;\n" % (m.np, mstr(m.name), "".join(param_decl(p) for p in m.params), rows, rn, doc_generated(m)))


def port_edges(n):
    """The y coordinates of n connectors spread over the edge of the icon, from 80 down to -80."""
    if n <= 1:
        return [0]
    return [int(round(80 - 160.0 * k / (n - 1))) for k in range(n)]


def port_half(n, largest):
    """Half the height of a connector on the icon: the usual size, smaller when n connectors would overlap."""
    e = port_edges(n)
    if len(e) < 2:
        return largest
    return max(2, min(largest, min(a - b for a, b in zip(e, e[1:])) // 2))


def connector_decl(p, y_edge, is_input, half):
    kind = "RealInput" if is_input else "RealOutput"
    dims = "[%d]" % p.width if p.width > 1 else ""
    attrs = ""
    if p.uattr:
        attrs = '(%sunit="%s")' % ("each " if p.width > 1 else "", p.uattr)
    desc = p.desc + unit_tag(p.unit)
    if p.type != 9:
        desc += " (DLL type %s%s)" % (TYPES[p.type][0], "; the adapter rounds and saturates the value" if is_input else "")
    if p.width > 1:
        desc += " (width %d)" % p.width
    if not is_input:
        desc += ", held between samples"
    if p.name != p.dll:
        desc += " (DLL name %s)" % p.dll
    if is_input:
        place = "Placement(transformation(extent={{%d,%d},{-100,%d}}))" % (-100 - 2 * half, y_edge - half, y_edge + half)
    else:
        place = "Placement(transformation(extent={{100,%d},{%d,%d}}))" % (y_edge - half, 100 + 2 * half, y_edge + half)
    return '  Modelica.Blocks.Interfaces.%s %s%s%s "%s"\n    annotation (%s);\n' % (kind, p.name, dims, attrs, mstr(desc), place)


def gen_block(m):
    hin, hout = port_half(len(m.inputs), 20), port_half(len(m.outputs), 10)
    ins = "".join(connector_decl(p, e, True, hin) for p, e in zip(m.inputs, port_edges(len(m.inputs))))
    outs = "".join(connector_decl(p, e, False, hout) for p, e in zip(m.outputs, port_edges(len(m.outputs))))
    # the scalar input vector in the DLL's order. With unit attributes (the default) the vectors u and y_k carry one
    # unit per element (an array modifier of the attribute, specification 3.6 section 7.2.5), so that a unit checker
    # verifies every element against its connector. With --units-hidden every element passes instead through the
    # identity function raw (not inlined), the workaround for OpenModelica 1.27.1, whose checker gives an array the
    # unit of its first element.
    typed = m.units_mode != "none" and m.units_hidden

    def unit_list(ports):
        if m.units_mode == "none" or m.units_hidden:
            return ""
        units = []
        for p in ports:
            units += [p.uattr or ""] * p.width
        if not any(units):
            return ""
        return "unit={%s}" % ", ".join('"%s"' % x for x in units)

    uunit = unit_list(m.inputs)
    yunit = unit_list(m.outputs)
    uunit = "(%s)" % uunit if uunit else ""
    yunit = ", " + yunit if yunit else ""

    def scalar(name):
        return "raw(%s)" % name if typed else name

    def vector(name, width):
        return "{raw(%s[i]) for i in 1:%d}" % (name, width) if typed else name

    if not m.inputs:
        uexpr = "zeros(0)"
    elif all(p.width == 1 for p in m.inputs):
        uexpr = "{%s}" % ", ".join(scalar(p.name) for p in m.inputs)
    else:
        parts, run = [], []
        for p in m.inputs:
            if p.width == 1:
                run.append(scalar(p.name))
            else:
                if run:
                    parts.append("{%s}" % ", ".join(run))
                    run = []
                parts.append(vector(p.name, p.width))
        if run:
            parts.append("{%s}" % ", ".join(run))
        uexpr = "cat(1, %s)" % ", ".join(parts) if len(parts) > 1 else parts[0]
    yeq = ""
    for p in m.outputs:
        if p.width == 1:
            yeq += "  %s = %s;\n" % (p.name, scalar("y_k[%d]" % p.first))
        elif typed:
            yeq += "  %s = {raw(y_k[i]) for i in %d:%d};\n" % (p.name, p.first, p.first + p.width - 1)
        else:
            yeq += "  %s = y_k[%d:%d];\n" % (p.name, p.first, p.first + p.width - 1)
    rawfn = ""
    if typed:
        rawfn = ('  function raw "Identity, not inlined: keeps a unit checker from relating a typed connector to the untyped DLL vector"\n'
                 '    input Real x "Value";\n'
                 '    output Real y "The same value";\n'
                 "  algorithm\n"
                 "    y := x;\n"
                 "    annotation (Inline=false);\n"
                 "  end raw;\n")
    pvec = "{%s}" % ", ".join(("0.0" if p.mtype == "String" else "par." + p.name) for p in m.params) if m.params else "zeros(0)"
    if m.snapshot:
        nstates = "Functions.count(3) + Functions.count(5) + Functions.count(4)"
        snap_params = ('  parameter Real x_start[:]=fill(0.0, 0) "DLL states to continue from (the %d values of x from an earlier '
                       'run, taken just before the DLL call at the start time); empty: start from Model_Initialize"\n'
                       '    annotation (Dialog(group="Initialization"));\n'
                       '  parameter Boolean statesOutput=false "= true to record the DLL states in x after every DLL call, '
                       'for a later x_start"\n'
                       '    annotation (Evaluate=true, Dialog(group="Initialization"));\n' % m.nx)
        snap_var = ('  discrete Real x[if statesOutput then %d else 0] "DLL states after the latest DLL call: the states the '
                    'next call starts from (double, then float, then int states; only with statesOutput = true)";\n' % m.nx)
        snap_ctor = ", x_start"
        snap_init = ('  assert(size(x_start, 1) == 0 or size(x_start, 1) == %s,\n'
                     '    "%s: x_start has " + String(size(x_start, 1)) + " values; the library %s has "\n'
                     '     + String(%s) + " states. Give all of them, or none to start from Model_Initialize.");\n'
                     "  if statesOutput then\n"
                     "    x := Functions.getStates(dll, size(x, 1));\n"
                     "  end if;\n" % (nstates, m.block, m.library, nstates))
        stepeq = ("  if statesOutput then\n"
                  "    when sample(0, Ts) then\n"
                  "      (y_k, status, x) = Functions.stepStates(dll, time, u, %d, size(x, 1));\n"
                  "    end when;\n"
                  "  else\n"
                  "    when sample(0, Ts) then\n"
                  "      (y_k, status) = Functions.step(dll, time, u, %d);\n"
                  "    end when;\n"
                  "  end if;\n" % (m.ny, m.ny))
        snap_doc = ("<h4>State snapshot: continuing an earlier run</h4>\n<ol>\n"
                    "<li>Simulate once with <code>statesOutput = true</code>: the vector <code>x</code> then holds, after "
                    "every DLL call, the %d states of the DLL (%d double, %d float and %d int states, as Real): the states "
                    "the next call starts from.</li>\n"
                    "<li>Choose a restart time t<sub>r</sub> on the DLL's sample grid (a multiple of <code>Ts</code>) and "
                    "take <code>x</code> just before the call at t<sub>r</sub>, that is its value at the last instant "
                    "before t<sub>r</sub> in the result file, and the state of the rest of the model at t<sub>r</sub>.</li>\n"
                    "<li>Start the new run at t<sub>r</sub> with <code>x_start</code> set to those values (and the rest of "
                    "the model's start values set to its state). The DLL is created as before (parameters, "
                    "<code>Model_CheckParameters</code>, <code>Model_Initialize</code> with <code>u_start</code> and "
                    "<code>y_start</code>); its states are then overwritten with <code>x_start</code>, and its first call "
                    "at t<sub>r</sub> continues the first run.</li>\n</ol>\n"
                    "<p>\nThis continues the model only if all of its state is in the TB 958 state arrays, as the standard "
                    "asks; a model that keeps state in its own memory (static variables) cannot be continued this way, and "
                    "<code>Model_Info</code> cannot tell. A result file in single precision gives a snapshot rounded to "
                    "about seven digits. An integer state is rounded to the nearest integer when it is written back.\n</p>\n"
                    % (m.nx, m.states[2], m.states[1], m.states[0]))
    else:
        snap_params = snap_var = snap_ctor = snap_init = snap_doc = ""
        stepeq = ("  when sample(0, Ts) then\n"
                  "    (y_k, status) = Functions.step(dll, time, u, %d);\n"
                  "  end when;\n" % m.ny)
    prow = "\n".join("<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%d</td></tr>"
                     % ("input" if p.kind == "input" else "output", p.name, html(p.dll), html(p.desc), html(p.unit), p.width)
                     for p in m.inputs + m.outputs)
    uattr_note = ("The connectors carry the DLL's units: the unit text of Model_Info is in every description in "
                  "square brackets, and the values are those the DLL reads and writes (no conversion).")
    if m.units_mode == "modelica":
        uattr_note += (" They also carry a Modelica <code>unit</code> attribute where the DLL's unit text has a known "
                       "spelling (<code>pu</code> is written as <code>1</code>).")
    elif m.units_mode == "raw":
        uattr_note += " They also carry the DLL's unit text as the Modelica <code>unit</code> attribute, unchecked."
    if typed:
        uattr_note += (" Every element enters and leaves the DLL's signal vectors <code>u</code> and <code>y_k</code> through "
                       "the identity function <code>raw</code> (not inlined, <code>--units-hidden</code>): the vectors mix "
                       "units, and a unit checker that gives an array one unit (OpenModelica 1.27.1) would otherwise warn "
                       "on every element of another unit; the function hides the connector's unit from it and costs one "
                       "trivial call per element.")
    elif m.units_mode != "none":
        uattr_note += (" The DLL's signal vectors <code>u</code> and <code>y_k</code> declare one unit per element (an array "
                       "modifier of the <code>unit</code> attribute, Modelica Language Specification 3.6 section 7.2.5), so "
                       "that a unit checker verifies every element against its connector. OpenModelica 1.27.1 gives an array "
                       "the unit of its first element and warns on every element of another unit; regenerate with "
                       "<code>--units-hidden</code> for a block that is silent there.")
    return head(m) + (
        'block %s "%s (%s %s): one DLL call per base sample of %s s, outputs held"\n'
        '  parameter Parameters par "DLL parameters (ParametersInfo order, DLL units)"\n'
        "    annotation (choicesAllMatching=true, Placement(transformation(extent={{-10,70},{10,90}})));\n"
        '  parameter Real u_start[%d]=zeros(%d) "Scalar inputs at time zero handed to Model_Initialize, DLL order and units: %s"\n'
        '    annotation (Dialog(group="Initialization"));\n'
        '  parameter Real y_start[%d]=zeros(%d) "Scalar outputs at time zero handed to Model_Initialize, DLL order and units: %s"\n'
        '    annotation (Dialog(group="Initialization"));\n'
        '  parameter Integer simToolMode=%d "SimTool_EMT_RMS_Mode handed to the DLL: 1 EMT, 2 RMS (Model_Info declares EMT_RMS_Mode = %d)"\n'
        '    annotation (Dialog(group="Initialization"));\n'
        "%s"
        '  final parameter Modelica.Units.SI.Time Ts=Functions.sampleTime() "Base sample time of the DLL, read from the library (%s s when generated)";\n'
        '  final parameter Real parameterVector[%d]=%s "The %d parameters in ParametersInfo order";\n'
        "%s%s"
        '  Real u[%d]%s "The %d scalar inputs handed to the DLL at the last call, in its order and units";\n'
        '  Integer status(start=0, fixed=true) "Return code of the last DLL step: 0 ok, 1 message, 2 error, -1 no instance, -2 size mismatch";\n'
        "%s"
        "protected\n"
        '  Instance dll=Instance(parameterVector, u_start, y_start, simToolMode%s) "One DLL instance";\n'
        '  discrete Real y_k[%d](start=y_start, each fixed=true%s) "Scalar outputs of the last DLL call, DLL order";\n'
        "%s"
        "initial algorithm\n"
        '  assert(Ts > 0, "%s: the library %s returned a non-positive base sample time.");\n'
        '  assert(Functions.count(0) == %d and Functions.count(1) == %d and Functions.count(2) == %d and Functions.count(3) == %d,\n'
        '    "%s: the library %s reports " + String(Functions.count(0)) + " inputs, " + String(Functions.count(1))\n'
        '     + " outputs, " + String(Functions.count(2)) + " parameters and " + String(Functions.count(3))\n'
        '     + " double states; this block was generated for %d, %d, %d and %d (%s %s).");\n'
        "%s"
        "equation\n"
        "  u = %s;\n"
        "%s"
        '  assert(status == 0 or status == 1, "%s: the DLL returned status " + String(status)\n'
        '     + " (2 error, -1 instance not created, -2 size mismatch); its message is on the standard error stream of the simulation.");\n'
        "%s"
        "  annotation (\n"
        "    Icon(coordinateSystem(preserveAspectRatio=false), graphics={\n"
        "        Rectangle(extent={{-100,100},{100,-100}}, lineColor={28,108,200}, fillColor={255,255,255}, fillPattern=FillPattern.Solid),\n"
        '        Text(extent={{-80,40},{80,-20}}, textColor={28,108,200}, textString="DLL"),\n'
        '        Text(extent={{-100,-40},{100,-80}}, textColor={0,0,0}, textString="%s"),\n'
        '        Text(extent={{-100,140},{100,100}}, textColor={0,0,255}, textString="%%name")}),\n'
        '    Documentation(info="<html>\n'
        "<p>\nThe IEEE/CIGRE DLL model <strong>%s</strong> %s as a sampled block. The inputs are handed to the DLL once per "
        "base sample in <code>when sample(0, Ts)</code> with the simulation time, <code>Ts</code> being read from the "
        "library, and the outputs are held between samples (zero-order hold), as in the host loop of the standard. Every "
        "sample is a time event, so every solver steps the DLL at the same instants; explicit Euler with the step "
        "<code>Ts</code> is the cheapest setting.\n</p>\n"
        "<h4>Ports</h4>\n<p>\n%s\n</p>\n"
        '<table cellspacing=\\"0\\" cellpadding=\\"2\\" border=\\"1\\">\n'
        "<tr><th>Kind</th><th>Connector</th><th>DLL name</th><th>Description</th><th>DLL unit</th><th>Width</th></tr>\n%s\n</table>\n"
        "<h4>Parameters and initialization</h4>\n"
        "<p>\n<code>par</code> is the record of the DLL's parameters (<a href=\\\"modelica://%s.Parameters\\\">Parameters</a>, "
        "defaults from <code>ParametersInfo</code>). <code>u_start</code> and <code>y_start</code> are the inputs and outputs "
        "at time zero that <code>Model_Initialize</code> works from (zero by default: the DLL starts from rest; a steady "
        "start needs the operating point's values, which Model_Info cannot tell). <code>simToolMode</code> is the mode "
        "handed to the DLL. The DLL's sample time and its input, output, parameter and double-state counts are read from "
        "the library at initialization and asserted against the counts this block was generated for.\n</p>\n%s"
        "<h4>Errors</h4>\n<p>\nA step status other than 0 or 1 stops the simulation; the DLL's own message "
        "(<code>LastErrorMessage</code>) is on the standard error stream, written by the adapter.\n</p>\n%s\n"
        '</html>"));\n'
        "end %s;\n"
        % (m.block, mstr(m.info.get("ModelDescription") or m.name), mstr(m.name), mstr(m.info.get("ModelVersion")), num(m.Ts),
           m.nu, m.nu, mstr(m.port_list(m.inputs)), m.ny, m.ny, mstr(m.port_list(m.outputs)), m.simToolMode, m.mode,
           snap_params, num(m.Ts), m.np, pvec, m.np, ins, outs, m.nu, uunit, m.nu, snap_var, snap_ctor, m.ny, yunit, rawfn,
           m.block, m.library, m.nu, m.ny, m.np, m.states[2], m.block, m.library, m.nu, m.ny, m.np, m.states[2],
           mstr(m.name), mstr(m.info.get("ModelVersion")), snap_init,
           uexpr, stepeq, m.block, yeq, mstr(m.library[:16]), html(m.name), html(m.info.get("ModelVersion")), uattr_note,
           prow, m.full, snap_doc, doc_generated(m), m.block))


def gen_examples(m):
    # one array of Constant sources, one connect per port (a modifier binding on an input connector is flagged by
    # System Modeler 15.0 as non-standard and a future error)
    # diagram: the sources at (-70, 0), the block in {{-20,-40},{60,40}} (0.4 of its icon), so that an input
    # connector whose centre is at (-100 - half, y) of the icon sits at (20 - 0.4 (100 + half), 0.4 y); every
    # connection gets its Line
    n = len(m.inputs)
    x = num(round(20 - 0.4 * (100 + port_half(n, 20)), 1))
    conns, k = [], 1
    for p, e in zip(m.inputs, port_edges(n)):
        y = num(round(0.4 * e, 1))
        if y == "0":
            line = "Line(points={{-59,0},{%s,0}}, color={0,0,127})" % x
        else:
            line = "Line(points={{-59,0},{-44,0},{-44,%s},{%s,%s}}, color={0,0,127})" % (y, x, y)
        if p.width > 1:
            conns.append("  connect(zero[%d:%d].y, dll.%s)\n    annotation (%s);\n" % (k, k + p.width - 1, p.name, line))
        else:
            conns.append("  connect(zero[%d].y, dll.%s)\n    annotation (%s);\n" % (k, p.name, line))
        k += p.width
    stop = num(10 * m.Ts)
    # a DLL without inputs gets no sources and no equation section
    sources = ('  Modelica.Blocks.Sources.Constant zero[%d](each k=0) "One zero per scalar input, DLL order"\n'
               "    annotation (Placement(transformation(extent={{-80,-10},{-60,10}})));\n" % m.nu) if m.nu else ""
    equations = "equation\n" + "".join(conns) if conns else ""
    pkg = head(m) + (
        'package Examples "Smoke test of the generated block"\n  extends Modelica.Icons.ExamplesPackage;\n'
        "end Examples;\n")
    ex = head(m, "Examples") + (
        'model OpenLoop "%s with every input at zero for ten base samples: loads, initializes and steps the DLL in any tool"\n'
        "  extends Modelica.Icons.Example;\n"
        '  %s dll "The DLL block"\n'
        "    annotation (Placement(transformation(extent={{-20,-40},{60,40}})));\n"
        "%s"
        "%s"
        "  annotation (\n"
        "    experiment(StopTime=%s, Interval=%s, Tolerance=1e-06),\n"
        '    Documentation(info="<html>\n'
        "<p>\nEvery input connector is fed zero by a constant source and the DLL steps ten times from its default parameters "
        "and zero initial values. Plot the outputs of <code>dll</code> and watch <code>dll.status</code>; a non-zero status "
        "message on the standard error stream comes from the DLL itself. The test proves that the library loads, "
        "that its counts match this package and that the adapter steps it; it says nothing about the model's "
        "behaviour on a circuit.\n</p>\n%s\n"
        '</html>"));\n'
        "end OpenLoop;\n" % (m.block, m.block, sources, equations, stop, num(m.Ts), doc_generated(m)))
    return {"package.mo": pkg, "package.order": "OpenLoop\n", "OpenLoop.mo": ex}


# ------------------------------------------------------------------ writing

def files_of(m):
    f = {"package.mo": gen_package(m), "package.order": "Instance\nFunctions\nParameters\n%s\nExamples\n" % m.block,
         "Instance.mo": gen_instance(m), "Parameters.mo": gen_parameters(m), m.block + ".mo": gen_block(m)}
    for k, v in gen_functions(m).items():
        f["Functions/" + k] = v
    for k, v in gen_examples(m).items():
        f["Examples/" + k] = v
    return f


def write_package(m, out, opts):
    folder = os.path.join(out, m.package)
    files = files_of(m)
    if opts.single_file:
        path = os.path.join(out, m.package + ".mo")
        if os.path.exists(path) and not opts.force:
            raise GenError("%s exists (--force overwrites)" % path)
        text = single_file(m, files)
        os.makedirs(out, exist_ok=True)
        open(path, "w", encoding="utf-8", newline="\n").write(text)
        return path, len(text.splitlines())
    if os.path.exists(folder):
        if not opts.force:
            raise GenError("%s exists (--force overwrites)" % folder)
        shutil.rmtree(folder)
    lines = 0
    for rel, text in files.items():
        p = os.path.join(folder, rel.replace("/", os.sep))
        os.makedirs(os.path.dirname(p), exist_ok=True)
        open(p, "w", encoding="utf-8", newline="\n").write(text)
        lines += len(text.splitlines())
    if opts.copy_library:
        dst = os.path.join(folder, "Resources", "Library", m.platform)
        os.makedirs(dst, exist_ok=True)
        shutil.copy2(m.library_file, dst)
        stem = os.path.splitext(m.library_file)[0]
        copied = False
        for ext in (".lib", ".dll.a"):
            if os.path.exists(stem + ext):
                shutil.copy2(stem + ext, dst)
                copied = True
        if m.platform.startswith("win") and not copied:
            warn("no import library (%s.lib) beside the DLL: tools that link with MSVC (System Modeler) need it next "
                 "to the DLL in Resources/Library/%s; OpenModelica and Dymola link the DLL without it"
                 % (os.path.basename(stem), m.platform))
    return folder, lines


def check_package(m, target, opts):
    """Compare the package on disk (a folder, or one .mo file with --single-file) with what would be written now.
    Returns the list of differences as text lines; empty when the package is the generator's output."""
    files = files_of(m)
    if opts.single_file:
        expected = {os.path.basename(target): single_file(m, files)}
        root = os.path.dirname(os.path.abspath(target))
        found = {os.path.basename(target)} if os.path.isfile(target) else set()
    else:
        expected, root, found = files, target, set()
        if not os.path.isdir(target):
            raise GenError("package folder not found: %s" % target)
        for folder, dirs, names in os.walk(target):
            rel = os.path.relpath(folder, target).replace(os.sep, "/")
            if rel == "Resources" or rel.startswith("Resources/"):
                continue
            for name in names:
                found.add(name if rel == "." else rel + "/" + name)
    out = []
    if opts.copy_library and not opts.single_file:
        # the text is compared below; the copied library must be the file given
        stem = os.path.splitext(m.library_file)[0]
        for src in [m.library_file] + [stem + ext for ext in (".lib", ".dll.a") if os.path.exists(stem + ext)]:
            rel = "Resources/Library/%s/%s" % (m.platform, os.path.basename(src))
            dst = os.path.join(target, rel.replace("/", os.sep))
            if not os.path.isfile(dst):
                out.append("missing on disk: %s" % rel)
            elif open(dst, "rb").read() != open(src, "rb").read():
                out.append("differs: %s (not the file given)" % rel)
    for rel in sorted(set(expected) - found):
        out.append("missing on disk: %s" % rel)
    for rel in sorted(found - set(expected)):
        out.append("not written by the generator: %s" % rel)
    for rel in sorted(set(expected) & found):
        with open(os.path.join(root, rel.replace("/", os.sep)), encoding="utf-8", newline="") as f:
            disk = f.read().replace("\r\n", "\n")
        if disk != expected[rel]:
            out.append("differs: %s" % rel)
            diff = difflib.unified_diff(disk.splitlines(), expected[rel].splitlines(), "on disk", "generated",
                                        lineterm="", n=0)
            out.extend("  " + ln[:200] for k, ln in enumerate(diff) if k < 40)
    return out


def single_file(m, files):
    """The package as one file: every class text nested, within clauses removed."""
    def body(text):
        return re.sub(r"^within[^\n]*\n", "", text, count=1)

    def indent(text, n):
        return "".join((" " * n + ln if ln.strip() else ln) for ln in text.splitlines(True))

    def nest(prefix, order_key):
        order = files[prefix + "package.order"].split()
        pkg = body(files[prefix + "package.mo"])
        # insert the nested classes before the closing annotation of the package
        inner = "".join("\n" + indent(body(files[prefix + name + ".mo"]), 2) for name in order
                        if (prefix + name + ".mo") in files)
        for name in order:
            if (prefix + name + "/package.mo") in files:
                inner += "\n" + indent(nest(prefix + name + "/", name), 2)
        k = pkg.find("\n  annotation (")
        if k < 0:
            k = pkg.rfind("\nend ")
        return pkg[:k] + inner + pkg[k:]

    text = nest("", m.package)
    return ("within %s;\n" % m.within if m.within else "") + text


# ------------------------------------------------------------------ main

def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("library", help="the TB 958 model library with the OpenIPSL adapter (.dll, .so, .a)")
    ap.add_argument("--out", help="folder that receives <Package>/ (or <Package>.mo)")
    ap.add_argument("--check", metavar="PACKAGE",
                    help="instead of writing: compare the package folder PACKAGE (or the file, with --single-file) "
                         "with what the same options would write now; exit code 1 on any difference")
    ap.add_argument("--dump-info", metavar="FILE",
                    help="instead of writing a package: write Model_Info of the library as JSON to FILE (- for the "
                         "standard output), for --info-json on another machine")
    ap.add_argument("--info-json", help="Model_Info as JSON written by --dump-info, instead of loading the library")
    ap.add_argument("--package", help="name of the generated package (default: the model name made an identifier)")
    ap.add_argument("--within", help="parent package the generated package is written into (within clause); "
                                     "the library directory then defaults to that library's Resources/Library")
    ap.add_argument("--block", help="name of the sampled block (default: the model name made an identifier)")
    ap.add_argument("--library", dest="libname", help="name in the Library annotation (default: the file's stem without lib)")
    ap.add_argument("--library-directory", help='LibraryDirectory annotation (default modelica://<root>/Resources/Library)')
    ap.add_argument("--prefix", help="adapter prefix (default: read from the library's exports)")
    ap.add_argument("--mode", choices=["emt", "rms"], help="simToolMode default (else from EMT_RMS_Mode; EMT when 0 or 3)")
    ap.add_argument("--units", choices=["modelica", "raw", "none"], default="modelica",
                    help="unit attributes on connectors and record parameters: known TB 958 spellings mapped to "
                         "Modelica syntax (default), the DLL's unit text as given, or none. The DLL's unit text is in "
                         "every description either way. With attributes the DLL's vectors u and y_k declare one unit "
                         "per element")
    ap.add_argument("--units-hidden", action="store_true",
                    help="with unit attributes: no unit per element on the vectors; every element passes instead "
                         "through a non-inlined identity function, so that OpenModelica 1.27.1's unit checker, which "
                         "gives an array the unit of its first element, does not warn")
    ap.add_argument("--no-limits", action="store_true", help="no min/max attributes on the record parameters")
    ap.add_argument("--no-states", action="store_true",
                    help="no state snapshot (x_start, statesOutput, getStates) even if the library exports it")
    ap.add_argument("--copy-library", action="store_true", help="copy the library (and its import library) into "
                                                                 "<Package>/Resources/Library/<platform>/")
    ap.add_argument("--single-file", action="store_true", help="write one <Package>.mo instead of a folder")
    ap.add_argument("--force", action="store_true", help="overwrite an existing output")
    ap.add_argument("--version", action="version", version="tb958mo " + VERSION)
    opts = ap.parse_args(argv)
    try:
        if not os.path.isfile(opts.library):
            raise GenError("library not found: %s" % opts.library)
        if sum(1 for o in (opts.out, opts.check, opts.dump_info) if o) != 1:
            raise GenError("give exactly one of --out <folder>, --check <package> and --dump-info <file>")
        if opts.copy_library and opts.single_file:
            raise GenError("--copy-library needs the folder form of the package: it cannot go with --single-file")
        if opts.dump_info:
            text = info_json(info_from_library(opts.library))
            if opts.dump_info == "-":
                sys.stdout.write(text)
            else:
                open(opts.dump_info, "w", encoding="ascii", newline="\n").write(text)
            return 0
        info = read_info(opts.library, opts)
        m = Model(info, opts.library, opts)
        if opts.check:
            diffs = check_package(m, opts.check, opts)
            for ln in diffs:
                print(ln)
            print("tb958mo: %s is %s the output of tb958mo %s for %s (Model_Info fingerprint %s)"
                  % (opts.check, "NOT" if diffs else "exactly", VERSION, os.path.basename(opts.library), m.fingerprint))
            return 1 if diffs else 0
        if opts.copy_library and opts.within:
            warn("--copy-library with --within: the library is copied under the generated package, not under %s" % m.root)
        path, lines = write_package(m, opts.out, opts)
        print("tb958mo: %s %s -> %s (%d lines; %d inputs, %d outputs, %d parameters, Ts = %s s, prefix %s_oipsl_, library %s)"
              % (m.name, info.get("ModelVersion"), path, lines, m.nu, m.ny, m.np, num(m.Ts), m.prefix, m.library))
        return 0
    except GenError as e:
        sys.stderr.write("tb958mo: error: %s\n" % e)
        return 1


if __name__ == "__main__":
    sys.exit(main())
