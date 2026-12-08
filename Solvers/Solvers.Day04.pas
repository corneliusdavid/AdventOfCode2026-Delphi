unit Solvers.Day04;

interface

uses
  Solvers.Core;

type
  TSolverDay04 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  end;

implementation

class function TSolverDay04.Day: Integer;
begin
  Result := 4;
end;

class function TSolverDay04.Title: string;
begin
  Result := 'Perilous Pier';
end;

class function TSolverDay04.Description: string;
begin
  Result := 'Shortest Barcode Instructions';
end;

function TSolverDay04.Part1: string;
begin
  Result := inherited Part1;  // replace with the solution
end;

function TSolverDay04.Part2: string;
begin
  Result := inherited Part2;  // replace with the solution
end;

end.
