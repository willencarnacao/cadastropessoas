unit ViaCepService;

interface

uses
  uEndereco;

function ConsultarCEP(const CEP: string): TEndereco;

implementation

uses
  System.Net.HttpClient, System.JSON;

function ConsultarCEP(const CEP: string): TEndereco;
var
  Http: THttpClient;
  Resp: string;
  JSON: TJSONObject;
begin
  Http := THttpClient.Create;
  try
    Resp := Http.Get('https://viacep.com.br/ws/' + CEP + '/json/').ContentAsString;
    JSON := TJSONObject.ParseJSONValue(Resp) as TJSONObject;
    try
      Result.UF := JSON.GetValue('uf').Value;
      Result.Cidade := JSON.GetValue('localidade').Value;
      Result.Bairro := JSON.GetValue('bairro').Value;
      Result.Logradouro := JSON.GetValue('logradouro').Value;
      Result.Complemento := JSON.GetValue('complemento').Value;
    finally
      JSON.Free;
    end;
  finally
    Http.Free;
  end;
end;

end.
