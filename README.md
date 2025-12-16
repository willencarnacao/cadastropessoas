## Cadastro de Pessoas - Delphi

Projeto desenvolvido em Delphi VCL utilizando arquitetura em camadas
(UI, RGN, DAO, VO, Service).

### Tecnologias
- Delphi 12+
- FireDAC
- PostgreSQL
- REST (ViaCEP)
- Threads

### Funcionalidades
- CRUD de Pessoas
- Inserção em lote (batch)
- Atualização paralela de endereços via ViaCEP
- Controle de concorrência com Thread Pool
- Validação CPF/CNPJ

### Observações Técnicas
- Cada thread possui sua própria conexão FireDAC
- O processamento é feito em background
- A UI não bloqueia durante operações longas
