unit PessoaDTO;

interface

uses
  System.Generics.Collections, EnderecoDTO;

type
  TPessoaDTO = class
  public
    Nome: string;
    Sobrenome: string;
    Documento: string;
    Natureza: Integer;
    Enderecos: TObjectList<TEnderecoDTO>;

    constructor Create;
    destructor Destroy; override;
  end;

implementation

constructor TPessoaDTO.Create;
begin
  Enderecos := TObjectList<TEnderecoDTO>.Create(True);
end;

destructor TPessoaDTO.Destroy;
begin
  Enderecos.Free;
  inherited;
end;

end.
