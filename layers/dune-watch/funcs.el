;;; funcs.el --- dune-watch layer functions -*- lexical-binding: t -*-

(require 'term)
(require 'compile)

(declare-function projectile-project-root "projectile")
(declare-function evil-local-set-key "evil-core")
(declare-function vi-tilde-fringe-mode "vi-tilde-fringe")

;;; Locating the workspace

(defun dune-watch--topmost-containing (file dir)
  "Return the outermost ancestor of DIR containing FILE, or nil."
  (let ((found nil) (d dir))
    (while (and d (setq d (locate-dominating-file d file)))
      (setq found d)
      (let ((parent (file-name-directory (directory-file-name d))))
        (setq d (unless (equal (file-truename parent) (file-truename d))
                  parent))))
    found))

(defun dune-watch/workspace-root ()
  "Return the dune workspace root for `default-directory', or nil.
Prefers the nearest `dune-workspace', then the *outermost* `dune-project'
-- which is closer to how dune itself picks a root in a nested tree, so
one watch process covers the whole thing."
  (when-let* ((root (or (locate-dominating-file default-directory "dune-workspace")
                        (dune-watch--topmost-containing "dune-project"
                                                        default-directory)
                        (and (fboundp 'projectile-project-root)
                             (projectile-project-root)))))
    (expand-file-name root)))

(defvar-local dune-watch--cached-root 'unset
  "Memoised workspace root for this buffer, or nil if there is none.
The mode-line indicator runs on every redisplay and would otherwise walk
the directory tree to the filesystem root each time.  Stale if you create
a `dune-project' above an already-open buffer; call `(dune-watch/root t)'.")

(defun dune-watch/root (&optional refresh)
  "Workspace root for the current buffer, or nil.  With REFRESH, recompute."
  (when (or refresh (eq dune-watch--cached-root 'unset))
    (setq dune-watch--cached-root (funcall dune-watch-root-function)))
  dune-watch--cached-root)

(defun dune-watch--root ()
  (or (dune-watch/root)
      (user-error "No dune workspace above %s" default-directory)))

(defun dune-watch/default-buffer-name (root)
  (format "*dune watch for %s*"
          (file-name-nondirectory (directory-file-name root))))

(defun dune-watch/buffer (&optional root)
  "Return the watch buffer for ROOT (default: this buffer's workspace), or nil."
  (when-let* ((root (or root (dune-watch/root))))
    (get-buffer (funcall dune-watch-buffer-name-function root))))

(defun dune-watch/live-p (&optional root)
  (when-let* ((buf (dune-watch/buffer root)))
    (and (get-buffer-process buf) t)))

;;; Error navigation

(defun dune-watch--setup-errors ()
  "Enable compilation error parsing in the current term buffer.
Only reads text term.el has already rendered, so colour, clearing and
the progress display are untouched."
  ;; Just `ocaml' -- the default alist is a few dozen patterns, and dune's
  ;; progress lines and build spam trip several of them.
  (setq-local compilation-error-regexp-alist '(ocaml))
  (compilation-shell-minor-mode 1)
  ;; ;; `compilation-setup' turns font-lock on.  term.el colours its output
  ;; ;; with text properties it manages itself, and font-lock strips those
  ;; ;; when it refontifies.  Parsing does not need font-lock:
  ;; ;; `compilation-next-error' calls `compilation--ensure-parse' on demand.
  ;; ;; If colours look right without this, drop it -- see the notes.
  ;; (font-lock-mode -1)
  ;; `compilation-shell-minor-mode' leaves RET alone on purpose -- a shell
  ;; needs it to send input.  Nothing is ever typed here, so take it.
  ;; `evil-local-set-key' rather than `local-set-key', which would mutate
  ;; the shared `term-mode-map'.
  (when (fboundp 'evil-local-set-key)
    (evil-local-set-key 'normal (kbd "RET") #'compile-goto-error)
    (evil-local-set-key 'motion (kbd "RET") #'compile-goto-error)))

;;; Status

(defvar-local dune-watch--state nil
  "Cons of (SYMBOL . ERROR-COUNT): `building', `success' or `error'.")

(defun dune-watch--note-status (proc string)
  "Read dune's verdict off raw output before term.el renders it."
  (when (buffer-live-p (process-buffer proc))
    (with-current-buffer (process-buffer proc)
      (setq dune-watch--state
            (cond
             ;; Not the settle message: dune woke up and is working.
             ((not (string-match-p "waiting for filesystem changes" string))
              '(building . 0))
             ((string-match "Had \\([0-9]+\\) errors?" string)
              (cons 'error (string-to-number (match-string 1 string))))
             (t '(success . 0))))
      (force-mode-line-update t))))

(defun dune-watch--track-status (buf)
  ;; :before on term.el's own filter rather than replacing it -- the raw
  ;; string still carries the SGR escapes, which is why the patterns above
  ;; avoid anchoring or spanning the coloured words.
  (when-let* ((proc (get-buffer-process buf)))
    (add-function :before (process-filter proc) #'dune-watch--note-status)))

(defun dune-watch--mode-line ()
  (if-let* ((buf (dune-watch/buffer))
            ((get-buffer-process buf)))
      (pcase (buffer-local-value 'dune-watch--state buf)
        (`(success . ,_) (propertize " dune:ok" 'face 'success))
        (`(error . ,n)   (propertize (format " dune:%d" n) 'face 'error))
        (_               (propertize " dune:…" 'face 'warning)))
    ""))

;;; Commands

(defun dune-watch--term-name (name)
  "Strip the earmuffs from NAME; `make-term' adds its own."
  (string-trim name "\\*" "\\*"))

(defun dune-watch/start ()
  "Start or restart the watching build for this workspace.
Runs dune on a pty under `term-mode', so its output looks exactly as it
does in a shell.  `make-term' creates the buffer without displaying it."
  (interactive)
  (let* ((root (dune-watch--root))
         (name (funcall dune-watch-buffer-name-function root))
         (default-directory root))
    ;; `make-term' returns an existing buffer untouched if its process is
    ;; still live, so a restart has to clear the way first.
    (when-let* ((old (get-buffer name)))
      (when-let* ((proc (get-buffer-process old)))
        (set-process-query-on-exit-flag proc nil)
        (delete-process proc))
      (with-current-buffer old
        (let ((inhibit-read-only t)) (erase-buffer))))
    (let ((buf (make-term (dune-watch--term-name name)
                          shell-file-name nil "-c" dune-watch-command)))
      (with-current-buffer buf
        (setq buffer-read-only t)
        (when (fboundp 'evil-set-initial-state)
          (evil-motion-state))
        ;; The `shell' layer hooks `term-mode' to drop the tilde fringe; do
        ;; it here so this layer doesn't depend on it.  Runs after
        ;; `make-term', so after the globalized mode has switched itself on.
        (when (fboundp 'vi-tilde-fringe-mode)
          (vi-tilde-fringe-mode -1))
        ;; Nothing in term.el or Evil's motion state binds `q', so it fell
        ;; through to `self-insert-command' in a read-only buffer.
        (when (fboundp 'evil-local-set-key)
          (evil-local-set-key 'motion (kbd "q") #'quit-window)
          (evil-local-set-key 'normal (kbd "q") #'quit-window))
        ;; Line mode, not the `ansi-term' default of char mode: nothing is
        ;; ever typed here, and line mode leaves Evil's normal-state motions
        ;; and search working.  Output still goes through the full terminal
        ;; emulator either way -- the mode only governs input.  `C-c C-k'
        ;; switches to char mode if you do want to interact.
        (term-line-mode)
        (setq-local term-buffer-maximum-size dune-watch-scrollback)
        ;; The emulator hard-wraps at the pty width, inserting real newlines
        ;; mid-line.  A wrapped `File "...", line N, characters ...:' header
        ;; no longer matches, and dune's paths are long enough for this to
        ;; bite on a narrow window.  This keeps logical lines intact.
        (setq-local term-suppress-hard-newline t)
        (when dune-watch-error-navigation
          (dune-watch--setup-errors))
        (setq dune-watch--state '(building . 0))
        (dune-watch--track-status buf))
      ;; `next-error-find-buffer' prefers buffers visible in a window, so a
      ;; normally hidden one has to be nominated by hand.
      (setq next-error-last-buffer buf)
      (force-mode-line-update t)
      (message "dune watch: %s" root)
      buf)))

(defun dune-watch/stop ()
  "Stop this workspace's watching build."
  (interactive)
  (let* ((buf (or (dune-watch/buffer)
                  (user-error "No dune watch for this workspace")))
         (proc (or (get-buffer-process buf)
                   (user-error "No live process in %s" (buffer-name buf)))))
    ;; SIGINT to the pty's foreground group -- the same thing `C-c' does in
    ;; a shell, so dune shuts down the way it normally would.
    (interrupt-process proc)))

(defun dune-watch/toggle ()
  "Start the watch if it is not running, otherwise stop it."
  (interactive)
  (if (dune-watch/live-p) (dune-watch/stop) (dune-watch/start)))

(defun dune-watch/show ()
  "Display this workspace's watch buffer in the current window.
Plain `switch-to-buffer' is not enough: window-purpose advises it and
enforces one purpose per window, pushing the buffer into a split.  An
overriding action outranks purpose."
  (interactive)
  (let ((buf (or (dune-watch/buffer)
                 (user-error "No dune watch for this workspace"))))
    (setq next-error-last-buffer buf)
    (let ((display-buffer-overriding-action
           '(display-buffer-same-window . ((inhibit-same-window . nil)))))
      (pop-to-buffer buf))))

(defun dune-watch/promote ()
  "Promote pending expect-test corrections in this workspace."
  (interactive)
  (let* ((root (dune-watch--root))
         (default-directory root))
    ;; Through `opam exec' like `dune-watch-command', so a project-local
    ;; switch's dune is the one that runs.
    (if (zerop (call-process "opam" nil nil nil "exec" "--" "dune" "promote"))
        (let ((n 0))
          ;; Only reload buffers dune actually rewrote.
          ;; `verify-visited-file-modtime' is a stat against the modtime
          ;; Emacs recorded when it last read the file -- no re-read, so
          ;; unchanged buffers cost nothing.
          (dolist (buf (buffer-list))
            (with-current-buffer buf
              (when (and buffer-file-name
                         (not (buffer-modified-p))
                         (file-exists-p buffer-file-name)
                         (not (verify-visited-file-modtime buf))
                         (string-prefix-p root (expand-file-name buffer-file-name)))
                (revert-buffer t t t)
                (cl-incf n))))
          (message "dune: promoted (%d buffer%s reloaded)" n (if (= n 1) "" "s")))
      (message "dune: promote failed"))))
