unit UnitProizvodi;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Edit, FMX.Layouts, FMX.Objects;

type
  TfrmProizvodi = class(TForm)
    layHeader: TLayout;
    btnNazad: TSpeedButton;
    lblNaslov: TLabel;
    edtPretraga: TEdit;
    vsProizvodi: TVertScrollBox;
    layNav: TLayout;
    sbtnPocetna: TSpeedButton;
    sbtnProizvodi: TSpeedButton;
    sbtnKorpa: TSpeedButton;
    sbtnOmiljeno: TSpeedButton;
    sbtnProfil: TSpeedButton;
    procedure FormShow(Sender: TObject);
    procedure btnNazadClick(Sender: TObject);
    procedure edtPretragaChangeTracking(Sender: TObject);
    procedure sbtnPocetnaClick(Sender: TObject);
    procedure sbtnKorpaClick(Sender: TObject);
    procedure sbtnOmiljenoClick(Sender: TObject);
    procedure sbtnProfilClick(Sender: TObject);
  private
    procedure UcitajProizvode(const Pretraga: string = '');
    procedure NapraviProizvod(ProizvodID: Integer; const Naziv, Tezina, SlikaPath, Kategorija: string;
      Cena: Double);
    procedure DugmeDodajClick(Sender: TObject);
    procedure DugmeOmiljenoClick(Sender: TObject);
  public
    { Public declarations }
  end;

var
  frmProizvodi: TfrmProizvodi;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitMain, UnitKorpa, UnitOmiljeno, UnitProfil, UnitSlike;

procedure TfrmProizvodi.FormShow(Sender: TObject);
begin
  lblNaslov.Text := 'Svi proizvodi';
  edtPretraga.Text := '';
  UcitajProizvode;
end;

procedure TfrmProizvodi.UcitajProizvode(const Pretraga: string = '');
var
  I: Integer;
begin
  // Brisi SAMO kartice proizvoda (TRectangle) - nikad druge komponente,
  // inace nastaje Access Violation pri sledecem pristupu obrisanoj komponenti
  for I := vsProizvodi.Content.ChildrenCount - 1 downto 0 do
    if vsProizvodi.Content.Children[I] is TRectangle then
      vsProizvodi.Content.Children[I].Free;

  // Direktan SQL upit jer hocemo da filtriramo po nazivu
  dmPKV.qryProizvodi.Close;
  if Pretraga = '' then
    dmPKV.qryProizvodi.SQL.Text := 'SELECT * FROM Proizvodi ORDER BY Naziv'
  else
  begin
    dmPKV.qryProizvodi.SQL.Text :=
      'SELECT * FROM Proizvodi WHERE Naziv LIKE :P ORDER BY Naziv';
    dmPKV.qryProizvodi.ParamByName('P').AsString := '%' + Pretraga + '%';
  end;
  dmPKV.qryProizvodi.Open;

  dmPKV.qryProizvodi.First;
  while not dmPKV.qryProizvodi.Eof do
  begin
    NapraviProizvod(
      dmPKV.qryProizvodi.FieldByName('ID').AsInteger,
      dmPKV.qryProizvodi.FieldByName('Naziv').AsString,
      dmPKV.qryProizvodi.FieldByName('Tezina').AsString,
      dmPKV.qryProizvodi.FieldByName('SlikaPath').AsString,
      dmPKV.qryProizvodi.FieldByName('Kategorija').AsString,
      dmPKV.qryProizvodi.FieldByName('Cena').AsFloat
    );
    dmPKV.qryProizvodi.Next;
  end;
end;

procedure TfrmProizvodi.NapraviProizvod(ProizvodID: Integer;
  const Naziv, Tezina, SlikaPath, Kategorija: string; Cena: Double);
var
  Red: TRectangle;
  Slika: TRectangle;
  imgSlika: TImage;
  lblInicijal: TLabel;
  lblNaziv, lblTezina, lblCena: TLabel;
  btnDodaj, btnSrce: TButton;
