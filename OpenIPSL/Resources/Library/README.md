# Prebuilt external libraries of OpenIPSL

This folder is the `LibraryDirectory` of OpenIPSL's external functions
(`LibraryDirectory="modelica://OpenIPSL/Resources/Library"`, the default location of the Modelica
specification), with one sub-folder per platform: `win64` and `linux64` (MLS 3.6, section 12.9.4) and, on 64-bit
ARM, `aarch64-linux`, `aarch64-darwin` and `arm64-darwin`, the `<processor>-<os>` names that the tools search
there (FMI 3.0 uses the same tuples; on macOS System Modeler searches `aarch64-darwin`, OpenModelica
`arm64-darwin`, so both folders hold the same files).

It holds the IEEE/CIGRE DLL ("real code") model libraries used by `OpenIPSL.Electrical.Controls.IEEE_CIGRE`.
Each library is one model written according to the IEEE/CIGRE DLL Modeling Standard (API V2) plus the OpenIPSL
adapter, built from the sources in `../C-Sources/IEEE_CIGRE/` (see the README there for the sources, the
adapter interface and the licences). The Modelica wrappers call only adapter functions (`<Name>_oipsl_create`
or `_createWithStates`, `_step`, `_getStates`, `_free`, `_sampleTime`, `_count`; `_status` and `_setStates` are
exported for other hosts).

| File | Size (bytes) | SHA-256 |
|---|---|---|
| `win64/SCRX9.dll` | 159,232 | `64fdadfdb4f9ac5ef844a2b39e2ed54e6ff2c2bcda74e8b58b70d4b5f40ff84d` |
| `win64/SCRX9.lib` | 4,716 | `b269c8667a24ddb3c093f3349195f57f38d7ddc4f41084aef0b1683ec56949de` |
| `win64/GFM_GFL_IBR.dll` | 187,904 | `1211ab46825a533f17c8d8f51cd037b6a378111794c805be5d2109aea0e375ae` |
| `win64/GFM_GFL_IBR.lib` | 5,142 | `43db44b8c749a7a01e0cc8475f9d4fdcb11fae82b74b0d835252702d515a1dd3` |
| `linux64/libSCRX9.so` | 38,792 | `9be93fffd0a28e23eca573b2ee34215c91f0f657c042933bbad864708dc477b2` |
| `linux64/libGFM_GFL_IBR.so` | 49,824 | `c446039f9ee7b94d460c5855bff3aeb6e710adfb8e484eb3f3d56fed9723941a` |
| `aarch64-linux/libSCRX9.so` | 72,536 | `d0c41a5b5a4e007eb2281667e712afbf46083d56c20a73891a7bdec5005dd014` |
| `aarch64-linux/libGFM_GFL_IBR.so` | 75,368 | `fdb8a937f6f30930b81f53fe0c6fd3efd5006a94073b5c4559ef8b433689f98d` |
| `aarch64-darwin/libSCRX9.a` | 27,048 | `3340cf358319f6540d4efbe46f76a740471c2a35b6efcd3895738037697e3941` |
| `aarch64-darwin/libGFM_GFL_IBR.a` | 39,504 | `e0953947c23eff523c1adefee0b6c4a049243d1db0cb632f9d5648dec228809f` |
| `arm64-darwin/libSCRX9.a` | 27,048 | `3340cf358319f6540d4efbe46f76a740471c2a35b6efcd3895738037697e3941` |
| `arm64-darwin/libGFM_GFL_IBR.a` | 39,504 | `e0953947c23eff523c1adefee0b6c4a049243d1db0cb632f9d5648dec228809f` |

## Provenance (all twelve files built on 2026-12-24)

`win64` (MSVC):

- Machine: Windows 11 Pro 10.0.26300, x64.
- Tool chain: Visual Studio Community 2026 18.13.1, MSVC `cl` 19.52.37032 for x64, `link` 14.52.37032.0, Windows
  SDK 10.0.26100.0; CMake 4.3.1-msvc1 and Ninja 1.13.2 as bundled with Visual Studio. (The files of 2026-10-28
  were built with 18.11.2, `cl` 19.51.36260; that tool set is no longer installed, so the new files also differ
  outside the adapter.)
