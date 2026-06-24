unit UnitMain;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Edit, FMX.Layouts, FMX.Objects;

type
  TfrmMain = class(TForm)
    Z: TVertScrollBox;
    layHeader: TLayout;
    recLogo: TRectangle;
    lblLogoTekst: TLabel;
    lblLokacija: TLabel;
    edtSearch: TEdit;
    recBaner: TRectangle;
    layEksHeader: TLayout;
    lblEkskluzivna: TLabel;
    lblVidiSveEks: TLabel;
    hsEkskluzivna: THorzScrollBox;
    layPopHeader: TLayout;
    lblPopularno: TLabel;
    lblVidiSvePop: TLabel;
    hsPopularno: THorzScrollBox;
    laySlatkiHeader: TLayout;
    lblSlatkiSto: TLabel;
    hsSlatki: THorzScrollBox;
    layBottom: TLayout;
    sbtnPocetna: TSpeedButton;
    sbtnProizvodi: TSpeedButton;
    sbtnKorpa: TSpeedButton;
    sbtnOmiljeno: TSpeedButton;
    sbtnProfil: TSpeedButton;
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure sbtnKorpaClick(Sender: TObject);
    procedure sbtnOmiljenoClick(Sender: TObject);
    procedure sbtnProfilClick(Sender: TObject);
    procedure sbtnProizvodiClick(Sender: TObject);
    procedure sbtnPocetnaClick(Sender: TObject);
    procedure lblVidiSveEksClick(Sender: TObject);
    procedure lblVidiSvePopClick(Sender: TObject);
  private
    procedure UcitajSekciju(const Kategorija: string;
      Kontejner: THorzScrollBox);
    procedure NapraviKarticu(Kontejner: THorzScrollBox; ProizvodID: Integer;
      const Naziv, Tezina, Kategorija, SlikaPath: string; Cena: Double);
    procedure DugmePlusClick(Sender: TObject);
  public
    { Public declarations }
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitKorpa, UnitOmiljeno, UnitProfil, UnitProizvodi, UnitSlike;

// ================================================================
// INICIJALIZACIJA
// ================================================================

procedure TfrmMain.FormCreate(Sender: TObject);
begin
  // Sve je wrapped u try/except - ako neka komponenta ne postoji,
  // aplikacija nece pasti nego ce nastaviti normalno
  try
    if Assigned(recLogo) then
    begin
      recLogo.Fill.Color  := $FFE91E63;
      recLogo.Stroke.Kind := TBrushKind.None;
      recLogo.XRadius     := 22;
      recLogo.YRadius     := 22;
    end;

    if Assigned(lblLogoTekst) then
    begin
      lblLogoTekst.Text := 'PKV';
      lblLogoTekst.TextSettings.FontColor  := TAlphaColors.White;
      lblLogoTekst.TextSettings.Font.Style := [TFontStyle.fsBold];
      lblLogoTekst.StyledSettings := lblLogoTekst.StyledSettings
        - [TStyledSetting.FontColor, TStyledSetting.Style];
    end;

    if Assigned(lblLokacija) then
    begin
      lblLokacija.Text := 'Kragujevac, Srbija';
      lblLokacija.TextSettings.FontColor := TAlphaColors.Gray;
      lblLokacija.StyledSettings := lblLokacija.StyledSettings
        - [TStyledSetting.FontColor];
    end;

    if Assigned(edtSearch) then
      edtSearch.TextPrompt := 'Pretrazi...';

    if Assigned(recBaner) then
    begin
      recBaner.Stroke.Kind := TBrushKind.None;
      recBaner.XRadius     := 20;
      recBaner.YRadius     := 20;
    end;

    if Assigned(lblEkskluzivna) then
    begin
      lblEkskluzivna.Text := 'Ekskluzivna ponuda';
      lblEkskluzivna.TextSettings.Font.Style := [TFontStyle.fsBold];
      lblEkskluzivna.TextSettings.Font.Size  := 17;
      lblEkskluzivna.StyledSettings := lblEkskluzivna.StyledSettings
        - [TStyledSetting.Style, TStyledSetting.Size];
    end;

    if Assigned(lblVidiSveEks) then
    begin
      lblVidiSveEks.Text := 'vidi sve >';
      lblVidiSveEks.TextSettings.FontColor := $FFE91E63;
      lblVidiSveEks.TextSettings.Font.Size := 13;
      lblVidiSveEks.StyledSettings := lblVidiSveEks.StyledSettings
        - [TStyledSetting.FontColor, TStyledSetting.Size];
    end;

    if Assigned(lblPopularno) then
    begin
      lblPopularno.Text := 'Popularno';
      lblPopularno.TextSettings.Font.Style := [TFontStyle.fsBold];
      lblPopularno.TextSettings.Font.Size  := 17;
      lblPopularno.StyledSettings := lblPopularno.StyledSettings
        - [TStyledSetting.Style, TStyledSetting.Size];
    end;

    if Assigned(lblVidiSvePop) then
    begin
      lblVidiSvePop.Text := 'vidi sve >';
      lblVidiSvePop.TextSettings.FontColor := $FFE91E63;
      lblVidiSvePop.TextSettings.Font.Size := 13;
      lblVidiSvePop.StyledSettings := lblVidiSvePop.StyledSettings
        - [TStyledSetting.FontColor, TStyledSetting.Size];
    end;

    if Assigned(lblSlatkiSto) then
    begin
      lblSlatkiSto.Text := 'Slatki sto';
      lblSlatkiSto.TextSettings.Font.Style := [TFontStyle.fsBold];
      lblSlatkiSto.TextSettings.Font.Size  := 17;
      lblSlatkiSto.StyledSettings := lblSlatkiSto.StyledSettings
        - [TStyledSetting.Style, TStyledSetting.Size];
    end;

  except
    on E: Exception do
      ShowMessage('FormCreate greska: ' + E.Message);
  end;
