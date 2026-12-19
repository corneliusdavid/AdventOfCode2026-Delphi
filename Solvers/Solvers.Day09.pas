unit Solvers.Day09;

interface

uses
  Solvers.Core;

type
  TCompSides = (osLeftRight,
                osUpDown,
                osLeftUp,
                osLeftBottom,
                osRightUp,
                osRightBottom,
                osTooMany,
                osNone);
  TCompSide = (csTop, csLeft, csRight, csBottom, csNone);

  TSolverDay09 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  private
    Mainboard: TArray<Tarray<Char>>;
    ReplacePasses: Integer;
    procedure InitMainboard;
    procedure ClearMainboard;
    function  CharToGraphic(c: Char): Char;
    procedure DisplayMainboard(const Title: string);
    function  AtTop(const y: Integer): Boolean;
    function  AtLeft(const x: Integer): Boolean;
    function  AtRight(const x: Integer): Boolean;
    function  AtBottom(const y: Integer): Boolean;
    function  BelowTop(const y: Integer): Boolean;
    function  InsideLeft(const x: Integer): Boolean;
    function  InsideRight(const x: Integer): Boolean;
    function  AboveBottom(const y: Integer): Boolean;
    function  CharLeft(const y, x: Integer): Char;
    function  CharAbove(const y, x: Integer): Char;
    function  CharRight(const y, x: Integer): Char;
    function  CharBelow(const y, x: Integer): Char;
    function  BlockedLeft(const y, x: Integer): Boolean;
    function  BlockedRight(const y, x: Integer): Boolean;
    function  BlockedAbove(const y, x: Integer): Boolean;
    function  BlockedBelow(const y, x: Integer): Boolean;
    function  CanConnectUp(const y, x: Integer): Boolean;
    function  CanConnectLeft(const y, x: Integer): Boolean;
    function  CanConnectRight(const y, x: Integer): Boolean;
    function  CanConnectBelow(const y, x: Integer): Boolean;
    function  FindOpenSides(const y, x: Integer): TCompSides;
    function  FindConnectingSides(const y, x: Integer): TCompSides;
    procedure ReplaceDamagedComponents;
    procedure DeduceMissingComponenets;
    function  FindNearbyConnector(const y, x: Integer): TCompSide;
    function  CalculateCost: Int64;
  end;

implementation

uses
  System.SysUtils, System.Math, System.StrUtils;

class function TSolverDay09.Day: Integer;
begin
  Result := 9;
end;

class function TSolverDay09.Title: string;
begin
  Result := 'Peaceful Parlor';
end;

class function TSolverDay09.Description: string;
begin
  Result := 'Restore damaged mainboard';
end;

procedure TSolverDay09.InitMainboard;
begin
  SetLength(Mainboard, Length(Lines));
  for var y := 0 to High(Lines) do
    Mainboard[y] := Lines[y].ToCharArray;
end;

function TSolverDay09.AboveBottom(const y: Integer): Boolean;
begin
  Result := y < Length(Mainboard) - 1;
end;

function TSolverDay09.AtBottom(const y: Integer): Boolean;
begin
  Result := y = Length(Mainboard) - 1;
end;

function TSolverDay09.AtLeft(const x: Integer): Boolean;
begin
  Result := x = 0;
end;

function TSolverDay09.AtRight(const x: Integer): Boolean;
begin
  Result := x = Length(Mainboard[0]) - 1;
end;

function TSolverDay09.AtTop(const y: Integer): Boolean;
begin
  Result := y = 0;
end;

function TSolverDay09.BelowTop(const y: Integer): Boolean;
begin
  Result := y > 0;
end;

function TSolverDay09.BlockedAbove(const y, x: Integer): Boolean;
begin
  Result := AtTop(y) or CharInSet(CharAbove(y, x), ['#', '-','L','J']);
end;

function TSolverDay09.BlockedBelow(const y, x: Integer): Boolean;
begin
  Result := AtBottom(y) or CharInSet(CharBelow(y, x), ['#', '-','F','7']);
