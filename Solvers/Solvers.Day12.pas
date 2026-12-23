unit Solvers.Day12;

interface

uses
  Solvers.Core, Solvers.Grid;

type
  // same order as Dirs4 in Solvers.Grid: clockwise from up
  TDoor = (Up, Right, Down, Left);

  // fewest steps from one door of a room to another, or NoRoute
  TDoorSteps = array[TDoor, TDoor] of Int64;

  TRoom = record
    Name: Char;
    Template: TCharGrid;
    Pattern: TCharGrid;
    TemplateRooms: TIntGrid;  // Template, with each name replaced by its index in RoomList
    procedure Clear;
  end;

  TRoomList = TArray<TRoom>;

  TSolverDay12 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  private
    RoomList: TRoomList;
    procedure ReadRooms;
    function  FindRoom(const RoomName: Char): Integer;
    procedure LinkTemplates;
    function  PatternSteps(const APattern: TCharGrid): TDoorSteps;
    function  TemplateSteps(const ATemplate: TIntGrid; const ARoomSteps: TArray<TDoorSteps>): TDoorSteps;
  end;

implementation

uses
  SysUtils, StrUtils, System.Types, System.Generics.Collections;

const
  NoRoute = -1;
  ExpansionCount = 8;

{ The door in the middle of one side of a grid. }
function MiddleOfSide(const ADoor: TDoor; const AWidth, AHeight: Integer): TPoint;
begin
  case ADoor of
    TDoor.Up:    Result := Point(AWidth div 2, 0);
    TDoor.Right: Result := Point(AWidth - 1, AHeight div 2);
    TDoor.Down:  Result := Point(AWidth div 2, AHeight - 1);
  else
    Result := Point(0, AHeight div 2);
  end;
end;

function OppositeDoor(const ADoor: TDoor): TDoor;
begin
  Result := TDoor((Ord(ADoor) + 2) mod 4);
end;

class function TSolverDay12.Day: Integer;
begin
  Result := 12;
end;

class function TSolverDay12.Title: string;
begin
  Result := 'Unfathomable Workshop';
end;

class function TSolverDay12.Description: string;
begin
  Result := 'Expand Rooms on a Schematic, then';
end;

procedure TSolverDay12.ReadRooms;
var
  ReadingTemplate: Boolean;
  ReadingPattern: Boolean;
  CurrRoomIdx: Integer;
  TempLines: TArray<string>;

  procedure FinishRoom;
  begin
    RoomList[CurrRoomIdx].Pattern := CharGridFromLines(TempLines, ' ');
    SetLength(TempLines, 0);

    ReadingPattern := False;

    Log('Finished reading room %s with %d template lines and %d pattern lines',
          [RoomList[CurrRoomIdx].Name, RoomList[CurrRoomIdx].Template.Height,
                                       RoomList[CurrRoomIdx].Pattern.Height]);
  end;

begin
  CurrRoomIdx := 0;
  ReadingTemplate := False;
  ReadingPattern := False;

  // add a blank line to the end of Lines to trigger the close of the last room

  for var line in Lines do begin
    if LeftStr(line, 4) = 'Room' then begin
      // first line is the Room Name
      var RoomTitle:= line.Split(['"']);
      if Length(RoomTitle) <> 3 then
        raise Exception.Create('Invalid Room Title');
      ReadingTemplate := False;
      ReadingPattern := False;
      SetLength(TempLines, 0);

      SetLength(RoomList, Length(RoomList)+1);
      CurrRoomIdx := Length(RoomList)-1;
      RoomList[CurrRoomIdx].Name := RoomTitle[1][1];
    end else if Trim(line).IsEmpty then begin
      // blank line delineates sections
      if ReadingTemplate then begin
        // if was reading a template, save it; now read the pattern
        RoomList[CurrRoomIdx].Template := CharGridFromLines(TempLines, ' ');
        SetLength(TempLines, 0);

        ReadingTemplate := False;
        ReadingPattern := True;
      end else if ReadingPattern then begin
        // if was reading the pattern, save it; we're done with this room
        FinishRoom;
      end else begin
        // we must've just finished reading the room name
        ReadingTemplate := True;
      end;
    end else if ReadingTemplate or ReadingPattern then begin
      SetLength(TempLines, Length(TempLines)+1);
      TempLines[Length(TempLines)-1] := line;
    end;
  end;

  FinishRoom;
  Log('Read %d room templates', [Length(RoomList)]);
