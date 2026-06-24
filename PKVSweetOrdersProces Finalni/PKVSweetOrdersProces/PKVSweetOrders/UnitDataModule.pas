unit UnitDataModule;

interface

uses
  System.SysUtils, System.Classes,
  FMX.Forms, FMX.Dialogs,
  Data.DB,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Error, FireDAC.UI.Intf,
  FireDAC.Phys.Intf, FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Stan.Async,
  FireDAC.Phys, FireDAC.Phys.SQLite, FireDAC.Phys.SQLiteDef,
  FireDAC.Stan.ExprFuncs, FireDAC.FMXUI.Wait, FireDAC.Comp.Client,
  FireDAC.Comp.DataSet, FireDAC.DApt.Intf, FireDAC.DApt,
  FireDAC.Stan.Param, FireDAC.DatS, FireDAC.Phys.SQLiteWrapper.Stat,
  FireDAC.VCLUI.Wait;

type
  TdmPKV = class(TDataModule)
    FDConnection: TFDConnection;
    FDPhysSQLiteDriverLink: TFDPhysSQLiteDriverLink;
    procedure DataModuleCreate(Sender: TObject);
  private
    procedure KreirajTabele;
    procedure UbaciTestnePodatke;
    function NovQuery: TFDQuery;
  public
    CurrentUserID:    Integer;
    CurrentUserIme:   string;
    CurrentUserEmail: string;
    CurrentUserRole:  string;
    PromoKod:         string;
    PromoPopust:      Double;   // 0.10 = 10%, 0.20 = 20%
    qryProizvodi:  TFDQuery;
    qryKorpa:      TFDQuery;
    qryOmiljeno:   TFDQuery;
    qryPorudzbine: TFDQuery;
    function  PrijavaKorisnika(const Email, Lozinka: string): Boolean;
    function  RegistracijaKorisnika(const ImePrezime, Email, Lozinka: string): Boolean;
    procedure Odjava;
    procedure UcitajProizvode(const Kategorija: string = '');
    procedure DodajUKorpu(ProizvodID: Integer; Kolicina: Integer = 1);
    procedure IzbaciIzKorpe(ProizvodID: Integer);
    procedure PromeniKolicinuUKorpi(ProizvodID, Kolicina: Integer);
    procedure UcitajKorpu;
    procedure IsprazniKorpu;
    function  UkupnaCenaKorpe: Double;
    function  BrojStavkiUKorpi: Integer;
    function  KolicinaUKorpi(ProizvodID: Integer): Integer;
    function  PrimeniPromoKod(const Kod: string): Boolean;
    procedure DodajUOmiljeno(ProizvodID: Integer);
    procedure IzbaciIzOmiljenog(ProizvodID: Integer);
    function  JeUOmiljenom(ProizvodID: Integer): Boolean;
    procedure UcitajOmiljeno;
    function  KreirajPorudzbinu(const NacinPlacanja: string; Dostava: Double): Integer;
    procedure UcitajPorudzbine;
    procedure UcitajStavkePorudzbine(PorudzbinaID: Integer);
  end;

var
  dmPKV: TdmPKV;

implementation

{$R *.dfm}

const
  BAZA_IME = 'PKV.db';

function TdmPKV.NovQuery: TFDQuery;
begin
  Result := TFDQuery.Create(nil);
  Result.Connection := FDConnection;
end;

procedure TdmPKV.DataModuleCreate(Sender: TObject);
var
  DBPath: string;
