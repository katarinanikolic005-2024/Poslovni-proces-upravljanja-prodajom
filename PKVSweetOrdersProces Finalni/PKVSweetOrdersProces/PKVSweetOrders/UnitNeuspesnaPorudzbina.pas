unit UnitNeuspesnaPorudzbina;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs,
  FMX.StdCtrls, FMX.Objects, FMX.Controls.Presentation, FMX.Layouts;

type
  TfrmNeuspesnaPorudzbina = class(TForm)
    layCentar: TLayout;
    recIkona: TRectangle;
    lblIkona: TLabel;
    lblPoruka: TLabel;
    btnNazad: TButton;
    procedure FormShow(Sender: TObject);
    procedure btnNazadClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  frmNeuspesnaPorudzbina: TfrmNeuspesnaPorudzbina;

implementation

{$R *.fmx}

uses
  UnitKorpa;

procedure TfrmNeuspesnaPorudzbina.FormShow(Sender: TObject);
begin
  recIkona.Fill.Color := $FFFCE4EC;
  recIkona.Stroke.Kind := TBrushKind.None;
  recIkona.XRadius := 12;
  recIkona.YRadius := 12;

  lblIkona.Text := '!';
  lblIkona.TextSettings.Font.Size := 50;
  lblIkona.StyledSettings := lblIkona.StyledSettings - [TStyledSetting.Size];

  lblPoruka.Text := 'Ups! Neuspela porudzbina';
  btnNazad.Text := 'NAZAD';
end;

procedure TfrmNeuspesnaPorudzbina.btnNazadClick(Sender: TObject);
begin
  if Assigned(frmKorpa) then
  begin
    frmKorpa.Show;
    Self.Hide;
  end;
end;

end.
