unit Solvers.Sql;

{ A solver that can put data in TFDMemTables and query them with SQL (FireDAC Local SQL,
  which runs the SQL in an in-memory SQLite database). Days that want it inherit from
  TSqlSolver instead of TSolver, so the other days don't pull in FireDAC. }

interface

uses
  System.SysUtils, System.Generics.Collections, Data.DB,
  FireDAC.Comp.Client, FireDAC.Phys.SQLiteVDataSet, Solvers.Core;

type
  TSqlSolver = class(TSolver)
  private
    FConnection: TFDConnection;
    FLocalSQL: TFDLocalSQL;
    FTables: TObjectList<TFDMemTable>;
    procedure Connect;
  protected
    /// Creates an open, empty memtable that SQL can use as AName. ADefine adds its fields.
    /// The solver owns it.
    function AddTable(const AName: string; const ADefine: TProc<TFieldDefs>): TFDMemTable;
    /// Runs ASQL and calls AOnRow once per result row. The fields are only valid during the
    /// call, so copy out whatever you need.
    procedure Query(const ASQL: string; const AParams: array of Variant;
      const AOnRow: TProc<TFields>); overload;
    procedure Query(const ASQL: string; const AOnRow: TProc<TFields>); overload;
    /// The first column of the first row, or Null when there are no rows.
    function QueryValue(const ASQL: string; const AParams: array of Variant): Variant;
  public
    destructor Destroy; override;
  end;

implementation

uses
  System.Classes, System.Variants,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Def, FireDAC.Stan.Async,
  FireDAC.Stan.Param, FireDAC.Phys, FireDAC.Phys.Intf, FireDAC.DApt,
  FireDAC.Phys.SQLite,             // registers the SQLite driver Local SQL runs on
  FireDAC.Phys.SQLiteWrapper.Stat, // links SQLite into the exe: no sqlite3.dll needed beside it
  FireDAC.ConsoleUI.Wait;          // no-UI wait cursor: safe on a worker thread, no FMX

destructor TSqlSolver.Destroy;
begin
  FLocalSQL.Free;     // before the tables and the connection it uses
  FTables.Free;
  FConnection.Free;
  inherited;
end;

procedure TSqlSolver.Connect;
begin
  if not Assigned(FConnection) then begin
    FConnection := TFDConnection.Create(nil);
    FConnection.DriverName := 'SQLite';
    FConnection.Params.Database := ':memory:';
    FConnection.LoginPrompt := False;
    FConnection.ResourceOptions.SilentMode := True;
    FLocalSQL := TFDLocalSQL.Create(nil);
    FLocalSQL.Connection := FConnection;
    FTables := TObjectList<TFDMemTable>.Create;
  end;
end;

function TSqlSolver.AddTable(const AName: string; const ADefine: TProc<TFieldDefs>): TFDMemTable;
begin
  Connect;
  Result := TFDMemTable.Create(nil);
  FTables.Add(Result);
  ADefine(Result.FieldDefs);
  Result.CreateDataSet;
  // A table made in code has no Name, so give Local SQL one to use in queries
  FLocalSQL.DataSets.Add(Result, '', AName);
end;

procedure TSqlSolver.Query(const ASQL: string; const AParams: array of Variant;
  const AOnRow: TProc<TFields>);
begin
  Connect;
  FLocalSQL.Active := True;  // takes in every table added so far
  var Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := FConnection;
    Qry.SQL.Text := ASQL;
    for var I := 0 to High(AParams) do
      Qry.Params[I].Value := AParams[I];
    Qry.Open;
    while not Qry.Eof do
    begin
      CheckCanceled;
      AOnRow(Qry.Fields);
      Qry.Next;
    end;
  finally
    Qry.Free;
  end;
end;

procedure TSqlSolver.Query(const ASQL: string; const AOnRow: TProc<TFields>);
begin
  Query(ASQL, [], AOnRow);
end;

function TSqlSolver.QueryValue(const ASQL: string; const AParams: array of Variant): Variant;
begin
  var Value := Null;
  Query(ASQL, AParams,
    procedure(F: TFields)
    begin
      if VarIsNull(Value) then
        Value := F[0].Value;
    end);
  Result := Value;
end;

end.
