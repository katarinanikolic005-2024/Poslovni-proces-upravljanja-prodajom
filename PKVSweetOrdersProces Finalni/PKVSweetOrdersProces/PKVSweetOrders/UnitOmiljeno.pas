unit UnitOmiljeno;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Layouts, FMX.Objects;

type
  TfrmOmiljeno = class(TForm)
    layHeader: TLayout;
    btnNazad: TSpeedButton;
    lblNaslov: TLabel;
    vsStavke: TVertScrollBox;
    layDno: TLayout;
    btnDodajUKorpu: TButton;
    layNav: TLayout;
    sbtnPocetna: TSpeedButton;
    sbtnProizvodi: TSpeedButton;
    sbtnKorpa: TSpeedButton;
    sbtnOmiljeno: TSpeedButton;
    sbtnProfil: TSpeedButton;
    procedure FormShow(Sender: TObject);
    procedure btnNazadClick(Sender: TObject);
    procedure btnDodajUKorpuClick(Sender: TObject);
    procedure sbtnPocetnaClick(Sender: TObject);
    procedure sbtnKorpaClick(Sender: TObject);
    procedure sbtnProfilClick(Sender: TObject);
    procedure sbtnProizvodiClick(Sender: TObject);
  private
    procedure UcitajStavke;
    procedure NapraviStavku(ProizvodID: Integer; const Naziv, Tezina: string;
      Cena: Double);
    procedure DugmeUkloniClick(Sender: TObject);
  public
    { Public declarations }
  end;

var
  frmOmiljeno: TfrmOmiljeno;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitMain, UnitKorpa, UnitProfil, UnitProizvodi;

procedure TfrmOmiljeno.FormShow(Sender: TObject);
begin
  lblNaslov.Text := 'Omiljeno';
  UcitajStavke;
end;

procedure TfrmOmiljeno.UcitajStavke;
var
  I: Integer;
begin
  for I := vsStavke.Content.ChildrenCount - 1 downto 0 do
    vsStavke.Content.Children[I].Free;

  dmPKV.UcitajOmiljeno;

  if dmPKV.qryOmiljeno.IsEmpty then
  begin
    btnDodajUKorpu.Enabled := False;
    Exit;
  end;

  btnDodajUKorpu.Enabled := True;

  dmPKV.qryOmiljeno.First;
  while not dmPKV.qryOmiljeno.Eof do
  begin
    NapraviStavku(
      dmPKV.qryOmiljeno.FieldByName('ProizvodID').AsInteger,
      dmPKV.qryOmiljeno.FieldByName('Naziv').AsString,
      dmPKV.qryOmiljeno.FieldByName('Tezina').AsString,
      dmPKV.qryOmiljeno.FieldByName('Cena').AsFloat
    );
    dmPKV.qryOmiljeno.Next;
  end;
end;

procedure TfrmOmiljeno.NapraviStavku(ProizvodID: Integer;
  const Naziv, Tezina: string; Cena: Double);
var
  Red: TRectangle;
  Slika: TRectangle;
  lblNaziv, lblTezina, lblCena: TLabel;
  btnUkloni: TButton;
