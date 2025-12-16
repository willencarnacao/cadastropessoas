unit uRgnPessoa;

interface

uses
  uPessoa, uEndereco,
  dmCadastro,
  uDAOPessoa, uDAOEndereco,
  Data.DB, FireDAC.Comp.Client,
  System.Classes, System.SyncObjs, System.Generics.Collections;

type
  TOnProgress = procedure(Atual, Total: Integer) of object;

  TRgnPessoa = class
  public
    constructor Create;
    destructor Destroy; override;

    procedure CarregarPessoas;
    function GetDataSource: TDataSource;

    procedure Cadastrar(const Pessoa: TPessoa);
    procedure CadastrarLote(const Pessoas: TPessoaArray);
    procedure Atualizar(const Pessoa: TPessoa);
    procedure Excluir(const IdPessoa: Int64);

    function BuscarPorID(const AIdPessoa: Int64): TPessoa;
    function BuscarTodos: TObjectList<TPessoa>;

    procedure AtualizarEnderecosViaCep(const AOnProgress: TOnProgress);
    function EncontrarEnderecosRemovidos(
      const Antiga, Nova: TObjectList<TEndereco>
    ): TObjectList<TEndereco>;

  private
    FDmCadastro: TDmCadastro;
    FDAOPessoa: TDAOPessoa;
    FDAOEndereco: TDAOEndereco;

    function Conn: TFDConnection;
  end;

implementation

uses
  System.SysUtils,
  System.Generics.Defaults,
  uThreadAtualizaCEP;

const
  MAX_VIACEP_THREADS = 10;

{ === Infra === }

constructor TRgnPessoa.Create;
begin
  inherited Create;

  FDmCadastro := TDmCadastro.Create(nil);

  FDAOPessoa := TDAOPessoa.Create(
    FDmCadastro.Conexao,
    FDmCadastro.QryPessoa
  );

  FDAOEndereco := TDAOEndereco.Create(FDmCadastro.Conexao);
end;

destructor TRgnPessoa.Destroy;
begin
  FDAOEndereco.Free;
  FDAOPessoa.Free;
  FDmCadastro.Free;
  inherited;
end;

function TRgnPessoa.Conn: TFDConnection;
begin
  Result := FDmCadastro.Conexao;
end;

function TRgnPessoa.GetDataSource: TDataSource;
begin
  Result := FDmCadastro.DSPessoa;
end;

procedure TRgnPessoa.CarregarPessoas;
begin
  FDAOPessoa.CarregarDataSet;
end;

{ === CRUD Pessoa === }

procedure TRgnPessoa.Cadastrar(const Pessoa: TPessoa);
begin
  Conn.StartTransaction;
  try
    FDAOPessoa.Inserir(Pessoa);
    Conn.Commit;
  except
    Conn.Rollback;
    raise;
  end;
end;

procedure TRgnPessoa.CadastrarLote(const Pessoas: TPessoaArray);
begin
  Conn.StartTransaction;
  try
    FDAOPessoa.InserirLote(Pessoas);
    Conn.Commit;
  except
    Conn.Rollback;
    raise;
  end;
end;

procedure TRgnPessoa.Excluir(const IdPessoa: Int64);
begin
  Conn.StartTransaction;
  try
    FDAOPessoa.Excluir(IdPessoa);
    Conn.Commit;
  except
    Conn.Rollback;
    raise;
  end;
end;

procedure TRgnPessoa.Atualizar(const Pessoa: TPessoa);
var
  PessoaAntiga: TPessoa;
  NovoEndereco: TEndereco;
  EnderecosRemovidos: TObjectList<TEndereco>;
begin
  Conn.StartTransaction;
  PessoaAntiga := nil;

  try
    PessoaAntiga := FDAOPessoa.BuscarPorID(Pessoa.IdPessoa);
    if PessoaAntiga = nil then
      raise Exception.Create('Pessoa não encontrada para atualização.');

    FDAOPessoa.Atualizar(Pessoa);

    for NovoEndereco in Pessoa.FEnderecos do
    begin
      NovoEndereco.IdPessoa := Pessoa.IdPessoa;

      if NovoEndereco.IdEndereco = 0 then
        FDAOEndereco.Inserir(NovoEndereco)
      else
        FDAOEndereco.Atualizar(NovoEndereco);
    end;

    EnderecosRemovidos :=
      EncontrarEnderecosRemovidos(
        PessoaAntiga.FEnderecos,
        Pessoa.FEnderecos
      );
    try
      for var Endereco in EnderecosRemovidos do
        FDAOEndereco.Excluir(Endereco.IdEndereco);
    finally
      EnderecosRemovidos.Free;
    end;

    Conn.Commit;
  except
    Conn.Rollback;
    raise;
  end;

  PessoaAntiga.Free;
end;

{ === Consultas === }

function TRgnPessoa.BuscarPorID(const AIdPessoa: Int64): TPessoa;
begin
  Result := FDAOPessoa.BuscarPorID(AIdPessoa);
end;

function TRgnPessoa.BuscarTodos: TObjectList<TPessoa>;
begin
  Result := FDAOPessoa.BuscarTodos;
end;

{ === Utilidades === }

function TRgnPessoa.EncontrarEnderecosRemovidos(
  const Antiga, Nova: TObjectList<TEndereco>
): TObjectList<TEndereco>;
var
  HashSetNova: TDictionary<Int64, Boolean>;
begin
  Result := TObjectList<TEndereco>.Create(False);
  HashSetNova := TDictionary<Int64, Boolean>.Create;

  try
    for var EndNovo in Nova do
      if EndNovo.IdEndereco > 0 then
        HashSetNova.AddOrSetValue(EndNovo.IdEndereco, True);

    for var EndAntigo in Antiga do
      if not HashSetNova.ContainsKey(EndAntigo.IdEndereco) then
        Result.Add(EndAntigo);
  finally
    HashSetNova.Free;
  end;
end;

{ === Atualização ViaCEP === }

procedure TRgnPessoa.AtualizarEnderecosViaCep(const AOnProgress: TOnProgress);
var
  Pendentes: TEnderecoPendenteList;
  Semaphore: TSemaphore;
  Threads: TList<TThread>;
  I: Integer;
begin
  Pendentes := FDAOEndereco.BuscarEnderecosPendentes;

  Semaphore := TSemaphore.Create;
  Threads := TList<TThread>.Create;

  // Inicializa o semáforo com o número máximo de threads
  for I := 1 to MAX_VIACEP_THREADS do
    Semaphore.Release;

  try
    for var Pendente in Pendentes do
    begin
      Threads.Add(
        TThreadAtualizaCEP.Create(
          Semaphore,
          Pendente.IdEndereco,
          Pendente.CEP
        )
      );
    end;

    // Aguarda todas as threads finalizarem
    for var Th in Threads do
      Th.WaitFor;

  finally
    Pendentes.Free;
    Threads.Free;
    Semaphore.Free;
  end;
end;



end.

