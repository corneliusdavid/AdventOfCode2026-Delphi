unit AppTheme;

{ Colors and small helpers for the dark look. Buttons are a TRectangle holding a TText. }

interface

uses
  System.UITypes, System.Classes, FMX.Types, FMX.Objects, FMX.Memo;

const
  clrPanel  = TAlphaColor($FF161630);
  clrBorder = TAlphaColor($FF33335C);
  clrHover  = TAlphaColor($FF24244A);
  clrText   = TAlphaColor($FFCCCCCC);
  clrDim    = TAlphaColor($FF8484A0);
  clrGold   = TAlphaColor($FFFFD75E);
  clrRed    = TAlphaColor($FFFF6B6B);

  {$IFDEF MACOS}
  MonoFont = 'Menlo';
  {$ELSE}
  MonoFont = 'Consolas';
  {$ENDIF}

/// Makes a flat button with a caption, for the ones built in code.
function NewButton(const AOwner: TComponent; const AParent: TFmxObject;
  const ACaption: string; const AOnClick: TNotifyEvent): TRectangle;
/// Adds hover feedback to a button made in the designer.
procedure StyleButton(const AButton: TRectangle);
procedure SetButtonEnabled(const AButton: TRectangle; const AEnabled: Boolean);
procedure SetButtonSelected(const AButton: TRectangle; const ASelected: Boolean);
procedure StyleMemo(const AMemo: TMemo);

implementation

uses
  FMX.Graphics, FMX.Controls;

type
  TThemeEvents = class
    procedure ButtonEnter(Sender: TObject);
    procedure ButtonLeave(Sender: TObject);
    procedure MemoApplyStyle(Sender: TObject);
  end;

var
  Events: TThemeEvents;

procedure TThemeEvents.ButtonEnter(Sender: TObject);
begin
  TRectangle(Sender).Fill.Color := clrHover;
end;

procedure TThemeEvents.ButtonLeave(Sender: TObject);
begin
  TRectangle(Sender).Fill.Color := clrPanel;
end;

{ The platform style paints a memo's background itself, so cover it with our own. }
procedure TThemeEvents.MemoApplyStyle(Sender: TObject);
begin
  var Back := TMemo(Sender).FindStyleResource('background');
  if not (Back is TControl) then
    Exit;
  var Cover := TRectangle.Create(Back);
  Cover.Parent := Back;
  Cover.Align := TAlignLayout.Contents;
  Cover.HitTest := False;
  Cover.Fill.Color := clrPanel;
  Cover.Stroke.Color := clrBorder;
  Cover.SendToBack;
end;

function NewButton(const AOwner: TComponent; const AParent: TFmxObject;
  const ACaption: string; const AOnClick: TNotifyEvent): TRectangle;
begin
  Result := TRectangle.Create(AOwner);
  Result.Parent := AParent;
  Result.XRadius := 4;
  Result.YRadius := 4;
  Result.Fill.Color := clrPanel;
  Result.Stroke.Color := clrBorder;
  Result.OnClick := AOnClick;
  var Caption := TText.Create(Result);
  Caption.Parent := Result;
  Caption.Align := TAlignLayout.Client;
  Caption.HitTest := False;
  Caption.Text := ACaption;
  Caption.TextSettings.FontColor := clrText;
  Caption.TextSettings.Font.Size := 13;
  Caption.TextSettings.WordWrap := False;
  Caption.TextSettings.Trimming := TTextTrimming.Character;
  StyleButton(Result);
end;

procedure StyleButton(const AButton: TRectangle);
begin
  AButton.Cursor := crHandPoint;
  AButton.OnMouseEnter := Events.ButtonEnter;
  AButton.OnMouseLeave := Events.ButtonLeave;
end;

procedure SetButtonEnabled(const AButton: TRectangle; const AEnabled: Boolean);
begin
  AButton.Enabled := AEnabled;
  if AEnabled then
    AButton.Opacity := 1
  else
    AButton.Opacity := 0.4;
end;

procedure SetButtonSelected(const AButton: TRectangle; const ASelected: Boolean);
begin
  var TextColor := clrText;
  var LineColor := clrBorder;
  if ASelected then
  begin
    TextColor := clrGold;
    LineColor := clrGold;
  end;
  AButton.Stroke.Color := LineColor;
  for var I := 0 to AButton.ChildrenCount - 1 do
    if AButton.Children[I] is TText then
      TText(AButton.Children[I]).TextSettings.FontColor := TextColor;
end;

procedure StyleMemo(const AMemo: TMemo);
begin
  AMemo.StyledSettings := [];
  AMemo.TextSettings.Font.Family := MonoFont;
  AMemo.TextSettings.Font.Size := 13;
  AMemo.TextSettings.FontColor := clrText;
  AMemo.Caret.Color := clrGold;
  AMemo.OnApplyStyleLookup := Events.MemoApplyStyle;
end;

initialization
  Events := TThemeEvents.Create;

finalization
  Events.Free;

end.
