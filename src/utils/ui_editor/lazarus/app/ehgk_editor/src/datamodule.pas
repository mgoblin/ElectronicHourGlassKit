unit DataModule;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Dialogs, EhgkPage, EhgkPageContainer,
  EhgkFileLoader, ActnList, StdActns;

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

{ TMainDataModule }

procedure TMainDataModule.PdFileOpenAccept(Sender: TObject);
begin
  EhgkFileLoader.FileName := PdFileOpen.Dialog.FileName;
  if EhgkFileLoader.Load then
  begin
    ShowMessage(IntToStr(PageContainer.PageCount));
  end
  else
  begin
    // Show EhgkFileLoader.LastError
  end;
end;

end.

