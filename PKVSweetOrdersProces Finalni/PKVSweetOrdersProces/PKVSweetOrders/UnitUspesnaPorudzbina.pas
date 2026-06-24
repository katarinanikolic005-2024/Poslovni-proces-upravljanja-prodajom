unit UnitUspesnaPorudzbina;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Objects, FMX.Controls.Presentation, FMX.Layouts;

type
  TfrmUspesnaPorudzbina = class(TForm)
    layCentar: TLayout;
    circleCheck: TCircle;
    lblKvacica: TLabel;
    lblPoruka: TLabel;
    btnDalje: TButton;
    procedure FormShow(Sender: TObject);
    procedure btnDaljeClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmUspesnaPorudzbina: TfrmUspesnaPorudzbina;

implementation

{$R *.fmx}

uses
  UnitMain;

procedure TfrmUspesnaPorudzbina.FormShow(Sender: TObject);
begin
  lblKvacica.Text := #$2713;  // ✓ prava kvacica (Unicode checkmark)
  lblKvacica.TextSettings.FontColor := TAlphaColors.White;
  lblKvacica.TextSettings.Font.Size := 64;
  lblKvacica.TextSettings.Font.Style := [TFontStyle.fsBold];
  lblKvacica.TextSettings.HorzAlign := TTextAlign.Center;
  lblKvacica.TextSettings.VertAlign := TTextAlign.Center;
  lblKvacica.StyledSettings := lblKvacica.StyledSettings -
    [TStyledSetting.Size, TStyledSetting.FontColor, TStyledSetting.Style];
  circleCheck.Fill.Color := $FFE91E63; // roze boja
  circleCheck.Stroke.Kind := TBrushKind.None;

  lblPoruka.Text := 'Tvoja porudzbina je prihvacena';
  btnDalje.Text := 'DALJE';
end;

procedure TfrmUspesnaPorudzbina.btnDaljeClick(Sender: TObject);
begin
  frmMain.Show;
  Self.Hide;
end;

end.
