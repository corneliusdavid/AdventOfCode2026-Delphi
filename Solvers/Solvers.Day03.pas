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
  private
    function IsSquare(const x, y, size: Integer): Boolean;
  end;

implementation

uses
  Math, SysUtils;

class function TSolverDay03.Day: Integer;
begin
  Result := 3;
end;

class function TSolverDay03.Title: string;
begin
  Result := 'Tree Squares';  // the puzzle's name, once it is known
end;

function TSolverDay03.IsSquare(const x, y, size: Integer): Boolean;
const
  TREE = '#';
begin
  Result := (Lines[y][x] = TREE) and
            (Lines[y][x+Size] = TREE) and
            (Lines[y+size][x] = TREE) and
            (Lines[y+size][x+size] = TREE);
end;

function TSolverDay03.Part1: string;
var
  Squares: Integer;
begin
  Squares := 0;
  for var y := 0 to Length(Lines) - 1 do begin
    var LinesLeft := Length(Lines) - y - 1;
    for var x := 1 to Length(Lines[y]) do begin
      var ColsLeft := Length(Lines[y]) - x;
      for var size := 1 to Min(LinesLeft, ColsLeft) do begin
        if IsSquare(x, y, size) then begin
          Inc(Squares);
          Log('Found a square set of trees at %d,%d - %d,%d', [x,y+1, x+size,y+1+size]);
        end;
      end;
    end;
  end;

  Result := Squares.ToString;
end;

function TSolverDay03.Part2: string;
begin
  Result := inherited Part2;  // replace with the solution
end;

end.
