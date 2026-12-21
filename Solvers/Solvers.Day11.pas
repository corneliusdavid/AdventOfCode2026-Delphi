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
    InPart1: Boolean;
    procedure SplitInstruction(const ALine: string; out Instr, Cond: string);
    function  ConditionPasses(const Accumulator: Int64; const Condition: string): Boolean;
    function  CalcNewValue(const CurrValue: Int64; const Instruction: string): Int64;
  end;

implementation

uses
  System.SysUtils, System.StrUtils, System.Diagnostics, System.Math,
  System.Generics.Collections, System.Generics.Defaults;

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
  Result := 'Find the ID/Location';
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
    if InPart1 then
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

  if InPart1 then begin
    Log('Instruction: ' + inst);
    if not Cond.IsEmpty then
      Log('  Condtional: ' + Cond);
  end;
end;

function TSolverDay11.Part1: string;
begin
  InPart1 := True;

  var acc: Int64 := 2026;

  for var line in Lines do begin
    var Instruction, Condition: string;
    SplitInstruction(line, Instruction, Condition);
    if Condition.IsEmpty or ConditionPasses(acc, Condition) then begin
      acc := CalcNewValue(acc, Instruction);
      if InPart1 then
        Log('  New Balance: %d', [acc]);
    end;
  end;

  Result := acc.ToString;
end;

