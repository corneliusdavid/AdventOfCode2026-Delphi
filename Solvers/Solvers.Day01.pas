unit Solvers.Day01;

interface

uses
  Solvers.Core, Solvers.Sql;

type
  TSolverDay01 = class(TSqlSolver)
  protected
    function Part1: string; override;
    function Part2: string; override;
  public
    class function Day: Integer; override;
    class function Title: string; override;
    class function Description: string; override;
  private
    procedure LoadNumbers;
    procedure LogCounts;
    function MultiplyThreeIDs(const ACountOrder, ACaption: string): string;
  end;

implementation

uses
  System.SysUtils, Data.DB;

class function TSolverDay01.Day: Integer;
begin
  Result := 1;
end;

class function TSolverDay01.Title: string;
begin
  Result := 'Dusty Shed';
end;

class function TSolverDay01.Description: string;
begin
  Result := 'Find Top 3 Contraptions, Gizmos, and Apparatuses';
end;

{ One row per input line; SQL does the counting. }
procedure TSolverDay01.LoadNumbers;
begin
  var tblNums := AddTable('Nums',
    procedure(Defs: TFieldDefs)
    begin
      Defs.Add('ID', ftInteger);
    end);
  for var Line in Lines do
    tblNums.AppendRecord([Line.Trim.ToInteger]);

  var Unique: Integer := QueryValue('select count(distinct ID) from Nums', []);
  Log('Number of unique numbers: %d out of %d lines', [Unique, Length(Lines)]);
end;

procedure TSolverDay01.LogCounts;
begin
  Query('select ID, count(*) as Cnt from Nums group by ID order by ID',
    procedure(F: TFields)
    begin
      Log('Found %d instances of %d', [F.FieldByName('Cnt').AsInteger,
                                       F.FieldByName('ID').AsInteger]);
    end);
end;

{ The product of the three IDs found most often (ACountOrder = 'desc') or least often
  ('asc'). Equal counts are ordered by ID, so the choice is always the same. }
function TSolverDay01.MultiplyThreeIDs(const ACountOrder, ACaption: string): string;
begin
  var Product: Int64 := 1;
  var Found := 0;
  var Summary := '';
  Query('select ID, count(*) as Cnt from Nums group by ID order by Cnt ' + ACountOrder +
        ', ID limit 3',
    procedure(F: TFields)
    begin
      Inc(Found);
      Product := Product * F.FieldByName('ID').AsInteger;
      Summary := Summary + Format(' %d(%d)', [F.FieldByName('ID').AsInteger,
                                              F.FieldByName('Cnt').AsInteger]);
    end);
  if Found < 3 then
    raise Exception.Create('The list doesn''t have at least 3 IDs');

  Log('%s Three IDs:%s', [ACaption, Summary]);
  Result := Product.ToString;
end;

function TSolverDay01.Part1: string;
begin
  LoadNumbers;
  LogCounts;
  Result := MultiplyThreeIDs('desc', 'Top');
end;

function TSolverDay01.Part2: string;
begin
  LoadNumbers;
  LogCounts;
  Result := MultiplyThreeIDs('asc', 'Bottom');
end;

end.
