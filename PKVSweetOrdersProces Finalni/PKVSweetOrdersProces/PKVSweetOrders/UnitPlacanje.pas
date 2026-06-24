unit UnitPlacanje;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Edit, FMX.Layouts, FMX.Objects;

type
  TfrmPlacanje = class(TForm)
    // --- Header ---
    layHeader: TLayout;
    btnNazad: TSpeedButton;
    lblNaslov: TLabel;
    lblLokacija: TLabel;
    // --- Lista stavki iz korpe ---
    vsStavke: TVertScrollBox;
    // --- Sekcija: Isporuka ---
    layIsporuka: TLayout;
    recIsporuka: TRectangle;
    lblIsporukaHeader: TLabel;
    recPreuzimanje: TRectangle;
    lblPreuzimanje: TLabel;
    lblPreuzimanjeOpis: TLabel;
    recDostava: TRectangle;
    lblDostava: TLabel;
    lblDostavaOpis: TLabel;
    // --- Sekcija: Placanje ---
    layPlacanje: TLayout;
    recPlacanje: TRectangle;
    lblPlacanjeHeader: TLabel;
    recGotovina: TRectangle;
    lblGotovina: TLabel;
    recKartica: TRectangle;
    lblKartica: TLabel;
    // --- Summary ---
    laySummary: TLayout;
    recSummary: TRectangle;
    lblDostavaLabel: TLabel;
    lblDostavaVrednost: TLabel;
    lblUkupnoLabel: TLabel;
    lblUkupnoVrednost: TLabel;
    // --- Dugme potvrdi ---
    btnPotvrda: TButton;
    procedure FormShow(Sender: TObject);
    procedure btnNazadClick(Sender: TObject);
    procedure btnPotvrdaClick(Sender: TObject);
    procedure recPreuzimanjeClick(Sender: TObject);
    procedure recDostavaClick(Sender: TObject);
    procedure recGotovinaClick(Sender: TObject);
    procedure recKarticaClick(Sender: TObject);
  private
    FIsporuka: string;   // 'preuzimanje' ili 'dostava'
    FPlacanje: string;   // 'gotovina' ili 'kartica'
    procedure UcitajStavke;
    procedure NapraviStavku(const Naziv, Tezina: string; Cena: Double; Kolicina: Integer);
    procedure OsveziUkupno;
    procedure OsveziIzbor;
  public
    { Public declarations }
  end;

var
  frmPlacanje: TfrmPlacanje;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitKorpa, UnitUspesnaPorudzbina, UnitNeuspesnaPorudzbina,
  UnitSlike;

const
  CENA_DOSTAVE = 0;
  // Boje
  CLR_ROZE     = $FFE91E63;
  CLR_BELA     = $FFFFFFFF;
  CLR_SVETLO   = $FFFCE4EC;
  CLR_IVICA    = $FFEEEEEE;
  CLR_SELECTED = $FFFCE4EC; // pozadina izabranog

// ================================================================
// INICIJALIZACIJA
// ================================================================

