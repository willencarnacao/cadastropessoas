unit PessoaService;

interface

uses
  PessoaDTO;

type
  TPessoaService = class
  public
    procedure CriarPessoa(const DTO: TPessoaDTO);
  end;

implementation

uses
  Pessoa, Endereco,
  PessoaRepository,
  FDConnectionFactory,
  System.SysUtils,
  FireDAC.Comp.Client;

procedure TPessoaService.CriarPessoa(const DTO: TPessoaDTO);
var
  Pessoa: TPessoa;
  Repo: TPessoaRepository;
  Conn: TFDConnection;
begin
  if (DTO.Enderecos = nil) or (DTO.Enderecos.Count = 0) then
    raise Exception.Create('Pessoa não pode existir sem endereço');

  Pessoa := TPessoa.Create;
  Repo := TPessoaRepository.Create;
  Conn := GetConnection;

  try
    Pessoa.Nome := DTO.Nome;
    Pessoa.Sobrenome := DTO.Sobrenome;
    Pessoa.Documento := DTO.Documento;
    Pessoa.Natureza := DTO.Natureza;

    for var EndDTO in DTO.Enderecos do
    begin
      var Endereco := TEndereco.Create;
      Endereco.CEP := EndDTO.CEP;
      Endereco.Logradouro := EndDTO.Logradouro;
      Endereco.Cidade := EndDTO.Cidade;
      Endereco.UF := EndDTO.UF;
      Pessoa.Enderecos.Add(Endereco);
    end;

    Conn.StartTransaction;
    try
      Repo.Inserir(Pessoa, Conn);
      Conn.Commit;
    except
      Conn.Rollback;
      raise;
    end;

  finally
    Pessoa.Free;
    Repo.Free;
    Conn.Free;
  end;
end;

end.
