; a run button beside `fn main` at the top of a file
((source_file
  (function_declaration
    name: (identifier) @run
    (#eq? @run "main")))
  (#set! tag evie-main))
