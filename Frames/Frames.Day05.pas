unit Frames.Day05;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Objects, FMX.Layouts,
  FMX.Controls.Presentation, FMX.Memo.Types, FMX.ScrollBox, FMX.Memo,
  Solvers.Core, Frames.DayBase;

type
  TFrameDay05 = class(TFrameDayBase)
  public
    class function SolverClass: TSolverClass; override;
  end;

implementation

{$R *.fmx}

uses
  Solvers.Day05;

class function TFrameDay05.SolverClass: TSolverClass;
begin
  Result := TSolverDay05;
end;

end.