end;

function TSolverDay09.BlockedLeft(const y, x: Integer): Boolean;
begin
  Result := AtLeft(x) or CharInSet(CharLeft(y, x), ['#', '|','7','J']);
end;

function TSolverDay09.BlockedRight(const y, x: Integer): Boolean;
begin
  Result := AtRight(x) or CharInSet(CharRight(y, x), ['#', '|','F','L']);
end;

function TSolverDay09.InsideLeft(const x: Integer): Boolean;
begin
  Result := x > 0;
end;

function TSolverDay09.InsideRight(const x: Integer): Boolean;
begin
  Result := x < Length(Mainboard[0]) - 1;
end;

function TSolverDay09.CanConnectBelow(const y, x: Integer): Boolean;
begin
  Result := AboveBottom(y) and CharInSet(CharBelow(y, x), ['L','J','|']);
end;

function TSolverDay09.CanConnectLeft(const y, x: Integer): Boolean;
begin
  Result := InsideLeft(x) and CharInSet(CharLeft(y, x), ['F','L','-']);
end;

function TSolverDay09.CanConnectRight(const y, x: Integer): Boolean;
begin
  Result := InsideRight(x) and CharInSet(CharRight(y, x), ['7','J','-']);
end;

function TSolverDay09.CanConnectUp(const y, x: Integer): Boolean;
begin
  Result := BelowTop(y) and CharInSet(CharAbove(y, x), ['7','F','|']);
end;

function TSolverDay09.CharAbove(const y, x: Integer): Char;
begin
  Result := if BelowTop(y) then Mainboard[y-1][x] else ' ';
end;

function TSolverDay09.CharBelow(const y, x: Integer): Char;
begin
  Result := if AboveBottom(y) then Mainboard[y+1][x] else ' ';
end;

function TSolverDay09.CharLeft(const y, x: Integer): Char;
begin
  Result := if InsideLeft(x) then Mainboard[y][x-1] else ' ';
end;

function TSolverDay09.CharRight(const y, x: Integer): Char;
begin
  Result := if InsideRight(x) then Mainboard[y][x+1] else ' ';
end;

function TSolverDay09.CharToGraphic(c: Char): Char;
begin
  case c of
    '-': Result := #$2500;  // horizontal
    '|': Result := #$2502;  // vertical
    'F': Result := #$250C;  // corner: right + down
    '7': Result := #$2510;  // corner: left + down
    'L': Result := #$2514;  // corner: right + up
    'J': Result := #$2518;  // corner: left + up
    '#': Result := #$2588;  // solid block
    '.': Result := #$00B7;  // small centered dot
  else
    Result := c;
  end;
end;

procedure TSolverDay09.ClearMainboard;
begin
  SetLength(Mainboard, 0);
end;

procedure TSolverDay09.DisplayMainboard(const Title: string);
const
  MaxDispSize = 40;
var
  Msg: string;
  Width: Integer;
begin
  Msg := Title;
  if Length(Mainboard) > MaxDispSize then
    Msg := Msg + Format(' (cut off at %d)', [MaxDispSize]);

  Log(Msg);
  Width := Min(MaxDispSize, Length(Mainboard));
  for var y := 0 to Width-1 do begin
    Msg := DupeString('  ', Width);
    for var x := 0 to Width-1 do begin
      Msg[x*2+1] := CharToGraphic(Mainboard[y][x]);
      if CharInSet(Mainboard[y][x], ['-','F','L']) then
        Msg[x*2+2] := #$2500;
    end;
    Log(msg);
  end;
end;

