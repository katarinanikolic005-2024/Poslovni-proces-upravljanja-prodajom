unit UnitLogin;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Edit, FMX.Objects,
  FMX.Layouts;

type
  TfrmLogin = class(TForm)
    lblTitle: TLabel;
    edtEmail: TEdit;
    edtPassword: TEdit;
    btnShowPassword: TSpeedButton;
    btnLogin: TButton;
    btnCreateAccount: TButton;
    procedure btnShowPasswordClick(Sender: TObject);
    procedure btnLoginClick(Sender: TObject);
    procedure btnCreateAccountClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmLogin: TfrmLogin;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitMain, UnitRegister, UnitAdmin;

procedure TfrmLogin.FormCreate(Sender: TObject);
begin
  try
    if Assigned(edtPassword) then
    begin
      edtPassword.Password  := True;
      edtPassword.MaxLength := 8;
    end;
  except
    on E: Exception do
      ShowMessage('Login FormCreate greska: ' + E.Message);
  end;
end;

procedure TfrmLogin.btnShowPasswordClick(Sender: TObject);
begin
  if Assigned(edtPassword) then
    edtPassword.Password := not edtPassword.Password;
end;

procedure TfrmLogin.btnLoginClick(Sender: TObject);
begin
  if not Assigned(edtEmail) or not Assigned(edtPassword) then Exit;

  if Trim(edtEmail.Text) = '' then
  begin
    ShowMessage('Unesite email adresu!');
    edtEmail.SetFocus;
    Exit;
  end;

  if Trim(edtPassword.Text) = '' then
  begin
    ShowMessage('Unesite lozinku!');
    edtPassword.SetFocus;
    Exit;
  end;

  if not Assigned(dmPKV) then
  begin
    ShowMessage('Greska: baza nije dostupna!');
    Exit;
  end;

  if dmPKV.PrijavaKorisnika(Trim(edtEmail.Text), Trim(edtPassword.Text)) then
  begin
    ShowMessage('Uspesno prijavljeni!');
    edtEmail.Text    := '';
    edtPassword.Text := '';
    if dmPKV.CurrentUserRole = 'Admin' then
    begin
      // Admin ide na pregled prodaje
      if not Assigned(frmAdmin) then
        Application.CreateForm(TfrmAdmin, frmAdmin);
      frmAdmin.Show;
    end
    else
    begin
      if not Assigned(frmMain) then
        Application.CreateForm(TfrmMain, frmMain);
      frmMain.Show;
    end;
    Self.Hide;
  end
  else
    ShowMessage('Pogresan email ili lozinka!');
end;

procedure TfrmLogin.btnCreateAccountClick(Sender: TObject);
begin
  if not Assigned(frmRegister) then
    Application.CreateForm(TfrmRegister, frmRegister);
  frmRegister.Show;
  Self.Hide;
end;

end.
