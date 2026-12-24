;;; config.el --- scratchpad layer configuration -*- lexical-binding: t -*-

(defvar scratchpad-buffer-name "*scratchpad*"
  "Name of the buffer shown in the pad.
The buffer outlives its frame: dismissing the pad deletes the frame only,
so point, mark, undo history and evil state survive until the daemon does.")

(defvar scratchpad-frame-title "emacs-scratchpad"
  "Frame title of the pad.
AeroSpace floats the pad by matching this, so changing it means changing
the `on-window-detected' rule too.")
(defvar scratchpad-text-ratio 1.4
  "The amount by which the text in the scratchpad is scaled from the default")

(defvar scratchpad-area-fraction 0.085
  "Fraction of the monitor's work area the pad should cover.
Around 0.06-0.15 is a sensible range; the frame is centred on whichever
monitor it lands on.")

(defvar scratchpad-aspect-ratio 1.6
  "Width/height of the pad.  Only the area is pinned; this sets the shape.")

(defvar scratchpad-transparency nil
  "Opacity of the pad, 0-100, or nil to follow `dotspacemacs-active-transparency'.
Fades text as well as background: the Cocoa port implements `alpha' but
ignores `alpha-background', so crisp-text translucency is not available
without a different Emacs build.  Below about 85 the text gets hard work.")

(defvar scratchpad-refit-delays '(0.25 0.6)
  "Seconds after summoning at which the pad re-applies its geometry.
AeroSpace resizes a newly detected window asynchronously, some time after
Emacs has already sized the frame; floating then preserves that size, not
ours.  Re-fitting afterwards is what makes the pad come up small.")

(defvar scratchpad-undecorated t
  "When non-nil, the pad has no title bar.
Set to nil if AeroSpace stops recognising the window -- floating is driven
by the window title, which an undecorated frame still reports.")

(defvar scratchpad-background 8
  "Background tint for the pad, or nil to use the theme's own background.
A colour string, or an integer percentage to shift the theme background by
-- lighter on a dark theme, darker on a light one.  Computed per summon, so
it follows a theme switch.  Set on the frame rather than the buffer so the
internal border is tinted too, instead of ringing the text in theme colour.")

(defvar scratchpad-internal-border 12
  "Padding, in pixels, between the pad's text and its frame edge.")

(defvar scratchpad-hide-mode-line t
  "When non-nil, hide the mode line in the pad.  See `scratchpad-header-line'.")

(defvar scratchpad-header-line
  '(:eval (propertize " zz copy & close   zp copy, close & paste   zq dismiss   zh history"
                      'face 'shadow))
  "Header line of the pad: the transience indicator, doubling as documentation.")

(defvar scratchpad-flat-header t
  "When non-nil, paint the header line in the pad's own background.
The theme gives `header-line' a background of its own, which reads as a
chrome bar lying on top of the pad rather than a caption inside it.")

(defvar scratchpad-stash-directory
  (expand-file-name "scratchpad/"
                    (if (boundp 'spacemacs-cache-directory)
                        spacemacs-cache-directory
                      (expand-file-name ".cache/" user-emacs-directory)))
  "Directory holding one timestamped file per stashed pad.")

(defvar scratchpad-history-limit 200
  "How many stash files to keep.  Older ones are pruned on each stash.")

(defvar scratchpad-helper
  (expand-file-name "~/.local/bin/emacs-scratchpad")
  "Helper script used to hand focus back to the calling window.")

(defvar scratchpad-paste-timeout 1.0
  "Seconds `zp' waits for focus to leave Emacs before giving up on pasting.
The paste is dropped rather than sent late, since by then it would land
wherever focus happened to be.")
