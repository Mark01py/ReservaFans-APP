# API do ReservaFans

## Endereço

- Produção: `https://reservafans-api-production.up.railway.app/api`
- Verificação de disponibilidade: `GET /api/health`

As rotas abaixo são definidas no backend Node.js/Express. Salvo indicação em contrário, os endpoints funcionais exigem autenticação por token Bearer.

## Autenticação

| Método | Endpoint | Acesso | Finalidade |
|---|---|---|---|
| POST | `/auth/registrar` | Público | Registrar usuário |
| POST | `/auth/login` | Público | Autenticar e obter token |
| GET | `/auth/perfil` | Autenticado | Consultar perfil da sessão |

Nas requisições protegidas, enviar o cabeçalho:

```http
Authorization: Bearer TOKEN
```

## Categorias

| Método | Endpoint | Acesso | Finalidade |
|---|---|---|---|
| GET | `/categorias` | Autenticado | Listar categorias |
| POST | `/categorias` | Administrador | Cadastrar categoria |

## Recursos

| Método | Endpoint | Acesso | Finalidade |
|---|---|---|---|
| GET | `/recursos` | Autenticado | Listar recursos |
| GET | `/recursos/:id` | Autenticado | Consultar um recurso |
| GET | `/recursos/:id/disponibilidade` | Autenticado | Consultar disponibilidade no intervalo |
| POST | `/recursos` | Administrador | Cadastrar recurso |
| PUT | `/recursos/:id` | Administrador | Atualizar recurso |
| DELETE | `/recursos/:id` | Administrador | Remover recurso |

O cadastro e a atualização de recursos aceitam formulário multipart com a imagem no campo `foto`, conforme o middleware de upload do backend.

## Reservas

| Método | Endpoint | Acesso | Finalidade |
|---|---|---|---|
| POST | `/reservas` | Autenticado | Criar reserva |
| POST | `/reservas/periodo` | Autenticado | Criar reservas para um período |
| GET | `/reservas/minhas` | Autenticado | Consultar reservas do usuário |
| PATCH | `/reservas/:id/cancelar` | Autenticado | Cancelar reserva própria, conforme regras da API |
| GET | `/reservas` | Administrador | Listar todas as reservas |
| PATCH | `/reservas/:id/marcar-em-uso` | Administrador | Registrar retirada/início de uso |
| PATCH | `/reservas/:id/devolucao` | Administrador | Registrar devolução |

## Relatórios

| Método | Endpoint | Acesso | Finalidade |
|---|---|---|---|
| GET | `/relatorios/resumo` | Administrador | Consultar indicadores gerais |
| GET | `/relatorios/mais-solicitados` | Administrador | Consultar recursos mais solicitados |

## Observações

- Os níveis de acesso são aplicados pelos middlewares de autenticação e autorização do backend.
- Os parâmetros específicos de cada operação devem ser conferidos nos controladores correspondentes em `src/controllers/`.
- Esta documentação resume os caminhos e métodos registrados nos arquivos de rotas do backend; não substitui a validação das respostas reais da API.
