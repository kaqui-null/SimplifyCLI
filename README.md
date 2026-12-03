# Simple Linux CLI

A simplified Linux command interpreter built with Python and Lark. It translates custom commands into existing Linux utilities, displaying the generated commands and requesting confirmation before execution.

## Requirements

### To run the script

- Python 3.10+
- [Lark](https://pypi.org/project/lark/)

Install dependencies:

```bash
pip install -r requirements.txt
```

### Linux commands

Install the utilities required by the commands you intend to use:

| Utility | Used for |
|---|---|
| `find` | File searching and directory structure |
| `grep` | Searching text inside files |
| `zip` / `unzip` | ZIP compression and extraction |
| `7z` | 7Z compression and extraction |
| `tar` | TAR and TAR.GZ compression and extraction |
| `gzip` | GZIP compression and extraction |
| `git` | Git operations |

Some utilities may already be installed on your system.

## Running

Start the interpreter from the terminal:

```bash
python main.py
```

Type `exit` to close it.

## Commands

### File operations

| Command | Description | Example |
|---|---|---|
| `find name` | Find files by name | `find name "main.py"` |
| `find type` | Find files by pattern or extension | `find type "*.bin"` |
| `grep` | Search for text inside a file | `grep "hello world" file.txt` |
| `tree` | Display directory structure up to 2 levels deep | `tree` |

### Compression

| Command | Description | Example |
|---|---|---|
| `zip` | Create an archive based on its extension | `zip backup.zip ./src` |
| `unzip` | Extract an archive based on its extension | `unzip backup.zip` |

Supported formats: `.zip`, `.7z`, `.tar`, `.tar.gz`, `.tgz` and `.gz`.

### Git operations

| Command | Description | Example |
|---|---|---|
| `git save` | Stage all changes and create a commit | `git save "initial commit"` |
| `git switch` | Switch to an existing branch and pull changes | `git switch "develop"` |
| `git commit` | Open the configured Git editor to write a commit message | `git commit` |
| `git discard all` | Discard tracked changes and remove untracked files | `git discard all` |
| `git configure` | Configure local Git username and email | `git configure` |

**Warning:** `git discard all` permanently removes uncommitted tracked changes and untracked files.

## Environment configuration

The `.env_example` file provides a template for Git identity configuration.

Example:

```env
GIT_USRNAME="Your Name"
GIT_USREMAIL="your.email@example.com"
```

Copy it to `.env` and replace the values with your Git username and email:

```bash
cp .env_example .env
```

Then execute:

```text
git configure
```

This applies the identity to the current Git repository only.

## Execution behavior

Every DSL command follows the same process:

1. Parse the input using Lark.
2. Translate it into Linux commands.
3. Display the commands in the terminal.
4. Request user confirmation.
5. Execute the commands if approved.

Commands are executed using Python's `subprocess` module.
