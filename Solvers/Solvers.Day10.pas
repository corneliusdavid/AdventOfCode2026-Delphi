unit Solvers.Day10;

interface

uses
  System.Types,
  Solvers.Core, Solvers.Grid;

type
  TRobotMap = record
    Map: TGrid<Char>;
    TotalRobotSteps: Integer;
    procedure AddSteps(const NewSteps: Integer);
  end;
  TRobot = class
    MapNum: Integer;
    StartingPos: TPoint;
    StepsToShelter: Integer;
    constructor Create(const NewMapNum: Integer; const NewStartPos: TPoint);
  end;

  TSolverDay10 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  private
    maps: array of TRobotMap;
    robots: array of TRobot;
    procedure LoadMaps;
    procedure ReadRobotsFromMap(const MapNum: Integer);
    procedure ReadRobots;
    procedure ShowAllRobots;
    procedure FreeRobots;
    function  FindRightWall(const RobotNum: Integer): Integer;
    function  FindShelterFor(const RobotNum: Integer): TPoint;
    function  FindOpenPaths(const AMap: TGrid<Char>; const AP: TPoint): TArray<TPoint>;
    function  IsAtShelter(const AMap: TGRid<Char>; const AP: TPoint): Boolean;
    function  StepsToShelter(var AMap: TGrid<Char>; const RobotNum: Integer; const StartPos: TPoint): Integer;
  end;

implementation

uses
  System.SysUtils;

class function TSolverDay10.Day: Integer;
begin
  Result := 10;
end;

class function TSolverDay10.Title: string;
begin
  Result := 'Icy Expanse';
end;

class function TSolverDay10.Description: string;
begin
  Result := 'Shelter the Robots';
end;

function TSolverDay10.FindRightWall(const RobotNum: Integer): Integer;
begin
  Result := 0;

  var CurrMap := robots[RobotNum].MapNum;
  var StartPos := robots[RobotNum].StartingPos;

  // right wall is always just to the left of the next robot's starting position
  // unless it's the last robot in the map, then it's the map's right wall
  for var x := StartPos.X+1 to maps[CurrMap].Map.Width-1 do
    if maps[CurrMap].Map.Cells[x, StartPos.Y] = '@' then begin
      Result := x-1;
      Break;
    end;
  // if no other robot found to the right of this robot's starting position,
  // then this robot is the furthest right robot
  if Result = 0 then
    Result := maps[CurrMap].Map.Width - 1;
end;

function TSolverDay10.FindShelterFor(const RobotNum: Integer): TPoint;
begin
  // left wall is always just to the left of the starting position
  var LeftWall := robots[RobotNum].StartingPos.X - 1;
  var RightWall := FindRightWall(RobotNum);

  Result.X := 0;
  Result.Y := 0;
  var RobotMap := maps[robots[RobotNum].MapNum].Map.Clone;
  var AllShelters := RobotMap.FindAll('S');
  for var i := 0 to High(AllShelters) do
    if (AllShelters[i].x > LeftWall) and (AllShelters[i].X < RightWall) then begin
      Result := AllShelters[i];
      Break;
    end;
  if (Result.X = 0) or (Result.Y = 0) then
    raise Exception.Create('No Shelter found for robot ' + RobotNum.ToString);

  Log('Robot %d is going to shelter at %d,%d', [RobotNum, Result.X, Result.Y]);
end;

procedure TSolverDay10.FreeRobots;
begin
  for var r := 0 to High(robots) do
    robots[r].Free;

  SetLength(robots, 0);
end;

procedure TSolverDay10.LoadMaps;
{ maps are separated by blank lines; the last one may or may not have one after it }
begin
  var MapStart := 0;

  // runs one past the end so the last map is closed off; "or" short-circuits, so
  // Lines[i] is never read when i = Length(Lines)
  for var i := 0 to Length(Lines) do
    if (i = Length(Lines)) or (Length(Lines[i]) = 0) then begin
      if i > MapStart then begin  // skips repeated blank lines
        SetLength(maps, Length(Maps) + 1);
        Maps[Length(Maps)-1].Map := CharGridFromLines(Copy(Lines, MapStart, i - MapStart));
        Maps[Length(Maps)-1].TotalRobotSteps := 0;
      end;
      MapStart := i + 1;
    end;
