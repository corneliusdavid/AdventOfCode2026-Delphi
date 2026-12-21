unit Solvers.Day06;

interface

uses
  System.Types, System.Generics.Collections,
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
  private
    FWires: TObjectDictionary<Integer, TList<Integer>>;
    procedure AddWire(const AFrom, ATo: Integer);
    procedure ReadWires;
    function StepsFrom(const AStart: Integer): TDictionary<Integer, Integer>;
    function FindMiddle: Integer;
    function MapGrid: TDictionary<Integer, TPoint>;
    function PlaceLight(const ALight: Integer; const AReal1, AReal2, AReal3: TPoint): TPoint;
  end;

implementation

uses
  System.SysUtils;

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
  Result := 'Find Control Tower''s Line-of-sight';
end;

procedure TSolverDay06.AddWire(const AFrom, ATo: Integer);
begin
  if not FWires.ContainsKey(AFrom) then
    FWires.Add(AFrom, TList<Integer>.Create);
  if not FWires[AFrom].Contains(ATo) then
    FWires[AFrom].Add(ATo);
end;

procedure TSolverDay06.ReadWires;
{ each line is "light-light,light,..."; every wire is recorded in both directions }
begin
  for var Line in Lines do begin
    var Parts := Line.Split(['-', ',']);
    var Light := Parts[0].ToInteger;
    for var i := 1 to High(Parts) do begin
      var Other := Parts[i].ToInteger;
      AddWire(Light, Other);
      AddWire(Other, Light);
    end;
  end;
end;

function TSolverDay06.StepsFrom(const AStart: Integer): TDictionary<Integer, Integer>;
{ the fewest wires to follow from AStart to reach each light (breadth-first search) }
begin
  Result := TDictionary<Integer, Integer>.Create;
  var Queue := TQueue<Integer>.Create;
  try
    Result.Add(AStart, 0);
    Queue.Enqueue(AStart);
    while Queue.Count > 0 do begin
      var Light := Queue.Dequeue;
      for var Next in FWires[Light] do
        if not Result.ContainsKey(Next) then begin
          Result.Add(Next, Result[Light] + 1);
          Queue.Enqueue(Next);
        end;
    end;
  finally
    Queue.Free;
  end;
end;

function TSolverDay06.FindMiddle: Integer;
{ the middle light is the one whose farthest corner is the nearest }
const
  CORNER_WIRES = 2;
begin
  Result := 0;
  var Farthest := TDictionary<Integer, Integer>.Create;
  try
    for var Corner in FWires.Keys do
      if FWires[Corner].Count = CORNER_WIRES then begin
        Log('Light %d is a corner', [Corner]);
        var Steps := StepsFrom(Corner);
        try
          for var Light in Steps.Keys do
            if (not Farthest.ContainsKey(Light)) or (Steps[Light] > Farthest[Light]) then
              Farthest.AddOrSetValue(Light, Steps[Light]);
        finally
          Steps.Free;
        end;
      end;

    var Best := MaxInt;
    for var Light in Farthest.Keys do
      if Farthest[Light] < Best then begin
        Best := Farthest[Light];
        Result := Light;
      end;
    Log('Light %d is at most %d steps from every corner', [Result, Best]);
  finally
    Farthest.Free;
  end;
end;

function TSolverDay06.Part1: string;
begin
  FWires := TObjectDictionary<Integer, TList<Integer>>.Create([doOwnsValues]);
  try
    ReadWires;
    Result := FindMiddle.ToString;
  finally
    FWires.Free;
  end;
end;

function TSolverDay06.MapGrid: TDictionary<Integer, TPoint>;
{ gives every light a column (X) and row (Y), with one corner at 0,0 }
const
  CORNER_WIRES = 2;
var
  CornerA, CornerB, Width: Integer;
begin
  CornerA := 0;
  for var Light in FWires.Keys do
    if FWires[Light].Count = CORNER_WIRES then begin
      CornerA := Light;
      Break;
    end;

  var StepsA := StepsFrom(CornerA);
  try
    // of the other three corners, the nearest is on the same side of the grid as corner A
    CornerB := 0;
    Width := MaxInt;
    for var Light in FWires.Keys do
      if (Light <> CornerA) and (FWires[Light].Count = CORNER_WIRES) and (StepsA[Light] < Width) then begin
        CornerB := Light;
        Width := StepsA[Light];
      end;

    var StepsB := StepsFrom(CornerB);
    try
      // A is at column 0 and B is at column Width, both on row 0, so for every light:
      //   StepsA = Row + Col   and   StepsB = Row + Width - Col
      Result := TDictionary<Integer, TPoint>.Create;
      for var Light in FWires.Keys do
        Result.Add(Light, Point((StepsA[Light] - StepsB[Light] + Width) div 2,
                                (StepsA[Light] + StepsB[Light] - Width) div 2));
    finally
      StepsB.Free;
    end;
  finally
    StepsA.Free;
  end;
end;

function TSolverDay06.PlaceLight(const ALight: Integer; const AReal1, AReal2, AReal3: TPoint): TPoint;
{ where does ALight end up, once lights 1, 2 and 3 are at the given coordinates? }
begin
  var Grid := MapGrid;
  try
    for var Light in [1, 2, 3, ALight] do
      Log('Light %d is at column %d, row %d of my map', [Light, Grid[Light].X, Grid[Light].Y]);

    // the way from light 1 to each of the others, on the map
    var To2 := Grid[2] - Grid[1];
    var To3 := Grid[3] - Grid[1];
    var ToLight := Grid[ALight] - Grid[1];

    // find A and B so that  ToLight = (A * To2 + B * To3) / Scale
    var Scale := To2.X * To3.Y - To3.X * To2.Y;
    if Scale = 0 then
      raise Exception.Create('Lights 1, 2 and 3 are in a straight line');
    var A := ToLight.X * To3.Y - To3.X * ToLight.Y;
    var B := To2.X * ToLight.Y - ToLight.X * To2.Y;

    // the same recipe works with the real coordinates, however the grid is flipped or rotated
    var Real2 := AReal2 - AReal1;
    var Real3 := AReal3 - AReal1;
    Result.X := AReal1.X + (A * Real2.X + B * Real3.X) div Scale;
    Result.Y := AReal1.Y + (A * Real2.Y + B * Real3.Y) div Scale;
  finally
    Grid.Free;
  end;
end;

function TSolverDay06.Part2: string;
const
  REAL_LIGHT = 2026;
  SAMPLE_LIGHT = 7;
var
  Place: TPoint;
begin
  FWires := TObjectDictionary<Integer, TList<Integer>>.Create([doOwnsValues]);
  try
    ReadWires;
    // the sample has its own coordinates, and no light 2026
    if FWires.ContainsKey(REAL_LIGHT) then
      Place := PlaceLight(REAL_LIGHT, Point(47, 30), Point(29, 59), Point(56, 35))
    else
      Place := PlaceLight(SAMPLE_LIGHT, Point(11, 20), Point(10, 22), Point(12, 20));
    Result := Format('%d,%d', [Place.X, Place.Y]);
  finally
    FWires.Free;
  end;
end;

end.