{ part 2

  Far too many location IDs produce 2026 to try them, or even list them, one at a time
  (following them forwards or backwards both pass tens of millions within half the lines).
  So instead of IDs, follow VALUES and COUNT how many IDs share each value:

  - Keep the number line as ranges of values, each with a count: "every value from Lo to Hi
    is produced by Count different IDs so far". At the start every value is its own ID, so
    there is one range covering everything, with a count of 1.
  - Each line moves the part of every range that passes its condition: "acc + C" slides it,
    "C - acc" mirrors it. The part that fails stays where it is.
  - Where moved ranges land on top of others, their counts add up. The ranges are then
    re-cut so they don't overlap, and neighbours with equal counts are joined.

  Counts only change at condition limits and the places those limits are moved to, so there
  are never more than a few hundred ranges. At the end, the count of the range holding 2026
  is the answer.

  "All integers" is represented by -4e18..4e18. Every instruction changes a value by at most
  about 1e14, so an ID that far out can't reach 2026, and nothing overflows. }

const
  TargetItem = 2026;
  Infinity = Int64(4000000000000000000);

type
  TStep = record
    Flip: Boolean;   // True: acc := C - acc;  False: acc := acc + C
    C: Int64;
    Cond: Char;      // #0: always; '<' or '>': only when acc < K or acc > K
    K: Int64;
  end;

  /// every value from Lo to Hi is produced by Count different IDs
  TValueRange = record
    Lo, Hi: Int64;
    Count: UInt64;
  end;

  /// where a range starts (Change = +Count) or stops, just after its end (Change = -Count)
  TEdge = record
    At: Int64;
    Change: Int64;
  end;

function Moved(const ARange: TValueRange; const AStep: TStep): TValueRange;
{ the range after the step's instruction: slid by C, or mirrored into C - Hi .. C - Lo }
begin
  Result := ARange;
  if AStep.Flip then begin
    Result.Lo := AStep.C - ARange.Hi;
    Result.Hi := AStep.C - ARange.Lo;
  end else begin
    Result.Lo := ARange.Lo + AStep.C;
    Result.Hi := ARange.Hi + AStep.C;
  end;
end;

function RunStep(const ARanges: TArray<TValueRange>; const AStep: TStep): TArray<TValueRange>;
{ every range after one instruction line, re-cut so the ranges don't overlap }
begin
  var Edges := TList<TEdge>.Create;
  try
    var AddRange :=
      procedure(const R: TValueRange)
      begin
        if R.Lo > R.Hi then
          Exit;
        var E: TEdge;
        E.At := R.Lo;
        E.Change := Int64(R.Count);
        Edges.Add(E);
        E.At := R.Hi + 1;
        E.Change := -Int64(R.Count);
        Edges.Add(E);
      end;

    for var R in ARanges do begin
      if AStep.Cond = #0 then begin
        AddRange(Moved(R, AStep));
        Continue;
      end;
      var Pass := R;
      var Fail := R;
      if AStep.Cond = '<' then begin   // values below K pass
        Pass.Hi := Min(R.Hi, AStep.K - 1);
        Fail.Lo := Max(R.Lo, AStep.K);
      end else begin                   // values above K pass
        Pass.Lo := Max(R.Lo, AStep.K + 1);
        Fail.Hi := Min(R.Hi, AStep.K);
      end;
      if Pass.Lo <= Pass.Hi then
        AddRange(Moved(Pass, AStep));
      AddRange(Fail);
    end;

    // walk the edges left to right, keeping a running count, to re-cut into ranges
    Edges.Sort(TComparer<TEdge>.Construct(
      function(const A, B: TEdge): Integer
      begin
        Result := CompareValue(A.At, B.At);
      end));
    var Ranges := TList<TValueRange>.Create;
    try
      var Running: Int64 := 0;
      var i := 0;
      while i < Edges.Count do begin
        var At := Edges[i].At;
        while (i < Edges.Count) and (Edges[i].At = At) do begin
          Running := Running + Edges[i].Change;
          Inc(i);
        end;
        if i < Edges.Count then begin
          var R: TValueRange;
          R.Lo := At;
          R.Hi := Edges[i].At - 1;
          if Running < 0 then
            raise Exception.Create('More IDs than an Int64 can count');
          R.Count := UInt64(Running);
          if R.Count = 0 then
            Continue;
          if (Ranges.Count > 0) and (Ranges.Last.Hi + 1 = R.Lo) and (Ranges.Last.Count = R.Count) then begin
            var Last := Ranges.Last;
            Last.Hi := R.Hi;
            Ranges[Ranges.Count - 1] := Last;
          end else
            Ranges.Add(R);
        end;
      end;
      Result := Ranges.ToArray;
    finally
      Ranges.Free;
    end;
  finally
    Edges.Free;
  end;
end;

function TSolverDay11.Part2: string;
begin
  InPart1 := False;

  // read every line once: "acc + C", "acc - C", "C - acc" or "C + acc", maybe with a condition
  var Steps: TArray<TStep>;
  for var Line in Lines do begin
    var Instruction, Condition: string;
    SplitInstruction(Line, Instruction, Condition);
    var Parts := Instruction.Split([' ']);
    if Length(Parts) <> 3 then
      raise Exception.Create('Invalid Instruction: ' + Instruction);

    var Step: TStep;
    if Parts[0] = 'acc' then begin
      Step.Flip := False;
      Step.C := if Parts[1] = '-' then -Parts[2].ToInt64 else Parts[2].ToInt64;
    end else begin
      Step.Flip := Parts[1] = '-';
      Step.C := Parts[0].ToInt64;
    end;

    Step.Cond := #0;
    Step.K := 0;
    if not Condition.IsEmpty then begin
      var Values := Condition.Split(['<', '>']);
      if Length(Values) <> 2 then
        raise Exception.Create('Invalid Condition: ' + Condition);
      Step.Cond := if Condition.Contains('<') then '<' else '>';
      Step.K := StrToInt64(Trim(Values[1]));
    end;
    Steps := Steps + [Step];
  end;

  // at the start every value is produced by exactly one ID: itself
  var Everything: TValueRange;
  Everything.Lo := -Infinity;
  Everything.Hi := Infinity;
  Everything.Count := 1;
  var Ranges: TArray<TValueRange> := [Everything];
  var MostRanges := 1;
  for var Step in Steps do begin
    Ranges := RunStep(Ranges, Step);
    MostRanges := Max(MostRanges, Length(Ranges));
    CheckCanceled;
  end;
  Log('%d instructions; never more than %d value ranges', [Length(Steps), MostRanges]);

  var Count: UInt64 := 0;
  for var R in Ranges do
    if (R.Lo <= TargetItem) and (TargetItem <= R.Hi) then
      Count := R.Count;
  Result := Count.ToString;
end;

end.
