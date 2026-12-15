# Decisões, regras assumidas e limitações

O enunciado deixa várias regras em aberto e pede para documentar o que foi assumido. Este documento reúne essas escolhas e o motivo de cada uma.

## 1. Regras de negócio assumidas

1. **Ordem dos registros:** entrada → (pausa → retorno)\* → saída. Fora dessa ordem, a API recusa (`invalid_sequence`).
2. **Horário do servidor:** o horário de cada registro vem do relógio do servidor, nunca do aparelho. O app não consegue "adiantar" ou "atrasar" um ponto.
3. **UTC mais fuso:** cada registro guarda o instante em UTC e o fuso IANA de onde foi feito (ex.: `America/Sao_Paulo`, `Europe/Lisbon`). A tela mostra o horário no fuso em que o registro foi feito.
4. **Fuso vem do aparelho:** o app envia o fuso do aparelho em cada registro. Se o aparelho não informar, usa o fuso padrão do usuário. Por isso uma viagem aparece como "Lisbon → São Paulo" na mesma jornada.
5. **Jornada que passa da meia-noite** pertence ao dia da entrada.
6. **Horas trabalhadas em UTC:** o total é calculado sobre instantes UTC, então mudança de fuso e horário de verão não distorcem a soma.
7. **Registro não é editado nem apagado.** Correção é um pedido de ajuste com justificativa, decidido pelo gestor. O registro original continua no banco.
8. **Ajuste aprovado** cria um novo registro (origem "Ajuste") e marca o anterior como substituído. A jornada é recalculada. O novo conjunto de registros precisa continuar em ordem válida e sem horário futuro; senão o pedido é recusado já na criação.
9. **Ninguém aprova o próprio pedido.** Quem decide é sempre o gestor direto de quem pediu. O pedido de um gestor vai para o gestor dele; quem não tem gestor não consegue pedir ajuste (`no_approver`).
10. **Um pedido aberto por registro.** Para o mesmo registro (ou o mesmo tipo de registro esquecido na mesma jornada) só pode existir um pedido pendente.
11. **Sem cadastro público.** Os usuários de teste são criados ao iniciar a API em modo de demonstração.
12. **Sem GPS.** A localização não é coletada, por privacidade (LGPD e GDPR). Só o fuso é registrado.

### Jornada longa ou saída esquecida

O enunciado não define o que fazer com uma jornada muito longa; ele só cita as viagens entre países. Duas situações opostas se parecem de fora: a pessoa esqueceu a saída, ou está viajando de verdade. O sistema não decide sozinho:

- Depois de **16 horas** abertas, o app bloqueia as ações e pergunta se a pessoa **continua trabalhando** ou **esqueceu a saída**.
- **Continua trabalhando:** a jornada segue aberta, sem limite, e fica sinalizada ("Jornada longa") para o gestor ver na tela Equipe. A pergunta volta depois de mais 16 horas.
- **Esqueceu:** a jornada vira **incompleta**, não entra no total de horas e libera uma nova entrada. A saída que faltou é corrigida por pedido de ajuste ("registro esquecido").
- **O sistema nunca encerra uma jornada sozinho.** Inventar uma saída falsearia o registro.

O limite de 16 horas é uma constante (`Shift.LongShiftLimit`) fácil de mudar.

## 2. Simultaneidade

Clique duplo, duas abas ou dois aparelhos não geram registros duplicados:

- A jornada tem um número de versão que muda a cada ação; duas ações lidas da mesma versão não gravam as duas (`concurrent_update`).
- O banco tem um índice único que impede duas jornadas abertas para a mesma pessoa.
- No app, o botão fica travado enquanto a ação está em andamento.

## 3. Segurança

- Todo endpoint exige login, exceto `POST /auth/login`. O id do usuário vem **do token**, nunca do pedido: ninguém consegue ver ou registrar ponto de outra pessoa.
- Endpoints de gestor usam `Authorize(Roles = "Manager")`. Decidir pedido de quem não é da própria equipe retorna 403.
- Jornada de outra pessoa é tratada como inexistente (404) ao pedir ajuste.
- Login recusado não diz se o e-mail existe.
- O login aceita 10 tentativas por minuto por IP; o logout encerra o token no servidor.
- Um ajuste não pode invadir outra jornada da mesma pessoa, e há um só pedido pendente por registro, garantido pelo banco.
- O token não aparece em log.
- A chave do JWT não está no repositório: em desenvolvimento é gerada a cada execução; fora dele é obrigatória por configuração.
- A senha dos usuários de teste e a chave do `docker-compose.yml` são **valores de demonstração**, nomeados como tais no próprio arquivo.

## 4. Limitações conhecidas

- **Token na web:** o `flutter_secure_storage` na web usa o armazenamento do navegador, menos protegido que o Keychain/Keystore do mobile. Em produção, o ideal seria cookie `HttpOnly` emitido pela API.
- **Sem uso offline:** sem internet o ponto não é registrado, e isso é avisado na tela. Fila offline foi considerada e deixada de fora por enquanto.
- **Sem notificação:** quem pede um ajuste só vê a decisão ao abrir a aba Ajustes. Para avisar na hora, o caminho é o Firebase Cloud Messaging: criar o projeto no Firebase, registrar o aparelho no app e fazer a API enviar a mensagem quando o gestor aprovar ou recusar.
- **Equipe direta:** a aba Equipe mostra apenas quem tem a pessoa como gestor direto, não os subordinados dos subordinados.
- **Páginas de ajustes:** a API pagina as listas, mas o app mostra só a primeira página (200 itens).
- **Logout:** encerra apenas o token daquele aparelho; não há como encerrar todos os tokens de uma pessoa de uma vez.
- **Meta de 40 h:** o "Meta de referência: 40h" do card da semana é só uma referência visual; não é regra de negócio.
- **Fora do escopo da versão 1:** perfil de RH, relatórios exportados, feriados por país, banco de horas e jornadas parciais.
- **Mobile:** o app foi testado no navegador (larguras de celular e desktop), por testes automatizados e em dois emuladores Android diferentes, para ver se a tela se adapta a proporções diferentes. Não foi testado em iOS nem em aparelho físico.
- **Endereço da API no Docker:** o app web é compilado apontando para `http://localhost:5011`; funciona quando o navegador está na mesma máquina do Docker. Para outro endereço, mude o `API_URL` em `docker-compose.yml`.

## 5. Testes

- **API (xUnit, SQLite em memória):** regras de ordem, jornada longa, simultaneidade, índice único, fuso, login e ajustes (aprovação, recusa, autorização, duplicidade, validações).
- **App (flutter_test e mocktail):** modelos, parsing dos services, ViewModels (estado, erros, travas) e telas (mobile e desktop, snackbars e diálogos).

Veja o README para os comandos.
