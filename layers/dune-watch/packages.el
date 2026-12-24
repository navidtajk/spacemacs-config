;;; packages.el --- dune-watch layer packages -*- lexical-binding: t -*-

(defconst dune-watch-packages '(tuareg dune))

(defun dune-watch//set-leader-keys (mode)
  (spacemacs/declare-prefix-for-mode mode "mc" "compile/watch")
  (spacemacs/set-leader-keys-for-major-mode mode
    "cw" 'dune-watch/start
    "cs" 'dune-watch/show
    "ck" 'dune-watch/stop
    "ct" 'dune-watch/toggle
    "c!a" 'dune-watch/promote))

(defun dune-watch/post-init-tuareg ()
  (dune-watch//set-leader-keys 'tuareg-mode))

(defun dune-watch/post-init-dune ()
  (dune-watch//set-leader-keys 'dune-mode))
