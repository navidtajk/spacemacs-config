;;; config.el --- dune-watch layer configuration -*- lexical-binding: t -*-

(defvar dune-watch-command "opam exec -- dune build --watch"
  "Command used to start a watching build.
Run under a pty, so no display or colour flags are needed -- dune sees a
terminal and behaves exactly as it does in a shell.")

(defvar dune-watch-scrollback 20000
  "Maximum lines kept in a watch buffer.  See `term-buffer-maximum-size'.")

(defvar dune-watch-error-navigation t
  "When non-nil, parse OCaml errors in the watch buffer for `next-error'.")

(defvar dune-watch-root-function #'dune-watch/workspace-root
  "Function returning the directory to run dune in, or nil.
Called in the buffer whose workspace is being resolved.")

(defvar dune-watch-buffer-name-function #'dune-watch/default-buffer-name
  "Function taking a root directory and returning a buffer name.")

(defvar dune-watch-mode-line t
  "When non-nil, show the current workspace's build status in the mode line.")

(defvar dune-watch--status nil
  "Mode-line construct for `global-mode-string'.")