end;

procedure TfrmMain.FormShow(Sender: TObject);
begin
  // Proveri da li je dmPKV kreiran pre nego sto pozoves bazu
  if not Assigned(dmPKV) then
  begin
    ShowMessage('Greska: DataModule nije kreiran!' + #13#10 +
                'Idi na Project → Options → Forms' + #13#10 +
                'i postavi dmPKV kao PRVI u Auto-create listi.');
    Exit;
  end;

  try
    if Assigned(hsEkskluzivna) then
      UcitajSekciju('Ekskluzivno', hsEkskluzivna);
    if Assigned(hsPopularno) then
      UcitajSekciju('Popularno', hsPopularno);
    if Assigned(hsSlatki) then
      UcitajSekciju('', hsSlatki);
  except
    on E: Exception do
      ShowMessage('FormShow greska: ' + E.Message);
  end;
end;

// ================================================================
// UCITAJ SEKCIJU IZ BAZE
// ================================================================

procedure TfrmMain.UcitajSekciju(const Kategorija: string;
  Kontejner: THorzScrollBox);
var
  I: Integer;
begin
  if not Assigned(Kontejner) then Exit;
  if not Assigned(dmPKV) then Exit;

  // Obrisi stare kartice
  for I := Kontejner.Content.ChildrenCount - 1 downto 0 do
    Kontejner.Content.Children[I].Free;

  // Ucitaj iz baze
  try
    dmPKV.UcitajProizvode(Kategorija);
    dmPKV.qryProizvodi.First;
    while not dmPKV.qryProizvodi.Eof do
    begin
      NapraviKarticu(
        Kontejner,
        dmPKV.qryProizvodi.FieldByName('ID').AsInteger,
        dmPKV.qryProizvodi.FieldByName('Naziv').AsString,
        dmPKV.qryProizvodi.FieldByName('Tezina').AsString,
        dmPKV.qryProizvodi.FieldByName('Kategorija').AsString,
        dmPKV.qryProizvodi.FieldByName('SlikaPath').AsString,
        dmPKV.qryProizvodi.FieldByName('Cena').AsFloat
      );
      dmPKV.qryProizvodi.Next;
    end;
  except
    on E: Exception do
      ShowMessage('Greska pri ucitavanju proizvoda: ' + E.Message);
  end;
end;

// ================================================================
// NAPRAVI KARTICU
// ================================================================

procedure TfrmMain.NapraviKarticu(Kontejner: THorzScrollBox; ProizvodID: Integer;
  const Naziv, Tezina, Kategorija, SlikaPath: string; Cena: Double);
var
  Kartica:   TRectangle;
  layDno:    TLayout;
  lblCena:   TLabel;
  btnPlus:   TButton;
  lblTezina: TLabel;
  lblNaziv:  TLabel;
  recSlika:  TRectangle;
  imgSlika:  TImage;
  recBadge:  TRectangle;
  lblBadge:  TLabel;