function TSolverDay09.FindConnectingSides(const y, x: Integer): TCompSides;
begin
  if CanConnectLeft(y, x) and CanConnectUp(y, x) then
    Result := osLeftUp
  else if CanConnectLeft(y, x) and CanConnectRight(y, x) then
    Result := osLeftRight
  else if CanConnectUp(y, x) and CanConnectRight(y, x) then
    Result := osRightUp
  else if CanConnectLeft(y, x) and CanConnectBelow(y, x) then
    Result := osLeftBottom
  else if CanConnectRight(y, x) and CanConnectBelow(y, x) then
    Result := osRightBottom
  else if CanConnectUp(y, x) and CanConnectBelow(y, x) then
    Result := osUpDown
  else
    Result := osNone;
end;

function TSolverDay09.FindOpenSides(const y, x: Integer): TCompSides;
var
  TopBlocked: Boolean;
  LeftBlocked: Boolean;
  RightBlocked: Boolean;
  BottomBlocked: Boolean;
begin
  TopBlocked := BlockedAbove(y, x);
  BottomBlocked := BlockedBelow(y, x);

  LeftBlocked := BlockedLeft(y, x);
  RightBlocked := BlockedRight(y, x);

  if TopBlocked and BottomBlocked and
     ((CharLeft(y,x) = '.') or CanConnectLeft(y, x)) and
     ((CharRight(y, x) = '.') or CanConnectRight(y, x)) then
    Result := osLeftRight
  else if TopBlocked and LeftBlocked and
          ((CharBelow(y, x) = '.') or CanConnectBelow(y, x)) and
          ((CharRight(y, x) = '.') or CanConnectRight(y, x)) then
    Result := osRightBottom
  else if TopBlocked and RightBlocked and
          ((CharBelow(y, x) = '.') or CanConnectBelow(y, x)) and
          ((CharLeft(y, x) = '.') or CanConnectLeft(y, x)) then
    Result := osLeftBottom
  else if LeftBlocked and RightBlocked and
          ((CharAbove(y, x) = '.') or CanConnectUp(y, x)) and
          ((CharBelow(y, x) = '.') or CanConnectBelow(y, x)) then
    Result := osUpDown
  else if LeftBlocked and BottomBlocked and
          ((CharAbove(y, x) = '.') or CanConnectUp(y, x)) and
          ((CharRight(y, x) = '.') or CanConnectRight(y, x)) then
    Result := osRightUp
  else if RightBlocked and BottomBlocked and
          ((CharAbove(y, x) = '.') or CanConnectUp(y, x)) and
          ((CharLeft(y, x) = '.') or CanConnectLeft(y, x)) then
    Result := osLeftUp
  else
    Result := osTooMany;
end;

procedure TSolverDay09.ReplaceDamagedComponents;
var
  DamagedComponents: Integer;
  LastDamagedCount: Integer;
  OpenSides: TCompSides;
  ConnectSides: TCompSides;
begin
  ReplacePasses := 0;
  DamagedComponents := 0;

  repeat
    Inc(ReplacePasses);
    LastDamagedCount := DamagedComponents;
    DamagedComponents := 0;

    for var y := 0 to Length(Mainboard) - 1 do begin
      for var x := 0 to Length(Mainboard[y]) - 1 do begin
        if Mainboard[y][x] = '.' then begin
          OpenSides := FindOpenSides(y, x);
          case OpenSides of
            osLeftRight:   Mainboard[y][x] := '-';
            osUpDown:      Mainboard[y][x] := '|';
            osLeftUp:      Mainboard[y][x] := 'J';
            osLeftBottom:  Mainboard[y][x] := '7';
            osRightUp:     Mainboard[y][x] := 'L';
            osRightBottom: Mainboard[y][x] := 'F';
          else
            begin
              ConnectSides := FindConnectingSides(y, x);
              case ConnectSides of
                osLeftRight:   Mainboard[y][x] := '-';
                osUpDown:      Mainboard[y][x] := '|';
                osLeftUp:      Mainboard[y][x] := 'J';
                osLeftBottom:  Mainboard[y][x] := '7';
                osRightUp:     Mainboard[y][x] := 'L';
                osRightBottom: Mainboard[y][x] := 'F';
              else
                Inc(DamagedComponents);
              end;
            end;
          end;
        end;
      end;
    end;

  until (DamagedComponents = 0) or (LastDamagedCount = DamagedComponents)
