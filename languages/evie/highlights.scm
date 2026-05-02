(identifier) @variable

(variable_declaration
  name: (identifier) @function)

; Function definitions and calls
(function_declaration name: (identifier) @function)
(lambda_expression (parameter_list (identifier) @variable.parameter))
(parameter_list (identifier) @variable.parameter)

(call_expression function: (identifier) @function)
(call_expression function: (member_expression property: (identifier) @function))

; Package
(package_clause name: (identifier) @module)

; Keywords
[
  "package"
  "imports"
  "fn"
  "var"
  "while"
  "echo"
  "await"
  "return"
  "if"
  "else"
  "go"
  "switch"
  "case"
  "struct"
  "nil"
  "true"
  "false"
  "is"
  "catch"
  "continue"
  "break"
] @keyword

(number) @number
(string) @string
(comment) @comment

(operator) @operator
":=" @operator

(template_literal) @string
(template_expression "{" @punctuation.special)
(template_expression "}" @punctuation.special)

; Punctuation
[
  "("
  ")"
  "["
  "]"
  "{"
  "}"
] @punctuation.bracket

[
  ","
  ";"
  ":"
  "=>"
] @punctuation.delimiter

"?" @punctuation.special

(template_expression "{" @punctuation.special)
(template_expression "}" @punctuation.special)
