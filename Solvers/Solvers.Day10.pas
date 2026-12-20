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
    // part 2: one command moves every robot in a map
    function  CommandsToShelterAll(const AMap: TGrid<Char>): Integer;
  end;

implementation

uses
  System.SysUtils, System.Math, System.Generics.Collections;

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

{ part 2 }

{ Every robot in a map obeys the same command, so the search is over where ALL of them are at
  once. With 12 robots that is far too many combinations to try one by one, so:

  1. Each robot lives in its own maze. Number its squares and record, for every square and
     command, the square it ends up on (a wall leaves it where it is).
  2. For every group of 3 robots (fewer if the map has fewer), work out the exact fewest
     commands from EVERY combination of their positions. This is a breadth-first search run
     backwards from "all 3 on a shelter"; it is cheap because 3 robots have few combinations.
  3. The whole map can never finish sooner than its slowest group of 3. That lower bound
     steers an A* search: it tries combinations in order of "commands so far + lower bound",
     and the first one found with every robot sheltered used the fewest commands.
  A map with 3 robots or fewer is one group, so step 2 already gives its exact answer. }

const
  MaxGroupSize = 3;

type
  TShelterSearch = class
  private
    FRobots: Integer;
    FSquares: TArray<Integer>;                        // [robot] squares in its maze
    FMove: TArray<TArray<TArray<Integer>>>;           // [robot][square][command] square it ends on
    FInto: TArray<TArray<TArray<TArray<Integer>>>>;   // [robot][command][square] squares that end on it
    FIsShelter: TArray<TArray<Boolean>>;              // [robot][square]
    FStart: TArray<Integer>;                          // [robot] starting square
    FGroups: TArray<TArray<Integer>>;                 // [group] the robots in it
    FGroupCommands: TArray<TArray<Integer>>;          // [group][combination] fewest commands, -1 never
    FCheckCanceled: TProc;
    procedure BuildMazes(const AMap: TGrid<Char>);
    procedure BuildGroups(const ASize: Integer);
    function SolveGroup(const AGroup: TArray<Integer>): TArray<Integer>;
    function GroupIndex(const AGroup, AState: TArray<Integer>): Integer; inline;
    function LowerBound(const AState: TArray<Integer>): Integer;
    function KeyOf(const AState: TArray<Integer>): string;
    function StateOf(const AKey: string): TArray<Integer>;
  public
    constructor Create(const AMap: TGrid<Char>; const ACheckCanceled: TProc);
    /// <summary>
    /// <para>The fewest shared commands that put every robot on a shelter at the same moment</para>
    /// </summary>
    /// <returns>the number of commands, or -1 when it can't be done</returns>
    function Solve: Integer;
  end;

constructor TShelterSearch.Create(const AMap: TGrid<Char>; const ACheckCanceled: TProc);
begin
  inherited Create;
  FCheckCanceled := ACheckCanceled;
  BuildMazes(AMap);
  BuildGroups(Min(MaxGroupSize, FRobots));
  SetLength(FGroupCommands, Length(FGroups));
  for var g := 0 to High(FGroups) do
    FGroupCommands[g] := SolveGroup(FGroups[g]);
end;

