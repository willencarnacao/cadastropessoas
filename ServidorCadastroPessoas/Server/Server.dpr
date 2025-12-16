program ServidorCadastroPessoas;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  Horse,
  Horse.Jhonson,
  PessoaController in '..\Controllers\PessoaController.pas',
  Endereco in '..\Domain\Endereco.pas',
  Pessoa in '..\Domain\Pessoa.pas',
  PessoaService in '..\Services\PessoaService.pas',
  FDConnectionFactory in '..\Infra\FDConnectionFactory.pas',
  EnderecoDTO in '..\DTO\EnderecoDTO.pas',
  PessoaDTO in '..\DTO\PessoaDTO.pas',
  PessoaRepository in '..\Repositories\PessoaRepository.pas',
  PessoaListaDTO in '..\DTO\PessoaListaDTO.pas';

begin
  THorse.Use(Jhonson);

  //PessoaController.RegistrarRotas;

  THorse.Listen(9000);
end.

