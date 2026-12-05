from lark import Lark, UnexpectedInput
from pathlib import Path
from interpreter import interpret
from rich.console import Console
from rich.syntax import Syntax

console = Console()

BASE_DIR = Path(__file__).resolve().parent # project root


def viz_tree(tree):
    graph = Digraph("SyntaxTree")

    graph.attr(rankdir="TB")
    graph.attr("node", shape="box", style="rounded")

    add_node(graph, tree)

    graph.render("syntax_tree", format="png", view=True)


def main():
    parser = Lark.open(
        str(BASE_DIR / "grammar.lark"),
        parser="lalr",
        start="start"
    )

    print("Simple Unix command interpreter")
    print("type \"exit\" to quit")

    print_tree = input("Print tree as command is inputted? y/n ").strip()

    while True:

        try:
            usr_input = input("\n/> ").strip()

            if not usr_input:
                continue

            if usr_input == "exit":
                break

            syntax_tree = parser.parse(usr_input)

            if print_tree:
                print("---------- Tree -----------")
                console.print(
                    Syntax(
                        syntax_tree.pretty(),
                        "yaml",
                        theme="monokai",
                        line_numbers=True
                    )
                )
                print("---------------------------")
            interpret(syntax_tree)

        except UnexpectedInput as e:
            print("Invalid command syntax")
            print(e.get_context(usr_input))

        except KeyboardInterrupt:
            print("\nInterrupted")

        except EOFError:
            break

        except Exception as e:
            print(f"Error: {e}")

if __name__=="__main__":
    main()
