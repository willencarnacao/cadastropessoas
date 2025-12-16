unit uPessoa;

interface

uses
  uEndereco, System.Generics.Collections;

type
  TPessoa = class(TObject)
  public
    IdPessoa: Int64;
    Natureza: Integer; // flnatureza (int2)
    Documento: string; // dsdocumento
    Nome: string; // nmprimeiro
    Sobrenome: string; // nmsegundo
    DataRegistro: TDateTime; // dtregistro (date)
    
    FEnderecos: TObjectList<TEndereco>;
    constructor Create;
    destructor Destroy; override;
  end;

  TPessoaArray = TArray<TPessoa>;

implementation
{ TPessoa }

constructor TPessoa.Create;
begin
  FEnderecos := TObjectList<TEndereco>.Create;
end;

destructor TPessoa.Destroy;
begin
  FEnderecos.Free;
  inherited;
end;

end.
