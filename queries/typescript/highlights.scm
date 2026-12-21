;; extends

; VS Code scopes these keywords as "storage", which Ruby Blue shows in magenta.
; Colorschemes without @keyword.storage fall back to @keyword.
[
  "implements"
  "declare"
  "override"
  "module"
  "accessor"
] @keyword.storage

; Only the "type" of a type alias: "import type" is a plain keyword in VS Code.
(type_alias_declaration
  "type" @keyword.storage)