procedure TfrmPlacanje.FormShow(Sender: TObject);
begin
  FIsporuka := 'preuzimanje';
  FPlacanje := 'gotovina';

  // Header
  lblNaslov.Text := 'Placanje';
  lblNaslov.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblNaslov.TextSettings.Font.Size  := 18;
  lblNaslov.StyledSettings := lblNaslov.StyledSettings
    - [TStyledSetting.Style, TStyledSetting.Size];

  lblLokacija.Text := 'Kragujevac, Srbija';
  lblLokacija.TextSettings.FontColor := TAlphaColors.Gray;
  lblLokacija.TextSettings.Font.Size := 12;
  lblLokacija.StyledSettings := lblLokacija.StyledSettings
    - [TStyledSetting.FontColor, TStyledSetting.Size];

  // Sekcija Isporuka
  lblIsporukaHeader.Text := 'Isporuka';
  lblIsporukaHeader.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblIsporukaHeader.TextSettings.Font.Size  := 15;
  lblIsporukaHeader.StyledSettings := lblIsporukaHeader.StyledSettings
    - [TStyledSetting.Style, TStyledSetting.Size];

  lblPreuzimanje.Text := 'Preuzimanje u poslasticarnici';
  lblPreuzimanje.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblPreuzimanje.StyledSettings := lblPreuzimanje.StyledSettings - [TStyledSetting.Style];
  lblPreuzimanjeOpis.Text := 'Besplatno';
  lblPreuzimanjeOpis.TextSettings.FontColor := TAlphaColors.Gray;
  lblPreuzimanjeOpis.StyledSettings := lblPreuzimanjeOpis.StyledSettings
    - [TStyledSetting.FontColor];

  lblDostava.Text := 'Dostava na adresu';
  lblDostava.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblDostava.StyledSettings := lblDostava.StyledSettings - [TStyledSetting.Style];
  lblDostavaOpis.Text := '0 din';
  lblDostavaOpis.TextSettings.FontColor := TAlphaColors.Gray;
  lblDostavaOpis.StyledSettings := lblDostavaOpis.StyledSettings - [TStyledSetting.FontColor];

  recPreuzimanje.OnClick := recPreuzimanjeClick;
  recDostava.OnClick     := recDostavaClick;

  // Sekcija Placanje
  lblPlacanjeHeader.Text := 'Placanje';
  lblPlacanjeHeader.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblPlacanjeHeader.TextSettings.Font.Size  := 15;
  lblPlacanjeHeader.StyledSettings := lblPlacanjeHeader.StyledSettings
    - [TStyledSetting.Style, TStyledSetting.Size];

  lblGotovina.Text := 'Gotovina / kurirska sluzba';
  lblGotovina.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblGotovina.StyledSettings := lblGotovina.StyledSettings - [TStyledSetting.Style];

  lblKartica.Text := 'Platna kartica';
  lblKartica.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblKartica.StyledSettings := lblKartica.StyledSettings - [TStyledSetting.Style];

  recGotovina.OnClick := recGotovinaClick;
  recKartica.OnClick  := recKarticaClick;

  // Summary
  lblDostavaLabel.Text := 'Dostava';
  lblUkupnoLabel.Text  := 'Ukupno';

  // Dugme
  btnPotvrda.Text := 'POTVRDI I PLATI';
  btnPotvrda.TextSettings.FontColor  := TAlphaColors.White;
  btnPotvrda.TextSettings.Font.Style := [TFontStyle.fsBold];
  btnPotvrda.TextSettings.Font.Size  := 14;
  btnPotvrda.StyledSettings := btnPotvrda.StyledSettings
    - [TStyledSetting.FontColor, TStyledSetting.Style, TStyledSetting.Size];

  OsveziIzbor;
  UcitajStavke;
  OsveziUkupno;
end;

// ================================================================
// VIZUALNI PRIKAZ IZABRANE OPCIJE
// ================================================================

procedure TfrmPlacanje.OsveziIzbor;
begin
  // Isporuka
  if FIsporuka = 'preuzimanje' then
  begin
    recPreuzimanje.Fill.Color := CLR_SVETLO;
    recPreuzimanje.Stroke.Color := CLR_ROZE;
    recDostava.Fill.Color := CLR_BELA;
    recDostava.Stroke.Color := CLR_IVICA;
  end
  else
  begin
    recDostava.Fill.Color := CLR_SVETLO;
    recDostava.Stroke.Color := CLR_ROZE;
    recPreuzimanje.Fill.Color := CLR_BELA;
    recPreuzimanje.Stroke.Color := CLR_IVICA;
  end;

  // Nacin placanja
  if FPlacanje = 'gotovina' then
  begin
    recGotovina.Fill.Color := CLR_SVETLO;
    recGotovina.Stroke.Color := CLR_ROZE;
    recKartica.Fill.Color := CLR_BELA;
    recKartica.Stroke.Color := CLR_IVICA;
  end
  else
  begin
    recKartica.Fill.Color := CLR_SVETLO;
    recKartica.Stroke.Color := CLR_ROZE;
    recGotovina.Fill.Color := CLR_BELA;
    recGotovina.Stroke.Color := CLR_IVICA;
  end;

  OsveziUkupno;
end;

procedure TfrmPlacanje.recPreuzimanjeClick(Sender: TObject);
begin
  FIsporuka := 'preuzimanje';
  OsveziIzbor;
