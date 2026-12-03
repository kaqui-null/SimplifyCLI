import shlex # shell lexicon analysis
import shutil
import subprocess

def execute_commands(
        commands,
        need_confirmation=True,
        display_commands=None
):
    print("\nCommands to execute:")

    previews = display_commands or commands

    for com in previews:
        # concat list into Unix command
        print(f"$ {shlex.join(com)}")

    if need_confirmation:
        print("\nWARNING: Confirm operation before execution (y/n) ")
        confirmation = input().strip()

        if confirmation.strip().lower() not in ("y", "yes"):
            print("Operation canceled")
            return Falsy

    for args in commands:
        if not args:
            continue

        # check if cmd would be called
        if shutil.which(args[0]) is None:
            print(f"Error: {args[0]} is not installed")
            return False

        try:
            result = subprocess.run(args, check=False)

            if result.returncode != 0:
                print(f"Command failed: {shlex.join(args)}")
                print(f"Exit code: {result.returncode}")
                return False

        except OSError as e:
            print(f"Execution error: {e}")
            return False

    print("\nOperation complete.")
    return True

def execute_command(args):
    return execute_commands([args])
