;;; keybindings.el --- navid-swift layer key bindings -*- lexical-binding: t -*-

;; Under the same `h' (help) prefix the lsp layer uses for `SPC m h h'.
(spacemacs/set-leader-keys-for-major-mode 'swift-mode
  "hA" #'navid-swift/apple-docs-for-symbol)
