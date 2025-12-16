object dmCadastro: TdmCadastro
  OnCreate = DataModuleCreate
  OnDestroy = DataModuleDestroy
  Height = 750
  Width = 1000
  PixelsPerInch = 120
  object DSPessoa: TDataSource
    DataSet = FDQryPessoa
    Left = 144
    Top = 72
  end
  object FDQryPessoa: TFDQuery
    Left = 240
    Top = 72
  end
  object FDTransacao: TFDTransaction
    Left = 448
    Top = 80
  end
end
