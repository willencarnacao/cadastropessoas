unit uDAOPessoa;

interface

uses
  uPessoa,
  uEndereco,
  FireDAC.Comp.Client,
  System.Generics.Collections;

type
  TDAOPessoa = class
  private
    FConexao: TFDConnection;
    FQryPessoa: TFDQuery;

    function GetQueryPessoa: TFDQuery;
  public
    constructor Create(AConn: TFDConnection); overload;
    constructor Create(AConn: TFDConnection; AQryPessoa: TFDQuery); overload;

    procedure Inserir(const APessoa: TPessoa);
    procedure InserirLote(const APessoas: TPessoaArray);
    procedure Atualizar(const APessoa: TPessoa);
    procedure Excluir(const AIdPessoa: Int64);

    function BuscarPorID(const AIdPessoa: Int64): TPessoa;
    function BuscarTodos: TObjectList<TPessoa>;

    procedure CarregarDataSet;
  end;

implementation

uses
  System.SysUtils,
  Data.DB,
  uDAOEndereco;

const
  CHUNK_SIZE = 2000;

{ CONSTRUCTORS }

constructor TDAOPessoa.Create(AConn: TFDConnection);
begin
  inherited Create;
  FConexao := AConn;
  FQryPessoa := nil;
end;

constructor TDAOPessoa.Create(AConn: TFDConnection; AQryPessoa: TFDQuery);
begin
  inherited Create;
  FConexao := AConn;
  FQryPessoa := AQryPessoa;
end;

{ PRIVATE }

function TDAOPessoa.GetQueryPessoa: TFDQuery;
begin
  if not Assigned(FQryPessoa) then
    raise Exception.Create('Query de Pessoa não foi injetada no DAO.');

  Result := FQryPessoa;
end;

{ DATASET / GRID }

procedure TDAOPessoa.CarregarDataSet;
begin
  with GetQueryPessoa do
  begin
    Close;
    SQL.Text :=
      'SELECT idpessoa, flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro ' +
      'FROM pessoa ORDER BY idpessoa';
    Open;
  end;
end;

{ CRUD }

procedure TDAOPessoa.Inserir(const APessoa: TPessoa);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'INSERT INTO pessoa (flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro) ' +
      'VALUES (:NATUREZA, :DOCUMENTO, :PRIMEIRO, :SEGUNDO, :DATA) ' +
      'RETURNING idpessoa';

    Q.ParamByName('NATUREZA').AsInteger := APessoa.Natureza;
    Q.ParamByName('DOCUMENTO').AsString := APessoa.Documento;
    Q.ParamByName('PRIMEIRO').AsString := APessoa.Nome;
    Q.ParamByName('SEGUNDO').AsString := APessoa.Sobrenome;
    Q.ParamByName('DATA').AsDateTime := APessoa.DataRegistro;

    Q.Open;
    APessoa.IdPessoa := Q.FieldByName('idpessoa').AsLargeInt;
    Q.Close;
  finally
    Q.Free;
  end;
end;

procedure TDAOPessoa.InserirLote(const APessoas: TPessoaArray);
var
  Q: TFDQuery;
  I, J, ChunkLen, Total: Integer;
begin
  Total := Length(APessoas);
  if Total = 0 then
    Exit;

  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'INSERT INTO pessoa ' +
      '(flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro) ' +
      'VALUES ' +
      '(:NATUREZA, :DOCUMENTO, :PRIMEIRO, :SEGUNDO, :DATA)';

    // Define tipos uma única vez
    Q.ParamByName('NATUREZA').DataType := ftInteger;
    Q.ParamByName('DOCUMENTO').DataType := ftString;
    Q.ParamByName('PRIMEIRO').DataType := ftString;
    Q.ParamByName('SEGUNDO').DataType := ftString;
    Q.ParamByName('DATA').DataType := ftDateTime;

    I := 0;
    while I < Total do
    begin
      ChunkLen := CHUNK_SIZE;
      if (I + ChunkLen) > Total then
        ChunkLen := Total - I;

      // Tamanho do lote
      Q.Params.ArraySize := ChunkLen;

      // Alimenta os parâmetros do chunk
      for J := 0 to ChunkLen - 1 do
      begin
        Q.ParamByName('NATUREZA').AsIntegers[J] := APessoas[I + J].Natureza;
        Q.ParamByName('DOCUMENTO').AsStrings[J] := APessoas[I + J].Documento;
        Q.ParamByName('PRIMEIRO').AsStrings[J] := APessoas[I + J].Nome;
        Q.ParamByName('SEGUNDO').AsStrings[J] := APessoas[I + J].Sobrenome;
        Q.ParamByName('DATA').AsDateTimes[J] := APessoas[I + J].DataRegistro;
      end;

      // Executa o chunk
      Q.Execute(ChunkLen);

      Inc(I, ChunkLen);
    end;

  finally
    Q.Free;
  end;
