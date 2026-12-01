unit Solvers.Day03;

interface

uses
  Solvers.Core;

type
  TSolverDay03 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
  end;

implementation

class function TSolverDay03.Day: Integer;
begin
  Result := 3;
end;

class function TSolverDay03.Title: string;
begin
  Result := '';  // the puzzle's name, once it is known
end;

function TSolverDay03.Part1: string;
begin
  Result := inherited Part1;  // replace with the solution
end;

function TSolverDay03.Part2: string;
begin
  Result := inherited Part2;  // replace with the solution
end;

end.
