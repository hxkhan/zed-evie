; Zed applies the last pattern that matches a node, so the general patterns
; come first and the specific ones after them.

(identifier) @variable

((identifier) @variable.special
  (#eq? @variable.special "this"))

(super) @variable.special

; Packages
(package_clause name: (identifier) @namespace)
(import_spec alias: (identifier) @namespace)

; Members
(member_expression property: (identifier) @property)
(pair key: (identifier) @property)

; Functions
(parameter_list (identifier) @variable.parameter)
(variadic_parameter name: (identifier) @variable.parameter)

(function_declaration name: (identifier) @function)
(function_expression name: (identifier) @function)

(call_expression function: (identifier) @function)
(call_expression function: (member_expression property: (identifier) @function.method))
(await_group_expression kind: (identifier) @function.builtin)

; Classes and types
(class_declaration name: (identifier) @type)
(class_declaration parent: (identifier) @type)
(class_declaration fields: (parameter_list (identifier) @property))

(is_expression type: (identifier) @type)

; a call of a capitalised name makes an instance, as in Point(1, 2)
((call_expression function: (identifier) @type)
  (#match? @type "^[A-Z]"))

((is_expression type: (identifier) @type.builtin)
  (#any-of? @type.builtin "number" "bool" "string" "buffer" "array" "object" "task" "error"))

; Keywords
[
  "package"
  "imports"
  "as"
  "fn"
  "class"
  "var"
  "const"
  "echo"
  "is"
  "in"
] @keyword

[
  "if"
  "else"
  "while"
  "for"
  "switch"
  "case"
  "default"
  "return"
  "throw"
  "catch"
  "go"
  "await"
  "atomic"
  (break_statement)
  (continue_statement)
] @keyword.control

; Literals
(number) @number
[(true) (false)] @boolean
(nil) @constant.builtin

(string) @string
(raw_string) @string
(template_string) @string
(escape_sequence) @string.escape

(interpolation) @embedded
(interpolation ["{" "}"] @punctuation.special)

(comment) @comment

; Operators
[
  "+"
  "-"
  "*"
  "/"
  "%"
  "=="
  "!="
  "<"
  "<="
  ">"
  ">="
  "&&"
  "||"
  "!"
  "="
  ":="
  "+="
  "-="
  "*="
  "/="
  "%="
  "++"
  "--"
  "=>"
  "..."
  "?"
] @operator

; Punctuation
["(" ")" "[" "]" "{" "}"] @punctuation.bracket
["," ";" ":" "."] @punctuation.delimiter