begin
  Kartica := TRectangle.Create(Kontejner);
  Kartica.Parent  := Kontejner;
  Kartica.Align   := TAlignLayout.Left;
  Kartica.Width   := 150;
  Kartica.Height  := 220;
  Kartica.Margins.Left   := 10;
  Kartica.Margins.Right  := 4;
  Kartica.Margins.Top    := 8;
  Kartica.Margins.Bottom := 8;
  Kartica.Fill.Color   := TAlphaColors.White;
  Kartica.Stroke.Color := $FFEEEEEE;
  Kartica.XRadius      := 16;
  Kartica.YRadius      := 16;

  // U FMX, Align=Top kontrole se prikazuju OBRNUTIM redosledom od kreiranja.
  // Kreirati OBRNUTIM redom: dno prvo (bice na dnu), slika zadnja (bice na vrhu).

  // 1. Dno: cena + dugme + (kreirano prvo → prikazuje se na DNu)
  layDno := TLayout.Create(Kartica);
  layDno.Parent := Kartica;
  layDno.Align  := TAlignLayout.Top;
  layDno.Height := 40;
  layDno.Margins.Top := 4;

  lblCena := TLabel.Create(layDno);
  lblCena.Parent := layDno;
  lblCena.Align  := TAlignLayout.Left;
  lblCena.Width  := 85;
  lblCena.Text   := FormatFloat('#,##0', Cena) + ' din';
  lblCena.Margins.Left := 10;
  lblCena.TextSettings.Font.Size  := 12;
  lblCena.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblCena.StyledSettings := lblCena.StyledSettings
    - [TStyledSetting.Style, TStyledSetting.Size];

  btnPlus := TButton.Create(layDno);
  btnPlus.Parent  := layDno;
  btnPlus.Align   := TAlignLayout.Right;
  btnPlus.Width   := 36;
  btnPlus.Height  := 36;
  btnPlus.Margins.Right  := 8;
  btnPlus.Margins.Bottom := 2;
  btnPlus.Text    := '+';
  btnPlus.TextSettings.Font.Size  := 20;
  btnPlus.TextSettings.FontColor  := TAlphaColors.White;
  btnPlus.StyledSettings := btnPlus.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.FontColor];
  btnPlus.Tag     := ProizvodID;
  btnPlus.OnClick := DugmePlusClick;

  // 2. Tezina (kreirano 2. → iznad dna)
  lblTezina := TLabel.Create(Kartica);
  lblTezina.Parent := Kartica;
  lblTezina.Align  := TAlignLayout.Top;
  lblTezina.Height := 18;
  lblTezina.Text   := Tezina;
  lblTezina.Margins.Left := 10;
  lblTezina.Margins.Top  := 2;
  lblTezina.TextSettings.Font.Size  := 10;
  lblTezina.TextSettings.FontColor  := TAlphaColors.Gray;
  lblTezina.StyledSettings := lblTezina.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.FontColor];

  // 3. Naziv (kreirano 3. → iznad tezine)
  lblNaziv := TLabel.Create(Kartica);
  lblNaziv.Parent := Kartica;
  lblNaziv.Align  := TAlignLayout.Top;
  lblNaziv.Height := 22;
  lblNaziv.Text   := Naziv;
  lblNaziv.Margins.Left := 10;
  lblNaziv.Margins.Top  := 8;
  lblNaziv.TextSettings.Font.Size  := 13;
  lblNaziv.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblNaziv.TextSettings.WordWrap   := False;
  lblNaziv.StyledSettings := lblNaziv.StyledSettings
    - [TStyledSetting.Style, TStyledSetting.Size];

  // 4. Slika (kreirano zadnje → prikazuje se na VRHU)
  recSlika := TRectangle.Create(Kartica);
  recSlika.Parent := Kartica;
  recSlika.Align  := TAlignLayout.Top;
  recSlika.Height := 118;
  recSlika.Margins.Left   := 8;
  recSlika.Margins.Right  := 8;
  recSlika.Margins.Top    := 8;
  recSlika.Fill.Color     := $FFFCE4EC;
  recSlika.Stroke.Kind    := TBrushKind.None;
  recSlika.XRadius        := 12;
  recSlika.YRadius        := 12;

  // Placeholder: inicijal naziva (samo kada nema prave slike)
  if not ImaSliku(Naziv) then
  begin
    var lblInicijal: TLabel;
    lblInicijal := TLabel.Create(recSlika);
    lblInicijal.Parent   := recSlika;
    lblInicijal.Align    := TAlignLayout.Client;
    lblInicijal.HitTest  := False;
    lblInicijal.Text     := Copy(Naziv, 1, 1);
    lblInicijal.TextSettings.Font.Size  := 44;
    lblInicijal.TextSettings.Font.Style := [TFontStyle.fsBold];
    lblInicijal.TextSettings.FontColor  := $FFCC004A;
    lblInicijal.TextSettings.HorzAlign  := TTextAlign.Center;
    lblInicijal.TextSettings.VertAlign  := TTextAlign.Center;
    lblInicijal.StyledSettings := lblInicijal.StyledSettings
      - [TStyledSetting.FontColor, TStyledSetting.Size, TStyledSetting.Style];
  end;

  // Prava slika iz resursa (prekriva placeholder ako postoji)
  imgSlika := TImage.Create(recSlika);
  imgSlika.Parent  := recSlika;
  imgSlika.Align   := TAlignLayout.Client;
  imgSlika.Margins.Left   := 1;
  imgSlika.Margins.Right  := 1;
  imgSlika.Margins.Top    := 1;
  imgSlika.Margins.Bottom := 1;
  imgSlika.WrapMode := TImageWrapMode.Fit;
  imgSlika.HitTest := False;
  PostaviSliku(Naziv, imgSlika);
  if (SlikaPath <> '') and FileExists(SlikaPath) then
  try
    imgSlika.Bitmap.LoadFromFile(SlikaPath);
  except
  end;

  if Kategorija <> '' then
  begin
    recBadge := TRectangle.Create(recSlika);
    recBadge.Parent     := recSlika;
    recBadge.Position.X := 6;
    recBadge.Position.Y := 6;
    recBadge.Width      := 82;
    recBadge.Height     := 24;
    recBadge.Fill.Color  := $FFE91E63;
    recBadge.Stroke.Kind := TBrushKind.None;
    recBadge.XRadius    := 12;
    recBadge.YRadius    := 12;
    lblBadge := TLabel.Create(recBadge);
    lblBadge.Parent := recBadge;
    lblBadge.Align  := TAlignLayout.Client;
    lblBadge.Text   := Kategorija;
    lblBadge.TextSettings.FontColor := TAlphaColors.White;
    lblBadge.TextSettings.Font.Size := 10;
    lblBadge.TextSettings.HorzAlign := TTextAlign.Center;
    lblBadge.StyledSettings := lblBadge.StyledSettings
      - [TStyledSetting.FontColor, TStyledSetting.Size];
  end;
