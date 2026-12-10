# Agent notes

Runner: `.deskcheck\bin\deskcheck.exe` (E:\Delphi\AdventOfCode\2026\.deskcheck\bin\deskcheck.exe on this machine).

## Setup answers

- branch: in place
- delphi_version[AdventOfCode2026.dproj]: 13
- project: AdventOfCode2026.dproj
- base_configuration: Debug
- code_page: not needed
- build_tool: msbuild, platform Win64
- clean_machine_needs: the inputs\ folder (PuzzleInputs.InputsFolder looks for it in the exe's folder and each folder above it; in the checkout it is at the project root); no database server (FireDAC Local SQL in memory), no service, licence, login or runtime packages - confirmed by the first lane run (2026-12-09: the app started clean in DESKCHECK-AOC-01 and found inputs\input01-sample.txt). NOT linked in: FireDAC's SQLite driver loads sqlite3.dll at run time, which a clean machine lacks (2026-12-10: Day 1 Part 1 failed in the lane with FireDAC -314 "Cannot load vendor library"; this PC finds it in Delphi's bin64 on PATH)
- databases: in gui-tests/prerequisites.json
- other_prerequisites: in gui-tests/prerequisites.json
- first_case_control: "Day 1: Dusty Shed" (sidebar button) opens layDay01 on frmMain (the app opens no second window)

## Writing cases (learned 2026-12-10)

- Day pages are created the first time they are shown, and during December 2026 the app opens on today's day, so
  after a case opens another day two pages exist. Every page has btnInputSample, btnPart1, txtStatus and so on.
- Clicks by those shared names work (the click is found by its point on the visible page). Reads do not: a bare
  shared name is `locator.ambiguous_control`, and a label named by its catalogue path
  (`layDay01/layStatus/txtStatus`) cannot be read ("the adapter cannot say the text").
- So the answer and status labels get per-day ids (TFrameDayBase.NameLabelsForDay): read
  `frmMain.txtStatusDay01.text`, `frmMain.txtAnswer1Day01.text`, `frmMain.txtAnswer2Day01.text`.
- The FMX adapter reads the text of a TLabel, never of a TText: a control a case reads must be a TLabel (or an
  edit or memo).
- The answer label shows an error's text when a run fails: a wrong answer reads as the error, worth reading.
- A day page's frmMain catalogue entries come from `frmMain.day-01.catalog` (mode `day-01`, reached by the step
  `open-day-01`); another day needs its own mode and step the same way.

## License check (2026-12-10)

The runner's license check gives up after a fixed 4 s, and on this PC (a VMware VM and browsers beside the lane)
a lane often needs longer: exit 4, `license.unreachable`. `[fleet] guest_setup` (gui-tests/fleet/guest-setup.ps1)
waits until the guest reaches the service first, and calling `.deskcheck\bin\deskcheck.exe license status` from the
host every 20 s during a run helped, but neither stops it: retry an exit 4 once, then wait and try later.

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
