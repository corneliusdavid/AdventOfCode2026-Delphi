unit Solvers.Grid;

{ A 2D grid for puzzle maps, plus direction helpers. No FMX here, like the rest of Solvers.

  Coordinates are 0-based, X is the column and Y is the row, and Y grows downward (row 0 is
  the first line of the input). Cells live in one flat array, so a grid is cheap to make and
  fast to walk; make a TGrid<Boolean> or TGrid<Integer> of the same size for visited sets or
  distances.

  TGrid is a record holding a dynamic array: assigning one grid to another SHARES the cells.
  Use Clone when you need an independent copy (for example, the next step of a simulation). }

interface

uses
  System.SysUtils, System.Types, System.Generics.Defaults;

type
  TGrid<T> = record
  private
    FCells: TArray<T>;
    FWidth: Integer;
    FHeight: Integer;
    function IndexOf(const AX, AY: Integer): Integer; inline;
    function GetCell(const AX, AY: Integer): T; inline;
    procedure SetCell(const AX, AY: Integer; const AValue: T); inline;
    function GetAt(const AP: TPoint): T; inline;
    procedure SetAt(const AP: TPoint; const AValue: T); inline;
    function GetCount: Integer; inline;
  public
    /// <summary>
    /// <para>Create a new grid of the given size with every cell set to the same value</para>
    /// </summary>
    /// <param name="AWidth">number of columns; raises EGridError if negative</param>
    /// <param name="AHeight">number of rows; raises EGridError if negative</param>
    /// <param name="AFill">the value every cell starts with</param>
    constructor Create(const AWidth, AHeight: Integer; const AFill: T);
    /// <summary>
    /// <para>Create a new grid from raw input lines, one cell per character, width is set to the length of the longest line</para>
    /// </summary>
    /// <param name="ALines">array of strings (original, raw input)</param>
    /// <param name="AConvert">A function to convert characters from the input into the cell type</param>
    /// <param name="APad">the character used to fill out lines shorter than the longest one; converted with AConvert like the other characters</param>
    /// <returns>the newly created grid</returns>
    class function FromLines(const ALines: TArray<string>; const AConvert: TFunc<Char, T>;
      const APad: Char = ' '): TGrid<T>; static;
    /// <summary>
    /// <para>Turn the grid back into text, one string per row, for printing or logging</para>
    /// </summary>
    /// <param name="AConvert">A function to convert each cell into the character to show</param>
    /// <returns>Height strings, each Width characters long</returns>
    function ToLines(const AConvert: TFunc<T, Char>): TArray<string>;

    /// <summary>
    /// <para>Tell whether a column and row are on the grid</para>
    /// </summary>
    /// <param name="AX">column, 0-based</param>
    /// <param name="AY">row, 0-based</param>
    /// <returns>True when 0 &lt;= AX &lt; Width and 0 &lt;= AY &lt; Height</returns>
    function InBounds(const AX, AY: Integer): Boolean; overload; inline;
    /// <summary>
    /// <para>Tell whether a point is on the grid</para>
    /// </summary>
    /// <param name="AP">the point to check; X is the column, Y the row</param>
    /// <returns>True when the point is inside the grid</returns>
    function InBounds(const AP: TPoint): Boolean; overload; inline;
    /// <summary>
    /// <para>Read a cell without an off-grid error, handy for puzzles where "outside is empty"</para>
    /// </summary>
    /// <param name="AP">the point to read</param>
    /// <param name="ADefault">the value to return when AP is off the grid</param>
    /// <returns>the cell at AP, or ADefault when AP is off the grid</returns>
    function GetOrDefault(const AP: TPoint; const ADefault: T): T;

    /// <summary>
    /// <para>Make an independent copy of the grid; plain assignment shares the cells instead</para>
    /// </summary>
    /// <returns>a new grid with its own copy of every cell</returns>
    function Clone: TGrid<T>;
    /// <summary>
    /// <para>Set every cell to the same value</para>
    /// </summary>
    /// <param name="AValue">the value to put in every cell</param>
    procedure Fill(const AValue: T);
    /// <summary>
    /// <para>Create a new grid with the same width and height, possibly of another cell type</para>
    /// <para>Use it for a visited set (Boolean) or distances (Integer) that match a map</para>
    /// </summary>
    /// <param name="AFill">the value every cell of the new grid starts with</param>
    /// <returns>the newly created grid</returns>
    function SameSize<U>(const AFill: U): TGrid<U>;

    /// <summary>
    /// <para>Find the first cell equal to a value, reading row by row from the top left</para>
    /// </summary>
    /// <param name="AValue">the value to look for</param>
    /// <param name="AP">the position found, or (-1, -1) when there is none</param>
    /// <returns>True when a cell was found</returns>
    function Find(const AValue: T; out AP: TPoint): Boolean;
    /// <summary>
    /// <para>Find every cell equal to a value, reading row by row from the top left</para>
    /// </summary>
    /// <param name="AValue">the value to look for</param>
    /// <returns>the positions found, empty when there are none</returns>
    function FindAll(const AValue: T): TArray<TPoint>;
    /// <summary>
    /// <para>Count the cells equal to a value</para>
    /// </summary>
    /// <param name="AValue">the value to count</param>
    /// <returns>the number of matching cells</returns>
    function CountOf(const AValue: T): Integer;

    /// <summary>
    /// <para>List the neighbours of a point that are on the grid: up, right, down, left</para>
    /// </summary>
    /// <param name="AP">the point whose neighbours are wanted</param>
    /// <returns>up to 4 points, in clockwise order from up</returns>
    function Neighbors4(const AP: TPoint): TArray<TPoint>;
    /// <summary>
    /// <para>List the neighbours of a point that are on the grid, diagonals included</para>
    /// </summary>
    /// <param name="AP">the point whose neighbours are wanted</param>
    /// <returns>up to 8 points, in clockwise order from up</returns>
    function Neighbors8(const AP: TPoint): TArray<TPoint>;

    /// <summary>
    /// <para>The cell at a column and row; the default property, so G[X, Y] works</para>
    /// <para>Raises EGridError when the position is off the grid</para>
    /// </summary>
    property Cells[const AX, AY: Integer]: T read GetCell write SetCell; default;
    /// <summary>
    /// <para>The cell at a point; raises EGridError when the point is off the grid</para>
    /// </summary>
    property At[const AP: TPoint]: T read GetAt write SetAt;
    /// <summary>
    /// <para>The number of columns</para>
    /// </summary>
    property Width: Integer read FWidth;
    /// <summary>
    /// <para>The number of rows</para>
    /// </summary>
    property Height: Integer read FHeight;
    /// <summary>
    /// <para>The number of cells, Width * Height</para>
    /// </summary>
    property Count: Integer read GetCount;
  end;

  TCharGrid = TGrid<Char>;
  TBoolGrid = TGrid<Boolean>;
  TIntGrid = TGrid<Integer>;

  EGridError = class(Exception);

