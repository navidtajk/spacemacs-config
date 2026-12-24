;;; funcs.el --- navid-swift layer functions -*- lexical-binding: t -*-

(defun navid-swift/apple-docs-for-symbol (symbol)
  "Open Apple Developer Documentation search for SYMBOL."
  (interactive
   (list (read-string "Apple docs for: " (thing-at-point 'symbol t))))
  (require 'url-util)
  (browse-url (format "https://developer.apple.com/search/?q=%s"
                      (url-hexify-string symbol))))

;; Byte-compiler: both are defined by swift-mode-repl / compile, which are
;; loaded by the time this function can run.
(defvar swift-mode:compilation-swift-files)
(defvar compilation-directory)

(defun navid-swift/resolve-test-file (file)
  "Map a Swift Testing FILE name to its absolute path, without shelling out.

Swift Testing reports failures with a bare basename
\(`EscapingTests.swift:8:5'), so something has to turn that into a path
before `compile' can jump to it.  swift-mode's stock resolver does it by
running `swift package describe' synchronously -- from inside
`compilation-filter', i.e. from the process filter of the very `swift test'
run it is parsing.  That deadlocks Emacs hard:

  1. `swift test' takes the SwiftPM lock.
  2. A failure line arrives; the resolver shells out to `swift package
     describe', which wants the same lock.
  3. Emacs blocks in `read' waiting for it, so it stops draining the pty.
  4. The pty buffer (~1KB) fills, `swift test' blocks on `write', and never
     releases the lock.

Nothing can proceed and C-g cannot help, because Emacs is stuck in a C-level
`read'.  Walking the tree in Lisp builds the same basename -> path table with
no subprocess at all.  `.build' is skipped: it is large and holds no sources."
  (if (file-name-absolute-p file)
      (list file)
    (let ((root (or compilation-directory default-directory)))
      (when (null swift-mode:compilation-swift-files)
        (setq-local swift-mode:compilation-swift-files
                    (make-hash-table :test 'equal))
        (dolist (path (directory-files-recursively
                       root "\\.swift\\'" nil
                       (lambda (dir)
                         (not (equal (file-name-nondirectory dir) ".build")))))
          (puthash (file-name-nondirectory path) path
                   swift-mode:compilation-swift-files)))
      (let ((path (gethash (file-name-nondirectory file)
                           swift-mode:compilation-swift-files)))
        (and path (list path))))))