end;

function TSolverDay12.FindRoom(const RoomName: Char): Integer;
begin
  for var i := 0 to High(RoomList) do
    if RoomList[i].Name = RoomName then
      Exit(i);
  raise Exception.CreateFmt('Room "%s" not found', [RoomName]);
end;

procedure TSolverDay12.LinkTemplates;
begin
  for var i := 0 to High(RoomList) do begin
    var Template := RoomList[i].Template;
    var Linked := Template.SameSize<Integer>(0);
    for var y := 0 to Template.Height-1 do
      for var x := 0 to Template.Width-1 do
        Linked[x, y] := FindRoom(Template[x, y]);
    RoomList[i].TemplateRooms := Linked;
  end;
end;

{ Steps between the four doors of a room deployed in mundane mode: a plain BFS from each door. }
function TSolverDay12.PatternSteps(const APattern: TCharGrid): TDoorSteps;
begin
  var Queue := TQueue<TPoint>.Create;
  try
    for var FromDoor := Low(TDoor) to High(TDoor) do begin
      var Dist := APattern.SameSize<Integer>(NoRoute);
      var Start := MiddleOfSide(FromDoor, APattern.Width, APattern.Height);
      if APattern.At[Start] = '.' then begin
        Dist.At[Start] := 0;
        Queue.Enqueue(Start);
      end;

      while Queue.Count > 0 do begin
        var P := Queue.Dequeue;
        for var Next in APattern.Neighbors4(P) do
          if (APattern.At[Next] = '.') and (Dist.At[Next] = NoRoute) then begin
            Dist.At[Next] := Dist.At[P] + 1;
            Queue.Enqueue(Next);
          end;
      end;

      for var ToDoor := Low(TDoor) to High(TDoor) do
        Result[FromDoor, ToDoor] := Dist.At[MiddleOfSide(ToDoor, APattern.Width, APattern.Height)];
    end;
  finally
    Queue.Free;
  end;
end;

{ Steps between the four sides of a template whose rooms have the given door-to-door steps.

  A template has one outer door per room along each side, but in these puzzles only the middle one
  leads to any other outer door; the rest are dead ends. That is what lets a room of any size be
  described by four doors, so it is checked here instead of assumed.

  The moves have different costs, so a door is queued again whenever a shorter way to it is found. }
function TSolverDay12.TemplateSteps(const ATemplate: TIntGrid;
  const ARoomSteps: TArray<TDoorSteps>): TDoorSteps;
type
  TNode = record
    Room: TPoint;
    Door: TDoor;
  end;
  TDoorDist = array[TDoor] of Int64;
