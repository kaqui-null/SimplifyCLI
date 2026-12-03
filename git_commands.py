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
    if not branch or branch.startswith("-"):
        print("Invalid branch name")
        return None

    execute_commands([
        ["git", "switch", branch],
        ["git", "pull"]
    ])

# empty message commit
def git_commit():
    execute_command(["git", "commit"])

# discard all changes and reset to last commit
def git_discard():

    execute_commands([
        ["git", "reset", "--hard", "HEAD"],
        ["git", "clean", "-fd"]
    ])

# Auto config usrname and email
def git_configure():
    username = input("Git username: ").strip()
    email = input("Git email: ").strip()

    if not username or not email:
        print("Username and email cannot be empty.")
        return

    execute_commands(
        [
            ["git", "config", "--local", "user.name", username],
            ["git", "config", "--local", "user.email", email]
        ],
        display_commands=[
            ["git", "config", "--local", "user.name", "<provided username>"],
            ["git", "config", "--local", "user.email", "<provided email>"]
        ]
    )
