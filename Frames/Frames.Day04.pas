unit Frames.Day04;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Objects, FMX.Layouts,
  FMX.Controls.Presentation, FMX.Memo.Types, FMX.ScrollBox, FMX.Memo,
  Solvers.Core, Frames.DayBase;

type
  TFrameDay04 = class(TFrameDayBase)
  public
    class function SolverClass: TSolverClass; override;
  end;

implementation

{$R *.fmx}

uses
  Solvers.Day04;

class function TFrameDay04.SolverClass: TSolverClass;
begin
  Result := TSolverDay04;
end;

end.
