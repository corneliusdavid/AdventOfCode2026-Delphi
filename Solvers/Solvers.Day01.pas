unit Solvers.Day01;

interface

uses
  Solvers.Core;

type
  TSolverDay01 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
  private
    procedure InitNumberList;
    procedure LogNumberList;
    procedure FreeNumberList;
  end;

implementation

uses
  System.SysUtils,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param, FireDAC.Stan.Error,
  FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf, Data.DB, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client;

var
  Nums: TFDMemTable;

class function TSolverDay01.Day: Integer;
begin
  Result := 1;
end;

class function TSolverDay01.Title: string;
begin
  Result := 'Contraptions, Gizmos, and Apparatuses';  // the puzzle's name, once it is known
end;

procedure TSolverDay01.FreeNumberList;
begin
  Nums.Close;
  Nums.Free;
end;

procedure TSolverDay01.InitNumberList;
var
  count: Integer;
begin
  Nums := TFDMemTable.Create(nil);
  Nums.FieldDefs.Add('ID', ftString, 4, True);
  Nums.FieldDefs.Add('Count', ftInteger);
  with Nums.Indexes.Add do begin
    Name := 'ByID';
    Fields := 'ID';
    Active := True;
  end;
  with Nums.Indexes.Add do begin
    Name := 'ByCount';
    Fields := 'Count';
    Active := True;
  end;
  Nums.Open;

  Nums.IndexName := 'ByID';
  for var i := 0 to Length(Lines) - 1 do begin
    if Nums.FindKey([Lines[i]]) then begin
      Nums.Edit;
      Nums.FieldByName('Count').AsInteger := Nums.FieldByName('Count').AsInteger + 1;
      Nums.Post;
      Log('Another %s found', [Lines[i]]);
    end else begin
      Nums.InsertRecord([Lines[i], 1]);
      Log('Found first %s', [Lines[i]]);
    end;
  end;

  Log('Number of unique numbers: %d out of %d lines', [Nums.RecordCount, Length(Lines)]);
end;

procedure TSolverDay01.LogNumberList;
begin
  Nums.First;
  while not Nums.Eof do begin
    Log('Found %d instances of %s', [Nums.FieldByName('Count').AsInteger,
                                     Nums.FieldByName('ID').AsString]);
    Nums.Next;
  end;
end;

function TSolverDay01.Part1: string;
var
  TopIDS: array[1..3] of Integer;
  Counts: array[1..3] of Integer;
begin
  InitNumberList;
  try
    LogNumberList;
    if Nums.RecordCount < 3 then begin
      Log('ERROR: list doesn''t have at least 3 IDs');
      Exit;
    end;

    Nums.IndexName := 'ByCount';
    Nums.Last;
    TopIDs[1] := Nums.FieldByName('ID').AsInteger;
    Counts[1] := Nums.FieldByName('Count').AsInteger;
    Nums.Prior;
    TopIDs[2] := Nums.FieldByName('ID').AsInteger;
    Counts[2] := Nums.FieldByName('Count').AsInteger;
    Nums.Prior;
    TopIDs[3] := Nums.FieldByName('ID').AsInteger;
    Counts[3] := Nums.FieldByName('Count').AsInteger;

    Log('Top Three IDs: %d(%d), %d(%d), %d(%d)',
         [TopIDs[1], Counts[1], TopIDs[2], Counts[2], TopIDs[3], Counts[3]]);

    Result := IntToStr(TopIDs[1] * TopIDs[2] * TopIDs[3]);
  finally
    FreeNumberList;
  end;
end;

function TSolverDay01.Part2: string;
var
  BottomIDS: array[1..3] of Integer;
  Counts: array[1..3] of Integer;
begin
  InitNumberList;
  try
    LogNumberList;
    if Nums.RecordCount < 3 then begin
      Log('ERROR: list doesn''t have at least 3 IDs');
      Exit;
    end;

    Nums.IndexName := 'ByCount';
    Nums.First;
    BottomIDS[1] := Nums.FieldByName('ID').AsInteger;
    Counts[1] := Nums.FieldByName('Count').AsInteger;
    Nums.Next;
    BottomIDS[2] := Nums.FieldByName('ID').AsInteger;
    Counts[2] := Nums.FieldByName('Count').AsInteger;
    Nums.Next;
    BottomIDS[3] := Nums.FieldByName('ID').AsInteger;
    Counts[3] := Nums.FieldByName('Count').AsInteger;

    Log('Bottom Three IDs: %d(%d), %d(%d), %d(%d)',
         [BottomIDS[1], Counts[1], BottomIDS[2], Counts[2], BottomIDS[3], Counts[3]]);

    Result := IntToStr(BottomIDS[1] * BottomIDS[2] * BottomIDS[3]);
  finally
    FreeNumberList;
  end;
end;

end.
