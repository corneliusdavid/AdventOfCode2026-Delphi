unit Solvers.Day08;

interface

uses
  System.SysUtils,
  Solvers.Core;

type
  TSolverDay08 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  private
    Seed: string;
    PassLen: Int64;
    PassStart: Int64;
    PassContainer: TStringBuilder;
    procedure InitPassValues;
    procedure AddStrContainer(const Depth, MaxLen: Int64);
    function CharAt(const APosition: Int64): Char;
  end;

implementation

uses
  System.StrUtils;

class function TSolverDay08.Day: Integer;
begin
  Result := 8;
end;

class function TSolverDay08.Title: string;
begin
  Result := 'Word Pass';
end;

class function TSolverDay08.Description: string;
begin
  Result := 'Decipher the Anticryptographic Password Generator';
end;

procedure TSolverDay08.InitPassValues;
begin
  PassContainer := TStringBuilder.Create;

  for var line in Lines do begin
    var parts := SplitString(line, ':');
    if Length(parts) = 2 then begin
      if parts[0] = 'Seed' then
        Seed := Trim(parts[1])
      else if parts[0] = 'Password start' then
        PassStart := Trim(parts[1]).ToInt64
      else if parts[0] = 'Password length' then
        PassLen := Trim(Parts[1]).ToInt64;
    end;
  end;

  PassContainer.Append(Seed);
end;

procedure TSolverDay08.AddStrContainer(const Depth, MaxLen: Int64);
begin
  // TStringBuilder counts from 0, but the puzzle counts letters from 1
  var NewAddition := ReverseString(PassContainer.ToString(Depth - 1, Depth));
  PassContainer.Append(NewAddition);
  Log('-added %s to the end', [NewAddition]);

  if PassContainer.Length < MaxLen then
    AddStrContainer(Depth+1, MaxLen);
end;

function TSolverDay08.CharAt(const APosition: Int64): Char;
{ Finds one character of the long string without building it. Every character past the seed is a
  copy of an earlier one, so step back from copy to original until landing in the seed.
  Positions here count from 0, but the puzzle counts letters from 1. }
begin
  var Position := APosition;
  var Path := Position.ToString;

  while Position >= Seed.Length do begin
    // Which depth added this character? Depths 1, 2, 3... add 1, 2, 3... characters, so
    // Depth * (Depth-1) / 2 characters were added before it. Sqrt gets close; the loops make it exact.
    var Added := Position - Seed.Length;
    var Depth: Int64 := Trunc((1 + Sqrt(1 + 8.0 * Added)) / 2);
    while Depth * (Depth - 1) div 2 > Added do
      Dec(Depth);
    while Depth * (Depth + 1) div 2 <= Added do
      Inc(Depth);

    // That depth copied positions Depth-1 .. 2*Depth-2 in reverse, so count back from the last one
    var Offset := Added - Depth * (Depth - 1) div 2;
    Position := 2 * Depth - 2 - Offset;
    Path := Path + ' <- ' + Position.ToString;
  end;

  Result := Seed.Chars[Position];
  Log('%s = %s', [Path, Result]);
end;

function TSolverDay08.Part1: string;
begin
  InitPassValues;
  try
    Log('Seed = %s', [Seed]);
    Log('Length: %d', [PassLen]);
    Log('Start at: %d', [PassStart]);

    AddStrContainer(1, PassLen + PassStart);

    Result := PassContainer.ToString(PassStart - 1, PassLen);
  finally
    PassContainer.Free;
  end;
end;

function TSolverDay08.Part2: string;
begin
  InitPassValues;
  try
    PassStart := PassStart + 100000000000000; // 100 trillion
    Log('Seed = %s', [Seed]);
    Log('Length: %d', [PassLen]);
    Log('Start at: %d', [PassStart]);

    Result := '';
    for var i := 0 to PassLen - 1 do
      Result := Result + CharAt(PassStart - 1 + i);
  finally
    PassContainer.Free;
  end;
end;

end.
