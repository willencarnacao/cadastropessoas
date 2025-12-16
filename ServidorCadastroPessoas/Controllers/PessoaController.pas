unit PessoaController;

interface

procedure RegistrarRotas;

implementation

uses
  Horse,
  Horse.Jhonson,
  PessoaDTO,
  PessoaService,
  System.SysUtils;

procedure RegistrarRotas;
begin
  THorse.Post('/pessoas',
    procedure(Req: THorseRequest; Res: THorseResponse)
    var
      DTO: TPessoaDTO;
      Service: TPessoaService;
    begin
      DTO := Req.Body<TPessoaDTO>;
      Service := TPessoaService.Create;
      try
        Service.CriarPessoa(DTO);
        Res.Status(201).Send;
      finally
        DTO.Free;
        Service.Free;
      end;
    end
  );
end;

end.
