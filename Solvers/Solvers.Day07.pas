unit Solvers.Day07;

interface

uses
  Generics.Collections, Solvers.Core;

type
  TLocation = record
    X: Integer;
    Y: Integer;
  end;

  { One clue as an equation, e.g. "M is between A and X" is 2M - A - X = 0.
    Counts holds how many of each name there are, one column per name. The counts are the same
    for the x and y coordinates; only the totals differ. }
  TEquation = record
    Counts: TArray<Double>;
    TotalX: Double;
    TotalY: Double;
  end;

  TSolverDay07 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  private
    function FirstWord(const ALine: string): string;
    function LastWord(const ALine: string): string;
    function LocationOf(const LocName: string): TLocation;
    function ParseExactLocation(const ALine: string): TLocation;
    function HalfWayBetween(const ALoc1, ALoc2: TLocation): TLocation;
    procedure ParseBetweenLocations(const ALine: string; var ALoc1, ALoc2: string);
    procedure ParseRelativeCoords(const ALine: string; var DeltaX, DeltaY: Integer; var FromLocName: string);
    function NamesIn(const ALine: string): TArray<string>;
    function EquationFor(const ALine: string; const AColumns: TDictionary<string, Integer>): TEquation;
    procedure SubtractRow(var ARow: TEquation; const APivot: TEquation; const AColumn: Integer);
    function SolveFor(const ATarget: string): TLocation;
  end;

implementation

uses
  System.SysUtils, System.StrUtils, System.Classes;

const
  Tiny = 1e-9;  // anything smaller is a rounding error, not a real count

class function TSolverDay07.Day: Integer;
begin
  Result := 7;
end;

class function TSolverDay07.Title: string;
begin
  Result := 'Lava Flows';
end;

class function TSolverDay07.Description: string;
begin
  Result := 'Find the backup shovel';
end;

function TSolverDay07.FirstWord(const ALine: string): string;
begin
  Result := Trim(LeftStr(ALine, Pos(' ', ALine)));
end;

function TSolverDay07.HalfWayBetween(const ALoc1, ALoc2: TLocation): TLocation;
begin
  Result.X := (ALoc1.X + ALoc2.X) div 2;
  Result.Y := (ALoc1.Y + ALoc2.Y) div 2;
end;

procedure TSolverDay07.ParseBetweenLocations(const ALine: string; var ALoc1, ALoc2: string);
{ take a line with "between" and parse out the two locations referenced }
begin
  var BetweenLoc := Pos(' between ', ALine);
  var AndStr := Trim(Copy(ALine, BetweenLoc+9, 80));
  ALoc1 := FirstWord(AndStr);
  ALoc2 := Trim(Copy(AndStr, ALoc1.Length + 5, 50));
end;

function TSolverDay07.ParseExactLocation(const ALine: string): TLocation;
begin
  var Coords := Trim(Copy(ALine, Pos(' is at ', ALine)+7, 50));
  Result.X := StrToInt(Copy(Coords, 1, Pos(',', Coords)-1));
  Result.Y := StrToInt(Copy(Coords, Pos(',', Coords)+1, 50));
end;

procedure TSolverDay07.ParseRelativeCoords(const ALine: string; var DeltaX,
  DeltaY: Integer; var FromLocName: string);
begin
  var RefCoordStr := Trim(Copy(ALine, Pos(' is ', ALine)+4, 50));
  FromLocName := LastWord(RefCoordStr);
  var RefCoord1 := LeftStr(RefCoordStr, Pos(',', RefCoordStr)-1);
  var RefCoord2 := Copy(RefCoordStr, Pos(',', RefCoordStr)+1, 50);
  RefCoord2 := LeftStr(RefCoord2, Pos(' ', RefCoord2)-1);

  DeltaX := RefCoord1.ToInteger;
  DeltaY := RefCoord2.ToInteger;
end;

function TSolverDay07.LastWord(const ALine: string): string;
begin
  Result := ALine;

  for var i := Length(ALine) downto 1 do
    if ALine[i] = ' ' then begin
      Result := RightStr(ALine, Length(ALine) - i);
      Break;
    end;
end;

function TSolverDay07.LocationOf(const LocName: string): TLocation;
begin
  for var i := 0 to Length(Lines) - 1 do
    if FirstWord(Lines[i]) = LocName then begin
      if Pos(' is at ', Lines[i]) > 0 then begin
        Result := ParseExactLocation(Lines[i]);
        Log('Location %s is at %d,%d', [LocName, Result.X, Result.y]);
      end
      else
      if Pos(' between ', Lines[i]) > 0 then begin
        var Loc1, Loc2: string;
        ParseBetweenLocations(Lines[i], Loc1, Loc2);
        Result := HalfWayBetween(LocationOf(Loc1), LocationOf(Loc2));
        Log('Location %s is at %d,%d (between %s and %s)',
                  [LocName, Result.X, Result.y, Loc1, Loc2]);
      end
      else
      if Pos(' from ', Lines[i]) > 0 then begin
        var RelCoordX, RelCoordY: Integer;
        var RelLocName: string;
        ParseRelativeCoords(Lines[i], RelCoordX, RelCoordY, RelLocName);

        Result := LocationOf(RelLocName);
        Result.X := Result.x + RelCoordX;
        Result.Y := Result.Y + RelCoordY;

        Log('Location %s is at %d,%d (relative to %s)', [LocName, Result.X, Result.y, RelLocName]);
      end
      else
        Log('UNKNOWN LINE: ' + Lines[i]);
    end;

end;