procedure TShelterSearch.BuildMazes(const AMap: TGrid<Char>);
{ step 1: number each robot's squares (flood fill from its start) and record every move }
begin
  var Starts := AMap.FindAll('@');
  FRobots := Length(Starts);
  SetLength(FSquares, FRobots);
  SetLength(FMove, FRobots);
  SetLength(FInto, FRobots);
  SetLength(FIsShelter, FRobots);
  SetLength(FStart, FRobots);

  for var r := 0 to FRobots - 1 do begin
    var Number := AMap.SameSize<Integer>(-1);
    var Squares := TList<TPoint>.Create;
    try
      Number.At[Starts[r]] := 0;
      Squares.Add(Starts[r]);
      var i := 0;
      while i < Squares.Count do begin
        for var Dir in Dirs4 do begin
          var Next := Squares[i] + Dir;
          if AMap.InBounds(Next) and (AMap.At[Next] <> '#') and (Number.At[Next] < 0) then begin
            Number.At[Next] := Squares.Count;
            Squares.Add(Next);
          end;
        end;
        Inc(i);
      end;

      var Count := Squares.Count;
      FSquares[r] := Count;
      FStart[r] := 0;
      SetLength(FMove[r], Count, 4);
      SetLength(FInto[r], 4, Count);
      SetLength(FIsShelter[r], Count);
      for var s := 0 to Count - 1 do begin
        FIsShelter[r][s] := AMap.At[Squares[s]] = 'S';
        for var d := 0 to 3 do begin
          var Next := Squares[s] + Dirs4[d];
          var Lands := s;   // blocked by a wall: stays put
          if AMap.InBounds(Next) and (AMap.At[Next] <> '#') then
            Lands := Number.At[Next];
          FMove[r][s][d] := Lands;
          FInto[r][d][Lands] := FInto[r][d][Lands] + [s];
        end;
      end;
    finally
      Squares.Free;
    end;
  end;
end;

procedure TShelterSearch.BuildGroups(const ASize: Integer);
{ every combination of ASize robots: (0,1,2), (0,1,3) ... }
begin
  FGroups := nil;
  if ASize = 0 then
    Exit;
  var Pick: TArray<Integer>;
  SetLength(Pick, ASize);
  for var i := 0 to ASize - 1 do
    Pick[i] := i;
  while True do begin
    FGroups := FGroups + [Copy(Pick)];
    var i := ASize - 1;
    while (i >= 0) and (Pick[i] = FRobots - ASize + i) do
      Dec(i);
    if i < 0 then
      Break;
    Inc(Pick[i]);
    for var j := i + 1 to ASize - 1 do
      Pick[j] := Pick[j - 1] + 1;
  end;
end;

function TShelterSearch.GroupIndex(const AGroup, AState: TArray<Integer>): Integer;
{ the group's robots' squares as one number, like digits of a number in mixed bases }
begin
  Result := 0;
  for var r in AGroup do
    Result := Result * FSquares[r] + AState[r];
end;

function TShelterSearch.SolveGroup(const AGroup: TArray<Integer>): TArray<Integer>;
{ step 2: fewest commands from every combination of the group's squares to all sheltered,
  found backwards: start from the sheltered combinations, then everything 1 command before
  them, then 2 commands before, and so on }
begin
  var Size := Length(AGroup);
  var Total: Int64 := 1;
  for var r in AGroup do
    Total := Total * FSquares[r];
  if Total > 50000000 then
    raise Exception.CreateFmt('A group of %d robots has %d combinations: too many', [Size, Total]);

  var Combos := Integer(Total);
  SetLength(Result, Combos);
  var Queue: TArray<Integer>;
  SetLength(Queue, Combos);
  var Head := 0;
  var Tail := 0;
  var Digits: TArray<Integer>;
  SetLength(Digits, Size);

  for var Idx := 0 to Combos - 1 do begin
    var Rest := Idx;
    var AllSheltered := True;
    for var j := Size - 1 downto 0 do begin
      if not FIsShelter[AGroup[j]][Rest mod FSquares[AGroup[j]]] then
        AllSheltered := False;
      Rest := Rest div FSquares[AGroup[j]];
    end;
    if AllSheltered then begin
      Result[Idx] := 0;
      Queue[Tail] := Idx;
      Inc(Tail);
    end else
      Result[Idx] := -1;
  end;

  var Froms: TArray<TArray<Integer>>;   // per robot: the squares this command moves onto its square
  SetLength(Froms, Size);
  var Pick: TArray<Integer>;            // which of those squares, per robot
  SetLength(Pick, Size);
  while Head < Tail do begin
    var Idx := Queue[Head];
    Inc(Head);
    var Rest := Idx;
    for var j := Size - 1 downto 0 do begin
      Digits[j] := Rest mod FSquares[AGroup[j]];
      Rest := Rest div FSquares[AGroup[j]];
    end;

    for var d := 0 to 3 do begin
      var Possible := True;
      for var j := 0 to Size - 1 do begin
        Froms[j] := FInto[AGroup[j]][d][Digits[j]];
        if Length(Froms[j]) = 0 then
          Possible := False;
      end;
      if not Possible then
        Continue;

      // every combination of one "from" square per robot is a combination 1 command earlier
      for var j := 0 to Size - 1 do
        Pick[j] := 0;
      var j: Integer;
      repeat
        var Before := 0;
        for var k := 0 to Size - 1 do
          Before := Before * FSquares[AGroup[k]] + Froms[k][Pick[k]];
        if Result[Before] < 0 then begin
          Result[Before] := Result[Idx] + 1;
          Queue[Tail] := Before;
          Inc(Tail);
        end;
        j := Size - 1;
        while j >= 0 do begin
          Inc(Pick[j]);
          if Pick[j] < Length(Froms[j]) then
            Break;
          Pick[j] := 0;
          Dec(j);
        end;
      until j < 0;
    end;
  end;
end;

function TShelterSearch.LowerBound(const AState: TArray<Integer>): Integer;
{ the slowest group's exact answer; -1 when some group can never finish }
begin
  Result := 0;
  for var g := 0 to High(FGroups) do begin
    var Commands := FGroupCommands[g][GroupIndex(FGroups[g], AState)];
    if Commands < 0 then
      Exit(-1);
    if Commands > Result then
      Result := Commands;
  end;
end;

function TShelterSearch.KeyOf(const AState: TArray<Integer>): string;
{ one Char per robot holding its square number: a short dictionary key }
begin
  SetLength(Result, Length(AState));
  for var r := 0 to High(AState) do
    Result[r + 1] := Char(AState[r]);
end;

function TShelterSearch.StateOf(const AKey: string): TArray<Integer>;
begin
  SetLength(Result, Length(AKey));
  for var r := 0 to High(Result) do
    Result[r] := Ord(AKey[r + 1]);
end;

function TShelterSearch.Solve: Integer;
{ step 3: A*. Buckets[n] holds the combinations whose commands so far + lower bound = n;
  buckets are emptied in order, so nothing is tried before a cheaper possibility. }
begin
  if FRobots = 0 then
    Exit(0);
  var StartBound := LowerBound(FStart);
  if (StartBound < 0) or (Length(FGroups) = 1) then
    Exit(StartBound);   // one group is the whole map: its answer is exact

  var Best := TDictionary<string, Integer>.Create;      // combination -> fewest commands found
  var Buckets := TObjectList<TList<string>>.Create;
  try
    var StartKey := KeyOf(FStart);
    Best.Add(StartKey, 0);
    while Buckets.Count <= StartBound do
      Buckets.Add(TList<string>.Create);
    Buckets[StartBound].Add(StartKey);

    var Tried := 0;
    var Next: TArray<Integer>;
    SetLength(Next, FRobots);
    var Total := StartBound;
    while Total < Buckets.Count do begin
      var Bucket := Buckets[Total];
      while Bucket.Count > 0 do begin
        // newest first: it is furthest along, so it tends to reach the goal sooner
        var Key := Bucket.Last;
        Bucket.Delete(Bucket.Count - 1);
        var State := StateOf(Key);
        var Bound := LowerBound(State);
        var Commands := Total - Bound;
        if Best[Key] < Commands then
          Continue;   // reached more cheaply after this entry was added
        if Bound = 0 then
          Exit(Commands);   // every robot sheltered

        Inc(Tried);
        if Tried mod 4096 = 0 then
          FCheckCanceled();

        for var d := 0 to 3 do begin
          for var r := 0 to FRobots - 1 do
            Next[r] := FMove[r][State[r]][d];
          var NextBound := LowerBound(Next);
          if NextBound < 0 then
            Continue;
          var NextKey := KeyOf(Next);
          var Known: Integer;
          if Best.TryGetValue(NextKey, Known) and (Known <= Commands + 1) then
            Continue;
          Best.AddOrSetValue(NextKey, Commands + 1);
          var NextTotal := Commands + 1 + NextBound;
          while Buckets.Count <= NextTotal do
            Buckets.Add(TList<string>.Create);
          Buckets[NextTotal].Add(NextKey);
        end;
      end;
      Inc(Total);
    end;
    Result := -1;
  finally
    Buckets.Free;
    Best.Free;
  end;
end;

function TSolverDay10.CommandsToShelterAll(const AMap: TGrid<Char>): Integer;
{ fewest shared commands until every robot in the map is on a shelter at once; -1 if never }
begin
  var Search := TShelterSearch.Create(AMap,
    procedure
    begin
      CheckCanceled;
    end);
  try
    Result := Search.Solve;
  finally
    Search.Free;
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

    var MultipliedCommands: Int64 := 1;
    for var m := 0 to High(maps) do begin
      var Commands := CommandsToShelterAll(maps[m].Map);
      if Commands < 0 then
        raise Exception.CreateFmt('The robots in map %d can never all be sheltered at once', [m]);
      Log('Map %d takes %d commands to shelter all its robots', [m, Commands]);
      MultipliedCommands := MultipliedCommands * Commands;
    end;

    Result := MultipliedCommands.ToString;
  finally
    FreeRobots;
  end;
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
