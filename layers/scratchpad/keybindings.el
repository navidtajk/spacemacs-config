;;; keybindings.el --- scratchpad layer keybindings -*- lexical-binding: t -*-

;; `SPC o' is reserved for users.  The hotkeys come from AeroSpace; these are
;; for reaching the pad from inside Emacs.
(spacemacs/declare-prefix "os" "scratchpad")
(spacemacs/set-leader-keys
  "oss" 'scratchpad/summon
  "osr" 'scratchpad/restore
  "osh" 'scratchpad/history)

;; Bound in the minor mode only, so these keep their usual meanings in every
;; other buffer.  Visual state too, since `zz' takes the region.
;;
;; The two keys shadowed here are dead weight in this buffer specifically:
;; `zz' recentres a 23-line frame, and `zh' scrolls a column left in a
;; soft-wrapped buffer that never scrolls horizontally.  `zq' and `zp' are
;; unbound in evil.
(with-eval-after-load 'evil
  (evil-define-minor-mode-key '(normal visual) 'scratchpad-mode
    "zz" 'scratchpad/copy-and-close
    "zp" 'scratchpad/copy-close-and-paste
    "zq" 'scratchpad/dismiss
    "zh" 'scratchpad/history))
