# tb958mo: the Modelica wrapper package of an IEEE/CIGRE DLL, generated from its `Model_Info`

`tb958mo.py` reads `Model_GetInfo()` of an IEEE/CIGRE DLL (CIGRE Technical Brochure 958, API V2) that exports the
OpenIPSL adapter, and writes the Modelica package that hosts it: the external object, the external functions, the
parameter record, a sampled block with one connector per port, and a smoke test. The hand-written packages
`OpenIPSL.Electrical.Controls.IEEE_CIGRE.SCRX9` and `.GFM` show what an application adds on top of such a package;
`OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated` holds the generator's output for the two libraries OpenIPSL ships.

Python 3.8 or newer, standard library only. BSD 3-Clause, as OpenIPSL.

## 1. Before the generator: a library with the adapter

The generator needs the model as a library that also exports the six adapter functions `<Name>_oipsl_create`,
`_free`, `_step`, `_sampleTime`, `_count` and `_status`. The adapter of 2026-12-18 and later also exports
`_getStates`, `_setStates` and `_createWithStates`, the state snapshot (section 4.4); the generator uses them when they
are there. Compile the model's C source together with
`OpenIPSL/Resources/C-Sources/IEEE_CIGRE/src/oipsl_cigre_adapter.c` and the definition `-DOIPSL_PREFIX=<Name>`; in the
CMake project of that folder this is one line, `oipsl_add_cigre_library(<Name> <source>.c)`. `<Name>` is the name of
the library file (`<Name>.dll`, `lib<Name>.so`, `lib<Name>.a`) and of the `Library` annotation. For a DLL that exists
only as a binary, a small bridge library that exports the adapter and forwards to the DLL serves the same purpose.
The README of `OpenIPSL/Resources/C-Sources/IEEE_CIGRE` describes the adapter and the build on each platform.

## 2. Usage

```
python tb958mo.py <library> --out <folder> [options]       write the package
python tb958mo.py <library> --check <package> [options]    compare a package on disk with what would be written
python tb958mo.py <library> --dump-info <file>             write Model_Info as JSON (- for the standard output)
```

1. `<library>`: the model library (`.dll` on Windows, `.so` on Linux, `.a` on macOS). The adapter prefix is read
   from the library's export names; `--prefix` overrides it, and is needed for a library that will only exist later.
2. `Model_GetInfo` is read with Python's `ctypes` in a child process of the script. The model is never run. The
   library must be loadable by the Python that runs the script: same operating system, same bitness.
3. For a library that this Python cannot load (a static archive of macOS, a library of another platform), run
   `--dump-info <file>` on a machine where a build of the same model loads, and pass the file as `--info-json <file>`
   together with the library. The platform and the adapter prefix are still read from the library file.
4. Output of `--out`: `<folder>/<Package>/` as a Modelica directory package (`--single-file` writes `<Package>.mo`):

| File | Content |
|---|---|
| `package.mo` | the documentation of the model: name, version, description, general information, dates and authors, modification history, interface version, base sample time, `EMT_RMS_Mode`, port, parameter and state counts, the entry points the library exports, the Model_Info fingerprint, the library name and adapter prefix, the single-instance question, and the list of what `Model_Info` cannot tell |
| `Instance.mo` | the `ExternalObject`: constructor (parameters, initial inputs, initial outputs, mode; with the state snapshot also the states to continue from) and destructor, both bound by a literal `Library` annotation |
| `Functions/step.mo`, `sampleTime.mo`, `count.mo` | the adapter's functions as external functions (one base sample, the fixed base sample time, the scalar counts) |
| `Functions/getStates.mo`, `stepStates.mo` | with the state snapshot: read the DLL states of an instance; one base sample followed by reading the states |
| `Parameters.mo` | one record parameter per DLL parameter in `ParametersInfo` order: `Real`, `Integer` or `String` from the data type, the DLL's default, `min` and `max` from the declared range when the default lies in it, the unit text, description, group and `FixedValue` |
| `<Block>.mo` | the sampled block: one `RealInput` or `RealOutput` per port (array connectors for widths above one), named from the port names made Modelica identifiers, with the port's description and unit; the parameter record; `u_start`, `y_start` and `simToolMode` as parameters; with the state snapshot `x_start` and `statesOutput` and the vector `x`; `Ts` read from the library; the count checks in `initial algorithm`; one DLL call per base sample in `when sample(0, Ts)`; outputs held between samples; a status assertion |
| `Examples/OpenLoop.mo` | the block with every input fed zero by a constant source for ten base samples |
| `Resources/Library/<platform>/` | with `--copy-library`: the library file and its import library (`.lib`) when one sits beside it; the package documentation then also lists the file's SHA-256 |

