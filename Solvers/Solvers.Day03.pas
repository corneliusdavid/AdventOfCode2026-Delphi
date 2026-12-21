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
    class function Description: string; override;
  private
    function IsSquare(const x, y, size: Integer): Boolean;
    function NumTiltedSquares(const x, y, size: Integer): Integer;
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
  Result := 'Foggy Forest';
end;

class function TSolverDay03.Description: string;
begin
  Result := 'Find Tree Squares';
end;

function TSolverDay03.IsSquare(const x, y, size: Integer): Boolean;
{ is there a square with the upper-left at x,y with the given size? }
const
  TREE = '#';
begin
  Result := (Lines[y][x] = TREE) and
            (Lines[y][x+Size] = TREE) and
            (Lines[y+size][x] = TREE) and
            (Lines[y+size][x+size] = TREE);
end;

function TSolverDay03.NumTiltedSquares(const x, y, size: Integer): Integer;
{ how many squares can be made by pivoting from the upper-left at x,y with the given size? }
const
  TREE = '#';
begin
  Result := 0;
  for var t := 1 to size - 1 do
    if (Lines[y][x + t] = TREE) and
       (Lines[y + t][x + size] = TREE) and
       (Lines[y + size][x + size - t] = TREE) and
       (Lines[y + size - t][x] = TREE) then
      Inc(Result);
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
var
  Squares: Integer;
  TiltedSquares: Integer;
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
        TiltedSquares := NumTiltedSquares(x, y, size);
        if TiltedSquares > 0 then begin
          Inc(Squares, TiltedSquares);
          Log('Found %d tilted squares of trees at %d,%d with size %d',
               [TiltedSquares, x, y, size]);
        end;
      end;
    end;
  end;

  Result := Squares.ToString;
end;

end.
