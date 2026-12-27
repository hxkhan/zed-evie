(_ "{" "}" @end) @indent
(_ "[" "]" @end) @indent
(_ "(" ")" @end) @indent

; the statements under a case are indented up to the next case
(case_clause) @indent
(default_clause) @indent