end;

procedure TfrmPlacanje.recDostavaClick(Sender: TObject);
begin
  FIsporuka := 'dostava';
  OsveziIzbor;
end;

procedure TfrmPlacanje.recGotovinaClick(Sender: TObject);
begin
  FPlacanje := 'gotovina';
  OsveziIzbor;
end;

procedure TfrmPlacanje.recKarticaClick(Sender: TObject);
begin
  FPlacanje := 'kartica';
  OsveziIzbor;
end;

// ================================================================
// LISTA STAVKI
// ================================================================

procedure TfrmPlacanje.UcitajStavke;
var
  I: Integer;
begin
  for I := vsStavke.Content.ChildrenCount - 1 downto 0 do
    vsStavke.Content.Children[I].Free;

  dmPKV.UcitajKorpu;
  dmPKV.qryKorpa.First;
  while not dmPKV.qryKorpa.Eof do
  begin
    NapraviStavku(
      dmPKV.qryKorpa.FieldByName('Naziv').AsString,
      dmPKV.qryKorpa.FieldByName('Tezina').AsString,
      dmPKV.qryKorpa.FieldByName('Cena').AsFloat,
      dmPKV.qryKorpa.FieldByName('Kolicina').AsInteger
    );
    dmPKV.qryKorpa.Next;
  end;
end;

procedure TfrmPlacanje.NapraviStavku(const Naziv, Tezina: string;
  Cena: Double; Kolicina: Integer);
var
  Red:       TRectangle;
  recSlika:  TRectangle;
  lblNaziv:  TLabel;
  lblTezina: TLabel;
  lblKol:    TLabel;
  lblCena:   TLabel;
begin
  Red := TRectangle.Create(vsStavke);
  Red.Parent := vsStavke;
  Red.Align  := TAlignLayout.Top;
  Red.Height := 80;
  Red.Margins.Left   := 12;
  Red.Margins.Right  := 12;
  Red.Margins.Top    := 4;
  Red.Margins.Bottom := 4;
  Red.Fill.Color   := TAlphaColors.White;
  Red.Stroke.Color := CLR_IVICA;
  Red.XRadius := 10;
  Red.YRadius := 10;

  recSlika := TRectangle.Create(Red);
  recSlika.Parent := Red;
  recSlika.Align  := TAlignLayout.Left;
  recSlika.Width  := 65;
  recSlika.Margins.Left   := 8;
  recSlika.Margins.Top    := 8;
  recSlika.Margins.Bottom := 8;
  recSlika.Fill.Color     := CLR_SVETLO;
  recSlika.Stroke.Kind    := TBrushKind.None;
  recSlika.XRadius        := 8;
  recSlika.YRadius        := 8;

  var imgSlika := TImage.Create(recSlika);
  imgSlika.Parent   := recSlika;
  imgSlika.Align    := TAlignLayout.Client;
  imgSlika.WrapMode := TImageWrapMode.Fit;
  imgSlika.HitTest  := False;
  PostaviSliku(Naziv, imgSlika);

  lblNaziv := TLabel.Create(Red);
  lblNaziv.Parent     := Red;
  lblNaziv.Position.X := 82;
  lblNaziv.Position.Y := 12;
  lblNaziv.Width      := 140;
  lblNaziv.Height     := 22;
  lblNaziv.Text := Naziv;
  lblNaziv.TextSettings.Font.Size  := 13;
  lblNaziv.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblNaziv.StyledSettings := lblNaziv.StyledSettings
    - [TStyledSetting.Style, TStyledSetting.Size];

  lblTezina := TLabel.Create(Red);
  lblTezina.Parent     := Red;
  lblTezina.Position.X := 82;
  lblTezina.Position.Y := 33;
  lblTezina.Width      := 110;
  lblTezina.Height     := 18;
  lblTezina.Text := Tezina;
  lblTezina.TextSettings.Font.Size  := 10;
  lblTezina.TextSettings.FontColor  := TAlphaColors.Gray;
  lblTezina.StyledSettings := lblTezina.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.FontColor];

  lblKol := TLabel.Create(Red);
  lblKol.Parent     := Red;
  lblKol.Position.X := 82;
  lblKol.Position.Y := 52;
  lblKol.Width      := 60;
  lblKol.Height     := 18;
  lblKol.Text := 'Kolicina: ' + IntToStr(Kolicina);
  lblKol.TextSettings.Font.Size := 10;
  lblKol.TextSettings.FontColor := TAlphaColors.Gray;
  lblKol.StyledSettings := lblKol.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.FontColor];

  lblCena := TLabel.Create(Red);
  lblCena.Parent := Red;
  lblCena.Align  := TAlignLayout.Right;
  lblCena.Width  := 90;
  lblCena.Margins.Right := 12;
  lblCena.Text := FormatFloat('#,##0', Cena * Kolicina) + ' din';
  lblCena.TextSettings.Font.Size  := 13;
  lblCena.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblCena.TextSettings.HorzAlign  := TTextAlign.Trailing;
  lblCena.StyledSettings := lblCena.StyledSettings
    - [TStyledSetting.Style, TStyledSetting.Size];