begin
  CurrentUserID    := 0;
  CurrentUserIme   := '';
  CurrentUserEmail := '';
  CurrentUserRole  := '';
  PromoKod         := '';
  PromoPopust      := 0;

  qryProizvodi  := NovQuery;
  qryKorpa      := NovQuery;
  qryOmiljeno   := NovQuery;
  qryPorudzbine := NovQuery;

  DBPath := ExtractFilePath(ParamStr(0)) + BAZA_IME;

  FDConnection.Params.Clear;
  FDConnection.Params.DriverID              := 'SQLite';
  FDConnection.Params.Values['Database']    := DBPath;
  FDConnection.Params.Values['OpenMode']    := 'CreateUTF8';
  FDConnection.Params.Values['LockingMode'] := 'Normal';
  FDConnection.Params.Values['Synchronous'] := 'Normal';

  try
    FDConnection.Connected := True;
    KreirajTabele;
    UbaciTestnePodatke;
  except
    on E: Exception do
      ShowMessage('Greska pri konekciji:'#13#10 +
                  'Putanja: ' + DBPath + #13#10 + E.Message);
  end;
end;

procedure TdmPKV.KreirajTabele;
begin
  FDConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS Korisnici (' +
    'ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
    'ImePrezime TEXT NOT NULL,' +
    'Email TEXT UNIQUE NOT NULL,' +
    'Lozinka TEXT NOT NULL,' +
    'Uloga TEXT DEFAULT ' + QuotedStr('Kupac') + ')');

  FDConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS Proizvodi (' +
    'ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
    'Naziv TEXT NOT NULL,' +
    'Opis TEXT,' +
    'Cena REAL NOT NULL,' +
    'Tezina TEXT,' +
    'Kategorija TEXT,' +
    'SlikaPath TEXT,' +
    'Ekskluzivno INTEGER DEFAULT 0,' +
    'Popularno INTEGER DEFAULT 0)');

  // Dodaj kolone u staru bazu koristeci PRAGMA (bez exception-a u debuggeru)
  var qPrag := NovQuery;
  var HasSlika := False;
  var HasEks   := False;
  var HasPop   := False;
  try
    qPrag.SQL.Text := 'PRAGMA table_info(Proizvodi)';
    qPrag.Open;
    while not qPrag.Eof do
    begin
      var col := LowerCase(qPrag.FieldByName('name').AsString);
      if col = 'slikapath'   then HasSlika := True;
      if col = 'ekskluzivno' then HasEks   := True;
      if col = 'popularno'   then HasPop   := True;
      qPrag.Next;
    end;
  finally
    qPrag.Free;
  end;
  if not HasSlika then
    FDConnection.ExecSQL('ALTER TABLE Proizvodi ADD COLUMN SlikaPath TEXT');
  if not HasEks then
    FDConnection.ExecSQL('ALTER TABLE Proizvodi ADD COLUMN Ekskluzivno INTEGER DEFAULT 0');
  if not HasPop then
    FDConnection.ExecSQL('ALTER TABLE Proizvodi ADD COLUMN Popularno INTEGER DEFAULT 0');

  FDConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS Korpa (' +
    'ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
    'KorisnikID INTEGER NOT NULL,' +
    'ProizvodID INTEGER NOT NULL,' +
    'Kolicina INTEGER DEFAULT 1)');

  FDConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS Omiljeno (' +
    'ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
    'KorisnikID INTEGER NOT NULL,' +
    'ProizvodID INTEGER NOT NULL)');

  FDConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS Porudzbine (' +
    'ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
    'KorisnikID INTEGER NOT NULL,' +
    'Datum DATETIME DEFAULT CURRENT_TIMESTAMP,' +
    'Status TEXT DEFAULT ' + QuotedStr('U toku') + ',' +
    'NacinPlacanja TEXT,' +
    'Dostava REAL DEFAULT 0,' +
    'Ukupno REAL NOT NULL)');

  FDConnection.ExecSQL(
    'CREATE TABLE IF NOT EXISTS PorudzbinaStavke (' +
    'ID INTEGER PRIMARY KEY AUTOINCREMENT,' +
    'PorudzbinaID INTEGER NOT NULL,' +
    'ProizvodID INTEGER NOT NULL,' +
    'Kolicina INTEGER DEFAULT 1,' +
    'Cena REAL NOT NULL)');
end;

procedure TdmPKV.UbaciTestnePodatke;
var
  q: TFDQuery;
  Br: Integer;
begin
  q := NovQuery;
  try
    q.SQL.Text := 'SELECT COUNT(*) AS Br FROM Proizvodi';
    q.Open;
    Br := q.FieldByName('Br').AsInteger;
    q.Close;
  finally
    q.Free;
  end;

  // Uvek azuriraj flagove na poznatim testnim proizvodima
  FDConnection.ExecSQL(
    'UPDATE Proizvodi SET Ekskluzivno = 1 ' +
    'WHERE Naziv IN (' + QuotedStr('Cokoladna torta') + ',' +
    QuotedStr('Malenjirevi') + ',' + QuotedStr('Tiramisu') + ')');
  FDConnection.ExecSQL(
    'UPDATE Proizvodi SET Popularno = 1 ' +
    'WHERE Naziv IN (' + QuotedStr('Cokoladna torta') + ',' +
    QuotedStr('Krofne') + ',' + QuotedStr('Vocni cizkejk') + ')');

  if Br > 0 then Exit;

  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Cokoladna torta') + ',' + QuotedStr('Slasna cokoladna torta') + ',1800,' + QuotedStr('1kg') + ',' + QuotedStr('Torte') + ',1,1)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Malenjirevi') + ',' + QuotedStr('Tradicionalni kolac') + ',800,' + QuotedStr('500g') + ',' + QuotedStr('Kolaci') + ',1,0)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Tiramisu') + ',' + QuotedStr('Italijanski desert') + ',1500,' + QuotedStr('800g') + ',' + QuotedStr('Kolaci') + ',1,0)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Krofne') + ',' + QuotedStr('Sveze krofne') + ',700,' + QuotedStr('6 kom') + ',' + QuotedStr('Pecivo') + ',0,1)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Vocni cizkejk') + ',' + QuotedStr('Kremasti cizkejk') + ',1200,' + QuotedStr('900g') + ',' + QuotedStr('Kolaci') + ',0,1)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Bajadera') + ',' + QuotedStr('Poslastica od oraha') + ',500,' + QuotedStr('200g') + ',' + QuotedStr('Kolaci') + ',0,0)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Torta od visanja') + ',' + QuotedStr('Torta sa visnjama') + ',1300,' + QuotedStr('1kg') + ',' + QuotedStr('Torte') + ',0,0)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Pleten kuglof') + ',' + QuotedStr('Maslan kuglof') + ',500,' + QuotedStr('500g') + ',' + QuotedStr('Pecivo') + ',0,0)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Ferero torta') + ',' + QuotedStr('Torta sa ferero') + ',650,' + QuotedStr('1kg') + ',' + QuotedStr('Torte') + ',0,0)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Reneza torta') + ',' + QuotedStr('Slatka reneza torta') + ',150,' + QuotedStr('300g') + ',' + QuotedStr('Torte') + ',0,0)');
  FDConnection.ExecSQL('INSERT INTO Proizvodi (Naziv,Opis,Cena,Tezina,Kategorija,Ekskluzivno,Popularno) VALUES (' + QuotedStr('Rocna torta') + ',' + QuotedStr('Rolovana torta') + ',500,' + QuotedStr('1kg') + ',' + QuotedStr('Torte') + ',0,0)');
