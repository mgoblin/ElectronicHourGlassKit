unit DataModule;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Dialogs, EhgkPage, EhgkPageContainer,
  EhgkFileLoader, ActnList, StdActns, LCLType;

type

  { TMainDataModule }

  TMainDataModule = class(TDataModule)
    PdFileOpen: TFileOpen;
    MainActionList: TActionList;
    EhgkFileLoader: TEhgkFileLoader;
    PageContainer: TEhgkPageNavigatableContainer;
    procedure PdFileOpenAccept(Sender: TObject);
  private

  public

  end;

var
  MainDataModule: TMainDataModule;

implementation

{$R *.lfm}

uses Main;

{ TMainDataModule }

procedure TMainDataModule.PdFileOpenAccept(Sender: TObject);
begin
  EhgkFileLoader.FileName := PdFileOpen.Dialog.FileName;
  if EhgkFileLoader.Load then
  begin
    Main.MainForm.LoadLedsFromContainer;
  end
  else
  begin
    MessageDlg(EhgkFileLoader.LastError, mtError, [mbOK], 0);
  end;
end;

end.

