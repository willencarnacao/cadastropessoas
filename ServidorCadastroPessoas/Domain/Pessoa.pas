unit Pessoa;

interface

uses
  System.Generics.Collections, Endereco;

type
  TPessoa = class
  public
    Id: Int64;
    Nome: string;
    Sobrenome: string;
    Documento: string;
    Natureza: Integer;
    Enderecos: TObjectList<TEndereco>;

    constructor Create;
    destructor Destroy; override;
  end;

implementation

constructor TPessoa.Create;
begin
  Enderecos := TObjectList<TEndereco>.Create(True);
end;

destructor TPessoa.Destroy;
begin
  Enderecos.Free;
  inherited;
end;

end.
