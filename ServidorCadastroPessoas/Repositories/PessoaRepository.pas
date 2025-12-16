unit PessoaRepository;

interface

uses
  Pessoa, FireDAC.Comp.Client, PessoaListaDTO, System.Generics.Collections;

type
  TPessoaRepository = class
  public
    procedure Inserir(const Pessoa: TPessoa; Conn: TFDConnection);
    function Listar(const Limit, Offset: Integer; Conn: TFDConnection): TObjectList<TPessoaListaDTO>;
  end;

implementation

uses
  FireDAC.Comp.Client, Endereco;

procedure TPessoaRepository.Inserir(const Pessoa: TPessoa; Conn: TFDConnection);
var
  QryPessoa, QryEndereco: TFDQuery;
begin
  QryPessoa := TFDQuery.Create(nil);
  QryEndereco := TFDQuery.Create(nil);
  try
    QryPessoa.Connection := Conn;
    QryPessoa.SQL.Text :=
      'INSERT INTO pessoa (nome, sobrenome, documento, natureza) ' +
      'VALUES (:nome, :sobrenome, :documento, :natureza) RETURNING id';

    QryPessoa.ParamByName('nome').AsString := Pessoa.Nome;
    QryPessoa.ParamByName('sobrenome').AsString := Pessoa.Sobrenome;
    QryPessoa.ParamByName('documento').AsString := Pessoa.Documento;
    QryPessoa.ParamByName('natureza').AsInteger := Pessoa.Natureza;

    QryPessoa.Open;
    Pessoa.Id := QryPessoa.Fields[0].AsLargeInt;

    QryEndereco.Connection := Conn;
    QryEndereco.SQL.Text :=
      'INSERT INTO endereco (id_pessoa, cep, logradouro, cidade, uf) ' +
      'VALUES (:id, :cep, :log, :cid, :uf)';

    for var Endereco in Pessoa.Enderecos do
    begin
      QryEndereco.ParamByName('id').AsLargeInt := Pessoa.Id;
      QryEndereco.ParamByName('cep').AsString := Endereco.CEP;
      QryEndereco.ParamByName('log').AsString := Endereco.Logradouro;
      QryEndereco.ParamByName('cid').AsString := Endereco.Cidade;
      QryEndereco.ParamByName('uf').AsString := Endereco.UF;
      QryEndereco.ExecSQL;
    end;

  finally
    QryPessoa.Free;
    QryEndereco.Free;
  end;
end;

function TPessoaRepository.Listar(const Limit, Offset: Integer;
  Conn: TFDConnection): TObjectList<TPessoaListaDTO>;
var
  Qry: TFDQuery;
  Item: TPessoaListaDTO;
begin
  Result := TObjectList<TPessoaListaDTO>.Create(True);
  Qry := TFDQuery.Create(nil);
  try
    Qry.Connection := Conn;
    Qry.SQL.Text :=
      'SELECT id, nome, sobrenome, documento ' +
      'FROM pessoa ' +
      'ORDER BY id ' +
      'LIMIT :limit OFFSET :offset';

    Qry.ParamByName('limit').AsInteger := Limit;
    Qry.ParamByName('offset').AsInteger := Offset;

    Qry.Open;

    while not Qry.Eof do
    begin
      Item := TPessoaListaDTO.Create;
      Item.Id := Qry.FieldByName('id').AsLargeInt;
      Item.Nome := Qry.FieldByName('nome').AsString;
      Item.Sobrenome := Qry.FieldByName('sobrenome').AsString;
      Item.Documento := Qry.FieldByName('documento').AsString;

      Result.Add(Item);
      Qry.Next;
    end;
  finally
    Qry.Free;
  end;
end;
end;

end.
