unit Frames.DayBase;

{ The UI every day shares: input choice, a Run button and answer per part, and a log.
  Each day's frame inherits from this one and can add its own controls. }

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Objects, FMX.Layouts,
  FMX.Controls.Presentation, FMX.Memo.Types, FMX.ScrollBox, FMX.Memo, FMX.StdCtrls,
  Solvers.Core, Solvers.Runner, PuzzleInputs;

type
  TFrameDayBase = class(TFrame)
    recBack: TRectangle;
    layHeader: TLayout;
    txtTitle: TText;
    layInput: TLayout;
    txtInputCaption: TText;
    layInputButtons: TLayout;
    layPart1: TLayout;
    btnPart1: TRectangle;
    txtBtnPart1: TText;
    txtAnswer1: TLabel;  // TLabel, not TText: UI tests (Deskcheck) can read a label's text
    txtTime1: TText;
    btnCopy1: TRectangle;
    txtBtnCopy1: TText;
    layPart2: TLayout;
    btnPart2: TRectangle;
    txtBtnPart2: TText;
    txtAnswer2: TLabel;
    txtTime2: TText;
    btnCopy2: TRectangle;
    txtBtnCopy2: TText;
    layStatus: TLayout;
    btnCancel: TRectangle;
    txtBtnCancel: TText;
    txtStatus: TLabel;
    memLog: TMemo;
    tmrPoll: TTimer;
    txtSubTitle: TText;
    procedure btnPart1Click(Sender: TObject);
    procedure btnPart2Click(Sender: TObject);
    procedure btnCopy1Click(Sender: TObject);
    procedure btnCopy2Click(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure tmrPollTimer(Sender: TObject);
  private
    FInputs: TArray<TPuzzleInput>;
    FInputButtons: TArray<TRectangle>;
    FSelectedFile: string;
    FRun: ISolverRun;
    FRunPart: TPuzzlePart;
    procedure ClearInputButtons;
    procedure InputButtonClick(Sender: TObject);
    procedure MarkSelectedInput;
    procedure Run(const APart: TPuzzlePart);
    procedure ShowAnswer(const APart: TPuzzlePart; const AText: string; const AColor: TAlphaColor);
    procedure ShowCopyButton(const APart: TPuzzlePart);
    procedure ShowTime(const APart: TPuzzlePart; const AMs: Int64);
    procedure AddLogLines(const ALines: TArray<string>);
    procedure UpdateButtons;
  public
    constructor Create(AOwner: TComponent); override;
    class function SolverClass: TSolverClass; virtual;
    /// 'Day 1', or 'Day 1: Its Title' once the solver has a title.
    class function DayCaption: string;
    /// 'Sub-title or blank if none provided
    class function DaySubTitle: string;
    /// Called each time the day is selected: picks up new or removed input files.
    procedure RefreshInputs;
    /// Gives the answer and status labels ids unique on the main form (txtStatusDay01, ...) for UI tests
    /// (Deskcheck): every day page has them, and a test reads them by name.
    procedure NameLabelsForDay(const ADay: Integer);
    procedure CancelRun;
    /// False if a run is still going after the timeout.
    function WaitForRun(const ATimeoutMs: Cardinal): Boolean;
  end;

  TDayFrameClass = class of TFrameDayBase;

implementation

{$R *.fmx}

uses
  System.Math, FMX.Platform, FMX.TextLayout, AppTheme;

procedure CopyToClipboard(const AText: string);
begin
  var Clipboard: IFMXClipboardService;
  if TPlatformServices.Current.SupportsPlatformService(IFMXClipboardService, Clipboard) then
    Clipboard.SetClipboard(AText);
end;

constructor TFrameDayBase.Create(AOwner: TComponent);
begin
  inherited;
  StyleButton(btnPart1);
  StyleButton(btnCopy1);
  StyleButton(btnPart2);
  StyleButton(btnCopy2);
  StyleButton(btnCancel);
  StyleMemo(memLog);
  txtAnswer1.TextSettings.Font.Family := MonoFont;
  txtAnswer2.TextSettings.Font.Family := MonoFont;
  if SolverClass <> nil then begin
    txtTitle.Text := DayCaption;
    txtSubTitle.Text := DaySubTitle;
  end;
  UpdateButtons;
end;

{ Not abstract, so that the designer can create this frame. }
class function TFrameDayBase.SolverClass: TSolverClass;
begin
  Result := nil;
end;

class function TFrameDayBase.DayCaption: string;
begin
  Result := 'Day ' + SolverClass.Day.ToString;
  if SolverClass.Title <> '' then
    Result := Result + ': ' + SolverClass.Title;
end;

class function TFrameDayBase.DaySubTitle: string;
begin
  Result := SolverClass.Description;
end;

procedure TFrameDayBase.ClearInputButtons;
begin
  for var Button in FInputButtons do
    Button.Free;
  FInputButtons := [];
end;

procedure TFrameDayBase.RefreshInputs;
begin
  ClearInputButtons;
  FInputs := InputsForDay(SolverClass.Day);
  var StillThere := False;
  var X: Single := 0;
  for var I := 0 to High(FInputs) do
  begin
    var Button := NewButton(Self, layInputButtons, FInputs[I].Caption, InputButtonClick);
    // an id for UI tests (Deskcheck), from the caption: btnInputSample, btnInputSample2, btnInputReal
    var Id := 'btnInput';
    for var C in FInputs[I].Caption do
      if CharInSet(C, ['A'..'Z', 'a'..'z', '0'..'9']) then
        Id := Id + C;
    if FindComponent(Id) = nil then
      Button.Name := Id;
    Button.Tag := I;
    Button.SetBounds(X, 4, 92, 28);
    X := X + 100;
    FInputButtons := FInputButtons + [Button];
    if FInputs[I].FileName = FSelectedFile then
      StillThere := True;
  end;
  if not StillThere then
  begin
    FSelectedFile := '';
    if Length(FInputs) > 0 then
      FSelectedFile := FInputs[0].FileName;
  end;
  MarkSelectedInput;
end;

procedure TFrameDayBase.NameLabelsForDay(const ADay: Integer);
begin
  // Renaming a component clears the owner's published field of the old name (TComponent.SetReference),
  // so each field is set again after its rename.
  var Status := txtStatus;
  var Answer1 := txtAnswer1;
  var Answer2 := txtAnswer2;
  Status.Name := Format('txtStatusDay%.2d', [ADay]);
  Answer1.Name := Format('txtAnswer1Day%.2d', [ADay]);
  Answer2.Name := Format('txtAnswer2Day%.2d', [ADay]);
  txtStatus := Status;
  txtAnswer1 := Answer1;
  txtAnswer2 := Answer2;
end;

procedure TFrameDayBase.InputButtonClick(Sender: TObject);
begin
  FSelectedFile := FInputs[TRectangle(Sender).Tag].FileName;
  MarkSelectedInput;
end;

procedure TFrameDayBase.MarkSelectedInput;
begin
  for var I := 0 to High(FInputButtons) do
    SetButtonSelected(FInputButtons[I], FInputs[I].FileName = FSelectedFile);
  if FRun = nil then
  begin
    if FSelectedFile <> '' then
      txtStatus.Text := ExtractFileName(FSelectedFile)
    else
      txtStatus.Text := Format('No input%.2d.txt or input%.2d-sample.txt found in the inputs folder',
        [SolverClass.Day, SolverClass.Day]);
  end;
  UpdateButtons;
end;

procedure TFrameDayBase.btnPart1Click(Sender: TObject);
begin
  Run(TPuzzlePart.Part1);
end;

procedure TFrameDayBase.btnPart2Click(Sender: TObject);
begin
  Run(TPuzzlePart.Part2);
end;

procedure TFrameDayBase.Run(const APart: TPuzzlePart);
begin
  if FRun <> nil then
    Exit;
  memLog.Lines.Clear;
  ShowAnswer(APart, '', clrText);
  ShowTime(APart, -1);
  var Input: string;
  try
    Input := LoadInput(FSelectedFile);
  except
    on E: Exception do
    begin
      ShowAnswer(APart, E.Message, clrRed);
      Exit;
    end;
  end;
  if Input.Trim = '' then
  begin
    ShowAnswer(APart, ExtractFileName(FSelectedFile) + ' is empty', clrRed);
    Exit;
  end;
  txtStatus.Text := Format('Running with %s...', [ExtractFileName(FSelectedFile)]);
  FRunPart := APart;
  FRun := StartRun(SolverClass, APart, Input);
  tmrPoll.Enabled := True;
  UpdateButtons;
end;

procedure TFrameDayBase.tmrPollTimer(Sender: TObject);
begin
  if FRun = nil then
    Exit;
  var State := FRun.State;  // read before draining, so a finished run's last lines are included
  AddLogLines(FRun.DrainLog);
  ShowTime(FRunPart, FRun.ElapsedMs);
  if State = TRunState.Running then
    Exit;
  tmrPoll.Enabled := False;
  case State of
    TRunState.Solved:
      begin
        ShowAnswer(FRunPart, FRun.ResultText, clrGold);
        ShowCopyButton(FRunPart);
        txtStatus.Text := 'Solved with ' + ExtractFileName(FSelectedFile);
      end;
    TRunState.NotSolved, TRunState.Canceled:
      begin
        ShowAnswer(FRunPart, FRun.ResultText, clrDim);
        txtStatus.Text := ExtractFileName(FSelectedFile);
      end;
    TRunState.Failed:
      begin
        ShowAnswer(FRunPart, FRun.ResultText, clrRed);
        txtStatus.Text := 'Failed';
      end;
  end;
  FRun := nil;
  UpdateButtons;
end;

procedure TFrameDayBase.AddLogLines(const ALines: TArray<string>);
begin
  if Length(ALines) = 0 then
    Exit;
  memLog.Lines.BeginUpdate;
  try
    memLog.Lines.AddStrings(ALines);
  finally
    memLog.Lines.EndUpdate;
  end;
  memLog.GoToTextEnd;
end;

procedure TFrameDayBase.ShowAnswer(const APart: TPuzzlePart; const AText: string;
  const AColor: TAlphaColor);
begin
  var Answer := txtAnswer1;
  var CopyButton := btnCopy1;
  if APart = TPuzzlePart.Part2 then
  begin
    Answer := txtAnswer2;
    CopyButton := btnCopy2;
  end;
  Answer.Text := AText;
  Answer.TextSettings.FontColor := AColor;
  CopyButton.Visible := False;  // only a solved answer gets one: see ShowCopyButton
end;

{ Puts the part's Copy button just after its answer. The label fills the row, so its text is measured. }
procedure TFrameDayBase.ShowCopyButton(const APart: TPuzzlePart);
const
  Gap = 16;
begin
  var Answer := txtAnswer1;
  var CopyButton := btnCopy1;
  if APart = TPuzzlePart.Part2 then
  begin
    Answer := txtAnswer2;
    CopyButton := btnCopy2;
  end;
  var TextWidth: Single;
  var Layout := TTextLayoutManager.DefaultTextLayout.Create;
  try
    Layout.BeginUpdate;
    Layout.Font := Answer.TextSettings.Font;
    Layout.WordWrap := False;
    Layout.Text := Answer.Text;
    Layout.EndUpdate;
    TextWidth := Layout.TextWidth;
  finally
    Layout.Free;
  end;
  CopyButton.Position.X := Answer.Position.X +
    Max(0, Min(TextWidth + Gap, Answer.Width - CopyButton.Width));
  CopyButton.Visible := True;
end;

procedure TFrameDayBase.ShowTime(const APart: TPuzzlePart; const AMs: Int64);
begin
  var Time := txtTime1;
  if APart = TPuzzlePart.Part2 then
    Time := txtTime2;
  if AMs < 0 then
    Time.Text := ''
  else if AMs < 1000 then
    Time.Text := Format('%d ms', [AMs])
  else
    Time.Text := Format('%.2f s', [AMs / 1000]);
end;

procedure TFrameDayBase.btnCopy1Click(Sender: TObject);
begin
  CopyToClipboard(txtAnswer1.Text);
end;

procedure TFrameDayBase.btnCopy2Click(Sender: TObject);
begin
  CopyToClipboard(txtAnswer2.Text);
end;

procedure TFrameDayBase.btnCancelClick(Sender: TObject);
begin
  CancelRun;
end;

procedure TFrameDayBase.CancelRun;
begin
  if FRun = nil then
    Exit;
  FRun.Cancel;
  txtStatus.Text := 'Canceling...';
end;

function TFrameDayBase.WaitForRun(const ATimeoutMs: Cardinal): Boolean;
begin
  Result := (FRun = nil) or FRun.WaitFor(ATimeoutMs);
end;

procedure TFrameDayBase.UpdateButtons;
begin
  var CanRun := (FRun = nil) and (FSelectedFile <> '');
  SetButtonEnabled(btnPart1, CanRun);
  SetButtonEnabled(btnPart2, CanRun);
  SetButtonEnabled(btnCancel, FRun <> nil);
  // The input can't change mid-run, so the status line stays true
  for var Button in FInputButtons do
    Button.HitTest := FRun = nil;
end;

end.