end;

function TdmPKV.PrijavaKorisnika(const Email, Lozinka: string): Boolean;
var
  q: TFDQuery;
begin
  Result := False;
  CurrentUserID := 0; CurrentUserIme := ''; CurrentUserEmail := ''; CurrentUserRole := '';
  if (Trim(Email) = '') or (Trim(Lozinka) = '') then Exit;

  // Fiksni admin nalog u kodu (kao kod kolege): admin / admin
  if (LowerCase(Trim(Email)) = 'admin') and (Trim(Lozinka) = 'admin') then
  begin
    CurrentUserID    := -1;
    CurrentUserIme   := 'Administrator';
    CurrentUserEmail := 'admin@pkv.rs';
    CurrentUserRole  := 'Admin';
    Exit(True);
  end;

  q := NovQuery;
  try
    q.SQL.Text :=
      'SELECT ID, ImePrezime, Email, Uloga FROM Korisnici ' +
      'WHERE LOWER(TRIM(Email)) = LOWER(:Em) AND TRIM(Lozinka) = TRIM(:Loz) LIMIT 1';
    q.ParamByName('Em').AsString  := Trim(Email);
    q.ParamByName('Loz').AsString := Trim(Lozinka);
    q.Open;
    if not q.IsEmpty then
    begin
      CurrentUserID    := q.FieldByName('ID').AsInteger;
      CurrentUserIme   := q.FieldByName('ImePrezime').AsString;
      CurrentUserEmail := q.FieldByName('Email').AsString;
      CurrentUserRole  := q.FieldByName('Uloga').AsString;
      if CurrentUserID > 0 then Result := True else CurrentUserID := 0;
    end;
  except
    on E: Exception do begin CurrentUserID := 0; ShowMessage('Greska pri prijavi: ' + E.Message); end;
  end;
  q.Free;
