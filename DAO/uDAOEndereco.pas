unit uDAOEndereco;

interface

uses
  FireDAC.Comp.Client, System.Classes, System.Generics.Collections,
  FDConnectionFactory, uEndereco, FireDAC.Stan.Param, System.SysUtils;

type
  TEnderecoPendente = class
    IdEndereco: Int64;
    CEP: string;
  end;

  TEnderecoPendenteList = TObjectList<TEnderecoPendente>;

  TDAOEndereco = class(TObject)
  private
    FConexao: TFDConnection;
  public
    constructor Create(AConn: TFDConnection);
    destructor Destroy; override;

    function BuscarEnderecosPendentes: TEnderecoPendenteList;
    procedure BuscarPorIdPessoa(const AIdPessoa: Int64; const AList: TObjectList<TEndereco>);

    procedure Inserir(const AEndereco: TEndereco);
    procedure Atualizar(const AEndereco: TEndereco);
    procedure Excluir(const AIdEndereco: Int64);
    procedure UpdateIntegracao(const AEndereco: TEndereco);
  end;

implementation

constructor TDAOEndereco.Create(AConn: TFDConnection);
begin
  inherited Create;
  FConexao := AConn;
end;

destructor TDAOEndereco.Destroy;
begin
  inherited;
end;

procedure TDAOEndereco.Excluir(const AIdEndereco: Int64);
var
  oQuery: TFDQuery;
begin
  oQuery := TFDQuery.Create(nil);
  try
    oQuery.Connection := FConexao;

    // DELETE na tabela principal. A exclusão de endereco_integracao é feita
    // pelo banco via ON DELETE CASCADE (Se DDL estiver correta).
    oQuery.SQL.Text := 'DELETE FROM endereco WHERE idendereco = :IDENDERECO';

    oQuery.ParamByName('IDENDERECO').Value := AIdEndereco;
    oQuery.ExecSQL;
  finally
    oQuery.Free;
  end;
end;

procedure TDAOEndereco.Atualizar(const AEndereco: TEndereco);
var
  oQuery: TFDQuery;
begin
  oQuery := TFDQuery.Create(nil);
  try
    oQuery.Connection := FConexao;

    oQuery.SQL.Text :=
      'UPDATE endereco SET ' +
      '  dscep = :CEP ' +
      'WHERE idendereco = :IDENDERECO';

    oQuery.ParamByName('CEP').AsString := AEndereco.CEP;
    oQuery.ParamByName('IDENDERECO').Value := AEndereco.IdEndereco;

    oQuery.ExecSQL;

    oQuery.SQL.Text :=
      'UPDATE endereco_integracao SET ' +
      '  dsuf = :UF, ' +
      '  nmcidade = :CIDADE, ' +
      '  nmbairro = :BAIRRO, ' +
      '  nmlogradouro = :LOGRADOURO, ' +
      '  dscomplemento = :COMPLEMENTO ' +
      'WHERE idendereco = :IDENDERECO';

    // Os parâmetros de CEP e IDENDERECO já estão prontos, podemos reusar.
    oQuery.ParamByName('UF').AsString := AEndereco.UF;
    oQuery.ParamByName('CIDADE').AsString := AEndereco.Cidade;
    oQuery.ParamByName('BAIRRO').AsString := AEndereco.Bairro;
    oQuery.ParamByName('LOGRADOURO').AsString := AEndereco.Logradouro;
    oQuery.ParamByName('COMPLEMENTO').AsString := AEndereco.Complemento;

    // O parâmetro IDENDERECO será reusado da query anterior
    oQuery.ExecSQL;

    // Nota: Como o método está sendo chamado pela RGN dentro de uma transação,
    // se qualquer um dos dois UPDATES falhar, o Rollback na RGN será acionado.

  finally
    oQuery.Free;
    // NÃO LIBERA FConexao
  end;
end;

function TDAOEndereco.BuscarEnderecosPendentes: TEnderecoPendenteList;
var
  oQuery: TFDQuery;
  oConexao: TFDConnection;
  EnderecoPendente: TEnderecoPendente;
begin
  Result := TEnderecoPendenteList.Create(True);

  oConexao := GetConnection;
  oQuery := TFDQuery.Create(nil);

  try
    oQuery.Connection := oConexao;
    oQuery.SQL.Text :=
      'select e.idendereco, e.dscep ' +
      'from endereco e ' +
      'left join endereco_integracao i on i.idendereco = e.idendereco ' +
      'where i.idendereco is null and e.dscep is not null';

    oQuery.Open;

    while not oQuery.Eof do
    begin
      EnderecoPendente := TEnderecoPendente.Create;

      EnderecoPendente.IdEndereco := oQuery.FieldByName('idendereco').Value;
      EnderecoPendente.CEP := oQuery.FieldByName('dscep').AsString;

      Result.Add(EnderecoPendente);
      oQuery.Next;
    end;
  finally
    oQuery.Free;
    oConexao.Free;
  end;
