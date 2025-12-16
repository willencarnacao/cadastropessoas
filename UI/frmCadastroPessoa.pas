unit frmCadastroPessoa;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.Grids,
  uPessoa, uRgnPessoa, DocumentoValidator, Vcl.ComCtrls,
  uEndereco, System.Generics.Collections, Data.DB, Vcl.DBGrids,
  dmCadastro;

type
  TfrmCadastroPessoa = class(TForm)
    pnlTop: TPanel;
    lblNome: TLabel;
    lblSobrenome: TLabel;
    lblDocumento: TLabel;
    edtNome: TEdit;
    edtSobrenome: TEdit;
    edtDocumento: TEdit;
    btnSalvar: TButton;
    btnInserirLote: TButton;
    btnExcluir: TButton;
    rgNatureza: TRadioGroup;
    btnNovo: TButton;
    edtIdPessoa: TEdit;
    lblIdPessoa: TLabel;
    grdPessoas: TDBGrid;
    dsPessoa: TDataSource;

    procedure FormCreate(Sender: TObject);
    procedure btnSalvarClick(Sender: TObject);
    procedure btnInserirLoteClick(Sender: TObject);
    procedure btnExcluirClick(Sender: TObject);
    procedure grdPessoasSelectCell(Sender: TObject; ACol, ARow: LongInt;
      var CanSelect: Boolean);
    procedure btnNovoClick(Sender: TObject);
    procedure dsPessoasDataChange(Sender: TObject; Field: TField);
    procedure FormDestroy(Sender: TObject);
    procedure dsPessoaDataChange(Sender: TObject; Field: TField);
  private
    FRgnPessoa: TRgnPessoa;
    FIdPessoaEmEdicao: Int64;
    DmCadastro: TDmCadastro;

    procedure ConfigurarGrid;
    procedure LimparCampos;
    procedure ValidarDocumento(const Pessoa: TPessoa);
    function GetNaturezaSelecionada: SmallInt;
    procedure CarregarPessoaSelecionada;
//    procedure grdPessoasSelectCell(Sender: TObject; ACol, ARow: Integer; var CanSelect: Boolean);
  end;
  
var
  oFrmCadastroPessoa: TfrmCadastroPessoa;

implementation

{$R *.dfm}

procedure TfrmCadastroPessoa.FormCreate(Sender: TObject);
begin
  FRgnPessoa := TRgnPessoa.Create;
  dsPessoa.DataSet := FRgnPessoa.GetDataSource.DataSet;
  grdPessoas.Options := grdPessoas.Options + [dgRowSelect];
  FRgnPessoa.CarregarPessoas;
  FIdPessoaEmEdicao := 0;

  ConfigurarGrid;
//  CarregarListaDePessoas;
end;

procedure TfrmCadastroPessoa.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FRgnPessoa);
end;

procedure TfrmCadastroPessoa.ConfigurarGrid;
begin
  grdPessoas.Columns.BeginUpdate;
  try
    grdPessoas.Columns.Clear;

    with grdPessoas.Columns.Add do
    begin
      FieldName := 'idpessoa';
      Title.Caption := 'ID';
      Width := 60;
    end;

    with grdPessoas.Columns.Add do
    begin
      FieldName := 'nmprimeiro';
      Title.Caption := 'Nome';
      Width := 180;
    end;

    with grdPessoas.Columns.Add do
    begin
      FieldName := 'nmsegundo';
      Title.Caption := 'Sobrenome';
      Width := 180;
    end;

    with grdPessoas.Columns.Add do
    begin
      FieldName := 'dsdocumento';
      Title.Caption := 'Documento';
      Width := 150;
    end;

    with grdPessoas.Columns.Add do
    begin
      FieldName := 'dtregistro';
      Title.Caption := 'Data Cadastro';
      Width := 110;
    end;

  finally
    grdPessoas.Columns.EndUpdate;
  end;
end;

procedure TfrmCadastroPessoa.dsPessoaDataChange(Sender: TObject; Field: TField);
begin
  if (Field = nil) and (not dsPessoa.DataSet.IsEmpty) then
    CarregarPessoaSelecionada;
end;

procedure TfrmCadastroPessoa.dsPessoasDataChange(Sender: TObject; Field: TField);
begin
  if Field = nil then
    CarregarPessoaSelecionada;
end;

procedure TfrmCadastroPessoa.CarregarPessoaSelecionada;
var
  DS: TDataSet;
begin
  DS := dsPessoa.DataSet;

  if not Assigned(DS) or DS.IsEmpty then
    Exit;

  FIdPessoaEmEdicao := DS.FieldByName('idpessoa').AsLargeInt;

  edtIdPessoa.Text := DS.FieldByName('idpessoa').AsString;
  edtNome.Text := DS.FieldByName('nmprimeiro').AsString;
  edtSobrenome.Text := DS.FieldByName('nmsegundo').AsString;
  edtDocumento.Text := DS.FieldByName('dsdocumento').AsString;

  rgNatureza.ItemIndex := DS.FieldByName('flnatureza').AsInteger - 1;