end;

// ================================================================
// DUGME + KLIK
// ================================================================

procedure TfrmMain.DugmePlusClick(Sender: TObject);
begin
  if not (Sender is TButton) then Exit;
  if not Assigned(dmPKV) then Exit;
  if dmPKV.CurrentUserID = 0 then
  begin
    ShowMessage('Prvo se morate prijaviti!');
    Exit;
  end;
  try
    dmPKV.DodajUKorpu(TButton(Sender).Tag, 1);
    ShowMessage('Proizvod je dodat u korpu!');
  except
    on E: Exception do
      ShowMessage('Greska: ' + E.Message);
  end;
end;

// ================================================================
// NAVIGACIJA
// ================================================================

procedure TfrmMain.lblVidiSveEksClick(Sender: TObject);
begin
  sbtnProizvodiClick(nil);
end;

procedure TfrmMain.lblVidiSvePopClick(Sender: TObject);
begin
  sbtnProizvodiClick(nil);
end;

procedure TfrmMain.sbtnPocetnaClick(Sender: TObject);
begin
  FormShow(nil);
end;

procedure TfrmMain.sbtnProizvodiClick(Sender: TObject);
begin
  if not Assigned(frmProizvodi) then
    Application.CreateForm(TfrmProizvodi, frmProizvodi);
  frmProizvodi.Show;
  Self.Hide;
end;

procedure TfrmMain.sbtnKorpaClick(Sender: TObject);
begin
  if not Assigned(frmKorpa) then
    Application.CreateForm(TfrmKorpa, frmKorpa);
  frmKorpa.Show;
  Self.Hide;
end;

procedure TfrmMain.sbtnOmiljenoClick(Sender: TObject);
begin
  if not Assigned(frmOmiljeno) then
    Application.CreateForm(TfrmOmiljeno, frmOmiljeno);
  frmOmiljeno.Show;
  Self.Hide;
end;

procedure TfrmMain.sbtnProfilClick(Sender: TObject);
begin
  if not Assigned(frmProfil) then
    Application.CreateForm(TfrmProfil, frmProfil);
  frmProfil.Show;
  Self.Hide;
end;

end.
