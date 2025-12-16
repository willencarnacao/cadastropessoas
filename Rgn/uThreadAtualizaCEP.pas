unit uThreadAtualizaCEP;

interface

uses
  System.Classes, System.SyncObjs, uDAOEndereco, uEndereco;

type
  // Adiciona um tipo para o procedimento de log/progresso
  TLogProcedure = reference to procedure(const AIdEndereco: Int64; const AMSG: string);

  TThreadAtualizaCEP = class(TThread)
  private
    FIdEndereco: Int64;
    FCEP: string;
    FSemaphore: TSemaphore;
    FLogCallback: TLogProcedure;

    // Objeto de sincronização para garantir que apenas uma thread acesse o log.
    // Embora o TThread.Queue seja melhor para VCL, Critical Section é necessário se o log for compartilhado.
    // Vamos usar TThread.Queue na RGN, mas manter TCriticalSection para boa prática se houver acesso direto.
    class var FCriticalSectionLog: TCriticalSection;

    // Método que você tentou declarar, mas estava incompleto no print
    procedure LogError(const AMSG: string);

  protected
    procedure Execute; override;
  public
    // Construtor: recebe o semáforo para controle de concorrência.
    constructor Create(ASemaphore: TSemaphore; const AIdEndereco: Int64; const ACEP: string);
    class constructor Create;
    class destructor Destroy;
  end;

implementation

uses
  System.SysUtils,
  FDConnectionFactory,
  IdHTTP,
  Data.DB, // Necessário para TFDQuery e TParam (se não estiver nos uses do DAO)
  System.JSON,
  Winapi.Windows, FireDAC.Comp.Client;

class constructor TThreadAtualizaCEP.Create;
begin
  // Cria a seção crítica para proteger o acesso ao log, se for necessário.
  // Usaremos TThread.Queue (sincronização VCL) na RGN, mas é bom ter aqui.
  FCriticalSectionLog := TCriticalSection.Create;
end;

class destructor TThreadAtualizaCEP.Destroy;
begin
  FCriticalSectionLog.Free;
end;

constructor TThreadAtualizaCEP.Create(ASemaphore: TSemaphore; const AIdEndereco: Int64; const ACEP: string);
begin
  inherited Create(True); // Suspensa
  FSemaphore := ASemaphore;
  FIdEndereco := AIdEndereco;
  FCEP := ACEP;
  FreeOnTerminate := True;

  // Inicia a execução da thread
  Start;
end;

procedure TThreadAtualizaCEP.LogError(const AMSG: string);
begin
  // Pode ser implementado para logar o erro em um arquivo ou BD.
  // Neste exemplo, apenas usamos o System.Error para reportar no Debug.
  OutputDebugString(PChar(Format('ERRO CEP ID %d: %s', [FIdEndereco, AMSG])));
end;

procedure TThreadAtualizaCEP.Execute;
var
  oHTTP: TIdHTTP;
  JSONString: string;
  JSONValue: TJSONObject;
  Endereco: TEndereco;
  oDAOEndereco: TDAOEndereco;
  oConexao: TFDConnection;
begin
  inherited;

  // O PRIMEIRO TRY GARANTE QUE O FINALLY SEMPRE SERÁ EXECUTADO
  try // <<-- NOVO TRY AQUI
    // Sinaliza que esta thread está usando o recurso (Decrementa)
    FSemaphore.Acquire;

    oHTTP := TIdHTTP.Create(nil);
    oConexao := GetConnection;
    oDAOEndereco := TDAOEndereco.Create(oConexao);

    // O SEGUNDO TRY (INTERNAL) PARA LIDAR COM OS ERROS DA CONSULTA
    try
      // 1. Consulta ViaCEP
      JSONString := oHTTP.Get(Format('https://viacep.com.br/ws/%s/json/', [FCEP]));

      // 2. Processa JSON
      JSONValue := TJSONObject.ParseJSONValue(JSONString) as TJSONObject;
      try
        if (JSONValue.GetValue<Boolean>('erro', False)) then
          Exit;

        // 3. Mapeia dados
        Endereco := TEndereco.Create;
        Endereco.IdEndereco := FIdEndereco;
        Endereco.CEP := FCEP;

        // Mapeamento
        Endereco.UF := JSONValue.GetValue<string>('uf');
        Endereco.Cidade := JSONValue.GetValue<string>('localidade');
        Endereco.Bairro := JSONValue.GetValue<string>('bairro');
        Endereco.Logradouro := JSONValue.GetValue<string>('logradouro');
        Endereco.Complemento := JSONValue.GetValue<string>('complemento');

        // 4. Atualiza no Banco de Dados
        oConexao.StartTransaction;
        try
          oDAOEndereco.UpdateIntegracao(Endereco);
          oConexao.Commit;
        except
          oConexao.Rollback;
          LogError(Format('Falha ao gravar CEP %s no BD: %s', [FCEP, Exception(ExceptObject).Message]));
        end; // Fim do try da Transação

      finally
        JSONValue.Free;
        Endereco.Free;
      end; // Fim do try do JSON

    except
      on E: Exception do
      begin
        LogError(Format('Falha na requisição ViaCEP para %s: %s', [FCEP, E.Message]));
      end;
    end; // Fim do try da Consulta/Processamento (Internal)

  finally // <<-- ESTE FINALLLY PERTENCE AO TRY NA LINHA 96 (NOVO)
    // Libera recursos criados
    oDAOEndereco.Free;
    oConexao.Free;
    oHTTP.Free;

    // Libera o semáforo
    FSemaphore.Release;
  end; // <<-- FIM DO TRY/FINALLY PRINCIPAL
end;

end.