- Compile: `/O2 /Ob2 /DNDEBUG -std:c11 -MT /W4 /utf-8 /Brepro -DOIPSL_PREFIX=<Name>`; link: `/dll /machine:x64
  /INCREMENTAL:NO /Brepro`. Static C runtime (`/MT`): each DLL depends on `KERNEL32.dll` only (`dumpbin
  /dependents`), no Visual C++ redistributable is needed. PE32+ x64 (`8664 machine`). `/Brepro` replaces the time
  stamps of the PE file by a hash of its content, so the build is reproducible with the same tool chain: a
  second build folder gave bit-identical DLLs and import libraries. A different tool chain gives different files
  from the same sources: the DLLs built on 2026-10-25 with Visual Studio 18.10.4 (same `cl` 19.51.36260) and a
  rebuild of the same sources with 18.11.2 had an identical code section and differed in 120 bytes each, the
  `KERNEL32` import hints taken from the SDK's `kernel32.lib` and the `/Brepro` hash and time stamps derived from
  them; the import libraries were identical.
- Exports (`dumpbin /exports`, 15 names each): `Model_CheckParameters`, `Model_GetInfo`, `Model_Initialize`,
  `Model_Outputs`, `Model_PrintInfo`, `Model_Terminate` and `<Name>_oipsl_count`, `_create`, `_createWithStates`,
  `_free`, `_getStates`, `_sampleTime`, `_setStates`, `_status`, `_step`. `<Name>.lib` is the import library of
  `<Name>.dll` (same 15 names).

`linux64` (gcc):

- Machine: Ubuntu 26.04.1 LTS under WSL2 (kernel 6.18.33.2-microsoft-standard-WSL2), x86-64.
- Tool chain: gcc (Ubuntu 15.2.0-16ubuntu1) 15.2.0, GNU ld 2.46, glibc 2.43 (Ubuntu GLIBC 2.43-2ubuntu2.7),
  CMake 4.2.3, GNU Make 4.4.1.
- Compile: `-O3 -DNDEBUG -std=c11 -fPIC -fvisibility=hidden -Wall -Wextra -ffp-contract=off
  -DOIPSL_PREFIX=<Name>` (gcc in ISO C mode does not contract anyway); link:
  `-shared -Wl,-Bsymbolic -Wl,-soname,lib<Name>.so -lm`. `-Bsymbolic` (dynamic section `FLAGS SYMBOLIC`, no
  `JUMP_SLOT` relocation against a `Model_*` name) makes the adapter call the `Model_*` functions of its own
  library; without it, a program that loads two of these libraries had the second library's adapter drive the
  first library's model (ELF symbol interposition; found by the review of 2026-10-25, fixed the same day).
- ELF64 x86-64 shared objects; `NEEDED libc.so.6` (and `libm.so.6` for GFM_GFL_IBR); highest symbol version
  required: `GLIBC_2.4` (`objdump -T`), so they should load on any x86-64 Linux with glibc 2.4 or newer (only
  Ubuntu 26.04 was tried). Exports (`nm -D --defined-only`): the same 15 names as on Windows. The build is
  reproducible: a second build tree gave bit-identical files.

`aarch64-linux` (gcc, 64-bit ARM):

- Machine: Raspberry Pi 400 (Cortex-A72), 64-bit Raspberry Pi OS (Debian 13 trixie), kernel 6.18.50, aarch64.
- Tool chain: gcc (Debian 14.2.0-19) 14.2.0, GNU ld 2.44, glibc 2.41, CMake 3.31.6, GNU Make 4.4.1.
- Compile and link: as `linux64` (the same `build_linux64.sh` and CMake project, which installs into
  `aarch64-linux` on 64-bit ARM), plus `-ffp-contract=off` for every gcc and clang build.
