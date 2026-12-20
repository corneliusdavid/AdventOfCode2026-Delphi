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
  TSide = (sdUp, sdRight, sdDown, sdLeft);
  TSides = set of TSide;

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
    Forbidden: TArray<TArray<TSides>>;  // per cell: sides proven OFF (part 2)
    ReplacePasses: Integer;
    TotalCells: Integer;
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
    function  ForbidBetween(const y1, x1, y2, x2: Integer): Boolean;
    function  CanConnectUp(const y, x: Integer): Boolean;
    function  CanConnectLeft(const y, x: Integer): Boolean;
    function  CanConnectRight(const y, x: Integer): Boolean;
    function  CanConnectBelow(const y, x: Integer): Boolean;
    function  FindOpenSides(const y, x: Integer): TCompSides;
    function  FindConnectingSides(const y, x: Integer): TCompSides;
    procedure ReplaceDamagedComponents;
    function  DeduceMissingComponents: Integer;
    function  CalculateCost: Int64;
  end;

implementation

uses
  System.SysUtils, System.Math, System.StrUtils;

const
  // row/column offset to the neighbour on each side
  SideDY: array[TSide] of Integer = (-1, 0, 1,  0);  // sdUp, sdRight, sdDown, sdLeft
  SideDX: array[TSide] of Integer = ( 0, 1, 0, -1);

  // the matching side as seen from that neighbour
  OppositeSide: array[TSide] of TSide = (sdDown, sdLeft, sdUp, sdRight);

function PipeExits(const c: Char): TSides;
{ the two sides a pipe connects through; [] for '.', '#' or anything else }
begin
  case c of
    '|': Result := [sdUp, sdDown];
    '-': Result := [sdLeft, sdRight];
    'L': Result := [sdUp, sdRight];
    'J': Result := [sdUp, sdLeft];
    '7': Result := [sdLeft, sdDown];
    'F': Result := [sdRight, sdDown];
  else
    Result := [];
  end;
end;

function OtherExit(const c: Char; const CameFrom: TSide; out ExitSide: TSide): Boolean;
{ the side a pipe is left through when it was entered through CameFrom;
  returns False if the pipe has no other exit }
var
  Remaining: TSides;
begin
  Remaining := PipeExits(c) - [CameFrom];
  Result := Remaining <> [];
  ExitSide := sdUp;
  for var s in Remaining do
    ExitSide := s;
end;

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
  TotalCells := 0;
  SetLength(Mainboard, Length(Lines));
  SetLength(Forbidden, Length(Lines));
  for var y := 0 to High(Lines) do begin
    Mainboard[y] := Lines[y].ToCharArray;
    SetLength(Forbidden[y], Length(Mainboard[y]));
    for var x := 0 to High(Forbidden[y]) do begin
      Forbidden[y][x] := [];
      if Mainboard[y][x] <> '#' then
        Inc(TotalCells);
    end;
  end;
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
  Result := AtTop(y) or (sdUp in Forbidden[y][x]) or
            CharInSet(CharAbove(y, x), ['#', '-','L','J']);
end;

function TSolverDay09.BlockedBelow(const y, x: Integer): Boolean;
begin
  Result := AtBottom(y) or (sdDown in Forbidden[y][x]) or
            CharInSet(CharBelow(y, x), ['#', '-','F','7']);
end;

function TSolverDay09.BlockedLeft(const y, x: Integer): Boolean;
begin
  Result := AtLeft(x) or (sdLeft in Forbidden[y][x]) or
            CharInSet(CharLeft(y, x), ['#', '|','7','J']);
end;

function TSolverDay09.BlockedRight(const y, x: Integer): Boolean;
begin
  Result := AtRight(x) or (sdRight in Forbidden[y][x]) or
            CharInSet(CharRight(y, x), ['#', '|','F','L']);
end;