5. Options: `--package`, `--block`, `--within <parent>` (the package is written as a sub-package of an existing
   library; the library directory then defaults to that library's `Resources/Library`), `--library`,
   `--library-directory`, `--prefix`, `--mode emt|rms` (the default of `simToolMode`; otherwise from `EMT_RMS_Mode`,
   EMT when it says 0 or 3), `--units modelica|raw|none`, `--units-hidden`, `--no-limits`, `--no-states` (no state
   snapshot even if the library exports it), `--copy-library`
   (not with `--single-file`), `--single-file`, `--force`.

Examples, from the root of an OpenIPSL checkout on Windows:

```
python OpenIPSL/Resources/utils/tb958mo/tb958mo.py OpenIPSL/Resources/Library/win64/SCRX9.dll --out <folder> --copy-library
python OpenIPSL/Resources/utils/tb958mo/tb958mo.py OpenIPSL/Resources/Library/win64/SCRX9.dll --within OpenIPSL.Tests.Controls.IEEE_CIGRE.Generated --check OpenIPSL/Tests/Controls/IEEE_CIGRE/Generated/SCRX9
```

The first writes a package that is complete on its own (it needs only the Modelica Standard Library). The second
proves that the package committed to OpenIPSL is the generator's output for the shipped library.

## 3. Which library a package belongs to

1. A library is identified by its counts (scalar inputs, scalar outputs, parameters, double states) and by the
   fingerprint of its `Model_Info`, never by `ModelName` and `ModelVersion`. Two different models may carry the same
   name and version: the `GFM-GFL-IBR-PWM-Model` that OpenIPSL ships (12 inputs, 12 outputs, 41 parameters, 36 double
   states) and EPRI's `GFL_GFM_IBR_PWM_Model` of 2023 (13, 15, 26, 29) both say version 1.1.0.0.
2. The fingerprint is the SHA-256 of a canonical JSON text of `Model_Info`: the interface version, the ten text
   fields, the base sample time, the mode, every port (name, description, unit, data type, width), every parameter
   (name, group, description, unit, data type, `FixedValue`, default, minimum, maximum) and the three state counts.
   It does not depend on the platform, the compiler or the file, so the builds of one model for Windows, Linux and
   macOS have one fingerprint, and the generated text is the same from each of them. The one exception is a
   `char_T` or `int8_T` default or limit above 127 (4.2 item 2): C itself reads that byte differently where plain
   `char` is unsigned, so the fingerprint follows.
3. Every generated class is stamped with the generator's version and the fingerprint. There is no date in the
   stamp: generating twice gives the same files.
4. At initialization the generated block asserts the four counts against the library it is linked to, so a library
   of another model stops the simulation before the first step, with both sets of counts in the message.
5. `--check` regenerates in memory with the options given and compares with the package on disk. Exit code 0 when
   every file is the generator's output, 1 otherwise, with the list of files that differ. Give it the same options
   as the generation. A `Resources` folder is not text of the generator and is left out, except with
   `--copy-library`: then the copied library, and its import library, must be the files given.

## 4. What the generator reads from `Model_Info`, and what it cannot know

4.1 Read from `Model_Info`: `ModelName`, `ModelVersion`, `ModelDescription`, `GeneralInformation`, the creation and
modification fields, `DLLInterfaceVersion`, `FixedStepBaseSampleTime`, `EMT_RMS_Mode`, the input and output ports
(name, description, unit, data type, width), the parameters (name, group, description, unit, data type,
`FixedValue`, default, minimum, maximum), the state counts, and the entry points the library exports
(`Model_FirstCall` and `Model_Iterate` are optional; the adapter never calls them). From the library file: the
platform (PE, ELF or Mach-O header) and the adapter prefix.

4.2 Decided by rules, stated in the generated documentation:

1. Port and parameter names that are not Modelica identifiers are rewritten (`circuitControls_OUT.v_bridge[0]`
   becomes `circuitControls_OUT_v_bridge_0`); an output named like an input gets the suffix `_out`; keywords, the
   names the block uses itself and the predefined types, built-in functions and top-level libraries of Modelica
   (`Real`, `sample`, `zeros`, `Modelica` and the like) get a trailing underscore; a port named like the block, the
   package or the root library gets a number. The DLL's name stays in the description and in the port table.
   `--package` and `--block` must be plain identifiers that are none of those names, and `--block` none of the
   package's own classes; otherwise the tool stops with a message.
2. A port of integer or float type is a `Real` connector (the adapter rounds and saturates the value); a
   `c_string_T` port is refused. A `c_string_T` parameter is a `String` parameter whose value the adapter does not
   use (the DLL keeps its default). A `real32_T` default or limit is written with the shortest decimal text that
   gives the same `real32_T`. `char_T` and `int8_T` are C's plain `char` in the standard's header, so their values
   are read with the signedness the platform gives it (unsigned on ARM Linux, signed elsewhere), as the adapter
   converts them. A default that is not a finite number is refused, and so
   are a port of unknown type or of a width below one and a base sample time that is not finite and above zero.
3. `min` and `max` attributes are written only when the declared range is proper, finite and contains the default,
   and, for an integer parameter, has whole-number bounds;
   otherwise the range is quoted in the description (`--no-limits` drops them all).
4. Units: the DLL's unit text is in every description in square brackets, and by default (`--units modelica`) known
   spellings (`sec`, `Amps`, `kV`, `MW`, `Mvar`, `pu` as `1`, ...) become Modelica unit attributes on the connectors
   and record parameters (`--units raw` writes the text as given, `--units none` writes no attribute). With
   attributes, the DLL's vectors `u` and `y_k` declare one unit per element (an array modifier of the attribute,
   Modelica Language Specification 3.6 section 7.2.5; an element without a known unit gets `""`), so that a unit
   checker verifies every element against its connector: Dymola does. OpenModelica 1.27.1 gives an array the unit of
   its first element and warns on every element of another unit (its issue 13424). `--units-hidden` writes instead a
   block whose elements pass through the identity function `raw` (`Inline=false`), which that checker does not look
   through: no warning, same numbers, one trivial function call per element.
