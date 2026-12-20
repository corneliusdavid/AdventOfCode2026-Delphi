program AdventOfCode2026;

uses
  System.StartUpCopy,
  FMX.Forms,
  ufrmMain in 'ufrmMain.pas' {frmMain},
  AppTheme in 'AppTheme.pas',
  PuzzleInputs in 'PuzzleInputs.pas',
  Solvers.Core in 'Solvers\Solvers.Core.pas',
  Solvers.Runner in 'Solvers\Solvers.Runner.pas',
  Solvers.Sql in 'Solvers\Solvers.Sql.pas',
  Solvers.Day01 in 'Solvers\Solvers.Day01.pas',
  Solvers.Day02 in 'Solvers\Solvers.Day02.pas',
  Solvers.Day03 in 'Solvers\Solvers.Day03.pas',
  Solvers.Day04 in 'Solvers\Solvers.Day04.pas',
  Solvers.Day05 in 'Solvers\Solvers.Day05.pas',
  Solvers.Day06 in 'Solvers\Solvers.Day06.pas',
  Solvers.Day07 in 'Solvers\Solvers.Day07.pas',
  Solvers.Day08 in 'Solvers\Solvers.Day08.pas',
  Solvers.Day09 in 'Solvers\Solvers.Day09.pas',
  Solvers.Day10 in 'Solvers\Solvers.Day10.pas',
  Solvers.Day11 in 'Solvers\Solvers.Day11.pas',
  Solvers.Day12 in 'Solvers\Solvers.Day12.pas',
{$IFDEF DESKCHECK}
  Deskcheck.Fmx,
{$ENDIF}
  Frames.DayBase in 'Frames\Frames.DayBase.pas' {FrameDayBase: TFrame},
  Frames.Day01 in 'Frames\Frames.Day01.pas' {FrameDay01: TFrame},
  Frames.Day02 in 'Frames\Frames.Day02.pas' {FrameDay02: TFrame},
  Frames.Day03 in 'Frames\Frames.Day03.pas' {FrameDay03: TFrame},
  Frames.Day04 in 'Frames\Frames.Day04.pas' {FrameDay04: TFrame},
  Frames.Day05 in 'Frames\Frames.Day05.pas' {FrameDay05: TFrame},
  Frames.Day06 in 'Frames\Frames.Day06.pas' {FrameDay06: TFrame},
  Frames.Day07 in 'Frames\Frames.Day07.pas' {FrameDay07: TFrame},
  Frames.Day08 in 'Frames\Frames.Day08.pas' {FrameDay08: TFrame},
  Frames.Day09 in 'Frames\Frames.Day09.pas' {FrameDay09: TFrame},
  Frames.Day10 in 'Frames\Frames.Day10.pas' {FrameDay10: TFrame},
  Frames.Day11 in 'Frames\Frames.Day11.pas' {FrameDay11: TFrame},
  Frames.Day12 in 'Frames\Frames.Day12.pas' {FrameDay12: TFrame},
  Solvers.Grid in 'Solvers\Solvers.Grid.pas';


{$R *.res}

begin
  {$IFDEF DEBUG}
  ReportMemoryLeaksOnShutdown := True;
  {$ENDIF}
  Application.Initialize;
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.
