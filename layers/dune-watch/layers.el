;;; layers.el --- dune-watch layer dependencies -*- lexical-binding: t -*-

;; The mode-local bindings hang off tuareg and dune, which the `ocaml' layer
;; brings in.  `declare-layer-dependencies' rather than `declare-layer': the
;; latter rebuilds an already-used layer from the bare name, wiping the
;; `:variables' given to `ocaml' in the dotfile.
(configuration-layer/declare-layer-dependencies '(ocaml))
