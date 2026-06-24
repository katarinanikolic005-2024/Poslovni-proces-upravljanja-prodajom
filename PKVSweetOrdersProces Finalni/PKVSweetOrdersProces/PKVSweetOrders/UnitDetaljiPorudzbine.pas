unit UnitDetaljiPorudzbine;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Layouts, FMX.Objects,
  FireDAC.Comp.Client;

type
  TfrmDetaljiPorudzbine = class(TForm)
    layHeader: TLayout;
    btnNazad: TSpeedButton;
    lblNaslov: TLabel;
    vsStavke: TVertScrollBox;
    layDno: TLayout;
    lblIsporukaLabel: TLabel;
    lblIsporukaVrednost: TLabel;
    lblPlacanjeLabel: TLabel;
    lblPlacanjeVrednost: TLabel;
    lblDostavaLabel: TLabel;
    lblDostavaVrednost: TLabel;
    lblUkupnoLabel: TLabel;
    lblUkupnoVrednost: TLabel;
    procedure FormShow(Sender: TObject);
    procedure btnNazadClick(Sender: TObject);
  private
    procedure UcitajDetalje;
    procedure NapraviStavku(const Naziv, Tezina: string;
      Cena: Double; Kolicina: Integer);
  public
    PorudzbinaIDZaPrikaz: Integer;
  end;

var
  frmDetaljiPorudzbine: TfrmDetaljiPorudzbine;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitPorudzbine, UnitSlike;

procedure TfrmDetaljiPorudzbine.FormShow(Sender: TObject);
begin
  lblNaslov.Text := 'Porudzbina #' + Format('%.4d', [PorudzbinaIDZaPrikaz]);
  lblIsporukaLabel.Text := 'Status';
  lblPlacanjeLabel.Text := 'Placanje';
  lblDostavaLabel.Text := 'Dostava';
  lblUkupnoLabel.Text := 'Ukupno';
  UcitajDetalje;
end;

procedure TfrmDetaljiPorudzbine.UcitajDetalje;
var
  I: Integer;
  q: TFDQuery;
begin
  for I := vsStavke.Content.ChildrenCount - 1 downto 0 do
    vsStavke.Content.Children[I].Free;

  // Ucitaj osnovne podatke porudzbine
  q := TFDQuery.Create(nil);
  q.Connection := dmPKV.FDConnection;
  q.Close;
  q.SQL.Text := 'SELECT Status, NacinPlacanja, Dostava, Ukupno ' +
                'FROM Porudzbine WHERE ID = :ID';
  q.ParamByName('ID').AsInteger := PorudzbinaIDZaPrikaz;
  q.Open;

  if not q.IsEmpty then
  begin
    var StatusTekst := q.FieldByName('Status').AsString;
    lblIsporukaVrednost.Text := StatusTekst;
    lblIsporukaVrednost.StyledSettings := lblIsporukaVrednost.StyledSettings
      - [TStyledSetting.FontColor];
    if (StatusTekst = 'Gotovo') or (StatusTekst = 'Isporuceno') then
      lblIsporukaVrednost.TextSettings.FontColor := $FF4CAF50
    else if (StatusTekst = 'Otkazana') or (StatusTekst = 'Odbijena') then
      lblIsporukaVrednost.TextSettings.FontColor := $FFF44336
    else
      lblIsporukaVrednost.TextSettings.FontColor := $FFFF9800;

    lblPlacanjeVrednost.Text := q.FieldByName('NacinPlacanja').AsString;
    lblDostavaVrednost.Text :=
      FormatFloat('#,##0', q.FieldByName('Dostava').AsFloat) + ' din';
    lblUkupnoVrednost.Text :=
      FormatFloat('#,##0', q.FieldByName('Ukupno').AsFloat) + ' din';
  end;

  // Ucitaj stavke porudzbine
  q.Close;
  q.SQL.Text :=
    'SELECT PS.Kolicina, PS.Cena, P.Naziv, P.Tezina ' +
    'FROM PorudzbinaStavke PS ' +
    'INNER JOIN Proizvodi P ON P.ID = PS.ProizvodID ' +
    'WHERE PS.PorudzbinaID = :PorID';
  q.ParamByName('PorID').AsInteger := PorudzbinaIDZaPrikaz;
  q.Open;

  q.First;
  while not q.Eof do
  begin
    NapraviStavku(
      q.FieldByName('Naziv').AsString,
      q.FieldByName('Tezina').AsString,
      q.FieldByName('Cena').AsFloat,
      q.FieldByName('Kolicina').AsInteger
    );
    q.Next;
  end;
  q.Free;