end;

procedure TSolverDay10.ReadRobotsFromMap(const MapNum: Integer);
begin
  var Positions := maps[MapNum].Map.FindAll('@');
  for var i := 0 to High(Positions) do begin
    SetLength(robots, Length(robots)+1);
    robots[Length(robots)-1] := TRobot.Create(MapNum, Positions[i]);
  end;
end;

function TSolverDay10.FindOpenPaths(const AMap: TGrid<Char>; const AP: TPoint): TArray<TPoint>;
{ returns an array of up to 4 points that are open for the robot to travel }
{ assumes AP is already an in-bounds, valid point }
begin
  var Found := 0;
  SetLength(Result, 4);

  for var Dir in Dirs4 do begin
    var Next := AP + Dir;
    if AMap.At[Next] = '.' then begin
      Result[Found] := Next;
      Inc(Found);
    end;
  end;
  SetLength(Result, Found);
end;

function TSolverDay10.IsAtShelter(const AMap: TGRid<Char>; const AP: TPoint): Boolean;
begin
  Result := False;
  for var Dir in Dirs4 do begin
    var Next := AP + Dir;
    if AMap.At[Next] = 'S' then begin
      Result := True;
      Break;
    end;
  end;
end;

function TSolverDay10.StepsToShelter(var AMap: TGrid<Char>; const RobotNum: Integer; const StartPos: TPoint): Integer;
{ returns the number of steps needed to move a robot to a shelter }
begin
  if IsAtShelter(AMap, StartPos) then
    Result := 1
  else begin
    Result := -1;

    for var TestPoint in FindOpenPaths(AMap, StartPos) do begin
      AMap.At[TestPoint] := '*';   // mark it so that StepsToShelter doesn't go there
      var Steps := StepsToShelter(AMap, RobotNum, TestPoint);
      AMap.At[TestPoint] := '.';   // clear it now that we've checked that path
      if (Steps >= 0) and ((Result < 0) or (Steps + 1 < Result)) then
        Result := Steps + 1;
    end;
  end;
end;

procedure TSolverDay10.ShowAllRobots;
begin
  for var r := 0 to High(robots) do
    Log('Robot in map %d starts at %d,%d', [robots[r].MapNum,
                                            robots[r].StartingPos.X,
                                            robots[r].StartingPos.Y]);
end;

procedure TSolverDay10.ReadRobots;
begin
  SetLength(robots, 0);
  for var m := 0 to High(maps) do
    ReadRobotsFromMap(m);
end;

function TSolverDay10.Part1: string;
begin
  LoadMaps;
  Log('Loaded %d maps', [Length(maps)]);
  ReadRobots;

  try
    ShowAllRobots;

    for var r := 0 to High(robots) do begin
      var WorkingMap := maps[robots[r].MapNum].Map;
      robots[r].StepsToShelter := StepsToShelter(WorkingMap, r, robots[r].StartingPos);
      maps[robots[r].MapNum].AddSteps(robots[r].StepsToShelter);
      Log('Map %d, Robot %d takes %d steps to reach a shelter',
          [robots[r].MapNum, r, robots[r].StepsToShelter]);
    end;

    var MultipliedSteps: Int64 := 1;
    for var m := 0 to High(maps) do begin
      Log('Map %d''s total robot steps: %d', [m, maps[m].TotalRobotSteps]);
      MultipliedSteps := MultipliedSteps * maps[m].TotalRobotSteps;
    end;

    Result := MultipliedSteps.ToString;
  finally
    FreeRobots;
  end;

end;

function TSolverDay10.Part2: string;
begin
  LoadMaps;
  Log('Loaded %d maps', [Length(maps)]);

  ReadRobots;

  try
    ShowAllRobots;

  finally
    FreeRobots;
  end;

  Result := 'not yet solved'
end;

{ TRobot }

constructor TRobot.Create(const NewMapNum: Integer; const NewStartPos: TPoint);
begin
  MapNum := NewMapNum;
  StartingPos := NewStartPos;
  StepsToShelter := 0;
end;

{ TRobotMap }

procedure TRobotMap.AddSteps(const NewSteps: Integer);
begin
  TotalRobotSteps := TotalRobotSteps + NewSteps;
end;

end.