end;

procedure TDAOEndereco.BuscarPorIdPessoa(const AIdPessoa: Int64; const AList: TObjectList<TEndereco>);
var
  oQuery: TFDQuery;
  Endereco: TEndereco;
begin
  oQuery := TFDQuery.Create(nil);
  try
    oQuery.Connection := FConexao;

    oQuery.SQL.Text :=
      'SELECT e.idendereco, e.dscep, ' +
      'i.dsuf, i.nmcidade, i.nmbairro, i.nmlogradouro, i.dscomplemento ' +
      'FROM endereco e ' +
      'LEFT JOIN endereco_integracao i ON e.idendereco = i.idendereco ' +
      'WHERE e.idpessoa = :IDPESSOA';

    oQuery.ParamByName('IDPESSOA').Value := AIdPessoa;
    oQuery.Open;

    while not oQuery.Eof do
    begin
      Endereco := TEndereco.Create;

      Endereco.IdEndereco := oQuery.FieldByName('idendereco').Value;
      Endereco.IdPessoa := AIdPessoa;
      Endereco.CEP := oQuery.FieldByName('dscep').AsString;

      Endereco.UF := oQuery.FieldByName('dsuf').AsString;
      Endereco.Cidade := oQuery.FieldByName('nmcidade').AsString;
      Endereco.Bairro := oQuery.FieldByName('nmbairro').AsString;
      Endereco.Logradouro := oQuery.FieldByName('nmlogradouro').AsString;
      Endereco.Complemento := oQuery.FieldByName('dscomplemento').AsString;

      AList.Add(Endereco);
      oQuery.Next;
    end;
  finally
    oQuery.Free;
  end;
end;

procedure TDAOEndereco.Inserir(const AEndereco: TEndereco);
var
  oQuery: TFDQuery;
  NovoIdEndereco: Int64;
begin
  oQuery := TFDQuery.Create(nil);
  try
    oQuery.Connection := FConexao;

    oQuery.SQL.Text :=
      'INSERT INTO endereco (idpessoa, dscep) ' +
      'VALUES (:IDPESSOA, :CEP) ' +
      'RETURNING idendereco';

    oQuery.ParamByName('IDPESSOA').Value := AEndereco.IdPessoa;
    oQuery.ParamByName('CEP').AsString := AEndereco.CEP;
    oQuery.Open;

    if not oQuery.Eof then
    begin
      NovoIdEndereco := oQuery.FieldByName('idendereco').Value;
      AEndereco.IdEndereco := NovoIdEndereco;
    end
    else
      raise Exception.Create('Falha ao obter o ID do novo endereço inserido.');

    oQuery.Close;

    oQuery.SQL.Text :=
      'INSERT INTO endereco_integracao (idendereco, dsuf, nmcidade, nmbairro, nmlogradouro, dscomplemento) ' +
      'VALUES (:IDENDERECO, :UF, :CIDADE, :BAIRRO, :LOGRADOURO, :COMPLEMENTO)';

    oQuery.ParamByName('IDENDERECO').Value := NovoIdEndereco;

    oQuery.ParamByName('UF').AsString := AEndereco.UF;
    oQuery.ParamByName('CIDADE').AsString := AEndereco.Cidade;
    oQuery.ParamByName('BAIRRO').AsString := AEndereco.Bairro;
    oQuery.ParamByName('LOGRADOURO').AsString := AEndereco.Logradouro;
    oQuery.ParamByName('COMPLEMENTO').AsString := AEndereco.Complemento;

    oQuery.ExecSQL;

  finally
    oQuery.Free;
  end;
end;

procedure TDAOEndereco.UpdateIntegracao(const AEndereco: TEndereco);
var
  oQuery: TFDQuery;
begin
  oQuery := TFDQuery.Create(nil);
  try
    oQuery.Connection := FConexao;

    oQuery.SQL.Text :=
      'UPDATE endereco_integracao SET ' +
      '  dsuf = :UF, ' +
      '  nmcidade = :CIDADE, ' +
      '  nmbairro = :BAIRRO, ' +
      '  nmlogradouro = :LOGRADOURO, ' +
      '  dscomplemento = :COMPLEMENTO ' +
      'WHERE idendereco = :IDENDERECO';

    oQuery.ParamByName('UF').AsString := AEndereco.UF;
    oQuery.ParamByName('CIDADE').AsString := AEndereco.Cidade;
    oQuery.ParamByName('BAIRRO').AsString := AEndereco.Bairro;
    oQuery.ParamByName('LOGRADOURO').AsString := AEndereco.Logradouro;
    oQuery.ParamByName('COMPLEMENTO').AsString := AEndereco.Complemento;

    oQuery.ParamByName('IDENDERECO').Value := AEndereco.IdEndereco;

    oQuery.ExecSQL;
  finally
    oQuery.Free;
  end;
end;

end.
