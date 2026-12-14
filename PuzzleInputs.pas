unit PuzzleInputs;

{ Finds the puzzle input files: inputs/inputNN.txt and inputs/inputNN-sample*.txt }

interface

type
  TPuzzleInput = record
    Caption: string;   // 'Sample', 'Sample 2', 'Real', ...
    FileName: string;
  end;

function LoadInput(const AFileName: string): string;
/// The inputs folder, or '' if there isn't one.
function InputsFolder: string;
/// A day's input files, samples first.
function InputsForDay(const ADay: Integer): TArray<TPuzzleInput>;

implementation

uses
  System.SysUtils, System.IOUtils, System.Generics.Collections;

function LoadInput(const AFileName: string): string;
begin
  Result := TFile.ReadAllText(AFileName, TEncoding.UTF8);
end;

{ Looks in the executable's folder and each one above it. That covers a Windows build run from
  Win64\Debug, and a Mac bundle, where the files are deployed to Contents/Resources/inputs. }
function InputsFolder: string;
begin
  var Folder := TPath.GetDirectoryName(TPath.GetFullPath(ParamStr(0)));
  while Folder <> '' do
  begin
    Result := TPath.Combine(Folder, 'inputs');
    if TDirectory.Exists(Result) then
      Exit;
    Result := TPath.Combine(TPath.Combine(Folder, 'Resources'), 'inputs');
    if TDirectory.Exists(Result) then
      Exit;
    var Up := TPath.GetDirectoryName(Folder);
    if Up = Folder then
      Break;
    Folder := Up;
  end;
  Result := '';
end;

function InputsForDay(const ADay: Integer): TArray<TPuzzleInput>;
const
  SampleTag = '-sample';
begin
  Result := [];
  var Folder := InputsFolder;
  if not Folder.IsEmpty then begin
    var Base := Format('input%.2d', [ADay]);
    var Files := TDirectory.GetFiles(Folder, Base + '*.txt');
    TArray.Sort<string>(Files);

    var Real: TArray<TPuzzleInput> := [];
    for var FileName in Files do
    begin
      var Item: TPuzzleInput;
      Item.FileName := FileName;

      var Tag := TPath.GetFileNameWithoutExtension(FileName).Substring(Base.Length);
      if Tag.IsEmpty then begin
        Item.Caption := 'Real';
        Real := Real + [Item];
      end
      else if Tag.StartsWith(SampleTag) then begin
        Item.Caption := Trim('Sample ' + Tag.Substring(SampleTag.Length));
        Result := Result + [Item];
      end;
    end;
    Result := Result + Real;
  end;
end;

end.