end;

procedure TDAOPessoa.Atualizar(const APessoa: TPessoa);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'UPDATE pessoa SET ' +
      ' flnatureza = :NATUREZA, ' +
      ' dsdocumento = :DOCUMENTO, ' +
      ' nmprimeiro = :PRIMEIRO, ' +
      ' nmsegundo = :SEGUNDO, ' +
      ' dtregistro = :DATA ' +
      'WHERE idpessoa = :ID';

    Q.ParamByName('NATUREZA').AsInteger := APessoa.Natureza;
    Q.ParamByName('DOCUMENTO').AsString := APessoa.Documento;
    Q.ParamByName('PRIMEIRO').AsString := APessoa.Nome;
    Q.ParamByName('SEGUNDO').AsString := APessoa.Sobrenome;
    Q.ParamByName('DATA').AsDateTime := APessoa.DataRegistro;
    Q.ParamByName('ID').AsLargeInt := APessoa.IdPessoa;

    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

procedure TDAOPessoa.Excluir(const AIdPessoa: Int64);
var
  Q: TFDQuery;
begin
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text := 'DELETE FROM pessoa WHERE idpessoa = :ID';
    Q.ParamByName('ID').AsLargeInt := AIdPessoa;
    Q.ExecSQL;
  finally
    Q.Free;
  end;
end;

function TDAOPessoa.BuscarPorID(const AIdPessoa: Int64): TPessoa;
var
  Q: TFDQuery;
  DAOEndereco: TDAOEndereco;
begin
  Result := nil;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'SELECT idpessoa, flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro ' +
      'FROM pessoa WHERE idpessoa = :ID';

    Q.ParamByName('ID').AsLargeInt := AIdPessoa;
    Q.Open;

    if Q.Eof then
      Exit;

    Result := TPessoa.Create;
    Result.IdPessoa := Q.FieldByName('idpessoa').AsLargeInt;
    Result.Natureza := Q.FieldByName('flnatureza').AsInteger;
    Result.Documento := Q.FieldByName('dsdocumento').AsString;
    Result.Nome := Q.FieldByName('nmprimeiro').AsString;
    Result.Sobrenome := Q.FieldByName('nmsegundo').AsString;
    Result.DataRegistro := Q.FieldByName('dtregistro').AsDateTime;

    DAOEndereco := TDAOEndereco.Create(FConexao);
    try
      DAOEndereco.BuscarPorIdPessoa(AIdPessoa, Result.FEnderecos);
    finally
      DAOEndereco.Free;
    end;
  finally
    Q.Free;
  end;
end;

function TDAOPessoa.BuscarTodos: TObjectList<TPessoa>;
var
  Q: TFDQuery;
  Pessoa: TPessoa;
begin
  Result := TObjectList<TPessoa>.Create(True);
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := FConexao;
    Q.SQL.Text :=
      'SELECT p.idpessoa, nmprimeiro, nmsegundo, dsdocumento, dscep ' +
      'FROM pessoa p ' +
      'LEFT JOIN endereco e ON e.idpessoa = p.idpessoa ' +
      'AND e.idendereco = (SELECT MIN(idendereco) FROM endereco WHERE idpessoa = p.idpessoa)';

    Q.Open;

    while not Q.Eof do
    begin
      Pessoa := TPessoa.Create;
      Pessoa.IdPessoa := Q.FieldByName('idpessoa').AsLargeInt;
      Pessoa.Nome := Q.FieldByName('nmprimeiro').AsString;
      Pessoa.Sobrenome := Q.FieldByName('nmsegundo').AsString;
      Pessoa.Documento := Q.FieldByName('dsdocumento').AsString;

      if not Q.FieldByName('dscep').IsNull then
      begin
        var E := TEndereco.Create;
        E.CEP := Q.FieldByName('dscep').AsString;
        Pessoa.FEnderecos.Add(E);
      end;

      Result.Add(Pessoa);
      Q.Next;
    end;
  finally
    Q.Free;
  end;
end;

end.

