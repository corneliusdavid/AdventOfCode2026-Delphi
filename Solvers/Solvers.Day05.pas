unit Solvers.Day05;

interface

uses
  System.Classes,
  Solvers.Core;

type
  TSolverDay05 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
  private
    Buttons: array of string;
    UniqueNums: TStringList;
    TotalUniqueNums: Integer;
    function AddUniqueNums(const CurrValue: Integer): Boolean;
    function AppendDigit(const NewDigit: string; const CurrStr: string): string;
    function MultiplyDigit(const NewDigit: string; const CurrNum: Integer): Integer;
    function DivideDigit(const NewDigit: string; const CurrNum: Integer): Integer;
    function ReplaceDigits(const OldDigit, NewDigit: string; const CurrStr: string): string;
    function ToOctal(const CurrStr: string): string;
    function DelLastDigit(const CurrStr: string): string;
    function ParseNextButton(const CurrStr: string; var CurrPos: Integer): string;
    procedure ReadButtons;
    function PushButton(const Button: string; const CurrValue: Integer): Integer;
  end;

implementation

uses
  System.SysUtils, StrUtils;

class function TSolverDay05.Day: Integer;
begin
  Result := 5;
end;

class function TSolverDay05.Title: string;
begin
  Result := 'Fancy Microwave';
end;

function TSolverDay05.AddUniqueNums(const CurrValue: Integer): Boolean;
{ returns true if unique and added to total }
begin
  Result := False;
  if UniqueNums.IndexOf(CurrValue.ToString) = -1 then begin
    UniqueNums.Add(CurrValue.ToString);
    TotalUniqueNums := TotalUniqueNums + CurrValue;
    Result := True;
  end;
end;

function TSolverDay05.AppendDigit(const NewDigit: string; const CurrStr: string): string;
begin
  if CurrStr = '0' then
    Result := NewDigit
  else
    Result := CurrStr + NewDigit;
end;

function TSolverDay05.DelLastDigit(const CurrStr: string): string;
begin
  if CurrStr.Length = 1 then
    Result := '0'
  else
    Result := LeftStr(CurrStr, CurrStr.Length - 1);
end;

function TSolverDay05.DivideDigit(const NewDigit: string; const CurrNum: Integer): Integer;
var
  x: Integer;
begin
  if TryStrToInt(NewDigit, x) and (x > 0) then
    Result := CurrNum div x
  else
    Result := CurrNum;
end;

function TSolverDay05.MultiplyDigit(const NewDigit: string; const CurrNum: Integer): Integer;
begin
  Result := CurrNum * StrToInt(NewDigit)
end;

function TSolverDay05.ToOctal(const CurrStr: string): string;

  function IntToOct(const Num: Integer): string;
  var
    x: Integer;
  begin
    Result := EmptyStr;
    x := Num;
    repeat
      Result := Char(Ord('0') + (x and 7)) + Result;
      x := x shr 3;
    until x = 0;
  end;

var
  x: Integer;
begin
  if TryStrToInt(CurrStr, x) then
    Result := IntToOct(x)
  else
    Result := '0';
end;

function TSolverDay05.ReplaceDigits(const OldDigit, NewDigit: string; const CurrStr: string): string;
begin
  Result := CurrStr;
  for var c := 1 to CurrStr.Length do
    if CurrStr[c] = OldDigit then
      Result[c] := NewDigit[1];
end;

function TSolverDay05.ParseNextButton(const CurrStr: string; var CurrPos: Integer): string;
{ starting at the CurrPos position in CurrStr, get the instruction/digits between
  the brackets [] and move CurrPos to the position after that }
var
  BracketStart, BracketEnd: Integer;
begin
  BracketStart := 0;
  BracketEnd := 0;

  // find first [
  for var i := CurrPos to CurrStr.Length do begin
    if CurrStr[i] = '[' then
      BracketStart := i;
    if CurrStr[i] = ']' then
      BracketEnd := i;
    if (BracketStart <> 0) and (BracketEnd <> 0) then begin
      CurrPos := i;
      Break;
    end;
  end;

  if (BracketStart > 0) and (BracketEnd > 0) then
    Result := MidStr(CurrStr, BracketStart+1, BracketEnd-BracketStart-1)
  else begin
    CurrPos := CurrStr.Length;
    Result := EmptyStr;
  end;
end;

procedure TSolverDay05.ReadButtons;
var
  BtnPos: Integer;
begin
  SetLength(Buttons, 0);

  BtnPos := 1;
  repeat
    var CurrBtn := ParseNextButton(Lines[0], BtnPos);
    if Length(Trim(CurrBtn)) > 0 then begin
      SetLength(Buttons, Length(Buttons) + 1);
      Buttons[Length(Buttons)-1] := CurrBtn;
      Log('Button found: ' + CurrBtn);
    end;
  until BtnPos >= Length(Trim(Lines[0]));
end;

function TSolverDay05.PushButton(const Button: string; const CurrValue: Integer): Integer;
{  #: append if not 0, else replace
  *#: multiply
  /#: divide (integer)
  #->#: replace individual digits, or 0
  oct: convert to octal
  bksp: removes right-most digits, or leave at 0
}
begin
  if Button.Length = 1 then
    Result := AppendDigit(Button, CurrValue.ToString).ToInteger
  else if Button[1] = '*' then
    Result := MultiplyDigit(RightStr(Button, Button.Length-1), CurrValue)
  else if Button[1] = '/' then
    Result := DivideDigit(RightStr(Button, Button.Length-1), CurrValue)
  else if Pos('->', Button) > 0 then
    Result := ReplaceDigits(Button[1], Button[4], CurrValue.ToString).ToInteger
  else if LowerCase(Button) = 'oct' then
    Result := ToOctal(CurrValue.ToString).ToInteger
  else if LowerCase(Button) = 'bksp' then
    Result := DelLastDigit(CurrValue.ToString).ToInteger
  else
    Result := CurrValue;
end;

function TSolverDay05.Part1: string;
var
  CurrValue: Integer;
begin
  ReadButtons;

  UniqueNums := TStringList.Create;
  try
    for var b1 := 0 to Length(Buttons) - 1 do begin
      for var b2 := 0 to Length(Buttons) - 1 do begin
        for var b3 := 0 to Length(Buttons) - 1 do begin
          CurrValue := PushButton(Buttons[b1], 0);
          if AddUniqueNums(CurrValue) then
            Log('%5d: [%s]', [CurrValue, Buttons[b1]]);

          CurrValue := PushButton(Buttons[b2], CurrValue);
          if AddUniqueNums(CurrValue) then
            Log('%5d: [%s][%s]', [CurrValue, Buttons[b1], Buttons[b2]]);

          CurrValue := PushButton(Buttons[b3], CurrValue);
          if AddUniqueNums(CurrValue) then
            Log('%5d: [%s][%s][%s]', [CurrValue, Buttons[b1], Buttons[b2], Buttons[b3]]);
        end;
      end;
    end;
  finally
    UniqueNums.Free;
  end;

  Result := TotalUniqueNums.ToString;
end;

function TSolverDay05.Part2: string;
begin
  Result := inherited Part2;  // replace with the solution
end;

end.
