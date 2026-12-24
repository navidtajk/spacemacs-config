;;; config.el --- navid-swift-autobuild layer configuration -*- lexical-binding: t -*-

;;; User options

(defvar navid-swift-autobuild-command "swift build"
  "Shell command `navid-swift-autobuild/build' runs at the package root.")

(defvar navid-swift-autobuild-commands
  '("swift build" "swift test" "swift test -q" "swift build -c release")
  "Candidates offered by `navid-swift-autobuild/set-command'.
The prompt accepts anything, so this is a shortlist rather than a
restriction -- `swift test --filter SomeSuite' is a perfectly good answer.")

(defvar navid-swift-autobuild-delay 0.4
  "Seconds of quiet after a save before a build starts.
Collapses a burst of saves (`SPC f S', a format-on-save round trip) into
one build instead of one per file.")

;;; Internal state

(defvar navid-swift-autobuild--timer nil)
(defvar navid-swift-autobuild--status "")
;; Mode-line constructs drop text properties from non-risky variables, and
;; the whole point of this one is its face.
(put 'navid-swift-autobuild--status 'risky-local-variable t)

;;; Behaviour
;;
;; `config.el' is loaded after `funcs.el', so the functions below already
;; exist by the time this runs.

(add-hook 'compilation-finish-functions #'navid-swift-autobuild--finished)

;; A real TERM (see `navid-swift-autobuild--run') also switches the *compiler*
;; into colour, so without this diagnostics arrive as literal
;; `ESC[1;31merror: ' noise -- and `compilation-filter-hook' is empty by
;; default.  Rendering the escapes as faces also has to happen before the
;; error parser runs, or the codes sit between `file:line:col: ' and
;; `error: ' and defeat the `gnu' matcher.
(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)

(navid-swift-autobuild-mode 1)

;; Keep a visible status buffer from blocking input while it fontifies a
;; large batch of diagnostics.  See `navid-swift-autobuild--defer-fontification'.
(add-hook 'compilation-mode-hook #'navid-swift-autobuild--defer-fontification)
