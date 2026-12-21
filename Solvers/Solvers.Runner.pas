unit Solvers.Runner;

{ Runs one part of a solver in a TTask. The UI polls the run from a timer instead of being
  called back, so a worker never touches a control or a frame that may be gone. }

interface

uses
  System.SysUtils, Solvers.Core;

type
  TRunState = (Running, Solved, NotSolved, Canceled, Failed);

  ISolverRun = interface
    ['{6E1B6E0B-6C0C-4C55-9C1E-7B7D0C7E2A11}']
    function State: TRunState;
    /// The answer when Solved, otherwise the reason there isn't one.
    function ResultText: string;
    function ElapsedMs: Int64;
    /// Returns the lines logged since the last call.
    function DrainLog: TArray<string>;
    procedure Cancel;
    function WaitFor(const ATimeoutMs: Cardinal): Boolean;
  end;

function StartRun(const ASolverClass: TSolverClass; const APart: TPuzzlePart;
  const AInput: string): ISolverRun;

implementation

uses
  System.Classes, System.SyncObjs, System.Diagnostics, System.Threading;

const
  MaxLogLines = 100000;  // per run, so a chatty loop can't bury the UI

type
  TSolverRun = class(TInterfacedObject, ISolverRun)
  private
    FLock: TCriticalSection;
    FDone: TEvent;
    FLog: TStringList;
    FLogCount: Integer;
    FWatch: TStopwatch;
    FElapsedMs: Int64;
    FState: TRunState;
    FResultText: string;
    FCanceled: Boolean;
    procedure AddLog(const AMessage: string);
    function IsCanceled: Boolean;
    procedure Finish(const AState: TRunState; const AText: string);
    procedure Execute(const ASolverClass: TSolverClass; const APart: TPuzzlePart;
      const AInput: string);
  public
    constructor Create;
    destructor Destroy; override;
    function State: TRunState;
    function ResultText: string;
    function ElapsedMs: Int64;
    function DrainLog: TArray<string>;
    procedure Cancel;
    function WaitFor(const ATimeoutMs: Cardinal): Boolean;
  end;

function StartRun(const ASolverClass: TSolverClass; const APart: TPuzzlePart;
  const AInput: string): ISolverRun;
begin
  var Run := TSolverRun.Create;
  var Intf: ISolverRun := Run;
  TTask.Run(
    procedure
    begin
      var KeepAlive := Intf;  // the run outlives its frame if it has to
      Run.Execute(ASolverClass, APart, AInput);
    end);
  Result := Intf;
end;

constructor TSolverRun.Create;
begin
  inherited;
  FLock := TCriticalSection.Create;
  FDone := TEvent.Create(nil, True, False, '');
  FLog := TStringList.Create;
  FWatch := TStopwatch.StartNew;
  FState := TRunState.Running;
end;

destructor TSolverRun.Destroy;
begin
  FLog.Free;
  FDone.Free;
  FLock.Free;
  inherited;
end;

procedure TSolverRun.Execute(const ASolverClass: TSolverClass; const APart: TPuzzlePart;
  const AInput: string);
begin
  try
    var Solver := ASolverClass.Create(AInput,
      procedure(AMessage: string)
      begin
        AddLog(AMessage);
      end,
      function: Boolean
      begin
        Result := IsCanceled;
      end);
    try
      FLock.Enter;
      try
        FWatch := TStopwatch.StartNew;  // leaves out the wait for a pool thread
      finally
        FLock.Leave;
      end;
      Finish(TRunState.Solved, Solver.Solve(APart));
    finally
      Solver.Free;
    end;
  except
    on E: ESolverCanceled do
      Finish(TRunState.Canceled, E.Message);
    on E: ENotSolvedYet do
      Finish(TRunState.NotSolved, E.Message);
    on E: Exception do
      Finish(TRunState.Failed, E.ClassName + ': ' + E.Message);
  end;
end;

procedure TSolverRun.Finish(const AState: TRunState; const AText: string);
begin
  FLock.Enter;
  try
    FElapsedMs := FWatch.ElapsedMilliseconds;
    FResultText := AText;
    FState := AState;
  finally
    FLock.Leave;
  end;
  FDone.SetEvent;
end;

procedure TSolverRun.AddLog(const AMessage: string);
begin
  FLock.Enter;
  try
    Inc(FLogCount);
    if FLogCount <= MaxLogLines then
      FLog.Add(AMessage)
    else if FLogCount = MaxLogLines + 1 then
      FLog.Add(Format('(log limit of %d lines reached)', [MaxLogLines]));
  finally
    FLock.Leave;
  end;
end;

function TSolverRun.DrainLog: TArray<string>;
begin
  FLock.Enter;
  try
    Result := FLog.ToStringArray;
    FLog.Clear;
  finally
    FLock.Leave;
  end;
end;

procedure TSolverRun.Cancel;
begin
  FLock.Enter;
  try
    FCanceled := True;
  finally
    FLock.Leave;
  end;
end;

function TSolverRun.IsCanceled: Boolean;
begin
  FLock.Enter;
  try
    Result := FCanceled;
  finally
    FLock.Leave;
  end;
end;

function TSolverRun.State: TRunState;
begin
  FLock.Enter;
  try
    Result := FState;
  finally
    FLock.Leave;
  end;
end;

function TSolverRun.ResultText: string;
begin
  FLock.Enter;
  try
    Result := FResultText;
  finally
    FLock.Leave;
  end;
end;

function TSolverRun.ElapsedMs: Int64;
begin
  FLock.Enter;
  try
    if FState = TRunState.Running then
      Result := FWatch.ElapsedMilliseconds
    else
      Result := FElapsedMs;
  finally
    FLock.Leave;
  end;
end;

function TSolverRun.WaitFor(const ATimeoutMs: Cardinal): Boolean;
begin
  Result := FDone.WaitFor(ATimeoutMs) = wrSignaled;
end;

end.
