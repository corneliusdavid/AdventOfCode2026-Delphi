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
    class function Description: string; override;
  private
    Buttons: array of string;
    UniqueNums: TStringList;
    NumList: TStringList;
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
    procedure PushSequence(const MaxPresses: Integer);
  end;

implementation

uses
  System.SysUtils, System.Generics.Collections, StrUtils;

class function TSolverDay05.Day: Integer;
begin
  Result := 5;
end;

class function TSolverDay05.Title: string;
begin
  Result := 'Rhythmic Factory';
end;

class function TSolverDay05.Description: string;
begin
  Result := 'Calculate Possible Timings Using Fancy Microwave Buttons';
end;

function TSolverDay05.AddUniqueNums(const CurrValue: Integer): Boolean;
{ returns true if unique and added to total }
begin
  Result := False;
  if UniqueNums.IndexOf(CurrValue.ToString) = -1 then begin
    UniqueNums.Add(CurrValue.ToString);
    TotalUniqueNums := TotalUniqueNums + CurrValue;
    NumList.Add(Format('%04d', [CurrValue]));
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
var
  tmp: string;
begin
  if Button.Length = 1 then
    tmp := AppendDigit(Button, CurrValue.ToString)
  else if Button[1] = '*' then
    tmp := MultiplyDigit(RightStr(Button, Button.Length-1), CurrValue).ToString
  else if Button[1] = '/' then
    tmp := DivideDigit(RightStr(Button, Button.Length-1), CurrValue).ToString
  else if Pos('->', Button) > 0 then
    tmp := ReplaceDigits(Button[1], Button[4], CurrValue.ToString)
  else if LowerCase(Button) = 'oct' then
    tmp := ToOctal(CurrValue.ToString)
  else if LowerCase(Button) = 'bksp' then
    tmp := DelLastDigit(CurrValue.ToString)
  else
    tmp := '     ';

  Result := if tmp.Length > 4 then CurrValue else tmp.ToInteger;
end;

procedure TSolverDay05.PushSequence(const MaxPresses: Integer);
{ Instead of trying every sequence of button presses (9 buttons ^ 9 presses = 387 million),
  track only the set of distinct values reachable after each press. Only the current value
  matters, so two sequences that land on the same value would produce identical results
  from then on.

  A value only needs exploring the first time it's reached: if it shows up again on a
  later press, it has fewer presses left, so everything it could reach is already covered.

  PushButton caps values at 4 digits, so there are at most 10,000 possible values. }
const
  MaxValue = 9999;
var
  Seen: array[0..MaxValue] of Boolean;
  Paths: array[0..MaxValue] of string;   // first button sequence found for each value (for logging)
  Current, Next, Tmp: TList<Integer>;
begin
  FillChar(Seen, SizeOf(Seen), 0);

  Current := TList<Integer>.Create;
  Next := TList<Integer>.Create;
  try
    Current.Add(0);   // start at 0, no buttons pushed
    Paths[0] := EmptyStr;

    for var Press := 1 to MaxPresses do begin
      Next.Clear;

      for var v in Current do
        for var b := 0 to Length(Buttons) - 1 do begin
          var NewValue := PushButton(Buttons[b], v);
          if not Seen[NewValue] then begin
            Seen[NewValue] := True;
            Paths[NewValue] := Paths[v] + '[' + Buttons[b] + ']';
            AddUniqueNums(NewValue);
            Log('%5d: %s', [NewValue, Paths[NewValue]]);
            Next.Add(NewValue);
          end;
        end;

      Log('After press %d: %d new values', [Press, Next.Count]);
      if Next.Count = 0 then
        Break;   // nothing new reachable; more presses won't help

      // the newly reached values become the starting points for the next press
      Tmp := Current;
      Current := Next;
      Next := Tmp;
    end;
  finally
    Next.Free;
    Current.Free;
  end;
end;

function TSolverDay05.Part1: string;
var
  CurrValue: Integer;
begin
  ReadButtons;
  TotalUniqueNums := 0;
  UniqueNums := TStringList.Create;
  NumList := TStringList.Create;
  NumList.Sorted := True;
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

    for var i := 0 to NumList.Count - 1 do
      Log('%s', [NumList[i]]);
  finally
    UniqueNums.Free;
    NumList.Free;
  end;

  Result := TotalUniqueNums.ToString;
end;

function TSolverDay05.Part2: string;
begin
  ReadButtons;
  TotalUniqueNums := 0;
  UniqueNums := TStringList.Create;
  NumList := TStringList.Create;
  NumList.Sorted := True;
  try
    PushSequence(MaxInt);   // keep pressing until no new values are reachable
    for var i := 0 to NumList.Count - 1 do
      Log('%s', [NumList[i]]);
  finally
    UniqueNums.Free;
    NumList.Free;
  end;

  Result := TotalUniqueNums.ToString;
end;

end.
