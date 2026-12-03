import json

from executor import execute_command
from git_commands import (
    git_save,
    git_switch,
    git_commit,
    git_discard,
    git_configure
)

def get_value(node):

    if not hasattr(node, "data"):
        return str(node)

    if node.data == "quoted":
        return json.loads(str(node.children[0]))

    return str(node.children[0])

# archive creation with various supported filetypes
def create_archive(archive, source):
    if archive.endswith(".zip"):
        args = ["zip", "-r", archive, source]
    elif archive.endswith(".7z"):
        args = ["7z", "a", archive, source]
    elif archive.endswith(".tar"):
        args = ["tar", "-cf", archive, source]
    elif archive.endswith((".tar.gz", ".tgz")):
        args = ["tar", "-czf", archive, source]
    elif archive.endswith(".gz"):
        args = ["gzip", "-k", source]

    else:
        print("Unsupported archive type")
        return None

    execute_command(args)


def extract_archive(archive):
    if archive.endswith(".zip"):
        args = ["unzip", archive]
    elif archive.endswith(".7z"):
        args = ["7z", "x", archive]
    elif archive.endswith(".tar"):
        args = ["tar", "-xf", archive]
    elif archive.endswith((".tar.gz", ".tgz")):
        args = ["tar", "-xzf", archive]
    elif archive.endswith(".gz"):
        args = ["gzip", "-dk", archive]

    else:
        print("Unsupported archive type")
        return None

    execute_command(args)

def interpret(tree):
    command = tree.children[0]
    operation = str(command.data)

    values = [
        get_value(value)
        for value in command.children
    ]

    match operation:
        # fiel operation
        case "find_name":
            execute_command(["find", ".", "-type", "f", "-name", values[0]])
        case "find_type":
            execute_command(["find", ".", "-type", "f", "-name", values[0]])
        case "grep_file":
            execute_command(["grep", "-n", "-F", "--", values[0], values[1]])
        case "tree_dir":
            execute_command(["find", ".", "-maxdepth", "3", "-print"])
        # compression
        case "zip_file":
            create_archive(values[0], values[1])
        case "unzip_file":
            extract_archive(values[0])
        # git
        case "git_save":
            git_save(values[0] if values else None)
        case "git_switch":
            git_switch(values[0])
        case "git_commit":
            git_commit()
        case "git_discard":
            git_discard()
        case "git_configure":
            git_configure()
        case _:
            print("Unkown operation")
