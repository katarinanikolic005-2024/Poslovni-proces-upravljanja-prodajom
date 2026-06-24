unit UnitAdmin;

// ================================================================
// ADMIN PANEL - "Pregled prodaje" (po uzoru na kolegin fraRadnik)
// Prikazuje: ukupan promet, broj porudzbina, promet po nacinu
// placanja, prodato po proizvodu (kolicina + zarada) i sve
// porudzbine sa detaljima na klik.
// Pristup: fiksni nalog admin / admin (definisan u UnitDataModule).
// ================================================================

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Layouts, FMX.Objects,
  FireDAC.Comp.Client;

type
  TfrmAdmin = class(TForm)
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    layHeader:  TLayout;
    btnOdjava:  TButton;
    lblTitle:   TLabel;
    vertScroll: TVertScrollBox;
    FNextY: Single;
    procedure BuildUI;
    procedure OcistiIzvestaje;
    procedure RefreshIzvestaji;
    procedure PrikaziDetaljePorudzbine(APorID: Integer);
    function  NovaSekcija(const ANaslov: string): TRectangle;
    procedure DodajRed(ABox: TRectangle; const ALevo, ADesno: string; ABold: Boolean);
    procedure DodajRed2(ABox: TRectangle; const AGlavni, ADetalj, ADesno: string;
      APorID: Integer);
    procedure RedPorudzbinaClick(Sender: TObject);
    procedure btnOdjavaClick(Sender: TObject);
  public
    { Public declarations }
  end;

var
  frmAdmin: TfrmAdmin;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitLogin;

procedure TfrmAdmin.FormCreate(Sender: TObject);
begin
  BuildUI;
end;

procedure TfrmAdmin.FormShow(Sender: TObject);
begin
  RefreshIzvestaji;
end;

// ================================================================
// IZGRADNJA UI (sve u kodu)
// ================================================================

procedure TfrmAdmin.BuildUI;
begin
  Self.Fill.Color := $FFF7F7F8;

  layHeader := TLayout.Create(Self);
  layHeader.Parent := Self;
  layHeader.Align  := TAlignLayout.Top;
  layHeader.Height := 56;
  layHeader.Padding.Left  := 12;
  layHeader.Padding.Right := 12;
  layHeader.Padding.Top   := 10;
  layHeader.Padding.Bottom := 6;

  btnOdjava := TButton.Create(Self);
  btnOdjava.Parent  := layHeader;
  btnOdjava.Align   := TAlignLayout.Right;
  btnOdjava.Width   := 80;
  btnOdjava.Text    := 'Odjava';
  btnOdjava.OnClick := btnOdjavaClick;

  lblTitle := TLabel.Create(Self);
  lblTitle.Parent := layHeader;
  lblTitle.Align  := TAlignLayout.Client;
  lblTitle.Text   := 'Pregled prodaje';
  lblTitle.TextSettings.Font.Size  := 18;
  lblTitle.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblTitle.TextSettings.HorzAlign  := TTextAlign.Center;
  lblTitle.StyledSettings := lblTitle.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.Style];

  vertScroll := TVertScrollBox.Create(Self);
  vertScroll.Parent := Self;
  vertScroll.Align  := TAlignLayout.Client;
  vertScroll.Padding.Bottom := 16;
end;

procedure TfrmAdmin.OcistiIzvestaje;
var
  I: Integer;
begin
  for I := vertScroll.Content.ChildrenCount - 1 downto 0 do
    vertScroll.Content.Children[I].Free;
end;

function TfrmAdmin.NovaSekcija(const ANaslov: string): TRectangle;
var
  T: TLabel;
