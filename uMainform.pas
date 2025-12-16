unit uMainForm;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.Menus;

type
  TFormMain = class(TForm)
    mmMenuPrincipal: TMainMenu;
    mnuCadastros: TMenuItem;
    mnuPessoas: TMenuItem;
    mnuEnderecos: TMenuItem;
    mnuSistema: TMenuItem;
    mnuSair: TMenuItem;
    procedure FormCreate(Sender: TObject);
    procedure mnuPessoasClick(Sender: TObject);
    procedure mnuEnderecosClick(Sender: TObject);
    procedure mnuSairClick(Sender: TObject);
  private
    procedure AbrirFormulario(const AFormClass: TFormClass);
  public
  end;

var
  FormMain: TFormMain;

implementation

{$R *.dfm}

uses
  frmCadastroPessoa,
  frmCadastroEndereco;

{ TFormMain }

procedure TFormMain.FormCreate(Sender: TObject);
begin
  Caption := 'Cadastro de Pessoas';
  Position := poScreenCenter;
end;

procedure TFormMain.AbrirFormulario(const AFormClass: TFormClass);
var
  Frm: TForm;
begin
  Frm := AFormClass.Create(Self);
  try
    Frm.Position := poScreenCenter;
    Frm.ShowModal;
  finally
    Frm.Free;
  end;
end;

procedure TFormMain.mnuPessoasClick(Sender: TObject);
begin
  AbrirFormulario(TfrmCadastroPessoa);
end;

procedure TFormMain.mnuEnderecosClick(Sender: TObject);
begin
  AbrirFormulario(TfrmCadastroEndereco);
end;

procedure TFormMain.mnuSairClick(Sender: TObject);
begin
  Close;
end;

end.

