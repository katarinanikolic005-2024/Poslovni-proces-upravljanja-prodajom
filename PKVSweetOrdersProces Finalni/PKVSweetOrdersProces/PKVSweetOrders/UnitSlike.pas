unit UnitSlike;

// ================================================================
// Ucitavanje slika proizvoda iz RESURSA ugradjenih u .exe.
// Slike su portabilne - putuju unutar .exe fajla, pa rade
// na svakom racunaru bez gresaka i bez spoljasnjih fajlova.
//
// Resurs se mapira iz naziva proizvoda:
//   'Cokoladna torta' -> 'COKOLADNA_TORTA'
//   'Vocni cizkejk'   -> 'VOCNI_CIZKEJK'
// (mala slova -> velika, razmaci -> _, ostali znaci se uklanjaju)
// ================================================================

interface

uses
  System.SysUtils, System.Classes, FMX.Objects;

// Postavi sliku proizvoda u dati TImage.
// Ako resurs ne postoji, Image ostaje prazan (vidi se placeholder ispod).
procedure PostaviSliku(const Naziv: string; Img: TImage);

// Da li uopste postoji slika za dati naziv (npr. za skrivanje placeholdera).
function ImaSliku(const Naziv: string): Boolean;

implementation

uses
  Winapi.Windows;

{$R slike.res}

function NazivUResurs(const Naziv: string): string;
var
  s: string;
  i: Integer;
begin
  s := LowerCase(Trim(Naziv));
  s := StringReplace(s, ' ', '_', [rfReplaceAll]);
  Result := '';
  for i := 1 to Length(s) do
    if CharInSet(s[i], ['a'..'z', '0'..'9', '_']) then
      Result := Result + s[i];
  Result := UpperCase(Result);
end;

function ImaSliku(const Naziv: string): Boolean;
var
  ResName: string;
begin
  ResName := NazivUResurs(Naziv);
  Result := (ResName <> '') and
            (FindResource(HInstance, PChar(ResName), RT_RCDATA) <> 0);
end;

procedure PostaviSliku(const Naziv: string; Img: TImage);
var
  ResName: string;
  Stream: TResourceStream;
begin
  if not Assigned(Img) then Exit;
  ResName := NazivUResurs(Naziv);
  if ResName = '' then Exit;
  if FindResource(HInstance, PChar(ResName), RT_RCDATA) = 0 then
    Exit; // nema resursa - ostaje placeholder
  try
    Stream := TResourceStream.Create(HInstance, ResName, RT_RCDATA);
    try
      Img.Bitmap.LoadFromStream(Stream);
    finally
      Stream.Free;
    end;
  except
    // ako ucitavanje ne uspe, ostaje placeholder
  end;
end;

end.
