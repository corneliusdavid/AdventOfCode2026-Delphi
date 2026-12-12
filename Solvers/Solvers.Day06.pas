unit Solvers.Day06;

interface

uses
  System.Generics.Collections,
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
  Result := 'Control Tower Line-of-sight';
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

function TSolverDay06.Part2: string;
begin
  Result := inherited Part2;  // replace with the solution
end;

end.
