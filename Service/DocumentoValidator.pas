unit DocumentoValidator;

interface

function CPFValido(const CPF: string): Boolean;
function CNPJValido(const CNPJ: string): Boolean;

implementation

function ApenasNumeros(const S: string): string;
var
  C: Char;
begin
  Result := '';
  for C in S do
    if C in ['0'..'9'] then
      Result := Result + C;
end;

function CPFValido(const CPF: string): Boolean;
var
  I, Soma, Resto: Integer;
  Num: string;
begin
  Num := ApenasNumeros(CPF);
  if Length(Num) <> 11 then Exit(False);

  Soma := 0;
  for I := 1 to 9 do
    Soma := Soma + (Ord(Num[I]) - 48) * (11 - I);

  Resto := (Soma * 10) mod 11;
  if Resto = 10 then Resto := 0;
  if Resto <> (Ord(Num[10]) - 48) then Exit(False);

  Soma := 0;
  for I := 1 to 10 do
    Soma := Soma + (Ord(Num[I]) - 48) * (12 - I);

  Resto := (Soma * 10) mod 11;
  if Resto = 10 then Resto := 0;

  Result := Resto = (Ord(Num[11]) - 48);
end;

function CNPJValido(const CNPJ: string): Boolean;
const
  Peso1: array[1..12] of Integer = (5,4,3,2,9,8,7,6,5,4,3,2);
  Peso2: array[1..13] of Integer = (6,5,4,3,2,9,8,7,6,5,4,3,2);
var
  I, Soma, Resto: Integer;
  Num: string;
begin
  Num := ApenasNumeros(CNPJ);
  if Length(Num) <> 14 then Exit(False);

  Soma := 0;
  for I := 1 to 12 do
    Soma := Soma + (Ord(Num[I]) - 48) * Peso1[I];

  Resto := Soma mod 11;
  if Resto < 2 then Resto := 0 else Resto := 11 - Resto;
  if Resto <> (Ord(Num[13]) - 48) then Exit(False);

  Soma := 0;
  for I := 1 to 13 do
    Soma := Soma + (Ord(Num[I]) - 48) * Peso2[I];

  Resto := Soma mod 11;
  if Resto < 2 then Resto := 0 else Resto := 11 - Resto;

  Result := Resto = (Ord(Num[14]) - 48);
end;

end.
