# SIMPLIFYCLI — ROTEIRO DE TESTES

Este documento apresenta os procedimentos para testar o SimplifyCLI, separando os testes automatizados, executados pelos scripts da pasta `tests/`, dos testes manuais realizados pelo terminal.

## 1. Testes automatizados

Execute os scripts a partir da raiz do projeto:

```bash
bash tests/test_basic.sh
bash tests/test_git.sh
```

### 1.1. `tests/test_basic.sh`

O script testa as operações básicas do SimplifyCLI:

- `find name`: procura um arquivo pelo nome.
- `find type`: procura arquivos que correspondem a um padrão.
- `grep`: procura um texto dentro de um arquivo.
- `tree`: exibe a estrutura de diretórios.
- `zip`: cria arquivos compactados.
- `unzip`: extrai arquivos compactados.

O script cria arquivos e diretórios temporários para os testes e remove esses arquivos quando termina com sucesso. Se ocorrer uma falha, preserva o diretório temporário para facilitar a investigação.

### 1.2. `tests/test_git.sh`

O script cria um repositório Git local e um repositório remoto bare temporário. Assim, é possível testar operações que dependem de branches e upstream sem utilizar um repositório real do usuário.

Testes realizados:

- `git configure`: informa nome e e-mail e verifica os valores com `git config --local`.
- `git save`: altera um arquivo, executa o comando e verifica a mensagem do commit.
- `git switch`: troca para a branch `main` e verifica a branch atual.
- `git discard all`: cria uma alteração e um arquivo não rastreado, executa o descarte e verifica se ambos foram removidos ou revertidos.

O teste de descarte deve enviar `y` como confirmação se o executor estiver usando a confirmação comum `[y/N]`.

---

## 2. Execução no GitHub Codespaces

O SimplifyCLI pode ser executado no GitHub Codespaces utilizando o ambiente Linux disponibilizado pela plataforma.

Não é necessário modificar o código-fonte do projeto. É necessário apenas preparar o ambiente com as dependências utilizadas pelo interpretador e pelos comandos nativos do Linux.

### 2.1. Criando o Codespace

1. Acesse o repositório do SimplifyCLI no GitHub.
2. Clique no botão **Code**.
3. Acesse a aba **Codespaces**.
4. Selecione **Create codespace on main** (ou a branch desejada).
5. Aguarde a inicialização do ambiente.

### 2.2. Instalando as dependências do sistema

Abra o terminal integrado do Codespaces e execute:

```bash
sudo apt update

sudo apt install -y \
    python3 \
    python3-venv \
    git \
    zip \
    unzip \
    p7zip-full
```

Os utilitários `find`, `grep`, `tar` e `gzip` normalmente já estão disponíveis no ambiente Linux.

### 2.3. Configurando o ambiente Python

Na raiz do projeto, execute:

```bash
python3 -m venv .venv

source .venv/bin/activate

pip install -r requirements.txt
```

O ambiente virtual `.venv` é utilizado pelos scripts de testes automatizados, que esperam encontrar o interpretador Python em `.venv/bin/python`.

### 2.4. Executando o SimplifyCLI

Para iniciar o interpretador:

```bash
python main.py
```

Após a inicialização, os comandos da DSL podem ser digitados diretamente no terminal do Codespaces.

### 2.5. Executando os testes automatizados

Com as dependências instaladas e a partir da raiz do projeto:

```bash
bash tests/test_basic.sh
```

Em seguida:

```bash
bash tests/test_git.sh
```

Os scripts criam seus próprios ambientes temporários de teste e verificam os resultados das operações.

**Observação:** o Codespaces utiliza um ambiente Linux isolado. Os arquivos criados durante os testes ficam dentro do ambiente de desenvolvimento, não diretamente no computador local.

---

## 3. Preparação para testes manuais

Na raiz do projeto, crie uma estrutura simples:

```bash
mkdir -p manual_test/src

echo "hello world" > manual_test/file.txt
echo "main file" > manual_test/src/main.py
echo "test file" > manual_test/src/test.py
```

Inicie o SimplifyCLI:

```bash
.venv/bin/python main.py
```

Os comandos DSL devem ser digitados dentro do programa, não diretamente no terminal do Linux.

---

## 4. Testes manuais — arquivos

### 4.1. Busca pelo nome

```text
find name "main.py"
```

Resultado esperado: encontrar `manual_test/src/main.py`, caso o programa esteja sendo executado a partir da raiz do projeto.

### 4.2. Busca por padrão

```text
find type "*.py"
```

Resultado esperado: listar os arquivos Python encontrados.

### 4.3. Busca por conteúdo

```text
grep "hello world" manual_test/file.txt
```

Resultado esperado: mostrar a linha que contém `hello world`.

### 4.4. Visualização de diretórios

```text
tree
```

Resultado esperado: mostrar a estrutura de diretórios até a profundidade definida pelo interpretador.

---

## 5. Testes manuais — compactação

### 5.1. Arquivo ZIP

Dentro do SimplifyCLI:

```text
zip manual_test.zip manual_test
```

Verifique no terminal do Linux:

```bash
unzip -l manual_test.zip
```

### 5.2. Arquivo 7z

Dentro do SimplifyCLI:

```text
zip manual_test.7z manual_test
```

Verifique:

```bash
7z l manual_test.7z
```

### 5.3. Arquivo TAR

Dentro do SimplifyCLI:

```text
zip manual_test.tar manual_test
```

Verifique:

```bash
tar -tf manual_test.tar
```

### 5.4. Arquivo TAR.GZ

