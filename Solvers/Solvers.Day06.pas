unit Solvers.Day06;

interface

uses
  Solvers.Core;

type
  TSolverDay06 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  end;

implementation

class function TSolverDay06.Day: Integer;
begin
  Result := 6;
end;

class function TSolverDay06.Title: string;
begin
  Result := 'Obscured Airfield';
end;

class function TSolverDay06.Description: string;
begin
  Result := 'Control Tower Line-of-sight';
end;

function TSolverDay06.Part1: string;
begin
  Result := inherited Part1;  // replace with the solution
end;

function TSolverDay06.Part2: string;
begin
  Result := inherited Part2;  // replace with the solution
end;

end.
