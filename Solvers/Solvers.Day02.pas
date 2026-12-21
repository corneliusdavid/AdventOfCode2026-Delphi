unit Solvers.Day02;

interface

uses
  System.Classes,
  Solvers.Core;

type
  TSolverDay02 = class(TSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  private
    FWayPoints: TStringList;
    procedure InitWayPoints;
    procedure FreeWayPoints;
    function DistToNextWaypoint(const CurrWayPoint, NextWayPoint: string): Integer;
    function CalcTotalDistance(const AProg: string): Integer;
    function RearrangeForLongest(const AProg: string): string;
  end;

implementation

uses
  System.SysUtils, System.StrUtils;

class function TSolverDay02.Day: Integer;
begin
  Result := 2;
end;

class function TSolverDay02.Description: string;
begin
  Result := 'Navigate the Waypoints';
end;

class function TSolverDay02.Title: string;

begin
  Result := 'Fulminating Farmland';
end;

procedure TSolverDay02.InitWayPoints;
begin
  FWayPoints := TStringList.Create;
  for var c in 'roygbv' do
    FWayPoints.Add(c);
end;

procedure TSolverDay02.FreeWayPoints;
begin
  FWayPoints.Free;
end;

function TSolverDay02.DistToNextWaypoint(const CurrWayPoint, NextWayPoint: string): Integer;
begin
  var CurrPoint := FWayPoints.IndexOf(CurrWayPoint);
  var NextPoint := FWayPoints.IndexOf(NextWayPoint);
  Result := if (CurrPoint = -1) or (NextPoint = -1) then 0 else NextPoint - CurrPoint;
  if Result <= 0 then Inc(Result, FWayPoints.Count);
end;

function TSolverDay02.CalcTotalDistance(const AProg: string): Integer;
var
  CurrWaypoint: string;
begin
  Result := 0;
  CurrWaypoint := 'r';
  for var i := 1 to Length(AProg) do begin
    var NextDist := DistToNextWayPoint(CurrWaypoint, AProg[i]);
    Inc(Result, NextDist);
    Log('Distance to %s: %d', [AProg[i], NextDist]);
    CurrWayPoint := AProg[i];
  end;
end;

function TSolverDay02.Part1: string;
var
  TotalDist: Integer;
begin
  InitWayPoints;
  try
    Log('Program: [%s]', [Lines[0]]);
    TotalDist := CalcTotalDistance(Lines[0]);
    Result := TotalDist.ToString;
  finally
    FreeWayPoints;
  end;
end;

function TSolverDay02.RearrangeForLongest(const AProg: string): string;
begin
  Result := EmptyStr;
  // we start at the first way point
  for var p := 1 to AProg.Length do
    Result := Result + IfThen(AProg[p] = FWayPoints[0], FWayPoints[0], EmptyStr);
  // now do the rest of the way points in reverse order
  for var i := FWayPoints.Count - 1 downto 1 do begin
    var CurrWayPoint := FWayPoints[i];
    for var p := 1 to AProg.Length do
      Result := Result + IfThen(AProg[p] = CurrWayPoint, CurrWayPoint, EmptyStr);
  end;
end;

function TSolverDay02.Part2: string;
var
  TotalDist: Integer;
  MaxDistLine: string;
begin
  InitWayPoints;
  try
    Log('Original Program: [%s]', [Lines[0]]);
    MaxDistLine := RearrangeForLongest(Lines[0]);
    Log('Rearranged Program: [%s]', [MaxDistLine]);
    TotalDist := CalcTotalDistance(MaxDistLine);

    Result := TotalDist.ToString;
  finally
    FreeWayPoints;
  end;
end;

end.