end;

function TdmPKV.RegistracijaKorisnika(const ImePrezime, Email, Lozinka: string): Boolean;
var
  q: TFDQuery;
begin
  Result := False;
  q := NovQuery;
  try
    q.SQL.Text :=
      'INSERT INTO Korisnici (ImePrezime, Email, Lozinka, Uloga) ' +
      'VALUES (:Ime, :Em, :Loz, ' + QuotedStr('Kupac') + ')';
    q.ParamByName('Ime').AsString := Trim(ImePrezime);
    q.ParamByName('Em').AsString  := Trim(Email);
    q.ParamByName('Loz').AsString := Trim(Lozinka);
    q.ExecSQL;
    Result := True;
  except
    on E: Exception do ShowMessage('Greska pri registraciji: ' + E.Message);
  end;
  q.Free;
end;

procedure TdmPKV.Odjava;
begin
  CurrentUserID := 0; CurrentUserIme := ''; CurrentUserEmail := ''; CurrentUserRole := '';
  PromoKod := ''; PromoPopust := 0;
end;

procedure TdmPKV.UcitajProizvode(const Kategorija: string = '');
begin
  qryProizvodi.Close;
  if Kategorija = '' then
    qryProizvodi.SQL.Text := 'SELECT * FROM Proizvodi ORDER BY Naziv'
  else if Kategorija = 'Ekskluzivno' then
    qryProizvodi.SQL.Text := 'SELECT * FROM Proizvodi WHERE Ekskluzivno = 1 ORDER BY Naziv'
  else if Kategorija = 'Popularno' then
    qryProizvodi.SQL.Text := 'SELECT * FROM Proizvodi WHERE Popularno = 1 ORDER BY Naziv'
  else
  begin
    qryProizvodi.SQL.Text := 'SELECT * FROM Proizvodi WHERE Kategorija = :Kat ORDER BY Naziv';
    qryProizvodi.ParamByName('Kat').AsString := Kategorija;
  end;
  qryProizvodi.Open;
end;

procedure TdmPKV.DodajUKorpu(ProizvodID: Integer; Kolicina: Integer = 1);
var
  q: TFDQuery;
  ExID, ExKol: Integer;
begin
  if CurrentUserID = 0 then begin ShowMessage('Morate biti prijavljeni!'); Exit; end;
  q := NovQuery;
  try
    q.SQL.Text := 'SELECT ID, Kolicina FROM Korpa WHERE KorisnikID=:K AND ProizvodID=:P';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.ParamByName('P').AsInteger := ProizvodID;
    q.Open;
    if not q.IsEmpty then
    begin
      ExID  := q.FieldByName('ID').AsInteger;
      ExKol := q.FieldByName('Kolicina').AsInteger;
      q.Close;
      q.SQL.Text := 'UPDATE Korpa SET Kolicina=:Kol WHERE ID=:ID';
      q.ParamByName('Kol').AsInteger := ExKol + Kolicina;
      q.ParamByName('ID').AsInteger  := ExID;
      q.ExecSQL;
    end
    else
    begin
      q.Close;
      q.SQL.Text := 'INSERT INTO Korpa (KorisnikID,ProizvodID,Kolicina) VALUES (:K,:P,:Kol)';
      q.ParamByName('K').AsInteger   := CurrentUserID;
      q.ParamByName('P').AsInteger   := ProizvodID;
      q.ParamByName('Kol').AsInteger := Kolicina;
      q.ExecSQL;
    end;
  except on E: Exception do ShowMessage('Greska korpa: ' + E.Message); end;
  q.Free;
end;

procedure TdmPKV.IzbaciIzKorpe(ProizvodID: Integer);
var q: TFDQuery;
begin
  q := NovQuery;
  try
    q.SQL.Text := 'DELETE FROM Korpa WHERE KorisnikID=:K AND ProizvodID=:P';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.ParamByName('P').AsInteger := ProizvodID;
    q.ExecSQL;
  finally q.Free; end;
end;

