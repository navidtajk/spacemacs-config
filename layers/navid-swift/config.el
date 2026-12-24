;;; config.el --- navid-swift layer configuration -*- lexical-binding: t -*-

;; Treat a directory containing buildServer.json (written by xcode-build-server)
;; as a project root, so LSP attaches at the repo top rather than a subdirectory.
(with-eval-after-load 'projectile
  (add-to-list 'projectile-project-root-files "buildServer.json"))

(with-eval-after-load 'swift-mode
  ;; swift-mode computes indentation from its own offset, not `tab-width',
  ;; and defaults it to 4 while `.swift-format' emits 2, so hand-written and
  ;; formatted code disagreed.  Keep this in sync with the "indentation"
  ;; value in .swift-format.  The two nil-defaulting offsets
  ;; (parenthesized-expression, multiline-statement) fall back to this one.
  (setq swift-mode:basic-offset 2))

;; Replace swift-mode's Swift Testing file resolver, which deadlocks Emacs by
;; running `swift package describe' synchronously from inside the compilation
;; filter.  See `navid-swift/resolve-test-file' for the full cycle.
(with-eval-after-load 'swift-mode
  (setq swift-mode:resolve-swift-test-file-function
        #'navid-swift/resolve-test-file))
