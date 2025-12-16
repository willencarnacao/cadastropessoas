unit dmCadastro;

interface

uses
  System.SysUtils, System.Classes, Data.DB,
  FireDAC.Comp.DataSet, FireDAC.Comp.Client,
  // Sua Factory
  FDConnectionFactory, FireDAC.Stan.Intf, FireDAC.Stan.Option,
  FireDAC.Stan.Param, FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf,
  FireDAC.DApt.Intf, FireDAC.Stan.Async, FireDAC.DApt, FireDAC.UI.Intf,
  FireDAC.Stan.Def, FireDAC.Stan.Pool, FireDAC.Phys, FireDAC.VCLUI.Wait;

type
  TDmCadastro = class(TDataModule)
    FDQryPessoa: TFDQuery;
    DSPessoa: TDataSource;
    FDTransacao: TFDTransaction;
    procedure DataModuleCreate(Sender: TObject);
    procedure DataModuleDestroy(Sender: TObject);
  private
    { Private declarations }
    FConexao: TFDConnection;
  public
    property Conexao: TFDConnection read FConexao;
    property QryPessoa: TFDQuery read FDQryPessoa;
  end;

implementation

{$R *.dfm}

procedure TDmCadastro.DataModuleCreate(Sender: TObject);
begin
  FConexao := GetConnection;

  FDQryPessoa.Connection := FConexao;
  FDQryPessoa.FetchOptions.Mode := fmOnDemand;
  FDQryPessoa.FetchOptions.RowsetSize := 100;
  FDQryPessoa.FetchOptions.Items := [fiBlobs, fiDetails];
  FDQryPessoa.SQL.Text :=
    'SELECT idpessoa, flnatureza, dsdocumento, nmprimeiro, nmsegundo, dtregistro ' +
    'FROM pessoa ORDER BY idpessoa';

  FDTransacao.Connection := FConexao;
end;

procedure TDmCadastro.DataModuleDestroy(Sender: TObject);
begin
  if Assigned(FDQryPessoa) and FDQryPessoa.Active then
    FDQryPessoa.Close;

  if Assigned(FConexao) then
  begin
    FConexao.Connected := False;
    FConexao.Free;
    FConexao := nil;
  end;
end;

end.
