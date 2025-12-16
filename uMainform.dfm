object FormMain: TFormMain
  Left = 0
  Top = 0
  Caption = 'Cadastro de Pessoas'
  ClientHeight = 400
  ClientWidth = 600
  Color = clSkyBlue
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -11
  Font.Name = 'Segoe UI'
  Font.Style = []
  Menu = mmMenuPrincipal
  Position = poScreenCenter
  WindowState = wsMaximized
  OnCreate = FormCreate
  TextHeight = 13
  object mmMenuPrincipal: TMainMenu
    Left = 24
    Top = 16
    object mnuCadastros: TMenuItem
      Caption = '&Cadastros'
      object mnuPessoas: TMenuItem
        Caption = '&Pessoas'
        OnClick = mnuPessoasClick
      end
      object mnuEnderecos: TMenuItem
        Caption = '&Endere'#231'os'
        OnClick = mnuEnderecosClick
      end
    end
    object mnuSistema: TMenuItem
      Caption = '&Sistema'
      object mnuSair: TMenuItem
        Caption = 'Sai&r'
        OnClick = mnuSairClick
      end
    end
  end
end
