;;; funcs.el --- navid-swift-autobuild layer functions -*- lexical-binding: t -*-

(require 'compile)

(defun navid-swift-autobuild/package-root (&optional file)
  "Root directory of the SwiftPM package containing FILE, or nil."
  (when-let* ((f (or file buffer-file-name)))
    (locate-dominating-file f "Package.swift")))

(defun navid-swift-autobuild--subcommand (command)
  "The SwiftPM verb in COMMAND (\"build\", \"test\", ...), for naming things.
Falls back to \"build\" so a hand-rolled `navid-swift-autobuild-command' with
flags in front of the verb still lands in a sensibly named buffer."
  (if (string-match "\\bswift\\s-+\\([a-z-]+\\)" command)
      (match-string 1 command)
    "build"))

(defun navid-swift-autobuild--buffer-name (root)
  "Name of the single status buffer for the package at ROOT.
One buffer per package, shared by every command: the on-save run and the
explicit `SPC m c c' / `SPC m t t' all land here, so there is one place to
look and one thing to bury.  A consequence worth knowing: starting either
interrupts whatever the other had running, since it is now the same
compilation buffer."
  (format "*swift status for %s*"
          (file-name-nondirectory (directory-file-name root))))

(defun navid-swift-autobuild--status-set (text face)
  (setq navid-swift-autobuild--status
        (concat " " (propertize text 'face face)))
  (force-mode-line-update t))

(defun navid-swift-autobuild--run (command &optional root)
  "Run COMMAND at ROOT, or at the current buffer's package root."
  (let ((root (or root (navid-swift-autobuild/package-root))))
    (unless root (user-error "Not inside a Swift package"))
    (let* ((default-directory root)
           (subcommand (navid-swift-autobuild--subcommand command))
           (bufname (navid-swift-autobuild--buffer-name root))
           ;; Interrupt an in-flight build rather than asking about it --
           ;; the newest save is the one that matters.
           (compilation-always-kill t)
           (compilation-ask-about-save nil)
           ;; ...and save nothing.  `compilation-start' otherwise calls
           ;; `(save-some-buffers t)', which writes every modified buffer.
           ;; Two things go wrong with that here.  Each save fires
           ;; `after-save-hook', scheduling an on-save run that -- now that
           ;; every command shares one buffer -- interrupts the command you
           ;; just asked for.  And saving a Swift buffer triggers
           ;; `lsp-format-buffer', a *synchronous* request to sourcekit-lsp,
           ;; blocking Emacs inside `compilation-start'.  Saving is already
           ;; what starts a run, so a run has no business saving.
           (compilation-save-buffers-predicate (lambda () nil))
           (compilation-scroll-output 'first-error)
           ;; SwiftPM animates its progress line (ESC[2K + CR, collapsed by
           ;; `comint-carriage-motion') only when TERM names a real terminal
           ;; -- and a windowed Emacs hands subprocesses TERM=dumb, which
           ;; gets the verbose one-line-per-file log instead.  This goes in
           ;; `compilation-environment' rather than a `process-environment'
           ;; let-binding because compile.el stores it buffer-locally, so
           ;; `g' (recompile) in the build buffer reuses it; a let-binding
           ;; would be long gone by then and `g' would quietly fall back to
           ;; the verbose form.

           (compilation-environment '("TERM=xterm-256color"))

           ;; Never steal a window -- not on save, not on failure.  This has
           ;; to be `display-buffer-overriding-action' rather than the more
           ;; obvious `display-buffer-alist': Spacemacs runs window-purpose,
           ;; which sets the overriding action to `purpose--action-function',
           ;; and `display-buffer' consults the overriding action BEFORE the
           ;; alist -- so an alist entry never gets a say and the buffer pops
           ;; up anyway.  A build buffer already on screen is unaffected;
           ;; this only prevents new windows.
           (display-buffer-overriding-action
            '(display-buffer-no-window . ((allow-no-window . t)))))
      (navid-swift-autobuild--status-set (format "swift %s…" subcommand)
                                         'warning)
      (compilation-start command nil (lambda (_mode) bufname)))))

(defun navid-swift-autobuild/build ()
  "Build the Swift package around point, into its build buffer."
  (interactive)
  (navid-swift-autobuild--run navid-swift-autobuild-command))

(defun navid-swift-autobuild/test ()
  "Run the Swift package's tests, into the package's status buffer."
  (interactive)
  (navid-swift-autobuild--run "swift test -q"))

(defun navid-swift-autobuild/set-command (command)
  "Choose the COMMAND run on save, from `navid-swift-autobuild-commands'.

Only the on-save command changes; `navid-swift-autobuild/build' and
`navid-swift-autobuild/test' keep running what their names say.  All
commands share the package's one status buffer (see
`navid-swift-autobuild--buffer-name'), so the next run replaces this
one's output."
  (interactive
   (list (completing-read
          (format "Run on save (now: %s): " navid-swift-autobuild-command)
          navid-swift-autobuild-commands
          nil nil nil nil navid-swift-autobuild-command)))
  (setq navid-swift-autobuild-command command)
  ;; The indicator still shows the previous command's verdict, which is now
  ;; about something you are no longer running.  Blank it until the next save.
  (navid-swift-autobuild--status-set "" 'default)
  (message "On save: %s" command))

(defun navid-swift-autobuild/show-buffer ()
  "Display the status buffer for the package around point."
  (interactive)
  (let* ((root (or (navid-swift-autobuild/package-root)
                   (user-error "Not inside a Swift package")))
         (name (navid-swift-autobuild--buffer-name root)))
    ;; Show it in the window you asked from rather than splitting the frame.
    ;; Plain `switch-to-buffer' is not enough: window-purpose advises it and
    ;; enforces one purpose per window, so a compilation buffer gets pushed
    ;; into a split.  An overriding action outranks purpose (see
    ;; `navid-swift-autobuild--run' for the same problem in reverse).
    (let ((display-buffer-overriding-action
           '(display-buffer-same-window . ((inhibit-same-window . nil)))))
      (pop-to-buffer (or (get-buffer name)
                         (user-error "Nothing has run for %s yet" name))))))

(defun navid-swift-autobuild--finished (buffer msg)
  "Record the outcome of BUFFER's run in the mode line.
Nothing is ever displayed: runs happen in the background and the mode-line
indicator is the whole notification.  Read the log by selecting the
`*swift status for ...*' buffer, or with `navid-swift-autobuild/show-buffer'."
  (when (string-prefix-p "*swift status for " (buffer-name buffer))
    (cond
     ;; A newer save superseded this build; leave the running indicator
     ;; alone rather than flashing a failure that nobody caused.
     ((string-match-p "interrupt" msg))
     ((string-match-p "\\`finished" msg)
      (navid-swift-autobuild--status-set "swift ✓" 'success))
     (t
      (navid-swift-autobuild--status-set "swift ✗" 'error)))))

(defun navid-swift-autobuild--after-save ()
  (when-let* (((derived-mode-p 'swift-mode))
              (root (navid-swift-autobuild/package-root)))
    (when (timerp navid-swift-autobuild--timer)
      (cancel-timer navid-swift-autobuild--timer))
    (setq navid-swift-autobuild--timer
          (run-at-time navid-swift-autobuild-delay nil
                       #'navid-swift-autobuild--run
                       navid-swift-autobuild-command root))))

(define-minor-mode navid-swift-autobuild-mode
  "Rebuild the enclosing Swift package whenever a Swift file is saved."
  :global t :lighter "" :group 'tools
  (if navid-swift-autobuild-mode
      (progn
        (add-hook 'after-save-hook #'navid-swift-autobuild--after-save)
        (add-to-list 'global-mode-string 'navid-swift-autobuild--status t))
    (remove-hook 'after-save-hook #'navid-swift-autobuild--after-save)
    (setq global-mode-string
          (delq 'navid-swift-autobuild--status global-mode-string))
    (when (timerp navid-swift-autobuild--timer)
      (cancel-timer navid-swift-autobuild--timer))
    (navid-swift-autobuild--status-set "" 'default)))

(defun navid-swift-autobuild--defer-fontification ()
  "Fontify the status buffer in idle time rather than during redisplay.

font-lock is lazy: jit-lock only colours text that is actually on screen,
and by default it does that work *during redisplay*, on the only thread
Emacs has.  So a visible status buffer taking a few hundred diagnostics
blocks input for as long as it takes to fontify them -- which is why
hiding the buffer is dramatically faster.  Deferring hands that work to
the idle timer instead, where input pre-empts it: text appears at once,
briefly unfontified, and colours in when you pause.

Nothing is dropped -- this changes only *when* the colouring happens."
  (when (string-prefix-p "*swift status for " (buffer-name))
    (setq-local jit-lock-defer-time 0.1)))
