unit Solvers.Day12;

interface

uses
  Solvers.Core, Solvers.Grid;

type
  TRoom = record
    Name: Char;
    Template: TGrid<Char>;
    Pattern: TGrid<Char>;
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
  end;

implementation

uses
  SysUtils, StrUtils;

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

function TSolverDay12.Part1: string;
begin
  SetLength(RoomList, 0);
  try
    ReadRooms;

    Result := 'not finished';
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
