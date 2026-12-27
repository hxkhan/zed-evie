(function_declaration
  "fn" @context
  name: (identifier) @name
  parameters: (parameter_list) @context) @item

(class_declaration
  "class" @context
  name: (identifier) @name
  fields: (parameter_list) @context) @item

; the bindings a file or a class declares, not the locals of a function
(source_file
  (variable_declaration
    name: (identifier) @name) @item)

(class_declaration
  body: (block
    (variable_declaration
      name: (identifier) @name) @item))