begin
  T := TLabel.Create(Self);
  T.Parent := vertScroll;
  T.Position.Y := FNextY;
  T.Align  := TAlignLayout.Top;
  T.Height := 28;
  T.Margins.Left  := 16;
  T.Margins.Right := 16;
  T.Margins.Top   := 10;
  T.Text := ANaslov;
  T.TextSettings.Font.Size  := 16;
  T.TextSettings.Font.Style := [TFontStyle.fsBold];
  T.StyledSettings := T.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.Style];
  FNextY := FNextY + 1;

  Result := TRectangle.Create(Self);
  Result.Parent := vertScroll;
  Result.Position.Y := FNextY;
  Result.Align  := TAlignLayout.Top;
  Result.Height := 12;
  Result.Margins.Left   := 16;
  Result.Margins.Right  := 16;
  Result.Margins.Bottom := 4;
  Result.Padding.Top := 6;
  Result.Stroke.Color := $FFE3E3E6;
  Result.Fill.Color   := TAlphaColors.White;
  Result.XRadius := 10;
  Result.YRadius := 10;
  FNextY := FNextY + 1;
end;

procedure TfrmAdmin.DodajRed(ABox: TRectangle; const ALevo, ADesno: string;
  ABold: Boolean);
var
  Red:  TLayout;
  L, D: TLabel;
begin
  Red := TLayout.Create(Self);
  Red.Parent := ABox;
  Red.Position.Y := ABox.Height;
  Red.Align  := TAlignLayout.Top;
  Red.Height := 24;
  Red.Margins.Left  := 12;
  Red.Margins.Right := 12;
  Red.Margins.Top   := 2;

  D := TLabel.Create(Self);
  D.Parent := Red;
  D.Align  := TAlignLayout.Right;
  D.Width  := 110;
  D.Text   := ADesno;
  D.TextSettings.Font.Size := 13;
  if ABold then D.TextSettings.Font.Style := [TFontStyle.fsBold];
  D.TextSettings.HorzAlign := TTextAlign.Trailing;
  D.TextSettings.VertAlign := TTextAlign.Center;
  D.StyledSettings := D.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.Style];

  L := TLabel.Create(Self);
  L.Parent := Red;
  L.Align  := TAlignLayout.Client;
  L.Text   := ALevo;
  L.TextSettings.Font.Size := 13;
  if ABold then L.TextSettings.Font.Style := [TFontStyle.fsBold];
  L.TextSettings.VertAlign := TTextAlign.Center;
  L.StyledSettings := L.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.Style];

  ABox.Height := ABox.Height + 26;
end;

procedure TfrmAdmin.DodajRed2(ABox: TRectangle; const AGlavni, ADetalj,
  ADesno: string; APorID: Integer);
var
  Red, Col:  TLayout;
  G, Det, D: TLabel;
begin
  Red := TLayout.Create(Self);
  Red.Parent := ABox;
  Red.Position.Y := ABox.Height;
  Red.Align  := TAlignLayout.Top;
  Red.Height := 40;
  Red.Margins.Left  := 12;
  Red.Margins.Right := 12;
  Red.Margins.Top   := 2;
  if APorID > 0 then
  begin
    Red.Tag := APorID;
    Red.HitTest := True;
    Red.Cursor  := crHandPoint;
    Red.OnClick := RedPorudzbinaClick;
  end;

  D := TLabel.Create(Self);
  D.Parent := Red;
  D.Align  := TAlignLayout.Right;
  D.Width  := 85;
  D.Text   := ADesno;
  D.TextSettings.Font.Size  := 13;
  D.TextSettings.Font.Style := [TFontStyle.fsBold];
  D.TextSettings.HorzAlign  := TTextAlign.Trailing;
  D.TextSettings.VertAlign  := TTextAlign.Center;
  D.StyledSettings := D.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.Style];
  D.HitTest := False;

  Col := TLayout.Create(Self);
  Col.Parent := Red;
  Col.Align  := TAlignLayout.Client;
  Col.HitTest := False;

  G := TLabel.Create(Self);
  G.Parent := Col;
  G.Position.Y := 0;
  G.Align  := TAlignLayout.Top;
  G.Height := 20;
  G.Text   := AGlavni;
  G.TextSettings.Font.Size := 13;
  G.StyledSettings := G.StyledSettings - [TStyledSetting.Size];
  G.HitTest := False;

  Det := TLabel.Create(Self);
  Det.Parent := Col;
  Det.Position.Y := 20;
  Det.Align  := TAlignLayout.Top;
  Det.Height := 16;
  Det.Text   := ADetalj;
  Det.TextSettings.Font.Size := 11;
  Det.TextSettings.FontColor := $FF8A8A8E;
  Det.StyledSettings := Det.StyledSettings
    - [TStyledSetting.Size, TStyledSetting.FontColor];
  Det.HitTest := False;

  ABox.Height := ABox.Height + 44;
