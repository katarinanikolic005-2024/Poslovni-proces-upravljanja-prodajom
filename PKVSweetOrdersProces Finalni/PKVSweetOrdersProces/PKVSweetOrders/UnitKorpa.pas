unit UnitKorpa;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Layouts, FMX.Objects,
  FMX.Edit, FireDAC.Comp.Client;

type
  TfrmKorpa = class(TForm)
    layHeader: TLayout;
    btnNazad: TSpeedButton;
    lblNaslov: TLabel;
    layNav: TLayout;
    sbtnPocetna: TSpeedButton;
    sbtnProizvodi: TSpeedButton;
    sbtnKorpa: TSpeedButton;
    sbtnOmiljeno: TSpeedButton;
    sbtnProfil: TSpeedButton;
    layDno: TLayout;
    layPromo: TLayout;
    edtPromo: TEdit;
    btnPromo: TButton;
    btnNaruci: TButton;
    vsStavke: TVertScrollBox;
    procedure FormShow(Sender: TObject);
    procedure btnNazadClick(Sender: TObject);
    procedure btnNaruciClick(Sender: TObject);
    procedure btnPromoClick(Sender: TObject);
    procedure sbtnPocetnaClick(Sender: TObject);
    procedure sbtnProizvodiClick(Sender: TObject);
    procedure sbtnOmiljenoClick(Sender: TObject);
    procedure sbtnProfilClick(Sender: TObject);
    procedure sbtnKorpaClick(Sender: TObject);
  private
    procedure UcitajKorpu;
    procedure NapraviStavku(ProizvodID: Integer; const Naziv, Tezina: string;
      Cena: Double; Kolicina: Integer);
    procedure DugmeMinusClick(Sender: TObject);
    procedure DugmePlusClick(Sender: TObject);
    procedure DugmeObrisiClick(Sender: TObject);
    procedure OsveziUkupno;
  public
    { Public declarations }
  end;

var
  frmKorpa: TfrmKorpa;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitMain, UnitOmiljeno, UnitProfil, UnitProizvodi,
  UnitPlacanje, UnitSlike;

procedure TfrmKorpa.FormShow(Sender: TObject);
begin
  lblNaslov.Text := 'Moja korpa';
  edtPromo.Text := dmPKV.PromoKod;
  UcitajKorpu;
  OsveziUkupno;
end;

procedure TfrmKorpa.UcitajKorpu;
var
  I: Integer;
begin
  for I := vsStavke.Content.ChildrenCount - 1 downto 0 do
    vsStavke.Content.Children[I].Free;

  if not Assigned(dmPKV) then Exit;
  if dmPKV.CurrentUserID = 0 then Exit;

  dmPKV.UcitajKorpu;
  dmPKV.qryKorpa.First;
  while not dmPKV.qryKorpa.Eof do
  begin
    NapraviStavku(
      dmPKV.qryKorpa.FieldByName('ProizvodID').AsInteger,
      dmPKV.qryKorpa.FieldByName('Naziv').AsString,
      dmPKV.qryKorpa.FieldByName('Tezina').AsString,
      dmPKV.qryKorpa.FieldByName('Cena').AsFloat,
      dmPKV.qryKorpa.FieldByName('Kolicina').AsInteger
    );
    dmPKV.qryKorpa.Next;
  end;
end;

procedure TfrmKorpa.NapraviStavku(ProizvodID: Integer; const Naziv, Tezina: string;
  Cena: Double; Kolicina: Integer);
var
  Red:      TRectangle;
  recSlika: TRectangle;
  imgSlika: TImage;
  layDesno: TLayout;
  btnX:     TButton;
  lblCena:  TLabel;
  lblNaz:   TLabel;
  lblTez:   TLabel;
  layKol:   TLayout;
  btnMinus: TButton;
  lblKol:   TLabel;
  btnPlus:  TButton;