- ELF64 aarch64 shared objects with `FLAGS SYMBOLIC`; `NEEDED libc.so.6` (and `libm.so.6` for GFM_GFL_IBR);
  highest symbol version required: `GLIBC_2.17`, the first glibc for aarch64, so they should load on any
  64-bit ARM Linux with glibc. Exports: the same 15 names. A second build tree gave bit-identical files.

`aarch64-darwin` and `arm64-darwin` (Apple clang, macOS on Apple Silicon; the two folders hold the same two files):

- Machine: Mac mini, Apple M2 Pro, macOS 27.3 (build 26C62), arm64.
- Tool chain: Xcode 27.3 (27C47), Apple clang 21.0.0 (clang-2100.5.3.3), macOS SDK 27.3, ld-27200, `ar` and
  `ranlib` of Xcode, CMake 4.4.5 (Unix Makefiles).
- Compile: `-O3 -DNDEBUG -std=c11 -arch arm64 -mmacosx-version-min=11.0 -fPIC -fvisibility=hidden -Wall -Wextra
  -ffp-contract=off -DOIPSL_PREFIX=<Name> -DModel_GetInfo=<Name>_Model_GetInfo` (and the same for the other seven
  entry points); archive: `ar qc`, then `ranlib -D -no_warning_for_no_symbols -c` (zero time stamps), installed with
  `install(FILES)` so that CMake does not run `ranlib` again on the installed copy.
- Static archives (`lipo -info`: arm64), two members each (`<Name>.c.o`, `oipsl_cigre_adapter.c.o`), `LC_BUILD_VERSION`
  minos 11.0, sdk 27.3. Defined globals (`nm -gU`, 15 each): `<Name>_Model_CheckParameters`, `_GetInfo`,
  `_Initialize`, `_Outputs`, `_PrintInfo`, `_Terminate` and `<Name>_oipsl_count`, `_create`, `_createWithStates`,
  `_free`, `_getStates`, `_sampleTime`, `_setStates`, `_status`, `_step`; undefined: functions of the C library (`libSystem`) only. Why archives and not
  dylibs: `../C-Sources/IEEE_CIGRE/README.md`, section "Building". A second build folder gave bit-identical
  archives.

`ctest` ran seven tests against these libraries on each of the three Windows and Linux machines (2026-12-24), all
passed: `adapter_test_SCRX9` (77 checks), `adapter_test_GFM_GFL_IBR` (82), `layout_test_SCRX9` (27),
`layout_test_GFM_GFL_IBR` (76), `two_libraries_test` linked in both orders (14 each) and `states_test` (21); on
the Mac nine, the same plus `two_archives_test` in both orders (14 each). The sources also build and pass the six
tests of then with OpenModelica's MinGW-w64 gcc 16.1.0 (not shipped; checked with the sources of 2026-10-25).

Rebuilt on 2026-12-24, with the same tool chains, because `createWithStates` takes its count of states as `size_t`
(the wrappers pass `size(initialStates, 1)`); nothing else changed, and on each machine two build folders gave
bit-identical files. Rebuilt on 2026-12-19 because the adapter gained three functions for state snapshots (`getStates`, `setStates`,
`createWithStates`; see `../C-Sources/IEEE_CIGRE/README.md`). The model code and the six earlier adapter functions
are unchanged. On each of the four machines, a C program linked once against the libraries of 2026-10-28 (win64,
linux64) and 2026-11-01 (ARM) and once against the new ones, stepping both with identical inputs, gave identical
outputs, every bit at every step: SCRX9 1201 steps; GFM_GFL_IBR 100 001 steps in PLL and in droop mode. (Before
that, rebuilt on 2026-10-28 because the adapter set `LastErrorMessage` and `LastGeneralMessage` to an empty string instead of
NULL before each call of the model.)

## Rebuilding