end;

function TSolverDay09.FindNearbyConnector(const y, x: Integer): TCompSide;
{ returns the first connecting side found surrounding the current location }
begin
  if CanConnectUp(y, x) then
    Result := csTop
  else if CanConnectLeft(y, x) then
    Result := csLeft
  else if CanConnectRight(y, x) then
    Result := csRight
  else if CanConnectBelow(y, x) then
    Result := csBottom
  else
    Result := csNone;
end;

procedure TSolverDay09.DeduceMissingComponenets;
var
  DamagedComponents: Integer;
  LastDamagedCount: Integer;
begin
  ReplacePasses := 0;
  DamagedComponents := 0;

  repeat
    Inc(ReplacePasses);
    LastDamagedCount := DamagedComponents;
    DamagedComponents := 0;

    for var y := 0 to Length(Mainboard) - 1 do begin
      for var x := 0 to Length(Mainboard[y]) - 1 do begin
        if Mainboard[y][x] = '.' then begin
          case FindNearbyConnector(y, x) of
            csTop:
              if (not BlockedBelow(y, x)) and CanConnectBelow(y+1,x) then begin
                Mainboard[y][x] := '|';
                Mainboard[y+1][x] := '|';
              end;
            csLeft:
              if (not BlockedRight(y, x)) and CanConnectRight(y, x+1) then begin
                Mainboard[y][x] := '-';
                Mainboard[y][x+1] := '-';
              end;
            csRight:
              if (not BlockedLeft(y, x)) and CanConnectLeft(y, x-1) then begin
                Mainboard[y][x] := '-';
                Mainboard[y][x-1] := '-';
              end;
            csBottom:
              if (not BlockedAbove(y, x)) and CanConnectUp(y-1, x) then begin
                Mainboard[y][x] := '|';
                Mainboard[y-1][x] := '|';
              end;
          end;
        end;
      end;
    end;

  until (DamagedComponents = 0) or (LastDamagedCount = DamagedComponents)
end;

function TSolverDay09.CalculateCost: Int64;

  function PositionFactor(const y, x: Integer): Int64;
  begin
    Result := 1 + y + 1000 * x;
  end;

begin
  Result := 0;

  // calculate microseconds to print
  for var y := 0 to High(Mainboard) do begin
    for var x := 0 to High(Mainboard[0]) do begin
      var xyTime: Int64;
      case Mainboard[y][x] of
        '|': xyTime := 2 * PositionFactor(y, x);
        '-': xyTime := 3 * PositionFactor(y, x);
        'F': xyTime := 5 * PositionFactor(y, x);
        '7': xyTime := 7 * PositionFactor(y, x);
        'L': xyTime := 11 * PositionFactor(y, x);
        'J': xyTime := 13 * PositionFactor(y, x);
      else
        xyTime := 0;
      end;
      Result := Result + xyTime;
    end;
  end;

  Log('The answer is how many microseconds it will take to print');
end;

function TSolverDay09.Part1: string;
begin
  InitMainboard;
  try
    DisplayMainboard('Original');
    ReplaceDamagedComponents;
    DisplayMainboard(Format('Fixed as many as possible after %d passes', [ReplacePasses]));

    Result := CalculateCost.ToString;
  finally
    ClearMainboard;
  end;
end;

function TSolverDay09.Part2: string;
var
  LastReplaced: Integer;
begin
  InitMainboard;
  try
    ReplaceDamagedComponents;
    DisplayMainboard('After fixing obvious ones');
    repeat
      LastReplaced := ReplacePasses;
      DeduceMissingComponenets;
      ReplaceDamagedComponents;
    until LastReplaced = ReplacePasses;
    DisplayMainboard('After fixing other connectors');

    Result := CalculateCost.ToString;
  finally
    ClearMainboard;
  end;
end;

end.
