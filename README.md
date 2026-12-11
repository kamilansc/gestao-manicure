# BelaTHE

O BelaTHE é um aplicativo de gestão desenvolvido como trabalho final da disciplina de Programação para Dispositivos Móveis para solucionar as dificuldades de organização de rotina e controle financeiro enfrentadas por profissionais autônomas da área de estética. O objetivo da aplicação é centralizar agendamentos, atendimentos, deslocamentos e finanças em uma única ferramenta.

O projeto foi desenvolvido em Flutter e também utiliza outras tecnologias como: Firebase Authentication, Cloud Firestore e Google Maps Platform.

## Sumário

- [Estrutura de diretórios](#estrutura-de-diretórios)
- [Funcionalidades](#funcionalidades)
- [Arquitetura](#arquitetura)
- [Modelagem dos dados](#modelagem-dos-dados)
- [Regras implementadas](#regras-implementadas)
- [Tecnologias](#tecnologias)
- [Configuração do ambiente](#configuração-do-ambiente)
- [Execução](#execução)
- [Testes](#testes)
- [Limitações e divergências da documentação](#limitações-e-divergências-da-documentação)

## Estrutura de diretórios

```text
assets/
└── images/

lib/
├── controllers/
├── models/
├── services/
├── utils/
├── views/
└── widgets/

test/
└── controllers/
```

## Funcionalidades

### Autenticação

- Cadastro de conta com nome, e-mail e senha.
- Login com e-mail e senha.
- Login com conta Google.
- Recuperação da sessão ativa por meio do Firebase Authentication.
- Encerramento da sessão.

### Procedimentos

- Cadastro de descrição, preço e duração estimada em minutos.
- Validação de preço e duração maiores que zero.
- Impedimento de duas descrições ativas iguais para o mesmo usuário.
- Edição de procedimentos ativos.
- Desativação do procedimento, mantendo o cadastro histórico dos atendimentos.

### Agenda e atendimentos

- Cadastro de nome da cliente, endereço, data, horário e procedimentos.
- Seleção de endereço por busca do Google Places.
- Salvamento opcional das coordenadas geográficas do endereço.
- Cálculo automático da duração pela soma das durações dos procedimentos.
- Verificação de conflito de horário no mesmo dia.
- Calendário mensal com destaque nos dias que possuem atendimentos.
- Consulta dos atendimentos de uma data selecionada.
- Edição de atendimentos que não estejam concluídos.
- Exclusão de atendimentos agendados e concluídos.
- Confirmação de atendimento com marcação dos procedimentos realizados.
- Inclusão de procedimentos extras durante a confirmação.
- Alteração manual dos valores dos procedimentos realizados.
- Conclusão parcial com pelo menos um procedimento realizado.

### Localização

- Exibição da localização do atendimento em um mapa.
- Solicitação da localização atual da profissional.
- Linha direta entre a localização atual e o atendimento.
- Botão para abrir o destino no Google Maps externo.
- Alternância entre mapa normal e satélite.

### Despesas

- Cadastro de descrição, categoria, valor e data.
- Edição e exclusão de despesas.
- Validação de valor maior que zero.
- Impedimento de datas futuras.
- Visualização das despesas por mês.
- Calendário mensal com dias que possuem despesas.

### Painel financeiro

- Entradas de atendimentos concluídos no mês selecionado.
- Saídas correspondentes às despesas do mês selecionado.
- Lucro, margem de lucro e percentual das entradas consumido pelas despesas.
- Quantidade de atendimentos concluídos e despesas no período.

## Arquitetura

O projeto segue uma separação por responsabilidades:

```text
lib/
├── controllers/  # regras de aplicação e coordenação das operações
├── models/       # representações dos dados persistidos
├── services/     # integração com Firebase e localização
├── utils/        # validadores e formatadores
├── views/        # telas e fluxos de interação
├── widgets/      # componentes reutilizáveis
└── main.dart     # inicialização do Firebase e controle de sessão
```

As listas são consultadas por `Stream`, de modo que alterações no Cloud Firestore atualizem a interface em tempo real.

## Modelagem dos dados

### Coleção `atendimentos`

| Campo | Tipo implementado | Descrição |
|---|---|---|
| `id_usuario` | `String` | UID do usuário proprietário |
| `nome_cliente` | `String` | Nome da cliente |
| `endereco_cliente` | `String` | Endereço informado |
| `localizacao` | `GeoPoint?` | Coordenadas obtidas pelo Google Places |
| `data` | `Timestamp` | Data e horário do atendimento |
| `duracao_estimada` | `int` | Soma das durações em minutos |
| `status` | `String` | `agendado` ou `concluido` |
| `valor_recebido` | `double?` | Soma dos procedimentos realizados |
| `procedimentos` | `List<Map>` | Procedimentos vinculados ao registro |

Cada item da lista `procedimentos` contém:

| Campo | Tipo implementado | Descrição |
|---|---|---|
| `id_procedimento` | `String` | Identificador do procedimento |
| `descricao` | `String` | Nome apresentado no atendimento |
| `valor_aplicado` | `double` | Valor utilizado no atendimento |

Os procedimentos não são armazenados em uma coleção associativa separada. Eles são registrados como um array dentro do próprio documento de atendimento. Ao confirmar, o atendimento mantém somente os procedimentos marcados como realizados.

### Coleção `procedimentos`

| Campo | Tipo | Descrição |
|---|---|---|
| `id_usuario` | `String` | UID do usuário proprietário |
| `descricao` | `String` | Nome do procedimento |
| `preco` | `double` | Preço padrão |
| `ativo` | `bool` | Indica se está disponível para novos agendamentos |
| `duracao_estimada` | `int` | Duração em minutos |
| `criado_em` | `Timestamp` | Data de criação |

### Coleção `despesas`

| Campo | Tipo | Descrição |
|---|---|---|
| `id_usuario` | `String` | UID do usuário proprietário |
| `descricao` | `String` | Descrição da despesa |
| `categoria` | `String` | Categoria informada pela profissional |
| `valor` | `double` | Valor da despesa |
| `data` | `Timestamp` | Data da despesa |

## Regras implementadas

| Regras de agendamento |
|---|
| Nome da cliente, endereço, data, horário e pelo menos um procedimento são obrigatórios. |
| A duração total é calculada somando a duração dos procedimentos selecionados. |
| O sistema impede horários que se sobreponham no mesmo dia. |
| A verificação considera os atendimentos existentes do dia, independentemente do status armazenado. |
| Um atendimento cujo horário já passou é criado ou atualizado com status `concluido`. |
| Atendimentos concluídos não podem ser editados pela interface. |
| Concluídos podem ser excluídos pela interface. |
| Os procedimentos vinculados são armazenados com os valores vigentes no momento do agendamento. |

| Regras de procedimentos |
|---|
| Preço deve ser maior que zero. |
| Duração estimada deve ser maior que zero. |
| Procedimentos ativos não podem ter descrição duplicada para o mesmo usuário. |
| Desativar não exclui o procedimento fisicamente nem os registros históricos que o referenciam. |

| Regras de confirmação |
|---|
| Pelo menos um procedimento precisa estar marcado como realizado. |
| Procedimentos desmarcados são removidos da lista final do atendimento. |
| Cada procedimento realizado precisa ter um valor maior que zero. |
| O valor recebido é a soma dos valores dos procedimentos realizados. |
| O status passa de `agendado` para `concluido`. |

| Regras de despesas e finanças |
|---|
| Descrição, categoria e valor são obrigatórios. |
| O valor precisa ser maior que zero. |
| A data não pode ser futura. |
| Implementação atual permite cadastrar ou editar despesas de meses anteriores. |
| As entradas e despesas são consideradas pelo mês selecionado no painel financeiro. |
| A receita utiliza o `valor_recebido` do atendimento concluído. |
| Quando um registro concluído antigo não possui `valor_recebido`, o painel usa o valor previsto dos procedimentos. |

## Tecnologias

| Tecnologia | Uso no projeto |
|---|---|
| Flutter e Dart | Desenvolvimento da interface e das regras de aplicação |
| Firebase Authentication | Autenticação por e-mail/senha e Google |
| Cloud Firestore | Persistência em tempo real |
| Google Sign-In | Login com conta Google |
| Google Places SDK | Busca de endereços e coordenadas |
| Google Maps Flutter | Exibição de mapa e marcadores |
| Geolocator | Solicitação pontual da localização atual |
| url_launcher | Abertura do Google Maps externo |
| currency_text_input_formatter | Formatação monetária no cadastro |
| lucide_icons_flutter | Ícones da interface |

## Configuração do ambiente

### Pré-requisitos

- Flutter SDK compatível com Dart `^3.13.0`.
- Android Studio ou VS Code com extensão Flutter.
- Projeto configurado no Firebase.
- Chave de API do Google Maps/Places habilitada no Google Cloud.
- Emulador ou aparelho Android.

### Configuração do Firebase

Mantenha os arquivos:

- `android/app/google-services.json`
- `lib/firebase_options.dart`

Habilite no Console do Firebase:

1. Authentication com provedor E-mail/Senha.
2. Authentication com provedor Google.
3. Cloud Firestore.

Para Android, registre o SHA-1/SHA-256 necessários ao login Google no projeto Firebase.

### Configuração da chave do Google

Crie `env.json` na raiz do pacote Flutter a partir do modelo:

```bash
copy env.example.json env.json
```

Edite `env.json`:

```json
{
  "GOOGLE_API_KEY": "SUA_CHAVE_DO_GOOGLE"
}
```

`env.json` é usado tanto pelo Gradle Android quanto pela execução Dart. Restrinja a chave por plataforma, pacote Android e pelas APIs necessárias. Não publique chaves reais em repositórios públicos.

## Execução

Na raiz do projeto:

```bash
cd gestao_manicure
flutter pub get
flutter run --dart-define-from-file=env.json
```

Para gerar uma análise estática:

```bash
flutter analyze
```

Para gerar um APK Android:

```bash
flutter build apk --dart-define-from-file=env.json
```

## Testes

Execute os testes automatizados disponíveis:

```bash
flutter test
```

O projeto atualmente possui testes para o período e validação de despesas, incluindo a gravação de datas anteriores e a rejeição de datas futuras.

## Conclusão

O desenvolvimento do BelaTHE permitiu aplicar os conhecimentos adquiridos na disciplina em uma proposta que soluciona um problema real na rotina de profissionais da beleza. Durante o projeto, a equipe teve a oportunidade de trabalhar com Flutter, banco de dados em nuvem, autenticação e APIs externas, além de desenvolver a colaboração e a resolução de problemas. Os desafios encontrados contribuíram para compreender melhor como as diferentes partes de uma aplicação móvel se conectam para realizar suas funcionalidades.

## Integrantes

- Ariele de Macêdo Silva
- Kamila Rocha do Nascimento
- Mylena Duarte da Silva
- Vitória Barbosa de Freitas