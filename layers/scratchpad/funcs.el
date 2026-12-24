;;; funcs.el --- scratchpad layer functions -*- lexical-binding: t -*-

(require 'subr-x)
(require 'color)

(declare-function evil-normal-state "evil-states")
(declare-function spacemacs/load-eyebrowse-for-perspective "funcs")
;; Must be known as special, or the `let' in `scratchpad--make-frame' would
;; bind a useless lexical instead of shadowing the hook when compiled.
(defvar persp-activated-functions)

;;; The buffer
;;
;; One buffer, reused forever.  Dismissing the pad deletes its frame and
;; leaves this alone, which is what makes an accidental dismissal cheap.

(defvar-local scratchpad--caller-window nil
  "AeroSpace window id focused when the pad was last summoned.")

(defvar-local scratchpad--caller-frame nil
  "Emacs frame focused when the pad was last summoned, or nil.
When set, `zp' yanks straight into it instead of synthesising Cmd-V.")

(defvar scratchpad--paste-timer nil
  "Timeout for a pending `zp' paste, while waiting for focus to leave Emacs.")

(defvar scratchpad--last-stash nil
  "Text of the most recent stash, so identical contents are not written twice.")

(defvar scratchpad--pristine-text nil
  "Text the pad was last filled with, from the clipboard or a stash.
A pad still holding exactly this is not stashed: nothing was typed, and the
text still exists where it came from.  This keeps an accidental summon over
a copied password from writing it to disk, and restored stashes from being
duplicated.")

(define-minor-mode scratchpad-mode
  "Minor mode active in the scratchpad buffer.
Exists to hang the transient bindings off something buffer-local, leaving
evil everywhere else untouched."
  :lighter " Pad")

(defun scratchpad--buffer ()
  "Return the pad buffer, creating it on first use.
Only the major mode is set here: `scratchpad--configure-buffer' does the
rest on every summon, and switching the major mode yourself is a thing you
are meant to be able to do."
  (or (get-buffer scratchpad-buffer-name)
      (with-current-buffer (get-buffer-create scratchpad-buffer-name)
        (text-mode)
        (current-buffer))))

(defun scratchpad--configure-buffer (frame)
  "Apply the pad's buffer-local settings, matched to FRAME.
Re-applied on each summon: the buffer outlives its frame, and outlives
edits to this layer, so configuring it once at creation would pin it to
whatever the settings were the first time it was ever opened."
  (visual-line-mode 1)
  (scratchpad-mode 1)
  (setq-local header-line-format scratchpad-header-line)
  (setq-local display-line-numbers nil)
  (setq-local mode-line-format
              (unless scratchpad-hide-mode-line (default-value 'mode-line-format)))
  ;; A 23-line frame has no room for a which-key side window.
  (when (boundp 'which-key-popup-type)
    (setq-local which-key-popup-type 'minibuffer))
  (when scratchpad-flat-header
    (face-remap-set-base 'header-line
                         `(:background ,(frame-parameter frame 'background-color)
                                       :foreground ,(face-attribute 'shadow :foreground nil t)
                                       :box nil :underline nil :overline nil))))

;;; The frame

(defun scratchpad--frame ()
  "Return the live pad frame, or nil."
  (seq-find (lambda (f) (frame-parameter f 'scratchpad)) (frame-list)))

(defun scratchpad--make-frame ()
  "Create the pad frame, unfocused and unarmed, with its text scaled up."
  (let* ((tint (scratchpad--tint-colour))
         (frame
          ;; Only matters with persp-mode (Spacemacs layouts) enabled, which
          ;; the dotfile currently excludes.  Spacemacs' eyebrowse loader (on
          ;; `persp-activated-functions') applies the layout's saved workspace
          ;; to the *selected* frame -- the one you summoned from -- wiping its
          ;; windows, and would split the pad besides.  The pad wants no
          ;; workspace, so skip it here.  `bound-and-true-p': without
          ;; persp-mode the hook variable is never bound.
          (let ((persp-activated-functions
                 (remq #'spacemacs/load-eyebrowse-for-perspective
                       (bound-and-true-p persp-activated-functions))))
            (make-frame `(,@(when tint (list (cons 'background-color tint)))
                          (name . ,scratchpad-frame-title)
                          (title . ,scratchpad-frame-title)
                          ;; Explicit, because `make-frame' otherwise uses the
                          ;; selected frame's display -- and with no frames
                          ;; open that is the daemon's initial frame, where it
                          ;; fails with "Unknown terminal type".
                          (window-system . ns)
                          ;; Created hidden; `scratchpad--open' shows it once
                          ;; the buffer, contents and geometry are in place.
                          (visibility . nil)
                          ;; `dotspacemacs-maximized-at-startup' puts (fullscreen
                          ;; . maximized) in `default-frame-alist', and Emacs
                          ;; ignores `set-frame-size' on a maximized frame.
                          (fullscreen . nil)
                          (scratchpad . t)
                          ;; persp-mode (when enabled) restores a window
                          ;; configuration into every new frame
                          ;; (`persp-init-new-frame'), which lands the pad in a
                          ;; corner beside whatever buffers the perspective held.
                          (persp-ignore-wconf . t)
                          (scratchpad-armed . nil)
                          (undecorated . ,scratchpad-undecorated)
                          ;; Rounded corners for the undecorated frame.  The NS
                          ;; port honours this; no NEWS file mentions it.
                          (undecorated-round . ,scratchpad-undecorated)
                          (menu-bar-lines . 0)
                          (tool-bar-lines . 0)
                          (vertical-scroll-bars . nil)
                          (horizontal-scroll-bars . nil)
                          (internal-border-width . ,scratchpad-internal-border)
                          (unsplittable . t))))))
    ;; With no other graphical frame there was nothing to take the theme's
    ;; background from; the brand-new pad is still untinted, so use it.
    (unless tint
      (when-let* ((late (scratchpad--tint-colour frame)))
        (set-frame-parameter frame 'background-color late)))
    ;; Scale once, here, from the new frame's own height (already sized for its
    ;; monitor by `after-make-frame-functions').  Doing it on every summon read
    ;; the *selected* frame -- the pad itself when re-summoned while open -- so
    ;; the text grew by `scratchpad-text-ratio' with each press.
    (set-face-attribute 'default frame
                        :height (round (* scratchpad-text-ratio
                                          (face-attribute 'default :height frame t))))
    frame))

(defun scratchpad--tint-colour (&optional ref)
  "Colour for the pad's background, shifted from the theme's own.
Read from REF, or else a frame that is not the pad: reading it from a pad
that is already tinted would shift an already-shifted background,
compounding the tint on every summon.  Nil if no graphical frame is found."
  (when scratchpad-background
    (if (stringp scratchpad-background)
        scratchpad-background
      (let* ((ref (or ref
                      (seq-find (lambda (f)
                                  (and (display-graphic-p f)
                                       (not (frame-parameter f 'scratchpad))
                                       ;; Child frames -- posframes,
                                       ;; which-key -- carry backgrounds of
                                       ;; their own.
                                       (not (frame-parameter f 'parent-frame))))
                                (frame-list))))
             (bg (and ref (face-attribute 'default :background ref t))))
        (when (and bg (color-defined-p bg))
          (if (eq (frame-parameter ref 'background-mode) 'dark)
              (color-lighten-name bg scratchpad-background)
            (color-darken-name bg scratchpad-background)))))))

(defun scratchpad--set-transparency (frame)
  "Apply `scratchpad-transparency' to FRAME.
Spacemacs' helper sets `alpha' and `alpha-background' together; on Cocoa
only the former has any effect, which is why setting `alpha-background'
by itself looks like nothing happened at all."
  (when-let* ((alpha (or scratchpad-transparency
                         (bound-and-true-p dotspacemacs-active-transparency))))
    (if (fboundp 'spacemacs//frame-alpha-set-pair)
        (spacemacs//frame-alpha-set-pair frame alpha alpha)
      (set-frame-parameter frame 'alpha (cons alpha alpha)))))

(defun scratchpad--fit-frame (frame)
  "Size FRAME to `scratchpad-area-fraction' of its monitor, and centre it.
Measured after the frame exists: in a daemon with no graphical frame yet,
character dimensions are not knowable in advance."
  (when (frame-parameter frame 'fullscreen)
    (set-frame-parameter frame 'fullscreen nil))
  (let* ((workarea (or (alist-get 'workarea (frame-monitor-attributes frame))
                       (list 0 0 (display-pixel-width) (display-pixel-height))))
         (mx (nth 0 workarea))
         (my (nth 1 workarea))
         (mw (nth 2 workarea))
         (mh (nth 3 workarea))
         (area (* scratchpad-area-fraction mw mh))
         (px (sqrt (* area scratchpad-aspect-ratio)))
         (py (sqrt (/ area scratchpad-aspect-ratio)))
         (cols (max 50 (floor px (frame-char-width frame))))
         (lines (max 10 (floor py (frame-char-height frame)))))
    (set-frame-size frame cols lines)
    (set-frame-position frame
                        (+ mx (max 0 (/ (- mw (frame-pixel-width frame)) 2)))
                        (+ my (max 0 (/ (- mh (frame-pixel-height frame)) 2))))))

(defun scratchpad--refit-later ()
  "Re-apply the pad's geometry once AeroSpace has finished with the window."
  (dolist (delay scratchpad-refit-delays)
    (run-at-time delay nil
                 (lambda ()
                   (when-let* ((frame (scratchpad--frame)))
                     (scratchpad--fit-frame frame))))))

;;; Dismissal on focus loss
;;
;; Armed only once the frame has actually been focused: a new frame spends
;; its first moments unfocused and would otherwise dismiss itself at birth.

(defun scratchpad--focused-emacs-frame ()
  "The focused graphical Emacs frame other than the pad, or nil."
  (seq-find (lambda (f)
              (and (display-graphic-p f)
                   (eq (frame-focus-state f) t)
                   (not (frame-parameter f 'scratchpad))))
            (frame-list)))

(defun scratchpad--emacs-focused-p ()
  (seq-some (lambda (f) (and (display-graphic-p f) (eq (frame-focus-state f) t)))
            (frame-list)))

(defun scratchpad--watch-focus (&rest _)
  ;; A pending `zp' paste fires once focus has actually left Emacs.
  (when (and scratchpad--paste-timer (not (scratchpad--emacs-focused-p)))
    (cancel-timer scratchpad--paste-timer)
    (setq scratchpad--paste-timer nil)
    ;; Not from inside the focus callback: the AppleScript call is synchronous.
    (run-at-time 0 nil #'scratchpad--send-paste))
  (when-let* ((frame (scratchpad--frame)))
    (if (frame-focus-state frame)
        (set-frame-parameter frame 'scratchpad-armed t)
      (when (frame-parameter frame 'scratchpad-armed)
        ;; Deleting a frame from inside the focus callback is asking for
        ;; trouble; let this one finish first.
        (run-at-time 0 nil #'scratchpad/dismiss)))))

;; Removed first, so a layer resync does not stack duplicate watchers.
(remove-function after-focus-change-function #'scratchpad--watch-focus)
(add-function :after after-focus-change-function #'scratchpad--watch-focus)

;;; Stash
;;
;; One timestamped file per stashed pad.  Every exit path writes one, so
;; nothing typed here is ever unrecoverable -- see `scratchpad/history'.

(defun scratchpad--stash-file-name ()
  "A new, unused stash file name for the current time.
Millisecond precision, bumped a millisecond at a time if taken: at one-second
precision, summoning over a pad (which stashes it) and dismissing within the
same second overwrote that stash -- the very contents it existed to keep.
Names still sort chronologically, which `scratchpad--stash-files' relies on."
  (let ((time (current-time))
        file)
    (while (file-exists-p
            (setq file (expand-file-name
                        (format-time-string "%Y-%m-%dT%H-%M-%S.%3N.txt" time)
                        scratchpad-stash-directory)))
      (setq time (time-add time 0.001)))
    file))

(defun scratchpad--stash ()
  "Write the pad's contents to `scratchpad-stash-directory', unless unchanged.
Unchanged means empty, the same as the last stash, or still exactly what the
pad was filled with (see `scratchpad--pristine-text')."
  (with-current-buffer (scratchpad--buffer)
    (let ((text (buffer-string)))
      (unless (or (string-empty-p (string-trim text))
                  (equal text scratchpad--last-stash)
                  (equal text scratchpad--pristine-text))
        (make-directory scratchpad-stash-directory t)
        (write-region text nil (scratchpad--stash-file-name) nil 'silent)
        (setq scratchpad--last-stash text)
        (scratchpad--prune)))))

(defun scratchpad--stash-files ()
  "Stash files, newest first."
  (when (file-directory-p scratchpad-stash-directory)
    (nreverse (directory-files scratchpad-stash-directory t "\\.txt\\'"))))

(defun scratchpad--prune ()
  (dolist (file (nthcdr scratchpad-history-limit (scratchpad--stash-files)))
    (ignore-errors (delete-file file))))

;;; Opening and closing

(defun scratchpad--open (caller fresh)
  "Show the pad, focused, for AeroSpace window CALLER.
With FRESH, replace the contents with the head of the kill ring; otherwise
leave whatever was there, falling back to the newest stash if it is empty."
  (let* ((buffer (scratchpad--buffer))
         ;; Summoned again from inside the focused pad (e.g. to reload the
         ;; clipboard)?  Then the helper captured the *pad's* own window as
         ;; CALLER, and the pad is excluded as a caller frame -- recording
         ;; either would lose the window to return (and paste) to on close.
         (resummoned (when-let* ((pad (scratchpad--frame)))
                       (eq (frame-focus-state pad) t)))
         ;; Before the pad exists or takes focus: was it summoned from Emacs?
         (caller-frame (scratchpad--focused-emacs-frame))
         (frame (or (scratchpad--frame) (scratchpad--make-frame))))
    (set-window-buffer (frame-selected-window frame) buffer)
    ;; Belt and braces: any other `after-make-frame-functions' hook could
    ;; populate the frame too, and one window is the whole point.
    (delete-other-windows (frame-selected-window frame))
    ;; Fill the pad before it is shown, so the old contents never flash.
    ;; Selecting the (still hidden) pad is enough for the clipboard: it only
    ;; needs a graphical frame, not a visible one.
    (with-selected-frame frame
      (with-current-buffer buffer
        (scratchpad--configure-buffer frame)
        (unless resummoned
          (setq scratchpad--caller-window (and (stringp caller)
                                               (not (string-empty-p caller))
                                               caller))
          (setq scratchpad--caller-frame caller-frame))
        (cond
         (fresh (scratchpad--replace-with-clipboard))
         ((zerop (buffer-size)) (scratchpad--replace-with-newest-stash)))))
    (scratchpad--fit-frame frame)
    (scratchpad--set-transparency frame)
    (unless (frame-visible-p frame)
      (make-frame-visible frame))
    (select-frame-set-input-focus frame)
    (scratchpad--refit-later)
    frame))

(defun scratchpad--clipboard-text ()
  "The text `yank' would insert, read so that it is actually current.
`current-kill' only sees the pasteboard when `interprogram-paste-function'
reports a *change*, and that signal is consumed by the first caller: any
earlier read in the same session -- a hook, a mouse selection, another
command -- leaves `current-kill' silently returning the kill ring's head
instead.  Reading the selection directly has no such state, and the kill
ring is synced afterwards so yank and \\[yank-pop] stay consistent."
  (let ((clip (ignore-errors (gui-get-selection 'CLIPBOARD 'STRING)))
        (kill (ignore-errors (current-kill 0))))
    (if (and (stringp clip) (not (string-empty-p clip)))
        (progn (unless (equal clip kill) (kill-new clip))
               clip)
      kill)))

(defun scratchpad--replace-with-clipboard ()
  "Replace the pad with what `yank' would insert right now.
The replacement is a single undo step, so \\[undo] brings back a pad you
overwrote by summoning onto it."
  (let ((text (scratchpad--clipboard-text)))
    (scratchpad--stash)
    (erase-buffer)
    (when text (insert (substring-no-properties text)))
    (setq scratchpad--pristine-text (buffer-string))
    (goto-char (point-min))
    (when (fboundp 'evil-normal-state) (evil-normal-state))))

(defun scratchpad--replace-with-newest-stash ()
  (when-let* ((file (car (scratchpad--stash-files))))
    (erase-buffer)
    (insert-file-contents file)
    (setq scratchpad--pristine-text (buffer-string))
    (goto-char (point-min))))

(defun scratchpad--send-paste ()
  "Synthesise Cmd-V into whatever app has focus.
In-process via `ns-do-applescript', so macOS asks for Emacs.app to control
System Events (and needs Accessibility permission) the first time."
  (condition-case err
      (ns-do-applescript
       "tell application \"System Events\" to keystroke \"v\" using command down")
    (error (message "scratchpad: paste failed: %s" (error-message-string err)))))

(defun scratchpad--paste-timed-out ()
  (setq scratchpad--paste-timer nil)
  (message "scratchpad: focus never left Emacs; not pasting"))

(defun scratchpad--paste-when-unfocused ()
  "Paste now if focus has left Emacs, else wait for it.
The wait ends in `scratchpad--watch-focus' or `scratchpad--paste-timed-out'."
  (if (not (scratchpad--emacs-focused-p))
      (scratchpad--send-paste)
    (when scratchpad--paste-timer (cancel-timer scratchpad--paste-timer))
    (setq scratchpad--paste-timer
          (run-at-time scratchpad-paste-timeout nil #'scratchpad--paste-timed-out))))

(defun scratchpad--close (&optional paste)
  "Delete the pad's frame and return focus to the calling window.
With PASTE, also paste the copied text there: by `yank' when the caller is
an Emacs frame, otherwise by Cmd-V once focus has actually left Emacs."
  (let* ((buffer (scratchpad--buffer))
         (caller (buffer-local-value 'scratchpad--caller-window buffer))
         (caller-frame (buffer-local-value 'scratchpad--caller-frame buffer))
         (frame (scratchpad--frame)))
    (when (frame-live-p frame)
      (set-frame-parameter frame 'scratchpad-armed nil)
      (delete-frame frame))
    (cond
     ;; Summoned from Emacs: no keystroke needed, yank into that frame.
     ((frame-live-p caller-frame)
      (select-frame-set-input-focus caller-frame)
      (when paste
        (with-selected-window (frame-selected-window caller-frame)
          (condition-case err (yank)
            (error (message "scratchpad: paste failed: %s"
                            (error-message-string err)))))))
     ((and caller (file-executable-p scratchpad-helper))
      (let ((proc (start-process "scratchpad-return" nil
                                 scratchpad-helper "return" caller)))
        ;; Once AeroSpace has moved focus, paste (or wait until it has left
        ;; Emacs -- macOS may briefly hand it to another Emacs frame first).
        (when paste
          (set-process-sentinel
           proc (lambda (p _event)
                  (when (memq (process-status p) '(exit signal))
                    (scratchpad--paste-when-unfocused))))))))))

;;; Commands

(defun scratchpad/summon (&optional caller)
  "Open the pad on the clipboard, replacing whatever was in it."
  (interactive)
  (scratchpad--open caller t))

(defun scratchpad/restore (&optional caller)
  "Open the pad on its previous contents, clipboard untouched."
  (interactive)
  (scratchpad--open caller nil))

(defun scratchpad/dismiss ()
  "Stash the pad and close it, leaving the clipboard alone.
Also what happens when the pad loses focus."
  (interactive)
  (when (scratchpad--frame)
    (scratchpad--stash)
    (scratchpad--close nil)))

(defun scratchpad/copy-and-close (&optional paste)
  "Copy the region, or the whole pad, then stash and close it."
  (interactive)
  (let ((text (if (use-region-p)
                  (buffer-substring-no-properties (region-beginning) (region-end))
                (buffer-substring-no-properties (point-min) (point-max)))))
    (unless (string-empty-p text) (kill-new text))
    (scratchpad--stash)
    (scratchpad--close paste)))

(defun scratchpad/copy-close-and-paste ()
  "Like \\[scratchpad/copy-and-close], and paste into the window you came from.
Separate from ZZ on purpose: use it when the target is a plain empty
field, and ZZ when you would rather place the paste yourself."
  (interactive)
  (scratchpad/copy-and-close t))

(defun scratchpad--history-label (file)
  (let ((stamp (file-name-base file))
        (head (with-temp-buffer
                (insert-file-contents file nil 0 200)
                (goto-char (point-min))
                (string-trim (buffer-substring-no-properties
                              (point) (line-end-position))))))
    (format "%s  %s" (replace-regexp-in-string "T" " " stamp) head)))

(defun scratchpad/history ()
  "Replace the pad with an earlier stash, chosen by completion.
The current contents are stashed first, so this is never destructive."
  (interactive)
  (let* ((files (scratchpad--stash-files))
         (candidates (mapcar (lambda (f) (cons (scratchpad--history-label f) f)) files)))
    (unless candidates (user-error "No scratchpad history yet"))
    (let ((file (cdr (assoc (completing-read "Scratchpad: " candidates nil t)
                            candidates))))
      (with-current-buffer (scratchpad--buffer)
        (scratchpad--stash)
        (erase-buffer)
        (insert-file-contents file)
        (setq scratchpad--pristine-text (buffer-string))
        (goto-char (point-min))))))
