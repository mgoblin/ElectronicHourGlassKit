unit DataModule;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Dialogs, LazSerial, EhgkPage, EhgkPageContainer,
  EhgkFileLoader;

type

  { TMainDataModule }

  TMainDataModule = class(TDataModule)
    EhgkFileLoader: TEhgkFileLoader;
    LazSerial: TLazSerial;
    OpenDialog: TOpenDialog;
    PageContainer: TEhgkPageNavigatableContainer;
    procedure LazSerialRxData(Sender: TObject);
  private

  public

  end;

var
  MainDataModule: TMainDataModule;

implementation

{$R *.lfm}

{ TMainDataModule }

procedure TMainDataModule.LazSerialRxData(Sender: TObject);
begin
  ShowMessage(LazSerial.ReadData);
end;

end.

