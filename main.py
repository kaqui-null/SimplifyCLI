from lark import Lark, UnexpectedInput
from pathlib import Path
from interpreter import interpret

BASE_DIR = Path(__file__).resolve().parent # project root

def main():
    parser = Lark.open(
        str(BASE_DIR / "grammar.lark"),
        parser="lalr",
        start="start"
    )

    print("Simple Unix command interpreter")
    print("type \"exit\" to quit")

    while True:

        try:
            usr_input = input("\n/> ").strip()

            if not usr_input:
                continue

            if usr_input == "exit":
                break

            syntax_tree = parser.parse(user_input)
            interpret(syntax_tree)

        except UnexpectedInput as e:
            print("Invalid command syntax")
            print(error.get_context(usr_input))

        except KeyboardInterrupt:
            print("\nInterrupted")

        except EOFError:
            break

        except Exception as e:
            print(f"Error: {e}")


if __name__=="__main__":
    main()
