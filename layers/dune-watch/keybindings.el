;;; keybindings.el --- dune-watch layer keybindings -*- lexical-binding: t -*-

;; `SPC o' is reserved for users, so the global bindings live there.
(spacemacs/declare-prefix "od" "dune watch")
(spacemacs/set-leader-keys
  "odw" 'dune-watch/start
  "ods" 'dune-watch/show
  "odk" 'dune-watch/stop
  "odt" 'dune-watch/toggle
  "od!a" 'dune-watch/promote)

(when dune-watch-mode-line
  (setq dune-watch--status '(:eval (dune-watch--mode-line)))
  (add-to-list 'global-mode-string dune-watch--status t))
