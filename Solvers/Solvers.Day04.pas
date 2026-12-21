unit Solvers.Day04;

interface

uses
  Solvers.Core;

type
  TSolverDay04 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  private
    function CanRepeat(const ABarcode: string; const ASize: Integer): Boolean;
    function FewestInstructions(const ABarcode: string): Integer;
  end;

implementation

uses
  System.SysUtils;

class function TSolverDay04.Day: Integer;
begin
  Result := 4;
end;

class function TSolverDay04.Title: string;
begin
  Result := 'Perilous Pier';
end;

class function TSolverDay04.Description: string;
begin
  Result := 'Write the Shortest Barcode Instructions';
end;

function TSolverDay04.CanRepeat(const ABarcode: string; const ASize: Integer): Boolean;
{ can some sequence of ASize instructions, repeated, produce this barcode? }
const
  ILLEGIBLE = '?';
var
  Instructions: string;
begin
  Instructions := StringOfChar(ILLEGIBLE, ASize);
  for var i := 1 to Length(ABarcode) do
    if ABarcode[i] <> ILLEGIBLE then begin
      var Slot := (i - 1) mod ASize + 1;
      if Instructions[Slot] = ILLEGIBLE then
        Instructions[Slot] := ABarcode[i]
      else if Instructions[Slot] <> ABarcode[i] then
        Exit(False);
    end;
  Result := True;
end;

function TSolverDay04.FewestInstructions(const ABarcode: string): Integer;
begin
  Result := 1;
  while not CanRepeat(ABarcode, Result) do
    Inc(Result);
end;

function TSolverDay04.Part1: string;
var
  Total: Integer;
begin
  Total := 0;
  for var Barcode in Lines do begin
    var Fewest := FewestInstructions(Barcode);
    Log('%s needs %d', [Barcode, Fewest]);
    Inc(Total, Fewest);
  end;
  Result := Total.ToString;
end;

function TSolverDay04.Part2: string;
var
  Total: Integer;
  SingleLine: string;
begin
  SingleLine := EmptyStr;
  for var i := 0 to Length(Lines) - 1 do
    SingleLine := SingleLine + Lines[i];

  Total := FewestInstructions(SingleLine);
  Log('%s needs %d', [SingleLine, Total]);

  Result := Total.ToString;
end;

end.