procedure TdmPKV.PromeniKolicinuUKorpi(ProizvodID, Kolicina: Integer);
var q: TFDQuery;
begin
  if Kolicina <= 0 then begin IzbaciIzKorpe(ProizvodID); Exit; end;
  q := NovQuery;
  try
    q.SQL.Text := 'UPDATE Korpa SET Kolicina=:Kol WHERE KorisnikID=:K AND ProizvodID=:P';
    q.ParamByName('Kol').AsInteger := Kolicina;
    q.ParamByName('K').AsInteger   := CurrentUserID;
    q.ParamByName('P').AsInteger   := ProizvodID;
    q.ExecSQL;
  finally q.Free; end;
end;

procedure TdmPKV.UcitajKorpu;
begin
  qryKorpa.Close;
  qryKorpa.SQL.Text :=
    'SELECT K.ID AS KorpaID, K.ProizvodID, K.Kolicina, P.Naziv, P.Cena, P.Tezina ' +
    'FROM Korpa K INNER JOIN Proizvodi P ON P.ID=K.ProizvodID ' +
    'WHERE K.KorisnikID=:K';
  qryKorpa.ParamByName('K').AsInteger := CurrentUserID;
  qryKorpa.Open;
end;

procedure TdmPKV.IsprazniKorpu;
var q: TFDQuery;
begin
  q := NovQuery;
  try
    q.SQL.Text := 'DELETE FROM Korpa WHERE KorisnikID=:K';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.ExecSQL;
  finally q.Free; end;
end;

function TdmPKV.UkupnaCenaKorpe: Double;
var q: TFDQuery;
begin
  Result := 0;
  q := NovQuery;
  try
    q.SQL.Text := 'SELECT SUM(K.Kolicina*P.Cena) AS Uk FROM Korpa K ' +
                  'INNER JOIN Proizvodi P ON P.ID=K.ProizvodID WHERE K.KorisnikID=:K';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.Open;
    if not q.FieldByName('Uk').IsNull then Result := q.FieldByName('Uk').AsFloat;
  finally q.Free; end;
end;

function TdmPKV.BrojStavkiUKorpi: Integer;
var q: TFDQuery;
begin
  Result := 0;
  q := NovQuery;
  try
    q.SQL.Text := 'SELECT COUNT(*) AS Br FROM Korpa WHERE KorisnikID=:K';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.Open;
    Result := q.FieldByName('Br').AsInteger;
  finally q.Free; end;
end;

function TdmPKV.KolicinaUKorpi(ProizvodID: Integer): Integer;
var q: TFDQuery;
begin
  Result := 0;
  q := NovQuery;
  try
    q.SQL.Text := 'SELECT Kolicina FROM Korpa WHERE KorisnikID=:K AND ProizvodID=:P';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.ParamByName('P').AsInteger := ProizvodID;
    q.Open;
    if not q.IsEmpty then
      Result := q.FieldByName('Kolicina').AsInteger;
  finally q.Free; end;
end;

function TdmPKV.PrimeniPromoKod(const Kod: string): Boolean;
var K: string;
begin
  K := UpperCase(Trim(Kod));
  if K = 'PKV10' then
  begin
    PromoKod := 'PKV10'; PromoPopust := 0.10; Result := True;
  end
  else if K = 'PKV20' then
  begin
    PromoKod := 'PKV20'; PromoPopust := 0.20; Result := True;
  end
  else
  begin
    PromoKod := ''; PromoPopust := 0; Result := False;
  end;
end;

procedure TdmPKV.DodajUOmiljeno(ProizvodID: Integer);
var q: TFDQuery;
begin
  if CurrentUserID = 0 then Exit;
  if JeUOmiljenom(ProizvodID) then Exit;
  q := NovQuery;
  try
    q.SQL.Text := 'INSERT INTO Omiljeno (KorisnikID,ProizvodID) VALUES (:K,:P)';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.ParamByName('P').AsInteger := ProizvodID;
    q.ExecSQL;
  finally q.Free; end;
end;

procedure TdmPKV.IzbaciIzOmiljenog(ProizvodID: Integer);
var q: TFDQuery;
begin
  q := NovQuery;
  try
    q.SQL.Text := 'DELETE FROM Omiljeno WHERE KorisnikID=:K AND ProizvodID=:P';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.ParamByName('P').AsInteger := ProizvodID;
    q.ExecSQL;
  finally q.Free; end;
