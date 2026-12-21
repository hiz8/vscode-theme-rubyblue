;; extends

; VS Code scopes these keywords as "storage", which Ruby Blue shows in magenta.
; Colorschemes without @keyword.storage fall back to @keyword.
[
  "const"
  "let"
  "var"
  "static"
  "extends"
  "async"
  "get"
  "set"
  "=>"
] @keyword.storage

(method_definition
  name: (property_identifier) @keyword.storage
  (#eq? @keyword.storage "constructor"))