const
  // Y grows downward, so Up is (0, -1).
  DirUp: TPoint = (X: 0; Y: -1);
  DirRight: TPoint = (X: 1; Y: 0);
  DirDown: TPoint = (X: 0; Y: 1);
  DirLeft: TPoint = (X: -1; Y: 0);

  /// <summary>
  /// <para>The four straight directions, clockwise from up</para>
  /// </summary>
  Dirs4: array[0..3] of TPoint = ((X: 0; Y: -1), (X: 1; Y: 0), (X: 0; Y: 1), (X: -1; Y: 0));
  /// <summary>
  /// <para>All eight directions, clockwise from up, diagonals included</para>
  /// </summary>
  Dirs8: array[0..7] of TPoint = ((X: 0; Y: -1), (X: 1; Y: -1), (X: 1; Y: 0), (X: 1; Y: 1),
    (X: 0; Y: 1), (X: -1; Y: 1), (X: -1; Y: 0), (X: -1; Y: -1));

/// <summary>
/// <para>Turn a direction a quarter turn clockwise: up, right, down, left, up</para>
/// </summary>
/// <param name="ADir">the direction to turn</param>
/// <returns>the new direction</returns>
function TurnRight(const ADir: TPoint): TPoint; inline;
/// <summary>
/// <para>Turn a direction a quarter turn counter-clockwise: up, left, down, right, up</para>
/// </summary>
/// <param name="ADir">the direction to turn</param>
/// <returns>the new direction</returns>
function TurnLeft(const ADir: TPoint): TPoint; inline;
/// <summary>
/// <para>Convert a character from the puzzle input into a direction</para>
/// </summary>
/// <param name="AChar">an arrow (^ &gt; v &lt;), a letter U/R/D/L or a compass letter N/E/S/W, in either case; raises EGridError for anything else</param>
/// <returns>DirUp, DirRight, DirDown or DirLeft</returns>
function DirFromChar(const AChar: Char): TPoint;
/// <summary>
/// <para>The number of straight steps between two points, moving only up, down, left or right</para>
/// </summary>
/// <param name="A">one point</param>
/// <param name="B">the other point</param>
/// <returns>|A.X - B.X| + |A.Y - B.Y|</returns>
function ManhattanDistance(const A, B: TPoint): Integer; inline;

