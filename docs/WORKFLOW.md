# NsonEngine — workflow notes

NsonEngine is a computer code maker: it generates real files from
templates — C++ classes, full C++ projects (with CMake), Python scripts,
and HTML pages — into `NsonOutput/`, with name validation and a
generation history for the session.

## Systems

- **CodeValidator** — names must start with a letter or underscore and
  contain only letters, digits, and underscores.
- **FileMaker** — creates directories, refuses to overwrite existing
  files, reports file errors.
- **TemplateLibrary** — C++ main, Python main, HTML page, C++ class
  header/implementation, CMake project file, README.
- **CodeGenerator** — GenerateCpp (class .h + .cpp), GenerateCppProject
  (main.cpp + CMakeLists.txt + README.md), GeneratePython (.py),
  GenerateHTML (.html); DisplayHistory, DisplayTemplates.
- **NsonCore** — menu (generate class/project/Python/HTML, templates,
  history, exit).

## Project file fix

The repo's `.vcxproj` had no `LanguageStandard`, so MSVC would default
to C++14 — but the engine uses `<filesystem>`, which needs C++17.
`<LanguageStandard>stdcpp17</LanguageStandard>` was added to all four
configurations (same fix as AIDoors9). The project file already builds
`Nsonengine1 2 3 AI.cpp` as its only source file.

## Build

MSBuild (Debug x64):

```
msbuild "Nsonengine1 2 3 AI.vcxproj" /p:Configuration=Debug /p:Platform=x64
```

## Workflow

`.github/workflows/nson.yml` (windows-latest):

1. Checks out the repo.
2. Builds the project in Debug x64 with MSBuild (no `|| echo` — a
   failed build fails the run).
3. Runs the smoke test: feeds a scripted session from a file
   (`cmd /c "exe < smoke-input.txt"`, no PowerShell piping) and fails
   unless the exe exits 0, generates a C++ project, a Python script
   and an HTML page, writes the generated files, and shuts down
   cleanly. It then builds the generated C++ project with CMake and
   fails unless it prints its greeting. The program output is printed
   to the log.
4. Runs every day at 06:00 UTC (01:00 EST).

Muse cannot write `.github/workflows/*` through the GitHub API, so the
workflow file is added by hand in the GitHub web UI:
create `.github/workflows/nson.yml` on the master branch and paste in
the file contents.

## The character: Nson

Menu option **7. Talk to Nson (AI character)** opens a typed chat with
Nson, the AI character of NsonEngine. The original menu behaviour is
unchanged — chat is an added mode, and the engine still generates
exactly as before.

Nson can:

- **Talk** — typed conversation in the program's own interface.
- **Remember across runs** — `my name is ...`, `remember ...`,
  `what do you remember`, `forget ...` / `forget all`, stored in
  `nson_memory.txt` in the working directory.
- **Answer from bundled knowledge** — NsonEngine itself, its 5
  templates, and Saul's ecosystem (FoxMail, CALL-VARS,
  Call_VarsAI14, the three-leg hub, 2ndOpinionAIDR, GeoFenceAI,
  CLOAKINGC_AI, ForceFieldAI9, WebsiteEngineeringSite, Ascension
  Engine, New Jerusalem AI, BlackLawAI).
- **Hold opinions** — e.g. it disagrees that Python is the best
  language for everything, with reasons.
- **Never guess** — anything it does not know is answered exactly:
  "I do not know that yet. I will not guess."
- **Act from chat on the real engine** — `generate cpp class Name`,
  `generate cpp project Name`, `generate python Name`,
  `generate html Name` write real files under `NsonOutput/`;
  `list templates`, `show history`, and `status` report the live
  state.
- **Tell the real local time** — `what time is it`.
- **State honest limits** — no microphone, camera, or speaker in
  this console build, and no network, so live news and weather are
  honestly unavailable, never invented; it points to the FoxMail
  assistant or Call_VarsAI14 for live data.

`scripts/nson-check.sh` includes 18 scripted chat output checks, 2
chat-generated files, memory-file verification, and 3
memory-across-runs checks.

## Local check

```
sh scripts/nson-check.sh
```

Compiles with g++, runs the scripted session in a temp directory,
checks the output and the generated files, builds and runs the
generated C++ project, and runs the generated Python script.