5. `simToolMode` defaults to 1 (EMT) unless `EMT_RMS_Mode` is 2; set it on the block or with `--mode rms` (the
   hand-written `SCRX9.SCRX9` passes 2).
6. The single-instance question: the standard has no `Model_Info` field for it. The documentation says how many
   states the model declares in the TB 958 state arrays (none means its state lives in the library's own memory),
   and quotes `GeneralInformation` when it mentions instances.

4.3 What `Model_Info` cannot tell, left to the user (listed in every generated package):

1. The initial inputs and outputs that `Model_Initialize` works from (`u_start`, `y_start`; zero by default).
   `SCRX9.SCRX9` derives them from the power flow and the exciter's initial equations; `GFM.GFM_GFL_IBR` seeds the
   power states from `P_0` and `Q_0`.
2. The conversion between the circuit's units and the DLL's (the block's connectors are in the DLL's units).
3. Which application signals feed which ports (the exciter's `ECOMP` feeds both `Ec` and `VT` of SCRX9), the
   parameter sets of a study, and the mode.
4. Whether more than one instance may live in one process.

4.4 State snapshot. When the library exports `<prefix>_oipsl_getStates` and `_createWithStates` and the model
declares states, the package gets:

1. a constructor argument `initialStates` bound to `createWithStates` (empty: exactly `create`);
2. the functions `getStates` (the double, then float, then int states, as `Real`) and `stepStates` (`step`, then
   `getStates`, in one algorithm, so that no tool can read the states before the step);
3. the block parameters `x_start` (empty by default) and `statesOutput` (`false` by default, `Evaluate=true`) and the
   discrete vector `x`, which holds the states after every call when `statesOutput` is `true`.

With the defaults the block calls `step` as without the snapshot. To continue a run: simulate once with
`statesOutput = true`, take `x` just before the DLL call at a restart time on the sample grid, and start a new run at
that time with `x_start` set to it (and the rest of the model in its state there). This continues the model only if
all of its state is in the TB 958 state arrays, as the standard asks; `Model_Info` cannot tell whether a model keeps
state elsewhere. The package documentation says which case applies (row "State snapshot").

The application model therefore stays the user's work. What the generator removes is the part that is otherwise
copied from `Model_Info` by hand: the external object, the functions, the record and a block with the right
counts, names, units, defaults and sample time, and the documentation of all of it.

## 5. Tools

The generated packages are checked and simulated with Dymola 2026x Refresh 1, OpenModelica 1.27.1 and Wolfram System
Modeler 15.0. How each tool finds the library, and what System Modeler asks before it calls an external function,
is in `OpenIPSL.Electrical.Controls.IEEE_CIGRE.README`. A Windows DLL needs its import library (`.lib`) beside it for
System Modeler, which links with MSVC.
