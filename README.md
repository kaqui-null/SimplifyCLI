# SimplifyCLI

Equipe: Emanuel Gomes

SimplifyCLI é um pequeno interpretador de comandos desenvolvido em Python e Lark. Ele oferece uma linguagem de comandos própria para simplificar operações complexas no Linux, incluindo buscas de arquivos, compactação e fluxos de trabalho com Git.

## Requisitos

- Linux
- Python 3.10 ou superior
- Git
- Lark (`lark`)
- Rich (`rich`) — formatação e exibição de informações no terminal.
- Utilitários Linux necessários dependendo dos comandos utilizados:
  - `find` e `grep` — operações com arquivos
  - `zip` e `unzip` — arquivos ZIP
  - `7z` — arquivos 7z
  - `tar` — arquivos TAR e TAR.GZ
  - `gzip` — compactação GZ

## Instalação

Clone o repositório e acesse seu diretório:

```bash
git clone <repository-url>
cd SimplifyCLI
```

Crie e ative um ambiente virtual:

```bash
python -m venv .venv
source .venv/bin/activate
```

Instale as dependências Python:

```bash
pip install -r requirements.txt
```

## Execução

Inicie o interpretador:

```bash
python main.py
```

Digite os comandos no prompt `/>`.

Para sair:

```text
exit
```

## Testes

[Guia de testes](testScript.md)

## Comandos

### Operações com arquivos

| Comando | Descrição | Exemplo |
|---|---|---|
| `find name` | Busca um arquivo pelo nome exato | `find name "main.py"` |
| `find type` | Busca arquivos que correspondam a um padrão | `find type "*.py"` |
| `grep` | Busca um texto dentro de um arquivo | `grep "hello world" file.txt` |
| `tree` | Exibe a estrutura de diretórios até uma profundidade limitada | `tree` |

### Compactação e extração

| Comando | Descrição | Exemplo |
|---|---|---|
| `zip` | Cria um arquivo compactado de acordo com sua extensão | `zip backup.zip ./src` |
| `unzip` | Extrai um arquivo compactado de acordo com sua extensão | `unzip backup.zip` |

Formatos de arquivo suportados:

| Extensão | Utilitário |
|---|---|
| `.zip` | zip / unzip |
| `.7z` | 7z |
| `.tar` | tar |
| `.tar.gz` / `.tgz` | tar |
| `.gz` | gzip |

Exemplos:

```text
zip backup.zip ./src
zip backup.7z ./src
zip backup.tar ./src
zip backup.tar.gz ./src

unzip backup.zip
unzip backup.7z
unzip backup.tar
unzip backup.tar.gz
```

Para arquivos `.gz`, a origem deve ser um arquivo individual, e não um diretório.

### Operações com Git

| Comando | Descrição | Exemplo |
|---|---|---|
| `git save` | Adiciona todas as alterações à área de preparação e cria um commit | `git save "Initial commit"` |
| `git switch` | Alterna para uma branch existente e atualiza seu conteúdo com a branch remota configurada | `git switch "develop"` |
| `git commit` | Abre o editor configurado para escrever uma mensagem de commit | `git commit` |
| `git configure` | Configura o nome de usuário e o e-mail local do Git | `git configure` |
| `git discard all` | Descarta alterações não commitadas e remove arquivos não rastreados | `git discard all` |

#### Configuração do Git

Execute:

```text
git configure
```

O interpretador solicitará:

```text
Git username: Your Name
Git email: your.email@example.com
```

Os valores serão aplicados ao repositório atual utilizando:

```bash
git config --local user.name
git config --local user.email
```

Essa operação não modifica a configuração global do Git.

#### Descartar alterações no Git

O comando `git discard all` executa:

```bash
git reset --hard HEAD
git clean -fd
```

**Aviso:** essa operação descarta permanentemente as alterações não commitadas em arquivos rastreados e remove arquivos e diretórios não rastreados. É necessário fornecer a frase exata de confirmação:

```text
DISCARD
```

Arquivos ignorados pelo Git não são removidos.

## Fluxo de execução

1. O usuário insere um comando na linguagem personalizada.
2. O Lark analisa a entrada de acordo com `grammar.lark`.
3. O interpretador traduz o comando analisado em argumentos de comandos Linux.
4. O executor exibe os comandos que serão executados.
5. O usuário confirma a operação.
6. O executor executa os comandos utilizando o módulo `subprocess` do Python.

## Estrutura do projeto

```text
SimplifyCLI/
├── main.py
├── grammar.lark
├── interpreter.py
├── executor.py
├── git_commands.py
├── requirements.txt
├── .gitignore
└── tests/
    ├── test_basic.sh
    └── test_git.sh
```

## Testes

Execute os testes das operações básicas:

```bash
bash tests/test_basic.sh
```

Execute os testes dos fluxos de trabalho com Git:

```bash
bash tests/test_git.sh
```

Os scripts de teste criam diretórios e repositórios temporários para validar os comandos. Os dados temporários são removidos após a execução bem-sucedida e preservados quando um teste falha.
