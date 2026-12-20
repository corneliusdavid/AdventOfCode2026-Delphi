program GridTest;

{$APPTYPE CONSOLE}

uses
  System.SysUtils, System.Types,
  Solvers.Grid in '..\..\Solvers\Solvers.Grid.pas';

var
  Failures: Integer = 0;

procedure Check(const ACond: Boolean; const AName: string);
begin
  if ACond then
    Writeln('ok   ', AName)
  else begin
    Writeln('FAIL ', AName);
    Inc(Failures);
  end;
end;

begin
  var G := CharGridFromLines(['#.S', '..', '.#.']);
  Check((G.Width = 3) and (G.Height = 3), 'size from ragged lines');
  Check(G[2, 1] = ' ', 'short line padded');
  Check(G[0, 0] = '#', 'cell 0,0');
  Check(G.At[Point(1, 2)] = '#', 'At[point]');
  var P: TPoint;
  Check(G.Find('S', P) and (P = Point(2, 0)), 'Find');
  Check(not G.Find('Z', P), 'Find missing');
  Check(G.CountOf('#') = 2, 'CountOf');
  Check(Length(G.FindAll('.')) = 5, 'FindAll');
  Check(Length(G.Neighbors4(Point(0, 0))) = 2, 'Neighbors4 corner');
  Check(Length(G.Neighbors8(Point(1, 1))) = 8, 'Neighbors8 middle');
  Check(G.GetOrDefault(Point(-1, 0), '?') = '?', 'GetOrDefault off grid');

  var Shared := G;
  var Copied := G.Clone;
  G[0, 0] := 'X';
  Check(Shared[0, 0] = 'X', 'assignment shares cells');
  Check(Copied[0, 0] = '#', 'Clone is independent');

  var Lines := CharGridToLines(G);
  Check((Lines[0] = 'X.S') and (Lines[1] = '.. '), 'ToLines');

  var Seen := G.SameSize<Boolean>(False);
  Seen.At[Point(2, 2)] := True;
  Check((Seen.Width = 3) and Seen[2, 2] and not Seen[0, 0], 'SameSize');

  var Raised := False;
  try
    G[3, 0] := '!';
  except
    on EGridError do Raised := True;
  end;
  Check(Raised, 'out of range raises');

  Check(TurnRight(DirUp) = DirRight, 'TurnRight up');
  Check(TurnRight(DirLeft) = DirUp, 'TurnRight left');
  Check(TurnLeft(DirUp) = DirLeft, 'TurnLeft up');
  Check(DirFromChar('v') = DirDown, 'DirFromChar');
  Check(DirUp + DirRight = Point(1, -1), 'TPoint add');
  Check(ManhattanDistance(Point(1, 2), Point(4, -2)) = 7, 'Manhattan');

  Writeln(Failures, ' failure(s)');
  ExitCode := Failures;
end.