end;

// ================================================================
// IZVESTAJI IZ BAZE
// ================================================================

procedure TfrmAdmin.RefreshIzvestaji;
var
  Q: TFDQuery;
  Box: TRectangle;
  BrPor: Integer;
  Suma: Double;
  Ima: Boolean;
begin
  if not Assigned(dmPKV) then Exit;
  OcistiIzvestaje;
  FNextY := 0;

  Q := TFDQuery.Create(nil);
  try
    Q.Connection := dmPKV.FDConnection;

    // --- Sekcija 1: Ukupan promet ---
    try
      Box := NovaSekcija('Ukupan promet');
      Q.SQL.Text := 'SELECT COUNT(*) FROM Porudzbine';
      Q.Open;
      BrPor := Q.Fields[0].AsInteger;
      Q.Close;
      Q.SQL.Text := 'SELECT IFNULL(SUM(Ukupno), 0) FROM Porudzbine';
      Q.Open;
      Suma := Q.Fields[0].AsFloat;
      Q.Close;
      DodajRed(Box, 'Broj porudzbina', BrPor.ToString, False);
      DodajRed(Box, 'Ukupan promet', FormatFloat('#,##0', Suma) + ' din', True);
      Q.SQL.Text :=
        'SELECT IFNULL(NacinPlacanja, ''-''), COUNT(*), IFNULL(SUM(Ukupno), 0) ' +
        'FROM Porudzbine GROUP BY NacinPlacanja ORDER BY NacinPlacanja';
      Q.Open;
      while not Q.Eof do
      begin
        DodajRed(Box,
          Q.Fields[0].AsString + ' (' + Q.Fields[1].AsString + 'x)',
          FormatFloat('#,##0', Q.Fields[2].AsFloat) + ' din', False);
        Q.Next;
      end;
      Q.Close;
    except
    end;

    // --- Sekcija 2: Prodato po proizvodu ---
    try
      Box := NovaSekcija('Prodato po proizvodu');
      Ima := False;
      Q.SQL.Text :=
        'SELECT P.Naziv, SUM(PS.Kolicina), SUM(PS.Cena * PS.Kolicina) ' +
        'FROM PorudzbinaStavke PS ' +
        'INNER JOIN Proizvodi P ON P.ID = PS.ProizvodID ' +
        'GROUP BY P.Naziv ORDER BY SUM(PS.Kolicina) DESC';
      Q.Open;
      while not Q.Eof do
      begin
        Ima := True;
        DodajRed(Box,
          Q.Fields[0].AsString + '  (x' + Q.Fields[1].AsString + ')',
          FormatFloat('#,##0', Q.Fields[2].AsFloat) + ' din', False);
        Q.Next;
      end;
      Q.Close;
      if not Ima then
        DodajRed(Box, 'Nema prodatih proizvoda', '', False);
    except
    end;

    // --- Sekcija 3: Sve porudzbine ---
    try
      Box := NovaSekcija('Sve porudzbine');
      Ima := False;
      Q.SQL.Text :=
        'SELECT Por.ID, IFNULL(K.ImePrezime, ''-'') AS Kupac, ' +
        'IFNULL(Por.Datum, '''') AS Datum, IFNULL(Por.Status, ''-'') AS Status, ' +
        'IFNULL(Por.NacinPlacanja, ''-'') AS Nacin, IFNULL(Por.Ukupno, 0) AS Ukupno ' +
        'FROM Porudzbine Por ' +
        'LEFT JOIN Korisnici K ON K.ID = Por.KorisnikID ' +
        'ORDER BY Por.ID DESC';
      Q.Open;
      while not Q.Eof do
      begin
        Ima := True;
        DodajRed2(Box,
          '#' + Format('%.4d', [Q.FieldByName('ID').AsInteger]) + '  ' +
            Q.FieldByName('Kupac').AsString + '  -  ' +
            Q.FieldByName('Status').AsString,
          Q.FieldByName('Datum').AsString + '   ' +
            Q.FieldByName('Nacin').AsString,
          FormatFloat('#,##0', Q.FieldByName('Ukupno').AsFloat) + ' din',
          Q.FieldByName('ID').AsInteger);
        Q.Next;
      end;
      Q.Close;
      if not Ima then
        DodajRed(Box, 'Nema porudzbina', '', False);
    except
    end;
  finally
    Q.Free;
  end;
end;

// ================================================================
// DETALJI PORUDZBINE (klik na red)
// ================================================================

procedure TfrmAdmin.PrikaziDetaljePorudzbine(APorID: Integer);
var
  Q: TFDQuery;
  S: string;
  ImaStavki: Boolean;
begin
  if not Assigned(dmPKV) then Exit;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := dmPKV.FDConnection;
    Q.SQL.Text :=
      'SELECT Por.ID, IFNULL(K.ImePrezime, ''-'') AS Kupac, ' +
      'IFNULL(Por.Datum, ''-'') AS Datum, IFNULL(Por.Status, ''-'') AS Status, ' +
      'IFNULL(Por.NacinPlacanja, ''-'') AS Nacin, ' +
      'IFNULL(Por.Dostava, 0) AS Dostava, IFNULL(Por.Ukupno, 0) AS Ukupno ' +
      'FROM Porudzbine Por ' +
      'LEFT JOIN Korisnici K ON K.ID = Por.KorisnikID ' +
      'WHERE Por.ID = :ID';
    Q.ParamByName('ID').AsInteger := APorID;
    Q.Open;
    if Q.IsEmpty then
    begin
      Q.Close;
      Exit;
    end;

    S := 'Porudzbina #' + Format('%.4d', [APorID]) + sLineBreak +
         'Kupac: '  + Q.FieldByName('Kupac').AsString  + sLineBreak +
         'Datum: '  + Q.FieldByName('Datum').AsString  + sLineBreak +
         'Status: ' + Q.FieldByName('Status').AsString + sLineBreak +
         'Nacin placanja: ' + Q.FieldByName('Nacin').AsString + sLineBreak +
         sLineBreak + 'Stavke:' + sLineBreak;

    var Dostava := Q.FieldByName('Dostava').AsFloat;
    var Ukupno  := Q.FieldByName('Ukupno').AsFloat;
    Q.Close;

    ImaStavki := False;
    Q.SQL.Text :=
      'SELECT P.Naziv, PS.Kolicina, PS.Cena FROM PorudzbinaStavke PS ' +
      'INNER JOIN Proizvodi P ON P.ID = PS.ProizvodID ' +
      'WHERE PS.PorudzbinaID = :ID';
    Q.ParamByName('ID').AsInteger := APorID;
    Q.Open;
    while not Q.Eof do
    begin
      ImaStavki := True;
      S := S + '   - ' + Q.FieldByName('Naziv').AsString +
           ' (x' + Q.FieldByName('Kolicina').AsString + ')  ' +
           FormatFloat('#,##0', Q.FieldByName('Cena').AsFloat *
             Q.FieldByName('Kolicina').AsInteger) + ' din' + sLineBreak;
      Q.Next;
    end;
    Q.Close;
    if not ImaStavki then
      S := S + '   Nema stavki' + sLineBreak;

    S := S + sLineBreak +
         'Dostava: ' + FormatFloat('#,##0', Dostava) + ' din' + sLineBreak +
         'Ukupno: '  + FormatFloat('#,##0', Ukupno)  + ' din';

    ShowMessage(S);
  finally
    Q.Free;
  end;
end;

procedure TfrmAdmin.RedPorudzbinaClick(Sender: TObject);
begin
  if Sender is TFmxObject then
    PrikaziDetaljePorudzbine(TFmxObject(Sender).Tag);
end;

// ================================================================
// ODJAVA
// ================================================================

procedure TfrmAdmin.btnOdjavaClick(Sender: TObject);
begin
  if Assigned(dmPKV) then
    dmPKV.Odjava;
  if Assigned(frmLogin) then
    frmLogin.Show;
  Self.Hide;
end;

end.
