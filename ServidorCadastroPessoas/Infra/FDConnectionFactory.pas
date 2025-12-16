unit FDConnectionFactory;

interface

uses FireDAC.Comp.Client;

function GetConnection: TFDConnection;

implementation

uses
  System.SysUtils,
  FireDAC.Phys.FB,
  FireDAC.Stan.Def;

function GetConnection: TFDConnection;
begin
  Result := TFDConnection.Create(nil);
  Result.DriverName := 'FB';
  Result.Params.Database := 'C:\db\cadastro.fdb';
  Result.Params.UserName := 'sysdba';
  Result.Params.Password := 'masterkey';
  Result.Connected := True;
end;

end.
