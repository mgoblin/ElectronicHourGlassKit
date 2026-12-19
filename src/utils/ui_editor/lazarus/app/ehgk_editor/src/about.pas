unit About;

{$mode ObjFPC}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls;

type

  { TAboutForm }

  TAboutForm = class(TForm)
    AuthorLabel1: TLabel;
    VersionLabel1: TLabel;
    CloseFormButton: TButton;
    ProgramLabel: TLabel;
    ProgramLabel1: TLabel;
    ProgramLabel2: TLabel;
    RepoLabel1: TLabel;
    RepoLabel2: TLabel;
    procedure CloseFormButtonClick(Sender: TObject);
  private

  public

  end;

var
  AboutForm: TAboutForm;

implementation

{$R *.lfm}

{ TAboutForm }

procedure TAboutForm.CloseFormButtonClick(Sender: TObject);
begin
  AboutForm.Close;
end;

end.

