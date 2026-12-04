# Testes do ReservaFans

## Objetivo

Documentar os testes automatizados do aplicativo Flutter, distinguindo testes unitários de regras de negócio e teste de integração do fluxo de autenticação.

## Ambiente

- Flutter e Dart instalados.
- Dependências instaladas com `flutter pub get`.
- Para o teste de integração: dispositivo Android ou emulador conectado.
- Conexão com a API de produção do ReservaFans.
- Conta de avaliação válida, fornecida separadamente ao avaliador.

## Testes unitários

Arquivo: `test/app_test.dart`

### Regra 1 – Quantidade de recursos

A validação impede quantidades negativas ou valores que não sejam números inteiros e permite o valor zero.

| Cenário | Entrada | Resultado esperado |
|---|---|---|
| Válido | `3` | Aceitar |
| Limite | `0` | Aceitar |
| Inválido | `-1` e `x` | Rejeitar |

### Regra 2 – Horário permitido para reservas

A reserva deve respeitar o período de aula definido pelo sistema, das 18h50 às 22h25, incluindo os dois horários-limite.

| Cenário | Entrada | Resultado esperado |
|---|---|---|
| Válido | 20h00 | Aceitar |
| Limite | 18h50 e 22h25 | Aceitar |
| Inválido | 18h49, 22h26 e horário não informado | Rejeitar |

### Execução

Na raiz do projeto, executar:

```bash
flutter test test/app_test.dart
```

Para executar todos os testes unitários:

```bash
flutter test
```

## Teste de integração

Arquivo: `integration_test/login_flow_test.dart`

O teste abre o aplicativo, preenche as credenciais de uma conta de avaliação, realiza a autenticação na API e verifica se o estado autenticado e a área do usuário são apresentados.

As credenciais são fornecidas no momento da execução por variáveis `--dart-define`. Elas não devem ser inseridas no código-fonte ou commitadas no repositório.

Exemplo para Android:

```bash
flutter test integration_test/login_flow_test.dart -d ID_DO_DISPOSITIVO --dart-define=RESERVAFANS_TEST_EMAIL=EMAIL_DA_CONTA_DE_TESTE --dart-define=RESERVAFANS_TEST_PASSWORD=SENHA_DA_CONTA_DE_TESTE
```

O teste depende da disponibilidade da API e de uma conta de avaliação ativa. Sem as duas variáveis, o teste é ignorado intencionalmente, sem tentar autenticar com credenciais fictícias.

## Critérios de aprovação

- Os testes unitários devem terminar sem falhas.
- Os cenários válidos e de limite devem ser aceitos pelas validações.
- Os cenários inválidos devem ser rejeitados.
- O teste de integração deve autenticar na API e localizar a área autenticada do aplicativo.
- Falhas de conexão, credenciais inválidas ou indisponibilidade da API devem ser registradas como falha de execução, e não como aprovação.

## Registro dos resultados

Preencher após executar os comandos no ambiente de avaliação:

| Verificação | Resultado | Evidência |
|---|---|---|
| `flutter analyze` | A preencher | Saída do terminal |
| `flutter test` | A preencher | Saída do terminal |
| Teste de integração Android | A preencher | Saída do terminal/captura de tela |

Não registrar como aprovado um teste que não tenha sido efetivamente executado.