end;

function TdmPKV.JeUOmiljenom(ProizvodID: Integer): Boolean;
var q: TFDQuery;
begin
  Result := False;
  q := NovQuery;
  try
    q.SQL.Text := 'SELECT ID FROM Omiljeno WHERE KorisnikID=:K AND ProizvodID=:P';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.ParamByName('P').AsInteger := ProizvodID;
    q.Open;
    Result := not q.IsEmpty;
  finally q.Free; end;
end;

procedure TdmPKV.UcitajOmiljeno;
begin
  qryOmiljeno.Close;
  qryOmiljeno.SQL.Text :=
    'SELECT O.ID AS OmiljenoID, O.ProizvodID, P.Naziv, P.Cena, P.Tezina ' +
    'FROM Omiljeno O INNER JOIN Proizvodi P ON P.ID=O.ProizvodID ' +
    'WHERE O.KorisnikID=:K';
  qryOmiljeno.ParamByName('K').AsInteger := CurrentUserID;
  qryOmiljeno.Open;
end;

function TdmPKV.KreirajPorudzbinu(const NacinPlacanja: string; Dostava: Double): Integer;
var
  q: TFDQuery;
  PorID: Integer;
begin
  Result := 0;
  q := NovQuery;
  try
    q.SQL.Text :=
      'INSERT INTO Porudzbine (KorisnikID,Status,NacinPlacanja,Dostava,Ukupno) ' +
      'VALUES (:K,' + QuotedStr('Prihvacena') + ',:N,:D,:U)';
    q.ParamByName('K').AsInteger := CurrentUserID;
    q.ParamByName('N').AsString  := NacinPlacanja;
    q.ParamByName('D').AsFloat   := Dostava;
    // Ukupno sa promo popustom (PKV10 = -10%, PKV20 = -20%)
    q.ParamByName('U').AsFloat   := UkupnaCenaKorpe * (1 - PromoPopust) + Dostava;
    q.ExecSQL;
    q.Close;
    q.SQL.Text := 'SELECT last_insert_rowid() AS ID';
    q.Open;
    PorID := q.FieldByName('ID').AsInteger;
    q.Close;
    UcitajKorpu;
    qryKorpa.First;
    while not qryKorpa.Eof do
    begin
      q.SQL.Text :=
        'INSERT INTO PorudzbinaStavke (PorudzbinaID,ProizvodID,Kolicina,Cena) ' +
        'VALUES (:Por,:P,:Kol,:C)';
      q.ParamByName('Por').AsInteger := PorID;
      q.ParamByName('P').AsInteger   := qryKorpa.FieldByName('ProizvodID').AsInteger;
      q.ParamByName('Kol').AsInteger := qryKorpa.FieldByName('Kolicina').AsInteger;
      q.ParamByName('C').AsFloat     := qryKorpa.FieldByName('Cena').AsFloat;
      q.ExecSQL;
      qryKorpa.Next;
    end;
    IsprazniKorpu;
    PromoKod := ''; PromoPopust := 0;  // promo vazi za jednu porudzbinu
    Result := PorID;
  except
    on E: Exception do ShowMessage('Greska porudzbina: ' + E.Message);
  end;
  q.Free;
end;

procedure TdmPKV.UcitajPorudzbine;
begin
  qryPorudzbine.Close;
  qryPorudzbine.SQL.Text :=
    'SELECT ID, Datum, Status, NacinPlacanja, Dostava, Ukupno ' +
    'FROM Porudzbine WHERE KorisnikID=:K ORDER BY Datum DESC';
  qryPorudzbine.ParamByName('K').AsInteger := CurrentUserID;
  qryPorudzbine.Open;
end;

procedure TdmPKV.UcitajStavkePorudzbine(PorudzbinaID: Integer);
begin
  qryKorpa.Close;
  qryKorpa.SQL.Text :=
    'SELECT PS.Kolicina, PS.Cena, P.Naziv, P.Tezina ' +
    'FROM PorudzbinaStavke PS INNER JOIN Proizvodi P ON P.ID=PS.ProizvodID ' +
    'WHERE PS.PorudzbinaID=:Por';
  qryKorpa.ParamByName('Por').AsInteger := PorudzbinaID;
  qryKorpa.Open;
end;

end.
