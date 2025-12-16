unit uEndereco;

interface

type
  TEndereco = class(TObject)
  public
    IdEndereco: Int64;
    IdPessoa: Int64;
    CEP: string; // dscep
    
    // Dados de integração (da tabela endereco_integracao)
    UF: string;
    Cidade: string;
    Bairro: string;
    Logradouro: string;
    Complemento: string;
  end;

implementation
end.