var
  Queue: TQueue<TNode>;
  Dist: TGrid<TDoorDist>;
  Unvisited: TDoorDist;

  procedure Reach(const ARoom: TPoint; const ADoor: TDoor; const ASteps: Int64);
  begin
    var Best := Dist.At[ARoom];
    if (Best[ADoor] = NoRoute) or (ASteps < Best[ADoor]) then begin
      Best[ADoor] := ASteps;
      Dist.At[ARoom] := Best;
      var Node: TNode;
      Node.Room := ARoom;
      Node.Door := ADoor;
      Queue.Enqueue(Node);
    end;
  end;

  function IsMiddle(const ARoom: TPoint; const ADoor: TDoor): Boolean;
  begin
    Result := ARoom = MiddleOfSide(ADoor, ATemplate.Width, ATemplate.Height);
  end;

  procedure SearchFrom(const AStart: TPoint; const AFromDoor: TDoor);
  begin
    Dist.Fill(Unvisited);
    Reach(AStart, AFromDoor, 0);
    while Queue.Count > 0 do begin
      var Node := Queue.Dequeue;
      var Steps := Dist.At[Node.Room][Node.Door];

      // through this room to its other doors
      var RoomIdx := ATemplate.At[Node.Room];
      for var Door := Low(TDoor) to High(TDoor) do
        if (Door <> Node.Door) and (ARoomSteps[RoomIdx][Node.Door, Door] <> NoRoute) then
          Reach(Node.Room, Door, Steps + ARoomSteps[RoomIdx][Node.Door, Door]);

      // one step through this door into the next room
      var NextRoom := Node.Room + Dirs4[Ord(Node.Door)];
      if ATemplate.InBounds(NextRoom) then
        Reach(NextRoom, OppositeDoor(Node.Door), Steps + 1)
      else if not ((Node.Room = AStart) and (Node.Door = AFromDoor)) then begin
        // reached another outer door
        if not (IsMiddle(AStart, AFromDoor) and IsMiddle(Node.Room, Node.Door)) then
          raise Exception.Create('A template has a route through a door that is not in the middle');
        Result[AFromDoor, Node.Door] := Steps;
      end;
    end;
  end;

begin
  for var Door := Low(TDoor) to High(TDoor) do begin
    Unvisited[Door] := NoRoute;
    for var ToDoor := Low(TDoor) to High(TDoor) do
      Result[Door, ToDoor] := NoRoute;
    Result[Door, Door] := 0;
  end;

  Dist := ATemplate.SameSize<TDoorDist>(Unvisited);
  Queue := TQueue<TNode>.Create;
  try
    for var x := 0 to ATemplate.Width-1 do begin
      SearchFrom(Point(x, 0), TDoor.Up);
      SearchFrom(Point(x, ATemplate.Height-1), TDoor.Down);
    end;
    for var y := 0 to ATemplate.Height-1 do begin
      SearchFrom(Point(0, y), TDoor.Left);
      SearchFrom(Point(ATemplate.Width-1, y), TDoor.Right);
    end;
  finally
    Queue.Free;
  end;
end;

{ The full map is far too big to draw (trillions of tiles on a side), so this never builds it.
  It works out the steps between each room's doors, then uses those to get the same thing for
  rooms made of rooms, one expansion at a time. }
function TSolverDay12.Part1: string;
begin
  SetLength(RoomList, 0);
  try
    ReadRooms;
    LinkTemplates;
    var StartRoom := FindRoom('T');

    var RoomSteps: TArray<TDoorSteps>;
    SetLength(RoomSteps, Length(RoomList));
    for var i := 0 to High(RoomList) do
      RoomSteps[i] := PatternSteps(RoomList[i].Pattern);

    // pass 0 is the starting template itself, before any expansion
    for var Expansion := 0 to ExpansionCount do begin
      var Expanded: TArray<TDoorSteps>;
      SetLength(Expanded, Length(RoomList));
      for var i := 0 to High(RoomList) do begin
        CheckCanceled;
        Expanded[i] := TemplateSteps(RoomList[i].TemplateRooms, RoomSteps);
      end;
      RoomSteps := Copy(Expanded);
      Log('After %d expansions: %d steps', [Expansion, RoomSteps[StartRoom][TDoor.Left, TDoor.Right]]);
    end;

    var Steps := RoomSteps[StartRoom][TDoor.Left, TDoor.Right];
    if Steps = NoRoute then
      raise Exception.Create('No route from the left side to the right side');
    Result := Steps.ToString;
  finally
    SetLength(RoomList, 0);
  end;
end;

function TSolverDay12.Part2: string;
begin
  SetLength(RoomList, 0);
  try

    Result := 'not finished';
  finally
    SetLength(RoomList, 0);
  end;
end;

{ TRoom }

procedure TRoom.Clear;
begin
  Name := ' ';
  Template.Fill(' ');
  Pattern.Fill(' ');
end;

end.
