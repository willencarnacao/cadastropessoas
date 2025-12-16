program projCadastroPessoas;

uses
  Vcl.Forms,
  uDAOEndereco in 'DAO\uDAOEndereco.pas',
  uDAOPessoa in 'DAO\uDAOPessoa.pas',
  FDConnectionFactory in 'Data\FDConnectionFactory.pas',
  uRgnPessoa in 'Rgn\uRgnPessoa.pas',
  uThreadAtualizaCEP in 'Rgn\uThreadAtualizaCEP.pas',
  DocumentoValidator in 'Service\DocumentoValidator.pas',
  ViaCepService in 'Service\ViaCepService.pas',
  uEndereco in 'VO\uEndereco.pas',
  uPessoa in 'VO\uPessoa.pas',
  frmCadastroPessoa in 'UI\frmCadastroPessoa.pas' {frmCadastroPessoa},
  uMainform in 'uMainform.pas' {FormMain},
  frmCadastroEndereco in 'UI\frmCadastroEndereco.pas' {frmCadastroEndereco},
  dmCadastro in 'Data\dmCadastro.pas' {dmCadastro: TDataModule};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TFormMain, FormMain);
  Application.Run;
end.