end;

procedure TfrmPlacanje.OsveziUkupno;
var
  Dostava, Ukupno: Double;
begin
  if FIsporuka = 'dostava' then
    Dostava := CENA_DOSTAVE
  else
    Dostava := 0;

  // Ukupno sa promo popustom iz korpe (PKV10 / PKV20)
  Ukupno := dmPKV.UkupnaCenaKorpe * (1 - dmPKV.PromoPopust) + Dostava;

  if dmPKV.PromoPopust > 0 then
    lblUkupnoLabel.Text := 'Ukupno (' + dmPKV.PromoKod + ' -' +
      FormatFloat('0', dmPKV.PromoPopust * 100) + '%)'
  else
    lblUkupnoLabel.Text := 'Ukupno';

  lblDostavaVrednost.Text := FormatFloat('#,##0', Dostava) + ' din';
  lblUkupnoVrednost.Text  := FormatFloat('#,##0', Ukupno)  + ' din';
  lblUkupnoVrednost.TextSettings.FontColor  := CLR_ROZE;
  lblUkupnoVrednost.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblUkupnoVrednost.StyledSettings := lblUkupnoVrednost.StyledSettings
    - [TStyledSetting.FontColor, TStyledSetting.Style];
end;

// ================================================================
// POTVRDI PORUDZBINU
// ================================================================

procedure TfrmPlacanje.btnPotvrdaClick(Sender: TObject);
var
  NacinPlacanja: string;
  PorudzbinaID: Integer;
  Uspeh: Boolean;
begin
  if dmPKV.qryKorpa.IsEmpty then
  begin
    ShowMessage('Korpa je prazna!');
    Exit;
  end;

  if FPlacanje = 'gotovina' then
    NacinPlacanja := 'Gotovina'
  else
    NacinPlacanja := 'Kartica';

  if FIsporuka = 'dostava' then
    NacinPlacanja := NacinPlacanja + ' - Dostava'
  else
    NacinPlacanja := NacinPlacanja + ' - Preuzimanje';

  // Simulacija: 90% uspeh
  Uspeh := Random(10) < 9;

  if Uspeh then
  begin
    try
      PorudzbinaID := dmPKV.KreirajPorudzbinu(NacinPlacanja, CENA_DOSTAVE);
      if PorudzbinaID > 0 then
      begin
        if not Assigned(frmUspesnaPorudzbina) then
          Application.CreateForm(TfrmUspesnaPorudzbina, frmUspesnaPorudzbina);
        frmUspesnaPorudzbina.Show;
        Self.Hide;
      end
      else
        Uspeh := False;
    except
      Uspeh := False;
    end;
  end;

  if not Uspeh then
  begin
    if not Assigned(frmNeuspesnaPorudzbina) then
      Application.CreateForm(TfrmNeuspesnaPorudzbina, frmNeuspesnaPorudzbina);
    frmNeuspesnaPorudzbina.Show;
    Self.Hide;
  end;
end;

procedure TfrmPlacanje.btnNazadClick(Sender: TObject);
begin
  if Assigned(frmKorpa) then
    frmKorpa.Show;
  Self.Hide;
end;

initialization
  Randomize;

end.
