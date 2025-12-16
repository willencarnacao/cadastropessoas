object frmCadastroPessoa: TfrmCadastroPessoa
  Left = 0
  Top = 0
  Caption = 'Cadastro de Pessoas'
  ClientHeight = 524
  ClientWidth = 659
  Color = clSkyBlue
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 15
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 659
    Height = 137
    Align = alTop
    TabOrder = 0
    ExplicitWidth = 657
    object lblNome: TLabel
      Left = 104
      Top = 11
      Width = 33
      Height = 15
      Caption = 'Nome'
    end
    object lblSobrenome: TLabel
      Left = 294
      Top = 11
      Width = 61
      Height = 15
      Caption = 'Sobrenome'
    end
    object lblDocumento: TLabel
      Left = 16
      Top = 56
      Width = 53
      Height = 15
      Caption = 'CPF/CNPJ'
    end
    object lblIdPessoa: TLabel
      Left = 16
      Top = 11
      Width = 39
      Height = 15
      Caption = 'C'#243'digo'
    end
    object edtNome: TEdit
      Left = 104
      Top = 27
      Width = 180
      Height = 23
      TabOrder = 1
    end
    object edtSobrenome: TEdit
      Left = 294
      Top = 27
      Width = 227
      Height = 23
      TabOrder = 2
    end
    object edtDocumento: TEdit
      Left = 16
      Top = 72
      Width = 209
      Height = 23
      TabOrder = 3
    end
    object btnSalvar: TButton
      Left = 336
      Top = 101
      Width = 123
      Height = 25
      Caption = '&Salvar'
      TabOrder = 4
      OnClick = btnSalvarClick
    end
    object btnInserirLote: TButton
      Left = 16
      Top = 101
      Width = 113
      Height = 25
      Caption = 'Inserir Lote'
      TabOrder = 5
      OnClick = btnInserirLoteClick
    end
    object btnExcluir: TButton
      Left = 472
      Top = 101
      Width = 129
      Height = 25
      Caption = '&Excluir'
      TabOrder = 6
      OnClick = btnExcluirClick
    end
    object rgNatureza: TRadioGroup
      Left = 551
      Top = 6
      Width = 74
      Height = 89
      Caption = 'Natureza'
      Items.Strings = (
        'F'#237'sica'
        'Jur'#237'dica')
      TabOrder = 7
    end
    object btnNovo: TButton
      Left = 192
      Top = 101
      Width = 123
      Height = 25
      Caption = '&Novo'
      TabOrder = 8
      OnClick = btnNovoClick
    end
    object edtIdPessoa: TEdit
      Left = 16
      Top = 27
      Width = 82
      Height = 23
      Color = clScrollBar
      ReadOnly = True
      TabOrder = 0
    end
  end
  object grdPessoas: TDBGrid
    Left = 0
    Top = 137
    Width = 659
    Height = 387
    Align = alClient
    DataSource = dsPessoa
    ReadOnly = True
    TabOrder = 1
    TitleFont.Charset = DEFAULT_CHARSET
    TitleFont.Color = clWindowText
    TitleFont.Height = -12
    TitleFont.Name = 'Segoe UI'
    TitleFont.Style = []
  end
  object dsPessoa: TDataSource
    OnDataChange = dsPessoaDataChange
    Left = 416
    Top = 240
  end
end