end;

procedure TfrmCadastroPessoa.LimparCampos;
begin
  FIdPessoaEmEdicao := 0;
  edtNome.Text := '';
  edtSobrenome.Text := '';
  edtDocumento.Text := '';
  rgNatureza.ItemIndex := 0;
end;

procedure TfrmCadastroPessoa.ValidarDocumento(const Pessoa: TPessoa);
begin
  if Pessoa.Natureza = 1 then
  begin
    if not CPFValido(Pessoa.Documento) then
      raise Exception.Create('CPF inválido');
  end
  else
  begin
    if not CNPJValido(Pessoa.Documento) then
      raise Exception.Create('CNPJ inválido');
  end;
end;

function TfrmCadastroPessoa.GetNaturezaSelecionada: SmallInt;
begin
  case rgNatureza.ItemIndex of
    0: Result := 1; // Pessoa Física
    1: Result := 2; // Pessoa Jurídica
  else
    Result := 1;
  end;
end;

procedure TfrmCadastroPessoa.grdPessoasSelectCell(Sender: TObject; ACol,
  ARow: LongInt; var CanSelect: Boolean);
var
  Pessoa: TPessoa;
begin
  if ARow = 0 then Exit;

  FIdPessoaEmEdicao := StrToIntDef(edtIdPessoa.Text, 0);//  StrToInt64(grdPessoas.Cells[0, ARow]);

  // BUSCA A PESSOA COMPLETA
  Pessoa := FRgnPessoa.BuscarPorID(FIdPessoaEmEdicao);

  if Assigned(Pessoa) then
  try
    edtIdPessoa.Text := IntToStr(Pessoa.IdPessoa);
    edtNome.Text := Pessoa.Nome;
    edtSobrenome.Text := Pessoa.Sobrenome;
    edtDocumento.Text := Pessoa.Documento;

    rgNatureza.ItemIndex := Pessoa.Natureza - 1;
  finally
    Pessoa.Free;
  end;
end;

procedure TfrmCadastroPessoa.btnSalvarClick(Sender: TObject);
var
  Pessoa: TPessoa;
  EnderecoPrincipal: TEndereco;
begin
  Pessoa := TPessoa.Create;
  try
    Pessoa.IdPessoa := FIdPessoaEmEdicao;
    Pessoa.Natureza := GetNaturezaSelecionada;
    Pessoa.Nome := edtNome.Text;
    Pessoa.Sobrenome := edtSobrenome.Text;
    Pessoa.Documento := edtDocumento.Text;
    Pessoa.DataRegistro := Now;

    ValidarDocumento(Pessoa);

    if Pessoa.IdPessoa = 0 then
      FRgnPessoa.Cadastrar(Pessoa)
    else
      FRgnPessoa.Atualizar(Pessoa);

    LimparCampos;
    FRgnPessoa.CarregarPessoas;
  finally
    Pessoa.Free;
  end;
end;

procedure TfrmCadastroPessoa.btnExcluirClick(Sender: TObject);
begin
  if FIdPessoaEmEdicao = 0 then
  begin
    ShowMessage('Selecione uma pessoa para excluir.');
    Exit;
  end;

  if MessageDlg('Tem certeza que deseja excluir a pessoa selecionada?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    FRgnPessoa.Excluir(FIdPessoaEmEdicao);
    LimparCampos;
    FRgnPessoa.CarregarPessoas;
  end;
end;

procedure TfrmCadastroPessoa.btnInserirLoteClick(Sender: TObject);
var
  Pessoas: TPessoaArray;
  I: Integer;
  Pessoa: TPessoa;
begin
  SetLength(Pessoas, 1000);

  try
    for I := 0 to High(Pessoas) do
    begin
      Pessoas[I] := TPessoa.Create;  // Criar cada instância
      Pessoas[I].Natureza := GetNaturezaSelecionada;
      Pessoas[I].Nome := 'Pessoa ' + I.ToString;
      Pessoas[I].Sobrenome := 'Lote';
      Pessoas[I].Documento := I.ToString;
      Pessoas[I].DataRegistro := Now;
    end;

    FRgnPessoa.CadastrarLote(Pessoas);

    ShowMessage('Lote inserido com sucesso!');
    FRgnPessoa.CarregarPessoas;
  finally
    for I := 0 to High(Pessoas) do
    begin
      if Assigned(Pessoas[I]) then
        Pessoas[I].Free;
    end;
  end;
end;

procedure TfrmCadastroPessoa.btnNovoClick(Sender: TObject);
begin
  LimparCampos;
  edtNome.SetFocus;
end;

end.
