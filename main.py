from lark import Lark, UnexpectedInput

from interpreter import interpret

def main():
    parser = Lark.open(
        "grammar.lark",
        parser="larl",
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

        except UnexpecterInput as e:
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
