unit Solvers.Day01;

interface

uses
  Solvers.Core;

type
  TSolverDay01 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
  end;

implementation

uses
  SysUtils;

class function TSolverDay01.Day: Integer;
begin
  Result := 1;
end;

class function TSolverDay01.Title: string;
begin
  Result := 'Contraptions, Gizmos, and Apparatuses';  // the puzzle's name, once it is known
end;

function TSolverDay01.Part1: string;
begin
  Result := 'Number of lines: ' + IntToStr(Length(Lines));
end;

function TSolverDay01.Part2: string;
begin
  Result := inherited Part2;  // replace with the solution
end;

end.