function TSolverDay09.ForbidBetween(const y1, x1, y2, x2: Integer): Boolean;
{ marks the shared side of two neighbouring cells as OFF, on both cells;
  returns True if it wasn't already forbidden }
var
  Side1, Side2: TSide;
begin
  if (y2 = y1 - 1) and (x2 = x1) then begin
    Side1 := sdUp;
    Side2 := sdDown;
  end else if (y2 = y1 + 1) and (x2 = x1) then begin
    Side1 := sdDown;
    Side2 := sdUp;
  end else if (y2 = y1) and (x2 = x1 - 1) then begin
    Side1 := sdLeft;
    Side2 := sdRight;
  end else if (y2 = y1) and (x2 = x1 + 1) then begin
    Side1 := sdRight;
    Side2 := sdLeft;
  end else
    raise Exception.CreateFmt('ForbidBetween: (%d,%d) and (%d,%d) are not neighbours',
                              [y1, x1, y2, x2]);

  Result := not (Side1 in Forbidden[y1][x1]);
  Include(Forbidden[y1][x1], Side1);
  Include(Forbidden[y2][x2], Side2);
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
  SetLength(Forbidden, 0);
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
     (not LeftBlocked) and
     (not RightBlocked) then
    Result := osLeftRight
  else if TopBlocked and LeftBlocked and
          (not BottomBlocked) and
          (not RightBlocked) then
    Result := osRightBottom
  else if TopBlocked and RightBlocked and
          (not BottomBlocked) and
          (not LeftBlocked) then
    Result := osLeftBottom
  else if LeftBlocked and RightBlocked and
          (not TopBlocked) and
          (not BottomBlocked) then
    Result := osUpDown
  else if LeftBlocked and BottomBlocked and
          (not TopBlocked) and
          (not RightBlocked) then
    Result := osRightUp
  else if RightBlocked and BottomBlocked and
          (not TopBlocked) and
          (not LeftBlocked) then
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

function TSolverDay09.DeduceMissingComponents: Integer;
{ rule 3: if the two loose ends of one pipe segment point into two neighbouring
  dots, joining those dots would close a loop too early, so forbid that side.
  Returns the number of sides newly forbidden. }

  function HasNeighbour(const y, x: Integer; const Side: TSide): Boolean;
  { is there a cell on this side of (y, x), i.e. not off the edge of the board? }
  begin
    case Side of
      sdUp:    Result := BelowTop(y);
      sdRight: Result := InsideRight(x);
      sdDown:  Result := AboveBottom(y);
      sdLeft:  Result := InsideLeft(x);
    else
      Result := False;
    end;
  end;

  function FindSegmentEnd(const StartY, StartX: Integer; const StartSide: TSide;
                          out EndY, EndX, SegLen: Integer): Boolean;
  { Starting at the dot (StartY, StartX), step through its StartSide into the
    pipe there and follow the segment to its other loose end. EndY/EndX is the
    dot that far end points into; SegLen counts the pipe cells walked.
    Returns False if the walk can't finish cleanly (pipe runs off the board or
    into something that doesn't connect back, or the segment is a closed loop). }
  var
    cy, cx, ny, nx: Integer;
    CameFrom, ExitSide: TSide;
    Walking: Boolean;
  begin
    Result := False;
    SegLen := 0;
    cy := StartY + SideDY[StartSide];
    cx := StartX + SideDX[StartSide];
    CameFrom := OppositeSide[StartSide];

    Walking := True;
    while Walking do begin
      Inc(SegLen);

      // keep going only while: we haven't gone round a closed loop (safety guard),
      // this pipe has an exit we didn't come in through, and it doesn't point off the board
      Walking := (SegLen <= TotalCells) and
                 OtherExit(Mainboard[cy][cx], CameFrom, ExitSide) and
                 HasNeighbour(cy, cx, ExitSide);

      if Walking then begin
        ny := cy + SideDY[ExitSide];
        nx := cx + SideDX[ExitSide];

        if Mainboard[ny][nx] = '.' then begin
          // found the other loose end
          EndY := ny;
          EndX := nx;
          Result := True;
          Walking := False;
        end else if OppositeSide[ExitSide] in PipeExits(Mainboard[ny][nx]) then begin
          // next cell is a pipe that connects back to us: step into it
          CameFrom := OppositeSide[ExitSide];
          cy := ny;
          cx := nx;
        end else
          Walking := False;  // runs into something that doesn't connect back
      end;
    end;
  end;

  function PipePointsInto(const y, x: Integer; const Side: TSide): Boolean;
  { is there a pipe on this side of (y, x) that points into it? }
  begin
    Result := HasNeighbour(y, x, Side) and
              (OppositeSide[Side] in PipeExits(Mainboard[y + SideDY[Side]][x + SideDX[Side]]));
  end;

var
  EndY, EndX, SegLen: Integer;
begin
  Result := 0;

  for var y := 0 to High(Mainboard) do
    for var x := 0 to High(Mainboard[y]) do
      if Mainboard[y][x] = '.' then
        for var Side := Low(TSide) to High(TSide) do
          // follow the segment that points into this dot from this side; if its far end
          // is a neighbouring dot, joining them would close a loop that leaves cells out
          // (segment + the two dots < all cells)
          if PipePointsInto(y, x, Side) and
             FindSegmentEnd(y, x, Side, EndY, EndX, SegLen) and
             (Abs(EndY - y) + Abs(EndX - x) = 1) and
             (SegLen + 2 < TotalCells) and
             ForbidBetween(y, x, EndY, EndX) then
            Inc(Result);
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
  ChangesMade: Integer;
begin
  InitMainboard;
  Log(Format('There are %d total cells in this grid.', [TotalCells]));
  try
    ReplaceDamagedComponents;
    DisplayMainboard('After fixing obvious ones');
    repeat
      ChangesMade := DeduceMissingComponents;
      if ChangesMade > 0 then
        ReplaceDamagedComponents;
    until ChangesMade = 0;
    DisplayMainboard('After fixing everything else');

    Result := CalculateCost.ToString;
  finally
    ClearMainboard;
  end;
end;

end.