begin
  Red := TRectangle.Create(vsStavke);
  Red.Parent  := vsStavke;
  Red.Align   := TAlignLayout.Top;
  Red.Height  := 90;
  Red.Margins.Left   := 12;
  Red.Margins.Right  := 12;
  Red.Margins.Top    := 4;
  Red.Margins.Bottom := 4;
  Red.Fill.Color   := TAlphaColors.White;
  Red.Stroke.Color := $FFEEEEEE;
  Red.XRadius := 12;
  Red.YRadius := 12;
  Red.Tag := ProizvodID;

  // Slika levo
  recSlika := TRectangle.Create(Red);
  recSlika.Parent := Red;
  recSlika.Align  := TAlignLayout.Left;
  recSlika.Width  := 70;
  recSlika.Margins.Left   := 8;
  recSlika.Margins.Top    := 8;
  recSlika.Margins.Bottom := 8;
  recSlika.Fill.Color  := $FFFCE4EC;
  recSlika.Stroke.Kind := TBrushKind.None;
  recSlika.XRadius := 8;
  recSlika.YRadius := 8;

  imgSlika := TImage.Create(recSlika);
  imgSlika.Parent   := recSlika;
  imgSlika.Align    := TAlignLayout.Client;
  imgSlika.WrapMode := TImageWrapMode.Fit;
  imgSlika.HitTest  := False;
  PostaviSliku(Naziv, imgSlika);

  // Desna kolona: malo X dugme gore + cena dole (uvek uz desnu ivicu)
  layDesno := TLayout.Create(Red);
  layDesno.Parent := Red;
  layDesno.Align  := TAlignLayout.Right;
  layDesno.Width  := 112;

  btnX := TButton.Create(layDesno);
  btnX.Parent     := layDesno;
  btnX.Position.X := 80;
  btnX.Position.Y := 8;
  btnX.Width      := 24;
  btnX.Height     := 24;
  btnX.Text       := 'X';
  btnX.Tag        := ProizvodID;
  btnX.OnClick    := DugmeObrisiClick;

  lblCena := TLabel.Create(layDesno);
  lblCena.Parent     := layDesno;
  lblCena.Position.X := 0;
  lblCena.Position.Y := 56;
  lblCena.Width      := 104;
  lblCena.Height     := 22;
  lblCena.Text       := FormatFloat('#,##0', Cena * Kolicina) + ' din';
  lblCena.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblCena.TextSettings.Font.Size  := 13;
  lblCena.TextSettings.FontColor  := $FFE91E63;
  lblCena.TextSettings.HorzAlign  := TTextAlign.Trailing;
  lblCena.StyledSettings := lblCena.StyledSettings
    - [TStyledSetting.Style, TStyledSetting.Size, TStyledSetting.FontColor];

  // Sredina: naziv, tezina, pa ispod - kolicina +
  lblNaz := TLabel.Create(Red);
  lblNaz.Parent     := Red;
  lblNaz.Position.X := 86;
  lblNaz.Position.Y := 8;
  lblNaz.Width      := 160;
  lblNaz.Height     := 20;
  lblNaz.Text       := Naziv;
  lblNaz.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblNaz.TextSettings.Font.Size  := 13;
  lblNaz.StyledSettings := lblNaz.StyledSettings - [TStyledSetting.Style, TStyledSetting.Size];

  lblTez := TLabel.Create(Red);
  lblTez.Parent     := Red;
  lblTez.Position.X := 86;
  lblTez.Position.Y := 28;
  lblTez.Width      := 150;
  lblTez.Height     := 16;
  lblTez.Text       := Tezina;
  lblTez.TextSettings.Font.Size  := 10;
  lblTez.TextSettings.FontColor  := TAlphaColors.Gray;
  lblTez.StyledSettings := lblTez.StyledSettings - [TStyledSetting.Size, TStyledSetting.FontColor];

  // Kolicina: [-] broj [+] - fiksne pozicije, bez preklapanja
  layKol := TLayout.Create(Red);
  layKol.Parent     := Red;
  layKol.Position.X := 86;
  layKol.Position.Y := 52;
  layKol.Width      := 92;
  layKol.Height     := 28;

  btnMinus := TButton.Create(layKol);
  btnMinus.Parent     := layKol;
  btnMinus.Position.X := 0;
  btnMinus.Position.Y := 0;
  btnMinus.Width      := 28;
  btnMinus.Height     := 28;
  btnMinus.Text       := '-';
  btnMinus.Tag        := ProizvodID;
  btnMinus.OnClick    := DugmeMinusClick;

  lblKol := TLabel.Create(layKol);
  lblKol.Parent     := layKol;
  lblKol.Position.X := 30;
  lblKol.Position.Y := 0;
  lblKol.Width      := 32;
  lblKol.Height     := 28;
  lblKol.Text       := IntToStr(Kolicina);
  lblKol.TextSettings.HorzAlign := TTextAlign.Center;
  lblKol.TextSettings.VertAlign := TTextAlign.Center;

  btnPlus := TButton.Create(layKol);
  btnPlus.Parent     := layKol;
  btnPlus.Position.X := 64;
  btnPlus.Position.Y := 0;
  btnPlus.Width      := 28;
  btnPlus.Height     := 28;
  btnPlus.Text       := '+';
  btnPlus.Tag        := ProizvodID;
  btnPlus.OnClick    := DugmePlusClick;
