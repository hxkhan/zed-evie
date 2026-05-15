; Variables
(identifier) @variable


(variable_declaration
  name: (identifier) @variable)
 
; Types
(variable_declaration type: (identifier) @type)
 
(struct_definition name: (identifier) @type)
(struct_definition parent: (identifier) @type)

(struct_field name: (identifier) @variable)
(struct_field type: (identifier) @type)
 
(object_literal type: (identifier) @type)
 
(call_expression function: (member_expression
  object: (identifier) @type)
  (#match? @type "^[A-Z]"))
 
; Function definitions, parameters, and calls
(function_declaration name: (identifier) @function)
(function_declaration return_type: (identifier) @type) ; FIX: Highlights function return types (e.g., float)

(parameter_declaration name: (identifier) @variable)
(parameter_declaration type: (identifier) @type)     ; FIX: Highlights parameter types (e.g., rectangle)
 
(call_expression function: (identifier) @function)
(call_expression function: (member_expression property: (identifier) @function))
 
; Package
(package_clause name: (identifier) @module)
 

(switch_statement name: (identifier) @variable)
 
; General Keywords
[
  "package"
  "imports"
  "fn"
  "let"
  "var"
  "echo"
  "struct"
  "is"
] @keyword

; Control Flow Keywords
[
  "if"
  "else"
  "while"
  "for"
  "return"
  "break"
  "continue"
  "switch"
  "case"
  "default"
  "throw"
  "catch"
  "await"
  "go"
] @keyword.control

; Booleans
[
  "true"
  "false"
] @boolean

; Built-in Constants
[
  "nil"
] @constant.builtin
 
(number) @number
(string) @string
(comment) @comment
 
; Operators
(operator) @operator
":=" @operator


(postfix_expression operator: _ @operator)
 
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
  "->"
] @punctuation.delimiter
 
"?" @punctuation.special