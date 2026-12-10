unit ufrmMain;

{ Main form: a sidebar of days driving a tab control whose own tabs are hidden. Each tab has a
  layout, where TFrameStand stands that day's frame the first time the day is selected. }

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Objects, FMX.Layouts,
  FMX.TabControl, FMX.StdCtrls, FMX.Controls.Presentation,
  SubjectStand, FrameStand, Frames.DayBase;

const
  DayCount = 12;

type
  TfrmMain = class(TForm)
    recSidebar: TRectangle;
    txtAppTitle: TText;
    scrDays: TVertScrollBox;
    MainTabs: TTabControl;
    tabDay01: TTabItem;
    layDay01: TLayout;
    tabDay02: TTabItem;
    layDay02: TLayout;
    tabDay03: TTabItem;
    layDay03: TLayout;
    tabDay04: TTabItem;
    layDay04: TLayout;
    tabDay05: TTabItem;
    layDay05: TLayout;
    tabDay06: TTabItem;
    layDay06: TLayout;
    tabDay07: TTabItem;
    layDay07: TLayout;
    tabDay08: TTabItem;
    layDay08: TLayout;
    tabDay09: TTabItem;
    layDay09: TLayout;
    tabDay10: TTabItem;
    layDay10: TLayout;
    tabDay11: TTabItem;
    layDay11: TLayout;
    tabDay12: TTabItem;
    layDay12: TLayout;
    FrameStand1: TFrameStand;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; var KeyChar: WideChar;
      Shift: TShiftState);
    procedure MainTabsChange(Sender: TObject);
  private
    FDayButtons: array[1..DayCount] of TRectangle;
    FFrames: array[1..DayCount] of TFrameDayBase;
    procedure BuildSidebar;
    procedure DayButtonClick(Sender: TObject);
    procedure SelectDay(const ADay: Integer);
    procedure ShowDay(const ADay: Integer);
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.fmx}

uses
  System.DateUtils, System.Math,
  {$IFDEF MSWINDOWS}
  Winapi.Windows,
  {$ENDIF}
  {$IFDEF POSIX}
  Posix.Unistd,
  {$ENDIF}
  AppTheme,
  Frames.Day01, Frames.Day02, Frames.Day03, Frames.Day04,
  Frames.Day05, Frames.Day06, Frames.Day07, Frames.Day08,
  Frames.Day09, Frames.Day10, Frames.Day11, Frames.Day12;

const
  ShutdownWaitMs = 2000;

  DayFrames: array[1..DayCount] of TDayFrameClass = (
    TFrameDay01, TFrameDay02, TFrameDay03, TFrameDay04,
    TFrameDay05, TFrameDay06, TFrameDay07, TFrameDay08,
    TFrameDay09, TFrameDay10, TFrameDay11, TFrameDay12);

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  BuildSidebar;
  // Open on today's puzzle during the event, otherwise on day 1
  var Day := 1;
  if (MonthOf(Date) = 12) and (YearOf(Date) = 2026) then
    Day := Min(DayOf(Date), DayCount);
  SelectDay(Day);
end;

{ The frames themselves are freed along with the form. A solver that never calls CheckCanceled
  can't be stopped, and would keep the process alive, so in that case exit the hard way. }
procedure TfrmMain.FormDestroy(Sender: TObject);
begin
  for var Frame in FFrames do
    if Frame <> nil then
      Frame.CancelRun;
  var Deadline := TThread.GetTickCount64 + ShutdownWaitMs;
  for var Frame in FFrames do
    if Frame <> nil then
    begin
      var Now64 := TThread.GetTickCount64;
      var Wait: Cardinal := 0;
      if Deadline > Now64 then
        Wait := Cardinal(Deadline - Now64);
      if not Frame.WaitForRun(Wait) then
      begin
        {$IFDEF MSWINDOWS}
        TerminateProcess(GetCurrentProcess, 0);
        {$ENDIF}
        {$IFDEF POSIX}
        _exit(0);
        {$ENDIF}
      end;
    end;
end;

procedure TfrmMain.BuildSidebar;
begin
  for var Day := 1 to DayCount do
  begin
    var Button := NewButton(Self, scrDays.Content, DayFrames[Day].DayCaption, DayButtonClick);
    Button.Name := Format('btnDay%.2d', [Day]);  // an id for UI tests (Deskcheck)
    Button.Tag := Day;
    Button.Align := TAlignLayout.Top;
    Button.Height := 36;
    Button.Margins.Rect := TRectF.Create(12, 0, 12, 6);
    Button.Position.Y := Day * 100;  // keeps them in order when aligned
    FDayButtons[Day] := Button;
  end;
end;

procedure TfrmMain.DayButtonClick(Sender: TObject);
begin
  SelectDay(TRectangle(Sender).Tag);
end;

procedure TfrmMain.SelectDay(const ADay: Integer);
begin
  if MainTabs.TabIndex = ADay - 1 then
    ShowDay(ADay)  // OnChange won't fire
  else
    MainTabs.TabIndex := ADay - 1;
end;

procedure TfrmMain.MainTabsChange(Sender: TObject);
begin
  // Also fires while the form is loading, before the sidebar is built
  if FDayButtons[DayCount] <> nil then
    ShowDay(MainTabs.TabIndex + 1);
end;

procedure TfrmMain.ShowDay(const ADay: Integer);
begin
  for var Day := 1 to DayCount do
    SetButtonSelected(FDayButtons[Day], Day = ADay);
  if FFrames[ADay] = nil then
  begin
    var Host := FindComponent(Format('layDay%.2d', [ADay])) as TLayout;
    var Info := FrameStand1.New(DayFrames[ADay].QualifiedClassName, Host);
    FFrames[ADay] := Info.Frame as TFrameDayBase;
    FFrames[ADay].Align := TAlignLayout.Client;
    FFrames[ADay].NameLabelsForDay(ADay);
    Info.Show;
  end;
  FFrames[ADay].RefreshInputs;
end;

{ Ctrl+Up and Ctrl+Down (Cmd on a Mac) step through the days. }
procedure TfrmMain.FormKeyDown(Sender: TObject; var Key: Word; var KeyChar: WideChar;
  Shift: TShiftState);
begin
  if Shift * [ssCtrl, ssCommand] = [] then
    Exit;
  var Day := MainTabs.TabIndex + 1;
  case Key of
    vkUp: SelectDay(Max(Day - 1, 1));
    vkDown: SelectDay(Min(Day + 1, DayCount));
  else
    Exit;
  end;
  Key := 0;
end;

end.