The binaries here are not meant to stay as they are. Real-code models are often distributed only as compiled
DLLs: a single platform, sometimes 32-bit only, sometimes linked against the Visual Studio debug runtime, which
may not be redistributed, and without a way to rebuild them when the tools change. OpenIPSL ships instead the
sources, the build project and the tests, uses only freely available tools (Visual Studio Community or any CMake
with MSVC, MinGW-w64, gcc or Apple clang), and links the C runtime statically on Windows, so the libraries need no Visual
Studio on the user's machine. Whenever Visual Studio, the Windows SDK, gcc or CMake are updated, the libraries
can be rebuilt and re-shipped with the most recent tool chain (run the tests, update the tables), instead of
remaining stale binaries that only their original build machine could reproduce.

From `../C-Sources/IEEE_CIGRE/` (CMake 3.20 or newer; build outside Dropbox/OneDrive-synchronised folders):

- Windows (Visual Studio 2022 or later with the C++ workload and its component "C++ CMake tools for Windows"):
  `build_win64.bat [build folder]`, i.e. `"C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvarsall.bat" x64`, then
  `cmake -S . -B <build> -G Ninja -DCMAKE_BUILD_TYPE=Release`, `cmake --build <build> --config Release`,
  `ctest --test-dir <build> -C Release --output-on-failure`, `cmake --install <build> --config Release`.
- WSL Ubuntu 26.04: `wsl.exe -d Ubuntu-26.04 -- sh /mnt/<drive>/<checkout>/OpenIPSL/Resources/C-Sources/IEEE_CIGRE/build_linux64.sh`,
  i.e. `cmake -S . -B /tmp/cigre_build_linux64 -DCMAKE_BUILD_TYPE=Release`, `cmake --build /tmp/cigre_build_linux64`,
  `ctest --test-dir /tmp/cigre_build_linux64 --output-on-failure`, `cmake --install /tmp/cigre_build_linux64`.
- Linux on 64-bit ARM (the shipped `aarch64-linux` files: Raspberry Pi 400, 64-bit Raspberry Pi OS): the same
  `sh build_linux64.sh`; CMake installs into `aarch64-linux`.
- macOS on Apple Silicon (Xcode command line tools and CMake): `cmake -S . -B /tmp/cigre_build_macos
  -DCMAKE_BUILD_TYPE=Release`, `cmake --build /tmp/cigre_build_macos`, `ctest --test-dir /tmp/cigre_build_macos
  --output-on-failure`, `cmake --install /tmp/cigre_build_macos`; the archives go into `aarch64-darwin` and
  `arm64-darwin`.
- Any build outside the CMake project with gcc or clang must add `-ffp-contract=off` (see
  `../C-Sources/IEEE_CIGRE/README.md`): with fused multiply-add the GFM/GFL inverter follows a different
  trajectory on ARM.

`cmake --install` writes into this folder. A CI job that runs the same steps on `ubuntu-latest` and
`windows-latest` and uploads the result as an artifact is proposed separately; it would not replace the files
here. After a rebuild, update the table above and the one in `../C-Sources/IEEE_CIGRE/README.md`.

## How the Modelica tools find these libraries

Measured on Windows 11 on 2026-10-25 with a test library of the same form (import library + DLL in `win64`,
`annotation(Library="<Name>", LibraryDirectory="modelica://.../Resources/Library")`); the verification of the
IEEE/CIGRE models themselves in the three tools is recorded separately.