begin
  Red := TRectangle.Create(vsStavke);
  Red.Parent := vsStavke;
  Red.Align  := TAlignLayout.Top;
  Red.Height := 80;
  Red.Margins.Left   := 10;
  Red.Margins.Right  := 10;
  Red.Margins.Top    := 5;
  Red.Margins.Bottom := 5;
  Red.Fill.Color   := TAlphaColors.White;
  Red.Stroke.Color := $FFEEEEEE;
  Red.XRadius := 10;
  Red.YRadius := 10;

  // Slika
  Slika := TRectangle.Create(Red);
  Slika.Parent := Red;
  Slika.Align  := TAlignLayout.Left;
  Slika.Width  := 60;
  Slika.Margins.Left   := 8;
  Slika.Margins.Top    := 8;
  Slika.Margins.Bottom := 8;
  Slika.Fill.Color := $FFFCE4EC;
  Slika.Stroke.Kind := TBrushKind.None;
  Slika.XRadius := 6;
  Slika.YRadius := 6;

  // Naziv
  lblNaziv := TLabel.Create(Red);
  lblNaziv.Parent := Red;
  lblNaziv.Position.X := 80;
  lblNaziv.Position.Y := 15;
  lblNaziv.Width  := 160;
  lblNaziv.Height := 22;
  lblNaziv.Text := Naziv;
  lblNaziv.TextSettings.Font.Size := 14;
  lblNaziv.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblNaziv.StyledSettings := lblNaziv.StyledSettings - [TStyledSetting.Style, TStyledSetting.Size];

  // Tezina
  lblTezina := TLabel.Create(Red);
  lblTezina.Parent := Red;
  lblTezina.Position.X := 80;
  lblTezina.Position.Y := 40;
  lblTezina.Width  := 100;
  lblTezina.Height := 18;
  lblTezina.Text := Tezina;
  lblTezina.TextSettings.Font.Size := 11;
  lblTezina.TextSettings.FontColor := TAlphaColors.Gray;
  lblTezina.StyledSettings := lblTezina.StyledSettings - [TStyledSetting.Size, TStyledSetting.FontColor];

  // Cena
  lblCena := TLabel.Create(Red);
  lblCena.Parent := Red;
  lblCena.Position.X := Red.Width - 110;
  lblCena.Position.Y := 25;
  lblCena.Width  := 70;
  lblCena.Height := 24;
  lblCena.Text := FormatFloat('#,##0', Cena) + ' din';
  lblCena.TextSettings.Font.Size := 13;
  lblCena.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblCena.StyledSettings := lblCena.StyledSettings - [TStyledSetting.Style, TStyledSetting.Size];

  // Dugme ukloni
  btnUkloni := TButton.Create(Red);
  btnUkloni.Parent := Red;
  btnUkloni.Position.X := Red.Width - 35;
  btnUkloni.Position.Y := 25;
  btnUkloni.Width  := 30;
  btnUkloni.Height := 30;
  btnUkloni.Text := 'X';
  btnUkloni.Tag := ProizvodID;
  btnUkloni.OnClick := DugmeUkloniClick;
end;

procedure TfrmOmiljeno.DugmeUkloniClick(Sender: TObject);
begin
  if not (Sender is TButton) then Exit;
  dmPKV.IzbaciIzOmiljenog(TButton(Sender).Tag);
  UcitajStavke;
end;

procedure TfrmOmiljeno.btnNazadClick(Sender: TObject);
begin
  frmMain.Show;
  Self.Hide;
end;

procedure TfrmOmiljeno.btnDodajUKorpuClick(Sender: TObject);
begin
  // Dodaje SVE omiljene proizvode u korpu
  dmPKV.qryOmiljeno.First;
  while not dmPKV.qryOmiljeno.Eof do
  begin
    dmPKV.DodajUKorpu(dmPKV.qryOmiljeno.FieldByName('ProizvodID').AsInteger, 1);
    dmPKV.qryOmiljeno.Next;
  end;
  ShowMessage('Svi omiljeni proizvodi su dodati u korpu!');
end;

// donji meni
procedure TfrmOmiljeno.sbtnPocetnaClick(Sender: TObject);
begin
  frmMain.Show;
  Self.Hide;
end;

procedure TfrmOmiljeno.sbtnProizvodiClick(Sender: TObject);
begin
  if not Assigned(frmProizvodi) then
    Application.CreateForm(TfrmProizvodi, frmProizvodi);
  frmProizvodi.Show;
  Self.Hide;
end;

procedure TfrmOmiljeno.sbtnKorpaClick(Sender: TObject);
begin
  if not Assigned(frmKorpa) then
    Application.CreateForm(TfrmKorpa, frmKorpa);
  frmKorpa.Show;
  Self.Hide;
end;

procedure TfrmOmiljeno.sbtnProfilClick(Sender: TObject);
begin
  if not Assigned(frmProfil) then
    Application.CreateForm(TfrmProfil, frmProfil);
  frmProfil.Show;
  Self.Hide;
end;

end.