end;

procedure TfrmDetaljiPorudzbine.NapraviStavku(const Naziv, Tezina: string;
  Cena: Double; Kolicina: Integer);
var
  Red: TRectangle;
  Slika: TRectangle;
  lblNaziv, lblTezina, lblCena, lblKolicina: TLabel;
begin
  Red := TRectangle.Create(vsStavke);
  Red.Parent := vsStavke;
  Red.Align  := TAlignLayout.Top;
  Red.Height := 75;
  Red.Margins.Left := 10;
  Red.Margins.Right := 10;
  Red.Margins.Top := 3;
  Red.Margins.Bottom := 3;
  Red.Fill.Color := TAlphaColors.White;
  Red.Stroke.Color := $FFEEEEEE;
  Red.XRadius := 8;
  Red.YRadius := 8;

  Slika := TRectangle.Create(Red);
  Slika.Parent := Red;
  Slika.Align := TAlignLayout.Left;
  Slika.Width := 55;
  Slika.Margins.Left := 6;
  Slika.Margins.Top := 6;
  Slika.Margins.Bottom := 6;
  Slika.Fill.Color := $FFFCE4EC;
  Slika.Stroke.Kind := TBrushKind.None;
  Slika.XRadius := 6;
  Slika.YRadius := 6;

  var imgSlika := TImage.Create(Slika);
  imgSlika.Parent   := Slika;
  imgSlika.Align    := TAlignLayout.Client;
  imgSlika.WrapMode := TImageWrapMode.Fit;
  imgSlika.HitTest  := False;
  PostaviSliku(Naziv, imgSlika);

  lblNaziv := TLabel.Create(Red);
  lblNaziv.Parent := Red;
  lblNaziv.Position.X := 75;
  lblNaziv.Position.Y := 12;
  lblNaziv.Width := 130;
  lblNaziv.Height := 22;
  lblNaziv.Text := Naziv;
  lblNaziv.TextSettings.Font.Size := 13;
  lblNaziv.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblNaziv.StyledSettings := lblNaziv.StyledSettings -
    [TStyledSetting.Style, TStyledSetting.Size];

  lblTezina := TLabel.Create(Red);
  lblTezina.Parent := Red;
  lblTezina.Position.X := 75;
  lblTezina.Position.Y := 34;
  lblTezina.Width := 100;
  lblTezina.Height := 18;
  lblTezina.Text := Tezina;
  lblTezina.TextSettings.Font.Size := 10;
  lblTezina.TextSettings.FontColor := TAlphaColors.Gray;
  lblTezina.StyledSettings := lblTezina.StyledSettings -
    [TStyledSetting.Size, TStyledSetting.FontColor];

  lblKolicina := TLabel.Create(Red);
  lblKolicina.Parent := Red;
  lblKolicina.Position.X := 75;
  lblKolicina.Position.Y := 52;
  lblKolicina.Width := 50;
  lblKolicina.Height := 18;
  lblKolicina.Text := 'x' + IntToStr(Kolicina);
  lblKolicina.TextSettings.Font.Size := 11;

  lblCena := TLabel.Create(Red);
  lblCena.Parent := Red;
  lblCena.Align  := TAlignLayout.Right;
  lblCena.Width  := 90;
  lblCena.Margins.Right  := 8;
  lblCena.Margins.Top    := 22;
  lblCena.Margins.Bottom := 20;
  lblCena.Text := FormatFloat('#,##0', Cena * Kolicina) + ' din';
  lblCena.TextSettings.Font.Size := 13;
  lblCena.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblCena.TextSettings.HorzAlign := TTextAlign.Trailing;
  lblCena.StyledSettings := lblCena.StyledSettings -
    [TStyledSetting.Style, TStyledSetting.Size];
end;

procedure TfrmDetaljiPorudzbine.btnNazadClick(Sender: TObject);
begin
  frmPorudzbine.Show;
  Self.Hide;
end;

end.