- Dymola 2026x Refresh 1 (compiles with MSVC): links `win64/<Name>.lib`. Because only a `win64` library exists,
  Dymola switches to a 64-bit simulator by itself ("Some 32-bit libraries are missing ... automatically
  switching to 64-bit mode"). It delay-loads `<Name>.dll`: the DLL's absolute path is compiled into `dsmodel.c`
  and the DLL is loaded from this folder before the first model evaluation. Nothing is copied, PATH is not
  changed, and `dymosim.exe` also runs outside Dymola. A missing DLL shows up at translation as "Process Setting
  up default experiment stopped without any error indication"; run-time errors of the Modelica model
  (assertions) are in `dslog.txt`, the library's messages on the standard error stream are not (see below).
- OpenModelica 1.27.1 (MinGW-w64 ucrt64 tool chain): `Library="<Name>"` becomes `-l<Name>` and
  `LibraryDirectory` becomes `-L<dir>/mingw64 -L<dir>/ucrt64 -L<dir>/win64 -L<dir>`; MinGW ld links the MSVC
  import library `<Name>.lib`. At run time the generated `<Model>.bat` puts the same folders first on PATH, so
  `simulate()` and OMEdit find `<Name>.dll` here; nothing is copied. An executable started by hand needs
  `Resources\Library\win64` on PATH (otherwise it exits with 0xC0000135, DLL not found). omc warns "Could not
  find library <Name>" at translation only if `<Name>.dll` is missing. A `ModelicaFormatError` raised inside an
  external object's constructor ends the simulation with 0xC0000005 and no message, which is why the adapter
  reports through status codes and the standard error stream instead.
- Wolfram System Modeler 15.0 (compiles with MSVC, `/MT`): links `<Name>.lib` with
  `/LIBPATH:<package>\Resources\Library\win64` (or `Resources\Library` itself when there is no platform
  folder); a DLL without `<Name>.lib` does not link (LNK1181). Only when `<Name>.dll` is in that folder does
  System Modeler record it in the `.sim` file and put the folder on the simulation executable's PATH; nothing is
  copied. External functions without arguments, such as `sampleTime()`, are evaluated at translation by a
  separate evaluator program that loads the DLL. System Modeler asks to trust a library before it evaluates its
  external functions ("Untrusted call to external function ... Enable evaluation of external functions for this
  library"): confirm in Model Center, or in Wolfram Language call
  ``WSMLink`Library`ConfigureExternalFunctionEvaluationForLibrary["OpenIPSL", True]`` once (the setting persists
  under `HKCU\Software\Wolfram\SystemModeler150002\LibrarySetup\trustedLibraries`). The standalone kernel
  `WSMKernelX.exe` run with a `.mos` script does not ask.
- Linux: Dymola 2026x Refresh 1, OpenModelica 1.27.1 and System Modeler 15.0 ran the tests with the `linux64`
  libraries on Ubuntu 24.04 LTS under WSL2 (glibc 2.39, 2026-10-25) and reproduced their Windows results to
  4.5e-9 relative. Dymola writes the library folder into the executable as `RUNPATH`, OpenModelica as `RPATH`;
  System Modeler writes none, so a System Modeler simulation executable run outside the tool needs
  `LD_LIBRARY_PATH=<OpenIPSL>/Resources/Library/linux64`.
- Linux on 64-bit ARM: OpenModelica 1.27.2 (the OpenModelica arm64 package for Debian 13) searches
  `Resources/Library/`, `aarch64-linux` and the base folder, never `linux64`, and writes `RPATH` as on x86-64. On a
  Raspberry Pi 400 with the 64-bit Raspberry Pi OS (2026-11-01) it ran the 15 verification runs with the
  `aarch64-linux` libraries of 2026-11-01 (the predecessors of the present ones, with the same outputs): 15 of 15
  finish, all event counters equal
  those of x86-64, and the results equal Linux x86-64 to 9.2e-10 relative and Windows to 4.5e-9 (the start-up of
  GFL_Fault, where Linux x86-64 and Windows differ by the same amount). Dymola and System Modeler are not available
  for Linux on ARM.
- macOS on Apple Silicon: System Modeler 15.0 searches only `aarch64-darwin` (its runtime platform name), OpenModelica
  1.27.1 `arm64-darwin`, `darwin64` and the base folder (`<processor>-<os>` with Apple's processor name), so the
  same archives are in both folders. Both link the archive into the simulation executable, which needs no
  `DYLD_LIBRARY_PATH` inside or outside the tool. Measured on a Mac mini with Apple M2 Pro: with libraries built
  from the same sources (2026-10-31), System Modeler 15.0 finished 13 of the 15 runs (the two failures of master's
  native SCRX, as on x86-64) and OpenModelica 1.27.1, built from source on the Mac (Apple clang, without ColPack),
  15 of 15, with the same events as on x86-64 and the Windows results to 2.0e-9 and 4.6e-9 relative; with the
  archives of 2026-11-01, the same runs give result files byte-identical to those of 2026-10-31 in both
  tools (OpenModelica 15 of 15, System Modeler 13 of 13). Dymola is not available for macOS.
- Dymola does not copy the simulator's standard error stream into `dslog.txt` or its log window, so the messages
  of the adapter (and of the model) do not show up there; run `dymosim.exe` from a command prompt in the working
  directory to see them. OpenModelica shows them among the simulation messages (measured with Dymola 2026x
  Refresh 1 and OpenModelica 1.27.1 on 2026-10-25).

## Known limitations

- The fixed step of each model is a compile-time constant of the library (`Model_Info.FixedStepBaseSampleTime`):
  GFM_GFL_IBR steps at 1e-5 s, SCRX9 at 0.005 s. The Modelica wrappers read it with `sampleTime()` and call the
  library once per step; a different step (e.g. the 2e-5 s of the PSCAD setup in PR #362) needs a rebuilt
  library from an edited source.
- Provided: `win64`, `linux64`, `aarch64-linux`, and `aarch64-darwin`/`arm64-darwin` (macOS on Apple Silicon,
  static archives for macOS 11.0 and later). Not provided: 32-bit Windows and Linux, 32-bit ARM (armhf), macOS on
  Intel, Windows on ARM.
- The vendor models share one message buffer between instances of the same library (states and data are per
  instance). Stepping instances of one library from several threads at once (for example parallel FMU
  instances) keeps states and outputs correct, but messages can be lost or reported by the wrong instance.

## Licences and citations

The model code in these binaries is not covered by the OpenIPSL licence: SCRX9 is the example model of the
IEEE/CIGRE DLL Modeling Standard (G. Irwin, Electranix, 2021; copyright of its author and of CIGRE/IEEE), in the
revision of the CIGRE JWG B4.82 example code (another revision is printed in CIGRE Technical Brochure 958,
Appendix E); GFM_GFL_IBR is EPRI's model (D. Ramasubramanian, 2022) from the same example code, distributed
with EPRI's written permission of 2026-06-09 on condition that [EPRI2023] and [Ramasubramanian2022] are cited
(the source is not printed in [EPRI2023]). Origins and differences from the originals: provenance blocks of the
sources and `OpenIPSL.Electrical.Controls.IEEE_CIGRE.Provenance`. The adapter and build files are OpenIPSL's
(BSD 3-Clause). Cite:

- H. Chang and L. Vanfretti, "Integrating the IEEE/CIGRE DLL Modeling Standard to Use 'Real Code' Models for
  Power System Analysis in Modelica Tools," Proceedings of the American Modelica Conference 2024, October 14-16,
  2024, Storrs, Connecticut, USA. DOI: [10.3384/ecp20772](https://doi.org/10.3384/ecp20772)
- H. Chang and L. Vanfretti, "EMT Modelling and Simulation of Grid Following Converters in Modelica Integrating
  the IEEE/CIGRE 'Real Code'/DLL Modelling Guidelines," CIGRE Paris Session 2026, paper C4-10724, Paris, France,
  August 2026.
  [e-cigre](https://www.e-cigre.org/publications/detail/c4-10724-2026-emt-modelling-and-simulation-of-grid-following-converters-in-modelica-integrating-the-ieeecigre-real-codedll-modelling-guidelines.html)
- [EPRI2023] EPRI, "Code Based Generic Inverter Based Resource Model," Technical Update 3002028322, Palo Alto,
  CA, November 2023 (CC BY 4.0). <https://www.epri.com/research/products/000000003002028322>
- [Ramasubramanian2022] D. Ramasubramanian, "Differentiating between plant level and inverter level voltage
  control to bring about operation of 100% inverter-based resource grids," Electric Power Systems Research,
  vol. 205, 107739, April 2022. DOI: [10.1016/j.epsr.2021.107739](https://doi.org/10.1016/j.epsr.2021.107739)
