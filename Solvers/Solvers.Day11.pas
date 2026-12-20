unit Solvers.Day11;

interface

uses
  Solvers.Core;

type
  TSolverDay11 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  private
    procedure SplitInstruction(const ALine: string; out Instr, Cond: string);
    function  ConditionPasses(const Accumulator: Int64; const Condition: string): Boolean;
    function  CalcNewValue(const CurrValue: Int64; const Instruction: string): Int64;
  end;

implementation

uses
  System.SysUtils, System.StrUtils;

class function TSolverDay11.Day: Integer;
begin
  Result := 11;
end;

class function TSolverDay11.Title: string;
begin
  Result := 'Sprawling Warehouse';  // the puzzle's name, once it is known
end;

class function TSolverDay11.Description: string;
begin
  Result := 'Location Finder';
end;

function TSolverDay11.ConditionPasses(const Accumulator: Int64; const Condition: string): Boolean;
begin
  if Condition.IsEmpty then
    Result := True
  else begin
    var values := Condition.Split(['<','>']);
    if Length(values) <> 2 then
      raise Exception.Create('Invalid Condition: ' + Condition);
    var CheckValue := StrToInt64(Trim(values[1]));

    Result := (Condition.Contains('<') and (Accumulator < CheckValue)) or
              (Condition.Contains('>') and (Accumulator > CheckValue));
    Log('  %d %s %d: %s', [Accumulator, MidStr(Condition, 5, 1), CheckValue, IfThen(Result, 'True', 'False')]);
  end;
end;

function TSolverDay11.CalcNewValue(const CurrValue: Int64; const Instruction: string): Int64;
begin
  var parts := Instruction.Split([' ']);
  if Length(parts) <> 3 then
    raise Exception.Create('Invalid Instruction: ' + Instruction);

  var value1, value2: Int64;
  if parts[0] = 'acc' then begin
    value1 := CurrValue;
    value2 := parts[2].ToInt64;
  end else begin
    value1 := parts[0].ToInt64;
    value2 := CurrValue;
  end;

  Result := if parts[1] = '-' then value1 - value2 else value1 + value2;
end;

procedure TSolverDay11.SplitInstruction(const ALine: string; out Instr, Cond: string);
begin
  var inst := Trim(ALine.Split(['='])[1]);

  // check for conditional
  var parts := inst.Split(['if']);
  if Length(parts) < 2 then begin
    Instr := inst;
    Cond := EmptyStr;
  end else begin
    Instr := Trim(parts[0]);
    Cond := Trim(parts[1]);
  end;

  Log('Instruction: ' + inst);
  if not Cond.IsEmpty then
    Log('  Condtional: ' + Cond);
end;

function TSolverDay11.Part1: string;
begin
  var acc: Int64 := 2026;

  for var line in Lines do begin
    var Instruction, Condition: string;
    SplitInstruction(line, Instruction, Condition);
    if Condition.IsEmpty or ConditionPasses(acc, Condition) then begin
      acc := CalcNewValue(acc, Instruction);
      Log('  New Balance: %d', [acc]);
    end;
  end;

  Result := acc.ToString;
end;

function TSolverDay11.Part2: string;
begin
  Result := inherited Part2;  // replace with the solution
end;

end.
