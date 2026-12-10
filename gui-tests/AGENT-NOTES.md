# Agent notes

Runner: `.deskcheck\bin\deskcheck.exe` (E:\Delphi\AdventOfCode\2026\.deskcheck\bin\deskcheck.exe on this machine).

## Setup answers

- branch: in place
- delphi_version[AdventOfCode2026.dproj]: 13
- project: AdventOfCode2026.dproj
- base_configuration: Debug
- code_page: not needed
- build_tool: msbuild, platform Win64
- clean_machine_needs: the inputs\ folder (PuzzleInputs.InputsFolder looks for it in the exe's folder and each folder above it; in the checkout it is at the project root); no database (FireDAC Local SQL in memory, SQLite linked in), no service, licence, login or runtime packages - confirmed by the first lane run (2026-12-09: the app started clean in DESKCHECK-AOC-01 and found inputs\input01-sample.txt)
- databases: in gui-tests/prerequisites.json
- other_prerequisites: in gui-tests/prerequisites.json
- first_case_control: "Day 1: Dusty Shed" (sidebar button) opens layDay01 on frmMain (the app opens no second window)

## Fleet

GUI work of this machine runs in the fleet's VMs, through this machine's wrapper of the gate,
`.deskcheck\deskcheck-fleet.ps1` (git-ignored; it passes every argument on, with this project and its runner):

- `.deskcheck\deskcheck-fleet.ps1 -Health` before queueing a run;
- `.deskcheck\deskcheck-fleet.ps1 -Arguments 'run suite <name>' -TimeoutMinutes 120` for a run (the gate's
  time-out bounds the suite, not the wait for a lane); `-Arguments 'run case <name>'` for one case.
  One `-Arguments` string is split at its spaces: for a name with a space give the array,
  `-Arguments 'run','case','my case'`, each word its own string - only when the wrapper is called inside
  PowerShell (`& .\.deskcheck\deskcheck-fleet.ps1 ...`), not through `powershell -File`.
- A run whose `push` line names `-SealPush` pushes those files again on every run: after its report, offer
  the developer once to seal them into the lanes' checkpoint, `.deskcheck\deskcheck-fleet.ps1 -SealPush`
  (every lane of the group, one line per lane; no runner arguments; exit 0 when every lane was sealed, 1 when
  any was not, a busy lane included), and run it on a yes.
