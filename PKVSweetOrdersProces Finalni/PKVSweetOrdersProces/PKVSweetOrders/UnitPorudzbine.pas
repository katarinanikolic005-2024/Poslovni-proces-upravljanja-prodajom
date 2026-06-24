unit UnitPorudzbine;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Controls.Presentation, FMX.Layouts, FMX.Objects;

type
  TfrmPorudzbine = class(TForm)
    layHeader: TLayout;
    btnNazad: TSpeedButton;
    lblNaslov: TLabel;
    vsPorudzbine: TVertScrollBox;
    procedure FormShow(Sender: TObject);
    procedure btnNazadClick(Sender: TObject);
  private
    procedure UcitajPorudzbine;
    procedure NapraviRedPorudzbine(PorudzbinaID: Integer; const Datum, Status: string;
      Ukupno: Double);
    procedure RedPorudzbineClick(Sender: TObject);
  public
    { Public declarations }
  end;

var
  frmPorudzbine: TfrmPorudzbine;

implementation

{$R *.fmx}

uses
  UnitDataModule, UnitProfil, UnitDetaljiPorudzbine;

procedure TfrmPorudzbine.FormShow(Sender: TObject);
begin
  lblNaslov.Text := 'Porudzbine';
  UcitajPorudzbine;
end;

procedure TfrmPorudzbine.UcitajPorudzbine;
var
  I: Integer;
begin
  for I := vsPorudzbine.Content.ChildrenCount - 1 downto 0 do
    vsPorudzbine.Content.Children[I].Free;

  dmPKV.UcitajPorudzbine;

  dmPKV.qryPorudzbine.First;
  while not dmPKV.qryPorudzbine.Eof do
  begin
    NapraviRedPorudzbine(
      dmPKV.qryPorudzbine.FieldByName('ID').AsInteger,
      FormatDateTime('dd.mm.yyyy hh:nn', dmPKV.qryPorudzbine.FieldByName('Datum').AsDateTime),
      dmPKV.qryPorudzbine.FieldByName('Status').AsString,
      dmPKV.qryPorudzbine.FieldByName('Ukupno').AsFloat
    );
    dmPKV.qryPorudzbine.Next;
  end;
end;

procedure TfrmPorudzbine.NapraviRedPorudzbine(PorudzbinaID: Integer;
  const Datum, Status: string; Ukupno: Double);
var
  Red: TRectangle;
  lblID, lblDatum, lblStatus, lblUkupno: TLabel;
  btnStrelica: TButton;
begin
  Red := TRectangle.Create(vsPorudzbine);
  Red.Parent := vsPorudzbine;
  Red.Align  := TAlignLayout.Top;
  Red.Height := 70;
  Red.Margins.Left   := 10;
  Red.Margins.Right  := 10;
  Red.Margins.Top    := 5;
  Red.Margins.Bottom := 5;
  Red.Fill.Color   := TAlphaColors.White;
  Red.Stroke.Color := $FFEEEEEE;
  Red.XRadius := 10;
  Red.YRadius := 10;
  Red.HitTest := True;
  Red.Tag := PorudzbinaID;
  Red.OnClick := RedPorudzbineClick;

  lblID := TLabel.Create(Red);
  lblID.Parent := Red;
  lblID.Position.X := 15;
  lblID.Position.Y := 10;
  lblID.Width := 200;
  lblID.Height := 22;
  lblID.Text := 'Porudzbina #' + Format('%.4d', [PorudzbinaID]);
  lblID.TextSettings.Font.Size := 14;
  lblID.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblID.StyledSettings := lblID.StyledSettings - [TStyledSetting.Style, TStyledSetting.Size];

  lblDatum := TLabel.Create(Red);
  lblDatum.Parent := Red;
  lblDatum.Position.X := 15;
  lblDatum.Position.Y := 35;
  lblDatum.Width := 150;
  lblDatum.Height := 18;
  lblDatum.Text := Datum;
  lblDatum.TextSettings.Font.Size := 11;
  lblDatum.TextSettings.FontColor := TAlphaColors.Gray;
  lblDatum.StyledSettings := lblDatum.StyledSettings -
    [TStyledSetting.Size, TStyledSetting.FontColor];

  lblStatus := TLabel.Create(Red);
  lblStatus.Parent := Red;
  lblStatus.Position.X := 170;
  lblStatus.Position.Y := 35;
  lblStatus.Width := 100;
  lblStatus.Height := 18;
  lblStatus.Text := Status;
  lblStatus.TextSettings.Font.Size := 11;
  lblStatus.TextSettings.FontColor := $FFE91E63;
  lblStatus.StyledSettings := lblStatus.StyledSettings -
    [TStyledSetting.Size, TStyledSetting.FontColor];

  // Desna strana: cena + strelica u zajednickom layoutu
  var layDesno: TLayout;
  layDesno := TLayout.Create(Red);
  layDesno.Parent := Red;
  layDesno.Align  := TAlignLayout.Right;
  layDesno.Width  := 115;

  btnStrelica := TButton.Create(layDesno);
  btnStrelica.Parent := layDesno;
  btnStrelica.Position.X := 85;
  btnStrelica.Position.Y := 22;
  btnStrelica.Width  := 25;
  btnStrelica.Height := 25;
  btnStrelica.Text := '>';
  btnStrelica.Tag := PorudzbinaID;
  btnStrelica.OnClick := RedPorudzbineClick;

  lblUkupno := TLabel.Create(layDesno);
  lblUkupno.Parent := layDesno;
  lblUkupno.Position.X := 0;
  lblUkupno.Position.Y := 22;
  lblUkupno.Width  := 82;
  lblUkupno.Height := 22;
  lblUkupno.Text := FormatFloat('#,##0', Ukupno) + ' din';
  lblUkupno.TextSettings.Font.Size := 13;
  lblUkupno.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblUkupno.TextSettings.HorzAlign := TTextAlign.Trailing;
  lblUkupno.StyledSettings := lblUkupno.StyledSettings -
    [TStyledSetting.Style, TStyledSetting.Size];
end;

procedure TfrmPorudzbine.RedPorudzbineClick(Sender: TObject);
var
  PorudzbinaID: Integer;
begin
  if Sender is TRectangle then
    PorudzbinaID := TRectangle(Sender).Tag
  else if Sender is TButton then
    PorudzbinaID := TButton(Sender).Tag
  else
    Exit;

  if not Assigned(frmDetaljiPorudzbine) then
    Application.CreateForm(TfrmDetaljiPorudzbine, frmDetaljiPorudzbine);
  frmDetaljiPorudzbine.PorudzbinaIDZaPrikaz := PorudzbinaID;
  frmDetaljiPorudzbine.Show;
  Self.Hide;
end;

procedure TfrmPorudzbine.btnNazadClick(Sender: TObject);
begin
  frmProfil.Show;
  Self.Hide;
end;

end.