end;

procedure TfrmKorpa.OsveziUkupno;
var
  Ukupno: Double;
begin
  if not Assigned(dmPKV) then Exit;
  Ukupno := dmPKV.UkupnaCenaKorpe * (1 - dmPKV.PromoPopust);
  if dmPKV.PromoPopust > 0 then
    btnNaruci.Text := 'Idi na naplatu  |  ' + FormatFloat('#,##0', Ukupno) +
      ' din  (' + dmPKV.PromoKod + ' -' +
      FormatFloat('0', dmPKV.PromoPopust * 100) + '%)'
  else
    btnNaruci.Text := 'Idi na naplatu  |  ' + FormatFloat('#,##0', Ukupno) + ' din';
end;

procedure TfrmKorpa.btnPromoClick(Sender: TObject);
begin
  if not Assigned(dmPKV) then Exit;
  if Trim(edtPromo.Text) = '' then
  begin
    dmPKV.PrimeniPromoKod('');
    OsveziUkupno;
    Exit;
  end;
  if dmPKV.PrimeniPromoKod(edtPromo.Text) then
    ShowMessage('Promo kod ' + dmPKV.PromoKod + ' je primenjen! Popust ' +
      FormatFloat('0', dmPKV.PromoPopust * 100) + '%')
  else
    ShowMessage('Nepostojeci promo kod!');
  OsveziUkupno;
end;

procedure TfrmKorpa.DugmeMinusClick(Sender: TObject);
var
  ProizvodID, NovaKol: Integer;
begin
  if not (Sender is TButton) then Exit;
  ProizvodID := TButton(Sender).Tag;
  NovaKol    := dmPKV.KolicinaUKorpi(ProizvodID) - 1;
  dmPKV.PromeniKolicinuUKorpi(ProizvodID, NovaKol);
  UcitajKorpu;
  OsveziUkupno;
end;

procedure TfrmKorpa.DugmePlusClick(Sender: TObject);
var
  ProizvodID: Integer;
begin
  if not (Sender is TButton) then Exit;
  ProizvodID := TButton(Sender).Tag;
  dmPKV.DodajUKorpu(ProizvodID, 1);
  UcitajKorpu;
  OsveziUkupno;
end;

procedure TfrmKorpa.DugmeObrisiClick(Sender: TObject);
begin
  if not (Sender is TButton) then Exit;
  dmPKV.IzbaciIzKorpe(TButton(Sender).Tag);
  UcitajKorpu;
  OsveziUkupno;
end;

procedure TfrmKorpa.btnNaruciClick(Sender: TObject);
begin
  if dmPKV.BrojStavkiUKorpi = 0 then
  begin
    ShowMessage('Korpa je prazna!');
    Exit;
  end;
  if not Assigned(frmPlacanje) then
    Application.CreateForm(TfrmPlacanje, frmPlacanje);
  frmPlacanje.Show;
  Self.Hide;
end;

procedure TfrmKorpa.btnNazadClick(Sender: TObject);
begin
  if Assigned(frmMain) then frmMain.Show;
  Self.Hide;
end;

procedure TfrmKorpa.sbtnPocetnaClick(Sender: TObject);
begin
  if Assigned(frmMain) then frmMain.Show;
  Self.Hide;
end;

procedure TfrmKorpa.sbtnProizvodiClick(Sender: TObject);
begin
  if not Assigned(frmProizvodi) then
    Application.CreateForm(TfrmProizvodi, frmProizvodi);
  frmProizvodi.Show;
  Self.Hide;
end;

procedure TfrmKorpa.sbtnKorpaClick(Sender: TObject);
begin
  UcitajKorpu;
end;

procedure TfrmKorpa.sbtnOmiljenoClick(Sender: TObject);
begin
  if not Assigned(frmOmiljeno) then
    Application.CreateForm(TfrmOmiljeno, frmOmiljeno);
  frmOmiljeno.Show;
  Self.Hide;
end;

procedure TfrmKorpa.sbtnProfilClick(Sender: TObject);
begin
  if not Assigned(frmProfil) then
    Application.CreateForm(TfrmProfil, frmProfil);
  frmProfil.Show;
  Self.Hide;
end;

end.
