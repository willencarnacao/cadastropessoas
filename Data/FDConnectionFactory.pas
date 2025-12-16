unit FDConnectionFactory;

interface

uses
  System.SysUtils, System.IniFiles,
  FireDAC.Comp.Client, FireDAC.Stan.Def, FireDAC.Phys.PG, FireDAC.DApt,
  FireDAC.Phys, FireDAC.Stan.Async;

function GetConnection: TFDConnection;

implementation

function GetConnection: TFDConnection;
var
  Ini: TIniFile;
  IniPath: string;
begin
  Result := TFDConnection.Create(nil);

  IniPath := ExtractFilePath(ParamStr(0)) + 'config.ini';

  if not FileExists(IniPath) then
  begin
    Result.Free;
    raise Exception.Create('Arquivo de configuração não encontrado: ' + IniPath);
  end;

  Ini := TIniFile.Create(IniPath);
  try
    Result.DriverName := 'PG';
    Result.Params.Add('VendorLib=' + ExtractFilePath(ParamStr(0)) + 'libpq.dll');
    Result.Params.Database := Ini.ReadString('Database', 'Database', 'delphibd');
    Result.Params.UserName := Ini.ReadString('Database', 'UserName', 'postgres');
    Result.Params.Password := Ini.ReadString('Database', 'Password', 'pg@2026!');
    Result.Params.Add('Server=' + Ini.ReadString('Database', 'Server', 'localhost'));
    Result.Params.Add('Port=' + Ini.ReadString('Database', 'Port', '5432'));

    Result.LoginPrompt := False;
    Result.ResourceOptions.SilentMode := True;
    try
      Result.Connected := True;
    except
      on E: Exception do
      begin
        Result.Free;
        raise Exception.Create('Erro ao conectar ao banco: ' + E.Message);
      end;
    end;
  finally
    Ini.Free;
  end;
end;

end.
