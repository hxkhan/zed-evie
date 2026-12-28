# Evie for Zed

Language support for [Evie](https://github.com/hxkhan/evie) (`.ev` files) in [Zed](https://zed.dev).

## Features

- **Syntax highlighting** from a [tree-sitter grammar](https://github.com/hxkhan/tree-sitter-evie) that follows Evie's own parser, template strings and their `{interpolations}` included.
- **Errors as you type.** Syntax and compile errors across the files and packages a program imports. Nothing is run to find them.
- **Go to definition** and **find all references**, across functions, closures, classes and files.
- **Hover** shows how a name is declared. Standard library functions show what they do.
- **Completion** of the names in scope, keywords, a package's members after `io.` and a class's fields and methods after `this.`.
- **Signature help** while a call is being typed.
- **Rename** a variable, parameter, function, class or import everywhere in the project.
- **Quick fixes** for misspelt names.
- **Outline** of a file's functions, classes, methods and bindings.
- **Run** a program from the play button beside `fn main`, or check it without running it, from the task list.
- Bracket matching, auto-closing of brackets, quotes and template backticks, indentation, comment toggling, and text objects for functions, classes and comments in Vim mode.

## The language server

The analysis is Evie itself, compiled to WebAssembly. The extension downloads it from the latest [Evie release](https://github.com/hxkhan/evie/releases) the first time an Evie file is opened and runs it with the Node that Zed provides, so there is nothing to install for it.

To use a server built by hand instead, name it in Zed's settings:

```json
{
  "lsp": {
    "evie": {
      "binary": {
        "arguments": ["/path/to/evie/extensions/vscode/out/server.js", "--stdio"]
      }
    }
  }
}
```

`binary.path` sets the program that runs it, when it should not be Zed's Node.

## Running programs

The run tasks call `evie`, so it has to be on your PATH:

```bash
go install github.com/hxkhan/evie/evie@latest
```

## Developing

Needs [Rust installed with rustup](https://zed.dev/docs/extensions/developing-extensions), which Zed uses to compile [`src/lib.rs`](src/lib.rs).

Clone this repository, run **zed: install dev extension** from the command palette and choose the folder. Zed builds the grammar pinned in [`extension.toml`](extension.toml) and the extension itself; **zed: open log** shows what went wrong when it does not.

The queries in [`languages/evie`](languages/evie) are written for the pinned commit of the grammar, so a change to the grammar's node names needs the pin and the queries updated together.

## License

Licensed under the [Apache License, Version 2.0](./LICENSE).