begin
  Red := TRectangle.Create(vsProizvodi);
  Red.Parent := vsProizvodi;
  Red.Align  := TAlignLayout.Top;
  Red.Height := 90;
  Red.Margins.Left   := 10;
  Red.Margins.Right  := 10;
  Red.Margins.Top    := 5;
  Red.Margins.Bottom := 5;
  Red.Fill.Color   := TAlphaColors.White;
  Red.Stroke.Color := $FFEEEEEE;
  Red.XRadius := 10;
  Red.YRadius := 10;

  Slika := TRectangle.Create(Red);
  Slika.Parent := Red;
  Slika.Align  := TAlignLayout.Left;
  Slika.Width  := 70;
  Slika.Margins.Left   := 8;
  Slika.Margins.Top    := 8;
  Slika.Margins.Bottom := 8;
  Slika.Fill.Color := $FFFCE4EC;
  Slika.Stroke.Kind := TBrushKind.None;
  Slika.XRadius := 6;
  Slika.YRadius := 6;

  if not ImaSliku(Naziv) then
  begin
    lblInicijal := TLabel.Create(Slika);
    lblInicijal.Parent   := Slika;
    lblInicijal.Align    := TAlignLayout.Client;
    lblInicijal.HitTest  := False;
    lblInicijal.Text     := Copy(Naziv, 1, 1);
    lblInicijal.TextSettings.Font.Size  := 30;
    lblInicijal.TextSettings.Font.Style := [TFontStyle.fsBold];
    lblInicijal.TextSettings.FontColor  := $FFCC004A;
    lblInicijal.TextSettings.HorzAlign  := TTextAlign.Center;
    lblInicijal.TextSettings.VertAlign  := TTextAlign.Center;
    lblInicijal.StyledSettings := lblInicijal.StyledSettings
      - [TStyledSetting.FontColor, TStyledSetting.Size, TStyledSetting.Style];
  end;

  imgSlika := TImage.Create(Slika);
  imgSlika.Parent  := Slika;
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

  lblNaziv := TLabel.Create(Red);
  lblNaziv.Parent := Red;
  lblNaziv.Position.X := 90;
  lblNaziv.Position.Y := 15;
  lblNaziv.Width  := 150;
  lblNaziv.Height := 22;
  lblNaziv.Text := Naziv;
  lblNaziv.TextSettings.Font.Size := 14;
  lblNaziv.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblNaziv.StyledSettings := lblNaziv.StyledSettings - [TStyledSetting.Style, TStyledSetting.Size];

  lblTezina := TLabel.Create(Red);
  lblTezina.Parent := Red;
  lblTezina.Position.X := 90;
  lblTezina.Position.Y := 38;
  lblTezina.Width  := 100;
  lblTezina.Height := 18;
  lblTezina.Text := Tezina;
  lblTezina.TextSettings.Font.Size := 11;
  lblTezina.TextSettings.FontColor := TAlphaColors.Gray;
  lblTezina.StyledSettings := lblTezina.StyledSettings - [TStyledSetting.Size, TStyledSetting.FontColor];

  lblCena := TLabel.Create(Red);
  lblCena.Parent := Red;
  lblCena.Position.X := 90;
  lblCena.Position.Y := 58;
  lblCena.Width  := 100;
  lblCena.Height := 22;
  lblCena.Text := FormatFloat('#,##0', Cena) + ' din';
  lblCena.TextSettings.Font.Size := 13;
  lblCena.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblCena.StyledSettings := lblCena.StyledSettings - [TStyledSetting.Style, TStyledSetting.Size];

  // Desna strana: srce + dodaj u zajednickom layoutu (uvek poravnati desno)
  var layDesno: TLayout;
  layDesno := TLayout.Create(Red);
  layDesno.Parent := Red;
  layDesno.Align  := TAlignLayout.Right;
  layDesno.Width  := 84;

  // Dugme srce (omiljeno)
  btnSrce := TButton.Create(layDesno);
  btnSrce.Parent := layDesno;
  btnSrce.Position.X := 4;
  btnSrce.Position.Y := 29;
  btnSrce.Width  := 34;
  btnSrce.Height := 34;
  if dmPKV.JeUOmiljenom(ProizvodID) then
    btnSrce.Text := #$2665   // ♥ u omiljenima
  else
    btnSrce.Text := #$2661;  // ♡ nije u omiljenima
  btnSrce.Tag := ProizvodID;
  btnSrce.OnClick := DugmeOmiljenoClick;

  // Dugme dodaj u korpu (+)
  btnDodaj := TButton.Create(layDesno);
  btnDodaj.Parent := layDesno;
  btnDodaj.Position.X := 44;
  btnDodaj.Position.Y := 29;
  btnDodaj.Width  := 34;
  btnDodaj.Height := 34;
  btnDodaj.Text := '+';
  btnDodaj.Tag := ProizvodID;
  btnDodaj.OnClick := DugmeDodajClick;
end;

procedure TfrmProizvodi.DugmeDodajClick(Sender: TObject);
begin
  if not (Sender is TButton) then Exit;

  if dmPKV.CurrentUserID = 0 then
  begin
    ShowMessage('Morate biti prijavljeni!');
    Exit;
  end;

  dmPKV.DodajUKorpu(TButton(Sender).Tag, 1);
  ShowMessage('Proizvod je dodat u korpu!');
end;

procedure TfrmProizvodi.DugmeOmiljenoClick(Sender: TObject);
var
  ProizvodID: Integer;
begin
  if not (Sender is TButton) then Exit;
  ProizvodID := TButton(Sender).Tag;

  if dmPKV.CurrentUserID = 0 then
  begin
    ShowMessage('Morate biti prijavljeni!');
    Exit;
  end;

  if dmPKV.JeUOmiljenom(ProizvodID) then
    dmPKV.IzbaciIzOmiljenog(ProizvodID)
  else
    dmPKV.DodajUOmiljeno(ProizvodID);

  UcitajProizvode(edtPretraga.Text);
end;

procedure TfrmProizvodi.edtPretragaChangeTracking(Sender: TObject);
begin
  UcitajProizvode(edtPretraga.Text);
end;

procedure TfrmProizvodi.btnNazadClick(Sender: TObject);
begin
  frmMain.Show;
  Self.Hide;
end;

procedure TfrmProizvodi.sbtnPocetnaClick(Sender: TObject);
begin
  frmMain.Show;
  Self.Hide;
end;

procedure TfrmProizvodi.sbtnKorpaClick(Sender: TObject);
begin
  if not Assigned(frmKorpa) then
    Application.CreateForm(TfrmKorpa, frmKorpa);
  frmKorpa.Show;
  Self.Hide;
end;

procedure TfrmProizvodi.sbtnOmiljenoClick(Sender: TObject);
begin
  if not Assigned(frmOmiljeno) then
    Application.CreateForm(TfrmOmiljeno, frmOmiljeno);
  frmOmiljeno.Show;
  Self.Hide;
end;

procedure TfrmProizvodi.sbtnProfilClick(Sender: TObject);
begin
  if not Assigned(frmProfil) then
    Application.CreateForm(TfrmProfil, frmProfil);
  frmProfil.Show;
  Self.Hide;
end;

end.
