unit DataModule;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Dialogs, EhgkPage, EhgkPageContainer,
  EhgkFileLoader, ActnList, StdActns, LCLType, About;

type

  { TMainDataModule }

  TMainDataModule = class(TDataModule)
    ShowAboutAction: TAction;
    NavLastPageAction: TAction;
    NavNextPageAction: TAction;
    NavPrevPageAction: TAction;
    NavFirstPageAction: TAction;
    PdFileOpen: TFileOpen;
    MainActionList: TActionList;
    EhgkFileLoader: TEhgkFileLoader;
    PageContainer: TEhgkPageNavigatableContainer;
    procedure DataModuleCreate(Sender: TObject);
    procedure NavFirstPageActionExecute(Sender: TObject);
    procedure NavLastPageActionExecute(Sender: TObject);
    procedure NavNextPageActionExecute(Sender: TObject);
    procedure NavPrevPageActionExecute(Sender: TObject);
    procedure PageContainerPageIndexChange(Sender: TObject);
    procedure PdFileOpenAccept(Sender: TObject);
    procedure ShowAboutActionExecute(Sender: TObject);
  private

  public
    procedure UpdateNavActionsEnabled;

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
  UpdateNavActionsEnabled;
end;

procedure TMainDataModule.ShowAboutActionExecute(Sender: TObject);
begin
  AboutForm := TAboutForm.Create(Main.MainForm);
  try
    AboutForm.ShowModal;
  finally
    FreeAndNil(AboutForm);
  end;
end;

procedure TMainDataModule.UpdateNavActionsEnabled;
begin
  NavFirstPageAction.Enabled := PageContainer.CanFirst;
  NavPrevPageAction.Enabled  := PageContainer.CanFirst;
  NavNextPageAction.Enabled  := PageContainer.CanLast;
  NavLastPageAction.Enabled  := PageContainer.CanLast;
end;

procedure TMainDataModule.NavFirstPageActionExecute(Sender: TObject);
begin
  PageContainer.First;
end;

procedure TMainDataModule.NavLastPageActionExecute(Sender: TObject);
begin
  PageContainer.Last;
end;

procedure TMainDataModule.NavNextPageActionExecute(Sender: TObject);
begin
  PageContainer.Next;
end;

procedure TMainDataModule.NavPrevPageActionExecute(Sender: TObject);
begin
  PageContainer.Prior;
end;

procedure TMainDataModule.DataModuleCreate(Sender: TObject);
begin
  UpdateNavActionsEnabled;
end;

procedure TMainDataModule.PageContainerPageIndexChange(Sender: TObject);
begin
  UpdateNavActionsEnabled;
  Main.MainForm.LoadLedsFromContainer;
end;

end.

