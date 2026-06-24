unit UnitProfil;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Layouts, FMX.Objects;

type
  TfrmProfil = class(TForm)
    layHeader: TLayout;
    lblNaslov: TLabel;
    circleAvatar: TCircle;
    lblImeKorisnika: TLabel;
    lblEmail: TLabel;
    layOpcije: TVertScrollBox;
    btnPorudzbine: TButton;
    btnLicniPodaci: TButton;
    btnAdresa: TButton;
    btnNacinPlacanja: TButton;
    btnOdjava: TButton;
    layNav: TLayout;
    sbtnPocetna: TSpeedButton;
    sbtnProizvodi: TSpeedButton;
    sbtnKorpa: TSpeedButton;
    sbtnOmiljeno: TSpeedButton;
    sbtnProfil: TSpeedButton;
    procedure FormShow(Sender: TObject);
    procedure btnPorudzbineClick(Sender: TObject);
    procedure btnOdjavaClick(Sender: TObject);
    procedure btnLicniPodaciClick(Sender: TObject);
    procedure btnAdresaClick(Sender: TObject);
    procedure btnNacinPlacanjaClick(Sender: TObject);
    procedure sbtnPocetnaClick(Sender: TObject);
    procedure sbtnKorpaClick(Sender: TObject);
    procedure sbtnOmiljenoClick(Sender: TObject);
    procedure sbtnProizvodiClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmProfil: TfrmProfil;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitMain, UnitKorpa, UnitOmiljeno, UnitLogin,
  UnitPorudzbine, UnitProizvodi;

procedure TfrmProfil.FormShow(Sender: TObject);
begin
  if dmPKV.CurrentUserID > 0 then
  begin
    lblImeKorisnika.Text := dmPKV.CurrentUserIme;
    lblEmail.Text := dmPKV.CurrentUserEmail;
  end
  else
  begin
    lblImeKorisnika.Text := 'Gost';
    lblEmail.Text := '';
  end;

  circleAvatar.Fill.Color := $FFFCE4EC;
  circleAvatar.Stroke.Color := $FFE91E63;

  btnPorudzbine.Text   := 'Porudzbine';
  btnLicniPodaci.Text  := 'Licni podaci';
  btnAdresa.Text       := 'Adresa dostave';
  btnNacinPlacanja.Text := 'Nacin placanja';
  btnOdjava.Text       := 'Sing Out';
end;

procedure TfrmProfil.btnPorudzbineClick(Sender: TObject);
begin
  if not Assigned(frmPorudzbine) then
    Application.CreateForm(TfrmPorudzbine, frmPorudzbine);
  frmPorudzbine.Show;
  Self.Hide;
end;

procedure TfrmProfil.btnLicniPodaciClick(Sender: TObject);
begin
  ShowMessage('Ime: ' + dmPKV.CurrentUserIme + #13#10 +
              'Email: ' + dmPKV.CurrentUserEmail);
end;

procedure TfrmProfil.btnAdresaClick(Sender: TObject);
begin
  ShowMessage('Adresa dostave: jos nije implementirana.');
end;

procedure TfrmProfil.btnNacinPlacanjaClick(Sender: TObject);
begin
  ShowMessage('Nacin placanja se bira u trenutku kreiranja porudzbine.');
end;

procedure TfrmProfil.btnOdjavaClick(Sender: TObject);
begin
  dmPKV.Odjava;
  if Assigned(frmLogin) then
  begin
    frmLogin.Show;
    Self.Hide;
    if Assigned(frmMain) then frmMain.Hide;
  end;
end;

// donji meni
procedure TfrmProfil.sbtnPocetnaClick(Sender: TObject);
begin
  frmMain.Show;
  Self.Hide;
end;

procedure TfrmProfil.sbtnProizvodiClick(Sender: TObject);
begin
  if not Assigned(frmProizvodi) then
    Application.CreateForm(TfrmProizvodi, frmProizvodi);
  frmProizvodi.Show;
  Self.Hide;
end;

procedure TfrmProfil.sbtnKorpaClick(Sender: TObject);
begin
  if not Assigned(frmKorpa) then
    Application.CreateForm(TfrmKorpa, frmKorpa);
  frmKorpa.Show;
  Self.Hide;
end;

procedure TfrmProfil.sbtnOmiljenoClick(Sender: TObject);
begin
  if not Assigned(frmOmiljeno) then
    Application.CreateForm(TfrmOmiljeno, frmOmiljeno);
  frmOmiljeno.Show;
  Self.Hide;
end;

end.
