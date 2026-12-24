;;; packages.el --- navid-swift-autobuild layer packages file -*- lexical-binding: t -*-

;; This layer configures built-in Emacs functionality only (compile.el,
;; ansi-color) and installs nothing.  swift-mode itself comes from the `swift'
;; layer, which this layer does not require -- the build commands work off
;; `Package.swift' and the buffer's file name, not off the major mode.

(defconst navid-swift-autobuild-packages '())