/// <summary>
/// <para>Create a character grid from raw input lines, the usual way to read a puzzle map</para>
/// </summary>
/// <param name="ALines">array of strings (original, raw input)</param>
/// <param name="APad">the character used to fill out lines shorter than the longest one</param>
/// <returns>the newly created grid</returns>
function CharGridFromLines(const ALines: TArray<string>; const APad: Char = ' '): TCharGrid;
/// <summary>
/// <para>Turn a character grid back into text, one string per row</para>
/// </summary>
/// <param name="AGrid">the grid to convert</param>
/// <returns>Height strings, each Width characters long</returns>
function CharGridToLines(const AGrid: TCharGrid): TArray<string>;

implementation

{ TGrid<T> }

constructor TGrid<T>.Create(const AWidth, AHeight: Integer; const AFill: T);
begin
  if (AWidth < 0) or (AHeight < 0) then
    raise EGridError.CreateFmt('Invalid grid size %d x %d', [AWidth, AHeight]);
  FWidth := AWidth;
  FHeight := AHeight;
  SetLength(FCells, AWidth * AHeight);
  Fill(AFill);
end;

class function TGrid<T>.FromLines(const ALines: TArray<string>; const AConvert: TFunc<Char, T>;
  const APad: Char): TGrid<T>;
begin
  var MaxWidth := 0;
  for var Line in ALines do
    if Length(Line) > MaxWidth then
      MaxWidth := Length(Line);

  Result := TGrid<T>.Create(MaxWidth, Length(ALines), AConvert(APad));
  for var Y := 0 to High(ALines) do
    for var X := 0 to Length(ALines[Y]) - 1 do
      Result.FCells[Y * MaxWidth + X] := AConvert(ALines[Y][X + 1]);
end;

function TGrid<T>.ToLines(const AConvert: TFunc<T, Char>): TArray<string>;
begin
  SetLength(Result, FHeight);
  for var Y := 0 to FHeight - 1 do begin
    var Line: string;
    SetLength(Line, FWidth);
    for var X := 0 to FWidth - 1 do
      Line[X + 1] := AConvert(FCells[Y * FWidth + X]);
    Result[Y] := Line;
  end;
end;

function TGrid<T>.IndexOf(const AX, AY: Integer): Integer;
begin
  // Without this check an X past the edge would quietly land on the next row.
  if (AX < 0) or (AX >= FWidth) or (AY < 0) or (AY >= FHeight) then
    raise EGridError.CreateFmt('(%d, %d) is outside the %d x %d grid', [AX, AY, FWidth, FHeight]);
  Result := AY * FWidth + AX;
end;

function TGrid<T>.GetCell(const AX, AY: Integer): T;
begin
  Result := FCells[IndexOf(AX, AY)];
end;

procedure TGrid<T>.SetCell(const AX, AY: Integer; const AValue: T);
begin
  FCells[IndexOf(AX, AY)] := AValue;
end;

function TGrid<T>.GetAt(const AP: TPoint): T;
begin
  Result := FCells[IndexOf(AP.X, AP.Y)];
end;

procedure TGrid<T>.SetAt(const AP: TPoint; const AValue: T);
begin
  FCells[IndexOf(AP.X, AP.Y)] := AValue;
end;

function TGrid<T>.GetCount: Integer;
begin
  Result := Length(FCells);
end;

function TGrid<T>.InBounds(const AX, AY: Integer): Boolean;
begin
  Result := (AX >= 0) and (AX < FWidth) and (AY >= 0) and (AY < FHeight);
end;

