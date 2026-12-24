;;; layers.el --- navid-swift layer dependencies -*- lexical-binding: t -*-

;; Everything here assumes swift-mode and an LSP session are present, unlike
;; `navid-swift-autobuild', which drives `swift build' off `Package.swift'
;; and needs neither.
(configuration-layer/declare-layer-dependencies '(swift lsp))
