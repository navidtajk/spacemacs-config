;;; keybindings.el --- navid-swift-autobuild key bindings -*- lexical-binding: t -*-

;; No `with-eval-after-load' here: `spacemacs/set-leader-keys-for-major-mode'
;; creates `spacemacs-swift-mode-map' via bind-map on the spot, so binding
;; before swift-mode is loaded works and the keys are live in the first Swift
;; buffer opened.  Deferring instead only adds a way for this to silently not
;; happen.

;; `mc' for compile and `mt' for tests is what the bundled language layers do
;; (16 and 15 of them respectively) -- rust, the closest analogue, likewise
;; builds at `m c c' and tests under `m t'.
(spacemacs/declare-prefix-for-mode 'swift-mode "mc" "compile")
(spacemacs/declare-prefix-for-mode 'swift-mode "mt" "test")
(spacemacs/set-leader-keys-for-major-mode 'swift-mode
  "cc" #'navid-swift-autobuild/build
  "cb" #'navid-swift-autobuild/show-buffer
  "ca" #'navid-swift-autobuild-mode
  "cs" #'navid-swift-autobuild/set-command
  "tt" #'navid-swift-autobuild/test)
