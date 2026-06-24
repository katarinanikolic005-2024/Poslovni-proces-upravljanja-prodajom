program PKVSweetOrders;

uses
  System.StartUpCopy,
  FMX.Forms,
  UnitSplash in 'UnitSplash.pas' {frmSplash},
  UnitSignIn in 'UnitSignIn.pas' {frmSignIn},
  UnitLogin in 'UnitLogin.pas' {frmLogin},
  UnitMain in 'UnitMain.pas' {frmMain},
  UnitDataModule in 'UnitDataModule.pas' {dmPKV: TDataModule},
  UnitSlike in 'UnitSlike.pas',
  UnitRegister in 'UnitRegister.pas' {frmRegister},
  UnitProizvodi in 'UnitProizvodi.pas' {frmProizvodi},
  UnitKorpa in 'UnitKorpa.pas' {frmKorpa},
  UnitOmiljeno in 'UnitOmiljeno.pas' {frmOmiljeno},
  UnitPlacanje in 'UnitPlacanje.pas' {frmPlacanje},
  UnitUspesnaPorudzbina in 'UnitUspesnaPorudzbina.pas' {frmUspesnaPorudzbina},
  UnitNeuspesnaPorudzbina in 'UnitNeuspesnaPorudzbina.pas' {frmNeuspesnaPorudzbina},
  UnitProfil in 'UnitProfil.pas' {frmProfil},
  UnitPorudzbine in 'UnitPorudzbine.pas' {frmPorudzbine},
  UnitDetaljiPorudzbine in 'UnitDetaljiPorudzbine.pas' {frmDetaljiPorudzbine},
  UnitAdmin in 'UnitAdmin.pas' {frmAdmin};

{$R *.res}

begin
  Application.Initialize;
  Application.CreateForm(TfrmSplash, frmSplash);
  Application.CreateForm(TfrmSignIn, frmSignIn);
  Application.CreateForm(TfrmLogin, frmLogin);
  Application.CreateForm(TfrmMain, frmMain);
  Application.CreateForm(TdmPKV, dmPKV);
  Application.CreateForm(TfrmRegister, frmRegister);
  Application.CreateForm(TfrmProizvodi, frmProizvodi);
  Application.CreateForm(TfrmKorpa, frmKorpa);
  Application.CreateForm(TfrmOmiljeno, frmOmiljeno);
  Application.CreateForm(TfrmPlacanje, frmPlacanje);
  Application.CreateForm(TfrmUspesnaPorudzbina, frmUspesnaPorudzbina);
  Application.CreateForm(TfrmNeuspesnaPorudzbina, frmNeuspesnaPorudzbina);
  Application.CreateForm(TfrmProfil, frmProfil);
  Application.CreateForm(TfrmPorudzbine, frmPorudzbine);
  Application.CreateForm(TfrmDetaljiPorudzbine, frmDetaljiPorudzbine);
  Application.CreateForm(TfrmAdmin, frmAdmin);
  Application.Run;
end.
