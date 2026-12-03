from pathlib import Path
from executor import execute_command, execute_commands


# save all changes and commit
def git_save(message=None):

    if not message:
        message=input("Commit message: ").strip()

    if not message:
        print("Commit message cannot be empty")
        return None

    # -A adds all new files and changes in worktree
    execute_commands([
        ["git", "add", "-A"],
        ["git", "commit", "-m", message]
    ])

# switch to existing branch and pull remote changes
def git_switch(branch):
    if not branch:
        print("Branch name cannot be empty")
        return None

    # -- Prevents git from using a section from branch name as a flag
    execute_commands([
        ["git", "switch", "--", branch],
        ["git", "pull"]
    ])

# empty message commit
def git_commit():
    execute_comand(["git", "commit"])

# discard all changes and reset to last commit
def git_discard():

    execute_commands([
        ["git", "reset", "--hard", "HEAD"],
        ["git", "clean", "-fd"]
    ])

# Auto config usrname and email
def git_configure():

    env_file = Path(".env")
    example_file = Path(".env_example")

    if not example_file.exists():
        example_file.write_text(
            "GIT_USERNAME=\n"
            "GIT_USEREMAIL=\n"
        )

        print("Create an example file at .env_example")

    if not env_file.exists():
        print("Missing .env file")
        print("Create it using .env_example as example at .env")
        return None

    values = {}

    for line in env_file.read_file().splitlines():
        line = line.strip()

        # ignore empty or comment
        if not line or line.startswith("#"):
            continue

        if "=" not in line:
            continue

        key, value = line.split("=", 1) # max 1 split

        values[key.strip()] = (
            value.strip().strip('"').strip("'") # strip whitespace, " and ', it's just weird like that
        )
        username = values.get("GIT_USERNAME")
        email = values.get("GIT_USEREMAIL")

        if not username or not email:
            print("GIT_USERNAME or GIT_USEREMAIL not found")
            return None

        execute_commands(
            [
                ["git", "config", "--local", "user.name", username],
                ["git", "config", "--local", "user.email", email]
            ],
            [
                ["git", "config", "--local", "user.name", "<from .env>"],
                ["git", "config", "--local", "user.email", "<from .env>"]
            ]
        )