function TGrid<T>.InBounds(const AP: TPoint): Boolean;
begin
  Result := InBounds(AP.X, AP.Y);
end;

function TGrid<T>.GetOrDefault(const AP: TPoint; const ADefault: T): T;
begin
  if InBounds(AP) then
    Result := FCells[AP.Y * FWidth + AP.X]
  else
    Result := ADefault;
end;

function TGrid<T>.Clone: TGrid<T>;
begin
  Result.FWidth := FWidth;
  Result.FHeight := FHeight;
  Result.FCells := Copy(FCells);
end;

procedure TGrid<T>.Fill(const AValue: T);
begin
  for var i := 0 to High(FCells) do
    FCells[i] := AValue;
end;

function TGrid<T>.SameSize<U>(const AFill: U): TGrid<U>;
begin
  Result := TGrid<U>.Create(FWidth, FHeight, AFill);
end;

function TGrid<T>.Find(const AValue: T; out AP: TPoint): Boolean;
begin
  var Comparer := TEqualityComparer<T>.Default;
  for var i := 0 to High(FCells) do
    if Comparer.Equals(FCells[i], AValue) then begin
      AP := Point(i mod FWidth, i div FWidth);
      Exit(True);
    end;
  AP := Point(-1, -1);
  Result := False;
end;

function TGrid<T>.FindAll(const AValue: T): TArray<TPoint>;
begin
  var Comparer := TEqualityComparer<T>.Default;
  var Found := 0;
  SetLength(Result, 16);
  for var i := 0 to High(FCells) do
    if Comparer.Equals(FCells[i], AValue) then begin
      if Found = Length(Result) then
        SetLength(Result, Found * 2);
      Result[Found] := Point(i mod FWidth, i div FWidth);
      Inc(Found);
    end;
  SetLength(Result, Found);
end;

function TGrid<T>.CountOf(const AValue: T): Integer;
begin
  var Comparer := TEqualityComparer<T>.Default;
  Result := 0;
  for var i := 0 to High(FCells) do
    if Comparer.Equals(FCells[i], AValue) then
      Inc(Result);
end;

function TGrid<T>.Neighbors4(const AP: TPoint): TArray<TPoint>;
begin
  var Found := 0;
  SetLength(Result, 4);
  for var Dir in Dirs4 do begin
    var Next := AP + Dir;
    if InBounds(Next) then begin
      Result[Found] := Next;
      Inc(Found);
    end;
  end;
  SetLength(Result, Found);
end;

function TGrid<T>.Neighbors8(const AP: TPoint): TArray<TPoint>;
begin
  var Found := 0;
  SetLength(Result, 8);
  for var Dir in Dirs8 do begin
    var Next := AP + Dir;
    if InBounds(Next) then begin
      Result[Found] := Next;
      Inc(Found);
    end;
  end;
  SetLength(Result, Found);
end;

{ directions }

function TurnRight(const ADir: TPoint): TPoint;
begin
  // with Y downward: up (0,-1) -> right (1,0) -> down (0,1) -> left (-1,0)
  Result := Point(-ADir.Y, ADir.X);
end;

function TurnLeft(const ADir: TPoint): TPoint;
begin
  Result := Point(ADir.Y, -ADir.X);
end;

function DirFromChar(const AChar: Char): TPoint;
begin
  case AChar of
    '^', 'U', 'u', 'N', 'n': Result := DirUp;
    '>', 'R', 'r', 'E', 'e': Result := DirRight;
    'v', 'V', 'D', 'd', 'S', 's': Result := DirDown;
    '<', 'L', 'l', 'W', 'w': Result := DirLeft;
  else
    raise EGridError.CreateFmt('"%s" is not a direction', [AChar]);
  end;
end;

function ManhattanDistance(const A, B: TPoint): Integer;
begin
  Result := Abs(A.X - B.X) + Abs(A.Y - B.Y);
end;

{ char grids }

function CharGridFromLines(const ALines: TArray<string>; const APad: Char): TCharGrid;
begin
  Result := TCharGrid.FromLines(ALines,
    function(C: Char): Char
    begin
      Result := C;
    end, APad);
end;

function CharGridToLines(const AGrid: TCharGrid): TArray<string>;
begin
  Result := AGrid.ToLines(
    function(C: Char): Char
    begin
      Result := C;
    end);
end;

end.
