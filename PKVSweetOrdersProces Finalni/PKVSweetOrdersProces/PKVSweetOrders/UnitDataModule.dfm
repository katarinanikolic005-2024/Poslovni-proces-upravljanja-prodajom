object dmPKV: TdmPKV
  OnCreate = DataModuleCreate
  Height = 750
  Width = 1000
  PixelsPerInch = 120
  object FDConnection: TFDConnection
    Params.Strings = (
      'DriverID=SQLite')
    LoginPrompt = False
    Left = 576
    Top = 296
  end
  object FDPysSQLiteDriverLink: TFDPhysSQLiteDriverLink
    Left = 576
    Top = 200
  end
end
