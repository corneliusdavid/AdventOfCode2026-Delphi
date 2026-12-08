unit Solvers.Core;

{ Base class for every day's solver. No FMX here: solvers can be unit tested or run from a
  console app. A day overrides Part1 and Part2 and returns each answer as a string. }

interface

uses
  System.SysUtils;

type
  TPuzzlePart = (Part1, Part2);

  ESolverCanceled = class(EAbort);
  ENotSolvedYet = class(Exception);

  TSolver = class
  private
    FText: string;
    FLines: TArray<string>;
    FOnLog: TProc<string>;
    FIsCanceled: TFunc<Boolean>;
  protected
    function Part1: string; virtual;
    function Part2: string; virtual;
    procedure Log(const AMessage: string); overload;
    procedure Log(const AFormat: string; const AArgs: array of const); overload;
    /// Call this inside long loops, so that Cancel (and closing the app) can stop them.
    procedure CheckCanceled;
    /// The whole input, with line breaks normalized to #10 and the final one removed.
    property Text: string read FText;
    property Lines: TArray<string> read FLines;
  public
    constructor Create(const AInput: string; const AOnLog: TProc<string> = nil;
      const AIsCanceled: TFunc<Boolean> = nil); virtual;
    class function Day: Integer; virtual; abstract;
    /// The puzzle's name; blank until it is known.
    class function Title: string; virtual;
    class function Description: string; virtual;
    function Solve(const APart: TPuzzlePart): string;
  end;

  TSolverClass = class of TSolver;

implementation

constructor TSolver.Create(const AInput: string; const AOnLog: TProc<string>;
  const AIsCanceled: TFunc<Boolean>);
begin
  inherited Create;
  FOnLog := AOnLog;
  FIsCanceled := AIsCanceled;
  FText := AInput.Replace(#13#10, #10).Replace(#13, #10);
  // Only the final line break goes: leading and trailing spaces can be part of a puzzle.
  if FText.EndsWith(#10) then
    SetLength(FText, Length(FText) - 1);
  FLines := FText.Split([#10]);
end;

class function TSolver.Description: string;
begin
  Result := EmptyStr;
end;

class function TSolver.Title: string;
begin
  Result := EmptyStr;
end;

function TSolver.Part1: string;
begin
  raise ENotSolvedYet.Create('Part 1 is not solved yet');
end;

function TSolver.Part2: string;
begin
  raise ENotSolvedYet.Create('Part 2 is not solved yet');
end;

function TSolver.Solve(const APart: TPuzzlePart): string;
begin
  if APart = TPuzzlePart.Part1 then
    Result := Part1
  else
    Result := Part2;
end;

procedure TSolver.Log(const AMessage: string);
begin
  if Assigned(FOnLog) then
    FOnLog(AMessage);
end;

procedure TSolver.Log(const AFormat: string; const AArgs: array of const);
begin
  Log(Format(AFormat, AArgs));
end;

procedure TSolver.CheckCanceled;
begin
  if Assigned(FIsCanceled) and FIsCanceled() then
    raise ESolverCanceled.Create('Canceled');
end;

end.
