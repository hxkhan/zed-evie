(function_declaration
  body: (_) @function.inside) @function.around

(function_expression
  body: (_) @function.inside) @function.around

(class_declaration
  body: (block) @class.inside) @class.around

(comment)+ @comment.around
