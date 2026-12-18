unit DataModule;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Dialogs, EhgkPage, EhgkPageContainer,
  EhgkFileLoader, ActnList, StdActns, LCLType;

type

  { TMainDataModule }

  TMainDataModule = class(TDataModule)
    NavPrevPageAction: TAction;
    NavFirstPageAction: TAction;
    PdFileOpen: TFileOpen;
    MainActionList: TActionList;
    EhgkFileLoader: TEhgkFileLoader;
    PageContainer: TEhgkPageNavigatableContainer;
    procedure DataModuleCreate(Sender: TObject);
    procedure NavFirstPageActionExecute(Sender: TObject);
    procedure NavPrevPageActionExecute(Sender: TObject);
    procedure PageContainerPageIndexChange(Sender: TObject);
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

procedure TMainDataModule.NavFirstPageActionExecute(Sender: TObject);
begin
  PageContainer.First;
end;

procedure TMainDataModule.NavPrevPageActionExecute(Sender: TObject);
begin
  PageContainer.Prior;
end;

procedure TMainDataModule.DataModuleCreate(Sender: TObject);
begin
  PageContainerPageIndexChange(Sender);
end;

procedure TMainDataModule.PageContainerPageIndexChange(Sender: TObject);
begin
  NavFirstPageAction.Enabled := PageContainer.CanFirst;
  // NavPrevPageAction.Enabled  := PageContainer.CanPrior;
end;

end.