Dentro do SimplifyCLI:

```text
zip manual_test.tar.gz manual_test
```

Verifique:

```bash
tar -tzf manual_test.tar.gz
```

### 5.5. Teste de extração

Teste a extração usando um diretório separado para cada formato, evitando misturar os arquivos.

Exemplo para ZIP:

```bash
mkdir -p extract_zip
```

Inicie o SimplifyCLI usando o caminho absoluto do projeto, ou volte à raiz antes de iniciá-lo.

Dentro do SimplifyCLI:

```text
unzip manual_test.zip
```

Repita o procedimento com os arquivos `.7z` e `.tar.gz`, utilizando diretórios de extração separados e ajustando o caminho dos arquivos conforme o diretório atual.

**Observação:** `.gz` normalmente representa a compressão de um arquivo individual. Para compactar diretórios, utilize `.tar.gz`.

---

## 6. Testes manuais — Git

Crie um repositório descartável:

```bash
mkdir manual_git_test
cd manual_git_test

git init -b main

git config user.name "Manual Tester"
git config user.email "test@example.com"

echo "initial content" > test.txt

git add .
git commit -m "Initial commit"
```

Para testar o SimplifyCLI dentro desse repositório, inicie o programa usando o caminho absoluto do arquivo `main.py` do projeto.

Exemplo:

```bash
/home/emanuel/Scripts/SimplifyCLI/.venv/bin/python \
/home/emanuel/Scripts/SimplifyCLI/main.py
```

Adapte o caminho ao local em que o projeto está instalado.

### 6.1. `git configure`

Dentro do SimplifyCLI:

```text
git configure
```

Informe um nome e um e-mail de teste.

Depois, no terminal do repositório, verifique:

```bash
git config --local user.name
git config --local user.email
```

Resultado esperado: os valores informados devem ser exibidos.

### 6.2. `git save`

Altere um arquivo:

```bash
echo "new content" >> test.txt
```

No SimplifyCLI:

```text
git save "Test commit"
```

Depois, no terminal:

```bash
git log -1 --oneline
git status
```

Resultado esperado: deve existir um novo commit com a mensagem `Test commit` e a árvore de trabalho deve estar limpa.

### 6.3. `git switch`

Para testar a troca de branch com pull, é necessário que a branch de destino exista e tenha um upstream configurado.

O script `tests/test_git.sh` já cria um remoto local e configura as branches para esse teste.

Para o teste manual, configure um remoto de teste ou utilize um repositório descartável que já tenha uma branch remota e upstream.

No SimplifyCLI:

```text
git switch "develop"
```

Depois, no terminal:

```bash
git branch --show-current
git status
```

Resultado esperado: a branch atual deve ser `develop` e o pull deve ser executado.

### 6.4. `git discard all`

Faça alterações no repositório descartável:

```bash
echo "modified content" >> test.txt
echo "temporary file" > temporary.txt
```

No SimplifyCLI:

```text
git discard all
```

Confirme com `y` quando solicitado.

Depois, no terminal:

```bash
git status
cat test.txt
ls
```

Resultado esperado:

- A alteração em `test.txt` deve ser revertida para o último commit.
- `temporary.txt` deve ser removido.
- `git status` deve indicar uma árvore de trabalho limpa.

**ATENÇÃO:** `git discard all` é destrutivo. Execute esse teste somente em um repositório descartável, pois alterações locais e arquivos não rastreados podem ser perdidos.

---

## 7. Testes de entradas inválidas

Execute também entradas que devem ser rejeitadas ou tratadas como erro:

```text
find invalid something
zip backup.rar ./src
git switch "-invalid"
unzip nonexistent.zip
```

Verifique se o programa apresenta uma mensagem de erro adequada e não executa uma operação incorreta.

Também teste argumentos com espaços:

```text
grep "hello world" manual_test/file.txt
git save "Mensagem com espaços"
```

---

## 8. Conferência de erros conhecidos

Se ocorrer um erro relacionado a `returnCode`, procure referências incorretas no executor:

```bash
grep -n "returnCode" executor.py
```

O atributo correto do resultado de `subprocess.run` é:

```python
result.returncode
```

A grafia é toda em letras minúsculas.

Se `git switch` apresentar erro dizendo que `str` não possui `startwith`, verifique se o código utiliza:

```python
branch.startswith("-")
```

O nome correto do método é `startswith()`, com `s` no final.

---

## 9. Limpeza

Depois de terminar os testes manuais, volte para fora dos diretórios de teste e remova apenas os diretórios e arquivos que foram criados para eles:

```bash
rm -rf manual_test manual_git_test

rm -f manual_test.zip \
      manual_test.7z \
      manual_test.tar \
      manual_test.tar.gz
```

Não execute esses comandos se tiver colocado arquivos próprios nesses diretórios ou se quiser preservar os resultados dos testes.

---

## 10. Resumo

### Testes automatizados

- `test_basic.sh`: busca, grep, tree, compactação e extração.
- `test_git.sh`: configuração, commit, troca de branch e descarte de alterações.

### Testes manuais

- Repetição das operações com entradas próprias.
- Inspeção dos arquivos compactados.
- Teste de configuração Git.
- Teste de branches com upstream.
- Teste de entradas inválidas.
- Verificação das mensagens e confirmações apresentadas pelo executor.

### Ambiente de execução

O SimplifyCLI pode ser executado localmente em Linux ou no GitHub Codespaces, desde que as dependências necessárias estejam instaladas e o ambiente virtual Python esteja configurado.