function TSolverDay07.NamesIn(const ALine: string): TArray<string>;
{ every location mentioned in a clue, starting with the one it describes }
begin
  Result := [FirstWord(ALine)];
  if Pos(' between ', ALine) > 0 then begin
    var Loc1, Loc2: string;
    ParseBetweenLocations(ALine, Loc1, Loc2);
    Result := Result + [Loc1, Loc2];
  end
  else
  if Pos(' from ', ALine) > 0 then
    Result := Result + [LastWord(ALine)];
end;

function TSolverDay07.EquationFor(const ALine: string;
  const AColumns: TDictionary<string, Integer>): TEquation;
{ rewrite a clue with all the names on the left and a plain number on the right }
begin
  Result := Default(TEquation);
  SetLength(Result.Counts, AColumns.Count);  // all zero to start with
  var Col := AColumns[FirstWord(ALine)];

  if Pos(' is at ', ALine) > 0 then begin
    // A is at 5,9  -->  A = 5 (and 9 for y)
    var Loc := ParseExactLocation(ALine);
    Result.Counts[Col] := 1;
    Result.TotalX := Loc.X;
    Result.TotalY := Loc.Y;
  end
  else
  if Pos(' between ', ALine) > 0 then begin
    // M is between A and B  -->  2M - A - B = 0
    var Loc1, Loc2: string;
    ParseBetweenLocations(ALine, Loc1, Loc2);
    Result.Counts[Col] := 2;
    Result.Counts[AColumns[Loc1]] := -1;
    Result.Counts[AColumns[Loc2]] := -1;
  end
  else
  if Pos(' from ', ALine) > 0 then begin
    // B is +17,-161 from A  -->  B - A = 17 (and -161 for y)
    var DeltaX, DeltaY: Integer;
    var FromLoc: string;
    ParseRelativeCoords(ALine, DeltaX, DeltaY, FromLoc);
    Result.Counts[Col] := 1;
    Result.Counts[AColumns[FromLoc]] := -1;
    Result.TotalX := DeltaX;
    Result.TotalY := DeltaY;
  end
  else
    Log('UNKNOWN LINE: ' + ALine);
end;

procedure TSolverDay07.SubtractRow(var ARow: TEquation; const APivot: TEquation; const AColumn: Integer);
{ subtract just enough of APivot from ARow to make ARow's count in AColumn zero }
begin
  var Factor := ARow.Counts[AColumn] / APivot.Counts[AColumn];
  if Factor = 0 then
    Exit;
  for var Col := AColumn to High(ARow.Counts) do begin
    ARow.Counts[Col] := ARow.Counts[Col] - Factor * APivot.Counts[Col];
    if Abs(ARow.Counts[Col]) < Tiny then
      ARow.Counts[Col] := 0;  // only a rounding error is left
  end;
  ARow.TotalX := ARow.TotalX - Factor * APivot.TotalX;
  ARow.TotalY := ARow.TotalY - Factor * APivot.TotalY;
end;

function TSolverDay07.SolveFor(const ATarget: string): TLocation;
{ Finds a location that has no clue of its own, by treating all the clues as simultaneous
  equations and canceling out one name at a time (Gaussian elimination). }
begin
  var Rows: TArray<TEquation> := [];
  var TargetCol: Integer;

  // Give every name a column, with the target last so that it is the one left at the end
  var Columns := TDictionary<string, Integer>.Create;
  try
    for var Line in Lines do
      for var Name in NamesIn(Line) do
        if Name <> ATarget then
          Columns.TryAdd(Name, Columns.Count);
    TargetCol := Columns.Count;
    Columns.Add(ATarget, TargetCol);

    for var Line in Lines do
      Rows := Rows + [EquationFor(Line, Columns)];
  finally
    Columns.Free;
  end;
  Log('%d clues about %d locations', [Length(Rows), TargetCol + 1]);

  // Each pass uses one row to clear a column in all the rows below it. Rows above Used are done with.
  var Used := 0;
  for var Col := 0 to TargetCol - 1 do begin
    CheckCanceled;
    if Used > High(Rows) then
      Break;

    var Best := Used;  // the largest count gives the smallest rounding errors
    for var Row := Used + 1 to High(Rows) do
      if Abs(Rows[Row].Counts[Col]) > Abs(Rows[Best].Counts[Col]) then
        Best := Row;
    if Rows[Best].Counts[Col] = 0 then
      Continue;  // this name is already gone from the rows that are left

    var Swap := Rows[Used];
    Rows[Used] := Rows[Best];
    Rows[Best] := Swap;

    for var Row := Used + 1 to High(Rows) do
      SubtractRow(Rows[Row], Rows[Used], Col);
    Inc(Used);
  end;
  Log('Canceled out %d locations', [Used]);

  // Every column but the target's is now zero in the rows that are left
  for var Row := Used to High(Rows) do begin
    var Count := Rows[Row].Counts[TargetCol];
    if Count <> 0 then begin
      Result.X := Round(Rows[Row].TotalX / Count);
      Result.Y := Round(Rows[Row].TotalY / Count);
      Log('Location %s is at %d,%d', [ATarget, Result.X, Result.Y]);
      Exit;
    end;
  end;
  raise ENotSolvedYet.CreateFmt('The clues do not say where %s is', [ATarget]);
end;

function TSolverDay07.Part1: string;
begin
  var Shovel := LocationOf('SHOVEL');
  Result := Shovel.X.ToString + ',' + Shovel.Y.ToString;
end;

function TSolverDay07.Part2: string;
begin
  var barrel := SolveFor('X');
  Result := barrel.X.ToString + ',' + barrel.Y.ToString;
end;

end.
