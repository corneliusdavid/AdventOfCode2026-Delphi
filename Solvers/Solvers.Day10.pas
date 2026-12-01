unit Solvers.Day10;

interface

uses
  Solvers.Core;

type
  TSolverDay10 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
  end;

implementation

class function TSolverDay10.Day: Integer;
begin
  Result := 10;
end;

class function TSolverDay10.Title: string;
begin
  Result := '';  // the puzzle's name, once it is known
end;

function TSolverDay10.Part1: string;
begin
  Result := inherited Part1;  // replace with the solution
end;

function TSolverDay10.Part2: string;
begin
  Result := inherited Part2;  // replace with the solution
end;

end.
