# SimplifyCLI

SimplifyCLI is a small command interpreter built with Python and Lark. It provides a custom command language for simplifying multi-step Linux operations, including file searches, compression, and Git workflows.

## Requirements

- Linux
- Python 3.10 or newer
- Git
- Lark (`lark`)
- Required Linux utilities depending on the commands used:
  - `find` and `grep` — file operations
  - `zip` and `unzip` — ZIP archives
  - `7z` — 7z archives
  - `tar` — TAR and TAR.GZ archives
  - `gzip` — GZ compression

## Installation

Clone the repository and enter its directory:

```bash
git clone <repository-url>
cd SimplifyCLI
```

Create and activate a virtual environment:

```bash
python -m venv .venv
source .venv/bin/activate
```

Install the Python dependencies:

```bash
pip install -r requirements.txt
```

## Running

Start the interpreter:

```bash
python main.py
```

Enter commands at the `/>` prompt.

To exit:

```text
exit
```

## Testing
[Testing Guide](testScript.md)

## Commands

### File operations

| Command | Description | Example |
|---|---|---|
| `find name` | Search for a file by exact name | `find name "main.py"` |
| `find type` | Search for files matching a pattern | `find type "*.py"` |
| `grep` | Search for text inside a file | `grep "hello world" file.txt` |
| `tree` | Display the directory structure up to a limited depth | `tree` |

### Compression and extraction

| Command | Description | Example |
|---|---|---|
| `zip` | Create an archive based on its extension | `zip backup.zip ./src` |
| `unzip` | Extract an archive based on its extension | `unzip backup.zip` |

Supported archive formats:

| Extension | Utility |
|---|---|
| `.zip` | zip / unzip |
| `.7z` | 7z |
| `.tar` | tar |
| `.tar.gz` / `.tgz` | tar |
| `.gz` | gzip |

Examples:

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

For `.gz`, the source must be an individual file rather than a directory.

### Git operations

| Command | Description | Example |
|---|---|---|
| `git save` | Stage all changes and create a commit | `git save "Initial commit"` |
| `git switch` | Switch to an existing branch and pull its upstream | `git switch "develop"` |
| `git commit` | Open the configured editor to write a commit message | `git commit` |
| `git configure` | Configure the local Git username and email | `git configure` |
| `git discard all` | Discard uncommitted changes and remove untracked files | `git discard all` |

#### Git configuration

Run:

```text
git configure
```

The interpreter asks for:

```text
Git username: Your Name
Git email: your.email@example.com
```

The values are applied to the current repository using:

```bash
git config --local user.name
git config --local user.email
```

This does not modify the global Git configuration.

#### Git discard

The `git discard all` command performs:

```bash
git reset --hard HEAD
git clean -fd
```

**Warning:** This operation permanently discards uncommitted tracked changes and removes untracked files and directories. It requires the exact confirmation phrase:

```text
DISCARD
```

Ignored files are not removed.

## Execution flow

1. The user enters a command in the custom language.
2. Lark parses the input according to `grammar.lark`.
3. The interpreter translates the parsed command into Linux command arguments.
4. The executor displays the commands that will run.
5. The user confirms the operation.
6. The executor runs the commands using Python's `subprocess` module.

## Project structure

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

## Tests

Run the basic operation tests:

```bash
bash tests/test_basic.sh
```

Run the Git workflow tests:

```bash
bash tests/test_git.sh
```

The test scripts create temporary directories and repositories to validate the commands. Temporary test data is removed after successful execution and preserved when a test fails.
