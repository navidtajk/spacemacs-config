;; -*- mode: emacs-lisp; lexical-binding: t -*-
;; This file is loaded by Spacemacs at startup.
;; It must be stored in your home directory.

(defun dotspacemacs/layers ()
  "Layer configuration:
This function should only modify configuration layer settings."
  (setq-default
   ;; Base distribution to use. This is a layer contained in the directory
   ;; `+distribution'. For now available distributions are `spacemacs-base'
   ;; or `spacemacs'. (default 'spacemacs)
   dotspacemacs-distribution 'spacemacs

   ;; Lazy installation of layers (i.e. layers are installed only when a file
   ;; with a supported type is opened). Possible values are `all', `unused'
   ;; and `nil'. `unused' will lazy install only unused layers (i.e. layers
   ;; not listed in variable `dotspacemacs-configuration-layers'), `all' will
   ;; lazy install any layer that support lazy installation even the layers
   ;; listed in `dotspacemacs-configuration-layers'. `nil' disable the lazy
   ;; installation feature and you have to explicitly list a layer in the
   ;; variable `dotspacemacs-configuration-layers' to install it.
   ;; (default 'unused)
   dotspacemacs-enable-lazy-installation 'unused

   ;; If non-nil then Spacemacs will ask for confirmation before installing
   ;; a layer lazily. (default t)
   dotspacemacs-ask-for-lazy-installation t

   ;; List of additional paths where to look for configuration layers.
   ;; Paths must have a trailing slash (i.e. "~/.mycontribs/")
   dotspacemacs-configuration-layer-path '()

   ;; List of configuration layers to load.
   dotspacemacs-configuration-layers
   '(lua
     python
     html
     toml
     yaml
     (javascript :variables
                 javascript-backend 'lsp
                 javascript-fmt-tool 'prettier
                 javascript-fmt-on-save t)
     (typescript :variables
                 typescript-backend 'lsp
                 typescript-fmt-tool 'prettier
                 typescript-fmt-on-save t
                 )
     c-c++
     ;; ----------------------------------------------------------------
     ;; Example of useful layers you may want to use right away.
     ;; Uncomment some layer names and press `SPC f e R' (Vim style) or
     ;; `M-m f e R' (Emacs style) to install them.
     ;; ----------------------------------------------------------------
     auto-completion
     ;; themes-megapack
     ;; better-defaults
     emacs-lisp
     git
     ivy
     lsp
     ;; markdown
     multiple-cursors
     org
     (swift :variables swift-backend 'lsp)
     (shell :variables
            shell-default-height 30
            shell-default-position 'bottom)
     spell-checking
     syntax-checking
     ;; version-control
     pdf
     (latex :variables
            latex-build-command "LatexMk"
            latex-enable-auto-fill t
            latex-enable-folding t
            latex-view-with-pdf-tools nil)
     bibtex
     (treemacs :packages nil)
     (cmake :variables cmake-backend 'lsp)
     (ocaml :variables ocaml-format-on-save t)
     navid-swift
     navid-swift-autobuild
     (dune-watch :variables
                 ;; Use `opam exec` so that any switches in the project
                 ;; directory resolve correctly (e.g. a project using oxcaml)
                 ;; TODO: Automatically prepend "opam exec -- " to the command variable
                 dune-watch-command "opam exec -- dune build @default @runtest @check --watch"
                 dune-watch-error-navigation t
                 dune-watch-mode-line t)
     osx
     (scratchpad :variables
                 scratchpad-area-fraction 0.15
                 scratchpad-text-ratio 1.2
                 scratchpad-background 15)
     )



   ;; List of additional packages that will be installed without being wrapped
   ;; in a layer (generally the packages are installed only and should still be
   ;; loaded using load/require/use-package in the user-config section below in
   ;; this file). If you need some configuration for these packages, then
   ;; consider creating a layer. You can also put the configuration in
   ;; `dotspacemacs/user-config'. To use a local version of a package, use the
   ;; `:location' property: '(your-package :location "~/path/to/your-package/")
   ;; Also include the dependencies as they will not be resolved automatically.
   dotspacemacs-additional-packages '(
                                      popper
                                      cdlatex
                                      ;; '(company-posframe)
                                      ;; ghostel
                                      nerd-icons-dired
                                      (org :location "~/src/org-mode/lisp")
                                      )

   ;; A list of packages that cannot be updated.
   dotspacemacs-frozen-packages '()

   ;; A list of packages that will not be installed and loaded.
   ;; code-review (git layer) is unmaintained and requires the standalone
   ;; `emacsql-sqlite' package, which was merged into `emacsql' and no longer
   ;; exists separately on MELPA -- so the dependency resolves to nil and the
   ;; install dies with (wrong-type-argument package-desc nil). Magit and forge
   ;; still cover everything else in the layer.
   ;; lsp-origami pulls in the unmaintained origami, which requires the deprecated `cl'.
   ;; persp-mode/eyebrowse are Spacemacs' layouts (SPC l) and workspaces (SPC l w),
   ;; unused here -- AeroSpace workspaces fill that role -- and they kept copying or
   ;; restoring stale window layouts into new frames (scratchpad, emacsclient -c).
   ;; treemacs-persp only bridges treemacs to persp-mode.
   dotspacemacs-excluded-packages '(code-review merlin merlin-eldoc flycheck-ocaml lsp-origami
                                                persp-mode eyebrowse treemacs-persp)

   ;; Defines the behaviour of Spacemacs when installing packages.
   ;; Possible values are `used-only', `used-but-keep-unused' and `all'.
   ;; `used-only' installs only explicitly used packages and deletes any unused
   ;; packages as well as their unused dependencies. `used-but-keep-unused'
   ;; installs only the used packages but won't delete unused ones. `all'
   ;; installs *all* packages supported by Spacemacs and never uninstalls them.
   ;; (default is `used-only')
   dotspacemacs-install-packages 'used-only))

(defun dotspacemacs/init ()
  "Initialization:
This function is called at the very beginning of Spacemacs startup,
before layer configuration.
It should only modify the values of Spacemacs settings."
  ;; This setq-default sexp is an exhaustive list of all the supported
  ;; spacemacs settings.
  (setq-default
   ;; Maximum allowed time in seconds to contact an ELPA repository.
   ;; (default 5)
   dotspacemacs-elpa-timeout 5

   ;; Set `gc-cons-threshold' and `gc-cons-percentage' when startup finishes.
   ;; This is an advanced option and should not be changed unless you suspect
   ;; performance issues due to garbage collection operations.
   ;; (default '(100000000 0.1))
   dotspacemacs-gc-cons '(100000000 0.1)

   ;; Set `read-process-output-max' when startup finishes.
   ;; This defines how much data is read from a foreign process.
   ;; Setting this >= 1 MB should increase performance for lsp servers
   ;; in emacs 27.
   ;; (default (* 1024 1024))
   dotspacemacs-read-process-output-max (* 1024 1024)

   ;; If non-nil then Spacelpa repository is the primary source to install
   ;; a locked version of packages. If nil then Spacemacs will install the
   ;; latest version of packages from MELPA. Spacelpa is currently in
   ;; experimental state please use only for testing purposes.
   ;; (default nil)
   dotspacemacs-use-spacelpa nil

   ;; If non-nil then verify the signature for downloaded Spacelpa archives.
   ;; (default t)
   dotspacemacs-verify-spacelpa-archives t

   ;; If non-nil then spacemacs will check for updates at startup
   ;; when the current branch is not `develop'. Note that checking for
   ;; new versions works via git commands, thus it calls GitHub services
   ;; whenever you start Emacs. (default nil)
   dotspacemacs-check-for-update nil

   ;; If non-nil, a form that evaluates to a package directory. For example, to
   ;; use different package directories for different Emacs versions, set this
   ;; to `emacs-version'. (default 'emacs-version)
   dotspacemacs-elpa-subdirectory 'emacs-version

   ;; One of `vim', `emacs' or `hybrid'.
   ;; `hybrid' is like `vim' except that `insert state' is replaced by the
   ;; `hybrid state' with `emacs' key bindings. The value can also be a list
   ;; with `:variables' keyword (similar to layers). Check the editing styles
   ;; section of the documentation for details on available variables.
   ;; (default 'vim)
   dotspacemacs-editing-style 'hybrid

   ;; If non-nil show the version string in the Spacemacs buffer. It will
   ;; appear as (spacemacs version)@(emacs version)
   ;; (default t)
   dotspacemacs-startup-buffer-show-version t

   ;; Specify the startup banner. Default value is `official', it displays
   ;; the official spacemacs logo. An integer value is the index of text
   ;; banner, `random' chooses a random text banner in `core/banners'
   ;; directory. A string value must be a path to an image format supported
   ;; by your Emacs build.
   ;; If the value is nil then no banner is displayed. (default 'official)
   dotspacemacs-startup-banner 'official

   ;; Scale factor controls the scaling (size) of the startup banner. Default
   ;; value is `auto' for scaling the logo automatically to fit all buffer
   ;; contents, to a maximum of the full image height and a minimum of 3 line
   ;; heights. If set to a number (int or float) it is used as a constant
   ;; scaling factor for the default logo size.
   dotspacemacs-startup-banner-scale 'auto

   ;; List of items to show in startup buffer or an association list of
   ;; the form `(list-type . list-size)`. If nil then it is disabled.
   ;; Possible values for list-type are:
   ;; `recents' `recents-by-project' `bookmarks' `projects' `agenda' `todos'.
   ;; List sizes may be nil, in which case
   ;; `spacemacs-buffer-startup-lists-length' takes effect.
   ;; The exceptional case is `recents-by-project', where list-type must be a
   ;; pair of numbers, e.g. `(recents-by-project . (7 .  5))', where the first
   ;; number is the project limit and the second the limit on the recent files
   ;; within a project.
   dotspacemacs-startup-lists '((recents . 5)
                                (projects . 7))

   ;; True if the home buffer should respond to resize events. (default t)
   dotspacemacs-startup-buffer-responsive t

   ;; Show numbers before the startup list lines. (default t)
   dotspacemacs-show-startup-list-numbers t

   ;; The maximum delay in seconds between number key presses. (default 0.4)
   dotspacemacs-startup-buffer-multi-digit-delay 0.4

   ;; If non-nil, show file icons for entries and headings on Spacemacs home buffer.
   ;; This has no effect in terminal or if "nerd-icons" package or the font
   ;; is not installed. (default nil)
   dotspacemacs-startup-buffer-show-icons nil

   ;; Default major mode for a new empty buffer. Possible values are mode
   ;; names such as `text-mode'; and `nil' to use Fundamental mode.
   ;; (default `text-mode')
   dotspacemacs-new-empty-buffer-major-mode 'text-mode

   ;; Default major mode of the scratch buffer (default `text-mode')
   dotspacemacs-scratch-mode 'text-mode

   ;; If non-nil, *scratch* buffer will be persistent. Things you write down in
   ;; *scratch* buffer will be saved and restored automatically.
   dotspacemacs-scratch-buffer-persistent nil

   ;; If non-nil, `kill-buffer' on *scratch* buffer
   ;; will bury it instead of killing.
   dotspacemacs-scratch-buffer-unkillable nil

   ;; Initial message in the scratch buffer, such as "Welcome to Spacemacs!"
   ;; (default nil)
   dotspacemacs-initial-scratch-message nil

   ;; List of themes, the first of the list is loaded when spacemacs starts.
   ;; Press `SPC T n' to cycle to the next theme in the list (works great
   ;; with 2 themes variants, one dark and one light). A theme from external
   ;; package can be defined with `:package', or a theme can be defined with
   ;; `:location' to download the theme package, refer the themes section in
   ;; DOCUMENTATION.org for the full theme specifications.
   dotspacemacs-themes '(spacemacs-dark
                         spacemacs-light)

   ;; Set the theme for the Spaceline. Supported themes are `spacemacs',
   ;; `all-the-icons', `custom', `doom', `vim-powerline' and `vanilla'. The
   ;; first three are spaceline themes. `doom' is the doom-emacs mode-line.
   ;; `vanilla' is default Emacs mode-line. `custom' is a user defined themes,
   ;; refer to the DOCUMENTATION.org for more info on how to create your own
   ;; spaceline theme. Value can be a symbol or list with additional properties.
   ;; (default '(spacemacs :separator wave :separator-scale 1.5))
   dotspacemacs-mode-line-theme '(spacemacs :separator nil)

   ;; If non-nil the cursor color matches the state color in GUI Emacs.
   ;; (default t)
   dotspacemacs-colorize-cursor-according-to-state t

   ;; Default font or prioritized list of fonts. This setting has no effect when
   ;; running Emacs in terminal. The font set here will be used for `default' and
   ;; `fixed-pitch' faces. The `:size' can be specified as
   ;; a non-negative integer (pixel size), or a floating-point (point size).
   ;; Point size is recommended, because it's device independent. (default 10.0)
   ;; Prioritized list: the first family that `find-font' resolves wins.
   ;; Source Code Pro is NOT installed by default on macOS -- when the family
   ;; is missing, Spacemacs silently keeps the fallback font and :size never
   ;; applies. Menlo ships with macOS, so it guarantees the size takes effect;
   ;; install Source Code Pro (brew install --cask font-source-code-pro) and
   ;; it will be picked up automatically on the next restart.
   dotspacemacs-default-font '(
                               ("Menlo"
                                :size 14.0
                                :weight normal
                                :width normal))

   ;; Default icons font, it can be `all-the-icons' or `nerd-icons'.
   dotspacemacs-default-icons-font 'all-the-icons

   ;; The leader key (default "SPC")
   dotspacemacs-leader-key "SPC"

   ;; The key used for Emacs commands `M-x' (after pressing on the leader key).
   ;; (default "SPC")
   dotspacemacs-emacs-command-key "SPC"

   ;; The key used for Vim Ex commands (default ":")
   dotspacemacs-ex-command-key ":"

   ;; The leader key accessible in `emacs state' and `insert state'
   ;; (default "M-m")
   dotspacemacs-emacs-leader-key "M-m"

   ;; Major mode leader key is a shortcut key which is the equivalent of
   ;; pressing `<leader> m`. Set it to `nil` to disable it. (default ",")
   dotspacemacs-major-mode-leader-key ","

   ;; Major mode leader key accessible in `emacs state' and `insert state'.
   ;; (default "C-M-m" for terminal mode, "M-<return>" for GUI mode).
   ;; Thus M-RET should work as leader key in both GUI and terminal modes.
   ;; C-M-m also should work in terminal mode, but not in GUI mode.
   ;; Not `(if window-system ...)': the daemon evaluates this once with no GUI
   ;; frame, so it was always "C-M-m" anyway. C-M-m works in GUI and terminal.
   dotspacemacs-major-mode-emacs-leader-key "C-M-m"

   ;; These variables control whether separate commands are bound in the GUI to
   ;; the key pairs `C-i', `TAB' and `C-m', `RET'.
   ;; Setting it to a non-nil value, allows for separate commands under `C-i'
   ;; and TAB or `C-m' and `RET'.
   ;; In the terminal, these pairs are generally indistinguishable, so this only
   ;; works in the GUI. (default nil)
   dotspacemacs-distinguish-gui-tab nil

   ;; Name of the default layout (default "Default")
   dotspacemacs-default-layout-name "Default"

   ;; If non-nil the default layout name is displayed in the mode-line.
   ;; (default nil)
   dotspacemacs-display-default-layout nil

   ;; If non-nil then the last auto saved layouts are resumed automatically upon
   ;; start. (default nil)
   dotspacemacs-auto-resume-layouts nil

   ;; If non-nil, auto-generate layout name when creating new layouts. Only has
   ;; effect when using the "jump to layout by number" commands. (default nil)
   dotspacemacs-auto-generate-layout-names nil

   ;; Size (in MB) above which spacemacs will prompt to open the large file
   ;; literally to avoid performance issues. Opening a file literally means that
   ;; no major mode or minor modes are active. (default is 1)
   dotspacemacs-large-file-size 1

   ;; Location where to auto-save files. Possible values are `original' to
   ;; auto-save the file in-place, `cache' to auto-save the file to another
   ;; file stored in the cache directory and `nil' to disable auto-saving.
   ;; (default 'cache)
   dotspacemacs-auto-save-file-location 'cache

   ;; Maximum number of rollback slots to keep in the cache. (default 5)
   dotspacemacs-max-rollback-slots 5

   ;; If non-nil, the paste transient-state is enabled. While enabled, after you
   ;; paste something, pressing `C-j' and `C-k' several times cycles through the
   ;; elements in the `kill-ring'. (default nil)
   dotspacemacs-enable-paste-transient-state nil

   ;; Which-key delay in seconds. The which-key buffer is the popup listing
   ;; the commands bound to the current keystroke sequence. (default 0.4)
   dotspacemacs-which-key-delay 0.4

   ;; Which-key frame position. Possible values are `right', `bottom' and
   ;; `right-then-bottom'. right-then-bottom tries to display the frame to the
   ;; right; if there is insufficient space it displays it at the bottom.
   ;; It is also possible to use a posframe with the following cons cell
   ;; `(posframe . position)' where position can be one of `center',
   ;; `top-center', `bottom-center', `top-left-corner', `top-right-corner',
   ;; `top-right-corner', `bottom-left-corner' or `bottom-right-corner'
   ;; (default 'bottom)
   dotspacemacs-which-key-position 'bottom

   ;; Control where `switch-to-buffer' displays the buffer. If nil,
   ;; `switch-to-buffer' displays the buffer in the current window even if
   ;; another same-purpose window is available. If non-nil, `switch-to-buffer'
   ;; displays the buffer in a same-purpose window even if the buffer can be
   ;; displayed in the current window. (default nil)
   dotspacemacs-switch-to-buffer-prefers-purpose nil

   ;; Make consecutive tab key presses after commands such as
   ;; `spacemacs/alternate-buffer' (SPC TAB) cycle through previous
   ;; buffers/windows/etc. Please see the option's docstring for more information.
   ;; Set the option to t in order to enable cycling for all current and
   ;; future cycling commands. Alternatively, choose a subset of the currently
   ;; supported commands: '(alternate-buffer alternate-window). (default nil)
   dotspacemacs-enable-cycling nil

   ;; Whether side windows (such as those created by treemacs or neotree)
   ;; are kept or minimized by `spacemacs/toggle-maximize-window' (SPC w m).
   ;; (default t)
   dotspacemacs-maximize-window-keep-side-windows t

   ;; If nil, no load-hints enabled. If t, enable the `load-hints' which will
   ;; put the most likely path on the top of `load-path' to reduce walking
   ;; through the whole `load-path'. It's an experimental feature to speedup
   ;; Spacemacs on Windows. Refer the FAQ.org "load-hints" session for details.
   dotspacemacs-enable-load-hints nil

   ;; If non-nil, enable the `package-quickstart' feature to avoid activating
   ;; all package autoloads one by one.
   ;; Requires building and maintaining a quickstart autoload file for all
   ;; installed packages.
   ;; Refer to the FAQ.org "package-quickstart" section for details.
   ;; (default nil)
   dotspacemacs-enable-package-quickstart nil

   ;; If non-nil a progress bar is displayed when spacemacs is loading. This
   ;; may increase the boot time on some systems and emacs builds, set it to
   ;; nil to boost the loading time. (default t)
   dotspacemacs-loading-progress-bar t

   ;; If non-nil the frame is fullscreen when Emacs starts up. (default nil)
   ;; (Emacs 24.4+ only)
   dotspacemacs-fullscreen-at-startup nil

   ;; If non-nil `spacemacs/toggle-fullscreen' will not use native fullscreen.
   ;; Use to disable fullscreen animations in OSX. (default nil)
   dotspacemacs-fullscreen-use-non-native nil

   ;; If non-nil the frame is maximized when Emacs starts up.
   ;; Takes effect only if `dotspacemacs-fullscreen-at-startup' is nil.
   ;; (default t) (Emacs 24.4+ only)
   dotspacemacs-maximized-at-startup t

   ;; If non-nil the frame is undecorated when Emacs starts up. Combine this
   ;; variable with `dotspacemacs-maximized-at-startup' to obtain fullscreen
   ;; without external boxes. Also disables the internal border. (default nil)
   dotspacemacs-undecorated-at-startup nil

   ;; A value from the range (0..100), in increasing opacity, which describes
   ;; the transparency level of a frame when it's active or selected.
   ;; Transparency can be toggled through `toggle-transparency'. (default 90)
   dotspacemacs-active-transparency 90

   ;; A value from the range (0..100), in increasing opacity, which describes
   ;; the transparency level of a frame when it's inactive or deselected.
   ;; Transparency can be toggled through `toggle-transparency'. (default 90)
   dotspacemacs-inactive-transparency 90

   ;; A value from the range (0..100), in increasing opacity, which describes the
   ;; transparency level of a frame background when it's active or selected. Transparency
   ;; can be toggled through `toggle-background-transparency'. (default 90)
   dotspacemacs-background-transparency 90

   ;; If non-nil show the titles of transient states. (default t)
   dotspacemacs-show-transient-state-title t

   ;; If non-nil show the color guide hint for transient state keys. (default t)
   dotspacemacs-show-transient-state-color-guide t

   ;; If non-nil unicode symbols are displayed in the mode line.
   ;; If you use Emacs as a daemon and wants unicode characters only in GUI set
   ;; the value to quoted `display-graphic-p'. (default t)
   dotspacemacs-mode-line-unicode-symbols t

   ;; If non-nil smooth scrolling (native-scrolling) is enabled. Smooth
   ;; scrolling overrides the default behavior of Emacs which recenters point
   ;; when it reaches the top or bottom of the screen. (default t)
   dotspacemacs-smooth-scrolling t

   ;; Show the scroll bar while scrolling. The auto hide time can be configured
   ;; by setting this variable to a number. (default t)
   dotspacemacs-scroll-bar-while-scrolling nil

   ;; Control line numbers activation.
   ;; If set to `t', `relative' or `visual' then line numbers are enabled in all
   ;; `prog-mode' and `text-mode' derivatives. If set to `relative', line
   ;; numbers are relative. If set to `visual', line numbers are also relative,
   ;; but only visual lines are counted. For example, folded lines will not be
   ;; counted and wrapped lines are counted as multiple lines.
   ;; This variable can also be set to a property list for finer control:
   ;; '(:relative nil
   ;;   :visual nil
   ;;   :disabled-for-modes dired-mode
   ;;                       doc-view-mode
   ;;                       markdown-mode
   ;;                       org-mode
   ;;                       pdf-view-mode
   ;;                       text-mode
   ;;   :size-limit-kb 1000)
   ;; When used in a plist, `visual' takes precedence over `relative'.
   ;; (default nil)
   dotspacemacs-line-numbers 'relative

   ;; Code folding method. Possible values are `evil', `origami' and `vimish'.
   ;; (default 'evil)
   dotspacemacs-folding-method 'evil

   ;; If non-nil and `dotspacemacs-activate-smartparens-mode' is also non-nil,
   ;; `smartparens-strict-mode' will be enabled in programming modes.
   ;; (default nil)
   dotspacemacs-smartparens-strict-mode nil

   ;; If non-nil smartparens-mode will be enabled in programming modes.
   ;; (default t)
   dotspacemacs-activate-smartparens-mode t

   ;; If non-nil pressing the closing parenthesis `)' key in insert mode passes
   ;; over any automatically added closing parenthesis, bracket, quote, etc...
   ;; This can be temporary disabled by pressing `C-q' before `)'.
   ;; Only effective when `dotspacemacs-activate-smartparens-mode' is non-nil.
   ;; Redundant when `smartparens-strict-mode' is enabled. (default nil)
   dotspacemacs-smart-closing-parenthesis nil

   ;; Select a scope to highlight delimiters. Possible values are `any',
   ;; `current', `all' or `nil'. Default is `all' (highlight any scope and
   ;; emphasis the current one). (default 'all)
   dotspacemacs-highlight-delimiters 'all

   ;; If non-nil, start an Emacs server if one is not already running.
   ;; (default nil)
   dotspacemacs-enable-server nil

   ;; Set the emacs server socket location.
   ;; If nil, uses whatever the Emacs default is, otherwise a directory path
   ;; like \"~/.emacs.d/server\". It has no effect if
   ;; `dotspacemacs-enable-server' is nil.
   ;; (default nil)
   dotspacemacs-server-socket-dir nil

   ;; If non-nil, advise quit functions to keep server open when quitting.
   ;; (default nil)
   dotspacemacs-persistent-server nil

   ;; List of search tool executable names. Spacemacs uses the first installed
   ;; tool of the list. Supported tools are `rg', `ag', `ack' and `grep'.
   ;; (default '("rg" "ag" "ack" "grep"))
   dotspacemacs-search-tools '("rg" "ag" "ack" "grep")

   ;; The backend used for undo/redo functionality. Possible values are
   ;; `undo-redo', `undo-fu' and `undo-tree' see also `evil-undo-system'.
   ;; Note that saved undo history does not get transferred when changing
   ;; your undo system from or to undo-tree. (default `undo-redo')
   dotspacemacs-undo-system 'undo-redo

   ;; Format specification for setting the frame title.
   ;; %a - the `abbreviated-file-name', or `buffer-name'
   ;; %t - `projectile-project-name'
   ;; %I - `invocation-name'
   ;; %S - `system-name'
   ;; %U - contents of $USER
   ;; %b - buffer name
   ;; %f - visited file name
   ;; %F - frame name
   ;; %s - process status
   ;; %p - percent of buffer above top of window, or Top, Bot or All
   ;; %P - percent of buffer above bottom of window, perhaps plus Top, or Bot or All
   ;; %m - mode name
   ;; %n - Narrow if appropriate
   ;; %z - mnemonics of buffer, terminal, and keyboard coding systems
   ;; %Z - like %z, but including the end-of-line format
   ;; If nil then Spacemacs uses default `frame-title-format' to avoid
   ;; performance issues, instead of calculating the frame title by
   ;; `spacemacs/title-prepare' all the time.
   ;; (default "%I@%S")
   dotspacemacs-frame-title-format "%I@%S"

   ;; Format specification for setting the icon title format
   ;; (default nil - same as frame-title-format)
   dotspacemacs-icon-title-format nil

   ;; Color highlight trailing whitespace in all prog-mode and text-mode derived
   ;; modes such as c++-mode, python-mode, emacs-lisp, html-mode, rst-mode etc.
   ;; (default t)
   dotspacemacs-show-trailing-whitespace t

   ;; Delete whitespace while saving buffer. Possible values are `all'
   ;; to aggressively delete empty line and long sequences of whitespace,
   ;; `trailing' to delete only the whitespace at end of lines, `changed' to
   ;; delete only whitespace for changed lines or `nil' to disable cleanup.
   ;; The variable `global-spacemacs-whitespace-cleanup-modes' controls
   ;; which major modes have whitespace cleanup enabled or disabled
   ;; by default.
   ;; (default nil)
   dotspacemacs-whitespace-cleanup nil

   ;; If non-nil activate `clean-aindent-mode' which tries to correct
   ;; virtual indentation of simple modes. This can interfere with mode specific
   ;; indent handling like has been reported for `go-mode'.
   ;; If it does deactivate it here.
   ;; (default t)
   dotspacemacs-use-clean-aindent-mode t

   ;; Accept SPC as y for prompts if non-nil. (default nil)
   dotspacemacs-use-SPC-as-y nil

   ;; If non-nil shift your number row to match the entered keyboard layout
   ;; (only in insert state). Currently supported keyboard layouts are:
   ;; `qwerty-us', `qwertz-de' and `querty-ca-fr'.
   ;; New layouts can be added in `spacemacs-editing' layer.
   ;; (default nil)
   dotspacemacs-swap-number-row nil

   ;; Either nil or a number of seconds. If non-nil zone out after the specified
   ;; number of seconds. (default nil)
   dotspacemacs-zone-out-when-idle nil

   ;; Run `spacemacs/prettify-org-buffer' when
   ;; visiting README.org files of Spacemacs.
   ;; (default nil)
   dotspacemacs-pretty-docs nil

   ;; If nil the home buffer shows the full path of agenda items
   ;; and todos. If non-nil only the file name is shown.
   dotspacemacs-home-shorten-agenda-source nil

   vim-style-remap-Y-to-y$ t

   ;; If non-nil then byte-compile some of Spacemacs files.
   dotspacemacs-byte-compile nil))

(defun dotspacemacs/user-env ()
  "Environment variables setup.
This function defines the environment variables for your Emacs session. By
default it calls `spacemacs/load-spacemacs-env' which loads the environment
variables declared in `~/.spacemacs.env' or `~/.spacemacs.d/.spacemacs.env'.
See the header of this file for more information."
  (spacemacs/load-spacemacs-env)
  ;; `spacemacs/load-spacemacs-env' skips the file without a GUI frame (the
  ;; daemon at startup, or `emacs -nw'), so load it ourselves in that case.
  (unless (display-graphic-p)
    (load-env-vars spacemacs-env-vars-file))
  )

(defun dotspacemacs/user-init ()
  "Initialization for user code:
This function is called immediately after `dotspacemacs/init', before layer
configuration.
It is mostly for variables that should be set before packages are loaded.
If you are unsure, try setting them in `dotspacemacs/user-config' first."

  ;; Resolve sourcekit-lsp via xcrun instead of the swift layer's hardcoded
  ;; Xcode.app path, so it follows Xcode upgrades and `xcode-select` switches.
  ;; Set here (before layers load) so the layer's own :config picks it up.
  (let ((sourcekit (string-trim
                    (shell-command-to-string "xcrun --find sourcekit-lsp 2>/dev/null"))))
    (when (file-executable-p sourcekit)
      (setq swift-lsp-executable-path sourcekit)))

  ;; dvisvgm needs Ghostscript for org-latex-preview; GUI Emacs doesn't inherit
  ;; the shell env, so point it at Homebrew's libgs here.
  (setenv "LIBGS" "/opt/homebrew/lib/libgs.dylib")

  ;; Spacemacs treats a built-in package (org) given a local :location as
  ;; uninstalled, so every startup refreshes the archives and then warns
  ;; "Cannot install package org". Drop local-path packages from that list.
  (advice-add 'configuration-layer//get-to-install-packages :filter-return
              #'navid/helpers/skip-local-path-packages))

(defun navid/helpers/skip-local-path-packages (pkg-names)
  (seq-remove (lambda (name)
                (let ((pkg (configuration-layer/get-package name)))
                  (and pkg (stringp (oref pkg location)))))
              pkg-names))

;; =========================== Config Helpers =======================================

(defun navid/config/indentation ()
  "Basic stuff here"
  (setq-default evil-shift-width 2)   ; Changes shift width for visual block shifts (< and > in evil mode)
  (setq-default indent-tabs-mode nil) ; Use spaces instead of actual tab characters
  )

(defun navid/config/latex ()
  "Setting up latex + LSP"

  ;; Don't visually raise/lower sub- and superscripts in the buffer.
  ;; (set before font-latex loads so its defcustom doesn't override it)
  (setq font-latex-fontify-script nil)

  ;; register and prioritize badness as an lsp client
  (with-eval-after-load 'lsp-mode
    (lsp-register-client
     (make-lsp-client :new-connection (lsp-stdio-connection '("/opt/homebrew/bin/badness" "lsp"))
                      :major-modes '(latex-mode LaTeX-mode plain-tex-mode bibtex-mode)
                      ;; Above texlab (1 when `lsp-tex-server' is texlab), digestif and texlab2
                      :priority 10
                      :server-id 'badness-lsp)))

  ;; For the AucTeX alignment to agree more with Badness
  (setq-default LaTeX-indent-level 2)
  (setq-default LaTeX-item-indent 0)

  (setq-default TeX-output-dir "build")

  ;; View PDFs in Skim (not Preview) with SyncTeX forward/inverse search.
  (with-eval-after-load 'tex
    (setq TeX-view-program-list
          '(("Skim"
             "/Applications/Skim.app/Contents/SharedSupport/displayline -b -g %n %o %b")))
    (setf (alist-get 'output-pdf TeX-view-program-selection) '("Skim"))
    ;; The latex layer already enables `TeX-source-correlate-mode' but sets
    ;; start-server to nil; Skim's inverse search needs the server.
    (setq TeX-source-correlate-start-server t
          TeX-source-correlate-method 'synctex))

  (add-hook 'LaTeX-mode-hook #'turn-on-cdlatex)
  (with-eval-after-load 'cdlatex
    (setq cdlatex-math-symbol-alist
          '((?\{ ("\\subseteq" "\\subset"))
            (?\} ("\\supseteq" "\\supset"))))
    (define-key cdlatex-mode-map "_" nil)
    (define-key cdlatex-mode-map "^" nil))
  )

(defun navid/helpers/lsp-drop-nulls (obj)
  "Recursively remove null-valued entries from OBJ."
  (cond
   ((hash-table-p obj)
    (let ((new (make-hash-table :test 'equal)))
      (maphash (lambda (k v)
                 (unless (null v) (puthash k (navid/helpers/lsp-drop-nulls v) new)))
               obj)
      new))
   ((vectorp obj)
    (vconcat (mapcar #'navid/helpers/lsp-drop-nulls obj)))
   ;; alist: a list whose first element is itself a cons
   ((and (consp obj) (consp (car obj)))
    (delq nil
          (mapcar (lambda (pair)
                    (let ((k (car pair)) (v (cdr pair)))
                      (unless (null v)
                        (cons k (navid/helpers/lsp-drop-nulls v)))))
                  obj)))
   (t obj)))

(defun navid/helpers/tsc-drop-null-capabilities (capabilities)
  "Strip nulls from CAPABILITIES, but only when starting `tsc-lsp'.
Advises the private `lsp--client-capabilities', which lsp-mode calls inside
`with-lsp-workspace'; if LSP stops starting after an lsp-mode update, look here."
  (if (and lsp--cur-workspace
           (eq (lsp--client-server-id (lsp--workspace-client lsp--cur-workspace))
               'tsc-lsp))
      (navid/helpers/lsp-drop-nulls capabilities)
    capabilities))

(defun navid/config/typescript/compile ()
  (interactive)
  "Save and run an npm action"
  (save-buffer)
  (call-interactively #'npm-mode-npm-run)
  )

(defun navid/config/typescript ()
  "Fix lsp stuff in TS"
  (with-eval-after-load 'lsp-mode
    (add-to-list 'lsp-disabled-clients 'ts-ls)
    (lsp-register-client
     (make-lsp-client
      :new-connection (lsp-stdio-connection
                       (lambda () (list "npx" "tsc" "--lsp" "--stdio")))
      :activation-fn (lsp-activate-on "javascript" "typescript" "javascriptreact" "typescriptreact")
      :priority 10
      :server-id 'tsc-lsp)))
  (setq-default typescript-indent-level 2)
  (with-eval-after-load 'lsp-mode
    (advice-add 'lsp--client-capabilities :filter-return
                #'navid/helpers/tsc-drop-null-capabilities))
  (spacemacs/set-leader-keys-for-major-mode 'typescript-mode "c" 'navid/config/typescript/compile)
  )

(defun navid/helpers/font-hook (&optional frame)
  "Set FRAME's font size from its monitor's PPI (laptop vs. external monitor)."
  ;; `after-focus-change-function' passes no frame; a nil FRAME would make
  ;; `set-face-attribute' change every frame, so resolve it explicitly.
  (let ((frame (or frame (selected-frame))))
    ;; Skip non-GUI frames (e.g. the daemon's initial frame), which have no
    ;; physical monitor size.
    (when (display-graphic-p frame)
      (let* ((attrs (frame-monitor-attributes frame))
             (mm-width (car (alist-get 'mm-size attrs)))
             (px-width (nth 2 (alist-get 'geometry attrs))))
        (when (and mm-width px-width (> mm-width 0))
          (let ((size (if (> (/ px-width (/ mm-width 25.4)) 100) 14.0 12.0)))
            ;; Focus changes fire constantly; only touch the face when the
            ;; size actually changes (e.g. the frame moved to another monitor).
            (unless (equal size (frame-parameter frame 'navid/font-size))
              (set-frame-parameter frame 'navid/font-size size)
              (set-face-attribute 'default frame
                                  :font (font-spec :family "Menlo"
                                                   :size size)))))))))

(defun navid/config/font-dpi-hooks ()
  "Make the font size scale inversely with dpi"
  ;; Right now this just applies to my laptop screen and monitor, hence the
  ;; single if.
  (add-function :after after-focus-change-function #'navid/helpers/font-hook)
  ;; Depth 90 so this runs after Spacemacs applies `dotspacemacs-default-font'
  ;; to the daemon's first GUI frame (`spacemacs//init-window-frame').
  (add-hook 'after-make-frame-functions #'navid/helpers/font-hook 90)

  ;; A config reload (SPC f e R) resets every frame to `dotspacemacs-default-font'
  ;; right before user-config runs, so drop the cached sizes and re-apply.
  (dolist (frame (frame-list))
    (set-frame-parameter frame 'navid/font-size nil)
    (navid/helpers/font-hook frame))
  )

(defconst navid/lsp-symbol-kind-icons
  ;; LSP SymbolKind number -> (codicon name . face)
  '((1  "nf-cod-symbol_file"        . nil)
    (2  "nf-cod-symbol_namespace"   . nil)                            ; Module
    (3  "nf-cod-symbol_namespace"   . nil)
    (4  "nf-cod-package"            . nil)
    (5  "nf-cod-symbol_class"       . font-lock-type-face)
    (6  "nf-cod-symbol_method"      . font-lock-function-name-face)
    (7  "nf-cod-symbol_property"    . font-lock-variable-name-face)
    (8  "nf-cod-symbol_field"       . font-lock-variable-name-face)
    (9  "nf-cod-symbol_method"      . font-lock-function-name-face)  ; Constructor
    (10 "nf-cod-symbol_enum"        . font-lock-type-face)
    (11 "nf-cod-symbol_interface"   . font-lock-type-face)
    (12 "nf-cod-symbol_method"      . font-lock-function-name-face)  ; Function
    (13 "nf-cod-symbol_variable"    . font-lock-variable-name-face)
    (14 "nf-cod-symbol_constant"    . font-lock-constant-face)
    (15 "nf-cod-symbol_string"      . font-lock-string-face)
    (16 "nf-cod-symbol_numeric"     . font-lock-constant-face)
    (17 "nf-cod-symbol_boolean"     . font-lock-constant-face)
    (18 "nf-cod-symbol_array"       . nil)
    (19 "nf-cod-symbol_namespace"   . nil)                            ; Object
    (20 "nf-cod-symbol_key"         . nil)
    (21 "nf-cod-symbol_misc"        . nil)                            ; Null
    (22 "nf-cod-symbol_enum_member" . font-lock-constant-face)
    (23 "nf-cod-symbol_structure"   . font-lock-type-face)
    (24 "nf-cod-symbol_event"       . nil)
    (25 "nf-cod-symbol_operator"    . nil)
    (26 "nf-cod-symbol_parameter"   . font-lock-type-face))          ; TypeParameter
  "Nerd-icons codicons for LSP symbol kinds, used in the breadcrumb.")

(defun navid/helpers/lsp-icon-by-symbol-kind (kind &optional feature)
  "Nerd-icons replacement for `lsp-icons-get-by-symbol-kind'."
  (when (and kind (lsp-icons--enabled-for-feature feature))
    (let* ((entry (or (alist-get kind navid/lsp-symbol-kind-icons)
                      '("nf-cod-symbol_misc" . nil)))
           (face (cdr entry)))
      (if face
          (nerd-icons-codicon (car entry) :face face)
        (nerd-icons-codicon (car entry))))))

(defun navid/helpers/lsp-icon-by-file-ext (file-ext &optional feature)
  "Nerd-icons replacement for `lsp-icons-get-by-file-ext'."
  (when (and file-ext (lsp-icons--enabled-for-feature feature))
    (nerd-icons-icon-for-extension file-ext)))

(defun navid/config/lsp ()
  "General LSP stuff"
  ;; Use nerd icons instead of the (blurry) standard lsp mode
  (with-eval-after-load 'lsp-icons
    ;; `nerd-icons-codicon' isn't autoloaded
    (require 'nerd-icons)
    (advice-add 'lsp-icons-get-by-symbol-kind :override
                #'navid/helpers/lsp-icon-by-symbol-kind)
    (advice-add 'lsp-icons-get-by-file-ext :override
                #'navid/helpers/lsp-icon-by-file-ext))

  ;; Show the doc popup when point rests on a symbol, not just on mouse hover
  ;; (lsp-ui defaults to mouse-only, which is useless when driving from the
  ;; keyboard). `SPC T l d' toggles the overlay off if it gets noisy.
  (setq lsp-ui-doc-show-with-cursor t
        lsp-ui-doc-delay 0.5
        lsp-ui-doc-position 'at-point)
  ;; `dotspacemacs-maximized-at-startup' puts (fullscreen . maximized) in
  ;; `default-frame-alist', which the doc child frame inherits.  A maximized
  ;; frame ignores resizes on macOS, so the popup stays a 1x1 black box.
  (with-eval-after-load 'lsp-ui-doc
    (add-to-list 'lsp-ui-doc-frame-parameters '(fullscreen . nil)))
  ;; Summon the popup at point on demand; works even with doc mode off.
  (spacemacs/set-leader-keys-for-minor-mode 'lsp-mode "hg" #'lsp-ui-doc-glance)

  ;; Format-on-save via LSP, only for these modes (matched exactly against
  ;; `major-mode'). JS/TS use prettier and OCaml uses ocamlformat instead.
  (setq-default lsp-format-buffer-on-save t)
  (setq lsp-format-buffer-on-save-list
        '(LaTeX-mode latex-mode swift-mode
                     c-mode c++-mode c-ts-mode c++-ts-mode))
  )

(defun navid/config/window-styling ()
  "Make window styling not ugly"
  ;; Use plain-size digits for the modeline window numbers instead of the tiny
  ;; Unicode circled glyphs.
  (with-eval-after-load 'spaceline-config
    (setq spaceline-window-numbers-unicode nil))
  )

(defun navid/config/cr-comments ()
  "Make SPC c R add a CR"
  (spacemacs/set-leader-keys "cR"
    (lambda ()
      (interactive) ;; Required for keybindings to execute it
      (evil-open-above 1)
      (let ((c-start (string-trim-right (or comment-start "")))
            (c-end   (string-trim-left  (or comment-end ""))))
        (insert (format "%s CR ntajkhkorshid:  %s" c-start c-end))
        (backward-char (1+ (length c-end)))))))

(defun navid/config/pdf-viewing ()
  ;; Just for pdf viewer
  (setq pdf-view-use-scaling t
        pdf-view-use-imagemagick nil)

  ;; Emacs Reader
  ;; (let ((reader-dir (expand-file-name "~/.emacs.d/private/local/emacs-reader")))
  ;;   (when (file-directory-p reader-dir)
  ;;     (add-to-list 'load-path reader-dir)
  ;;     (load (expand-file-name "reader-autoloads" reader-dir) t t)))
  )

(defun navid/config/ocaml-lsp ()
  ;; opam exec so that this finds any opam_ switches higher up
  (setq ocamlformat-command '("opam" "exec" "--" "ocamlformat"))
  ;; The OCaml package naturally hooks into eglot, not lsp-mode, so we need to set this
  (add-hook 'tuareg-mode-hook #'lsp-deferred)
  )

(defun navid/helpers/minibuffer-emacs-state ()
  "Makes minibuffer prompt use non-evil bindings"
  (when (and (fboundp 'evil-emacs-state)
             (not (bound-and-true-p evil-want-minibuffer)))
    (evil-emacs-state)))

(defun navid/config/evil-keys ()
  "Custom keymappings"
  (define-key evil-motion-state-map (kbd "H") 'evil-first-non-blank)
  (define-key evil-motion-state-map (kbd "L") 'evil-end-of-line)
  (define-key evil-normal-state-map (kbd "C-j")
              (lambda (count)
                (interactive "p")
                (spacemacs/evil-insert-line-below count)
                (evil-next-line count)))
  )

(defun navid/config/misc ()
  (add-hook 'minibuffer-setup-hook #'navid/helpers/minibuffer-emacs-state)
  ;; (navid/config/org-latex-preview)
  (spacemacs/set-leader-keys "cw" 'count-words)
  (add-hook 'dired-mode-hook 'nerd-icons-dired-mode)

  (setq-default display-line-numbers-width 3)
  (setq-default display-line-numbers-grow-only t)

  (add-hook 'text-mode-hook 'turn-on-auto-fill)
  )


(defun navid/config/org-latex-preview ()
  "Async LaTeX previews (org main's org-latex-preview)."
  ;; Only Org main has `org-latex-preview-mode'; on a release build, skip it
  ;; instead of erroring in every org buffer.
  (add-hook 'org-mode-hook
            (lambda ()
              (when (fboundp 'org-latex-preview-mode)
                (org-latex-preview-mode 1))))
  (with-eval-after-load 'org-latex-preview
    (setq org-latex-preview-mode-display-live t
          org-latex-preview-mode-update-delay 0.25)
    (plist-put org-latex-preview-appearance-options :scale 1.4)))

;; (defun navid/config/popper ()
;;   "Popper config")


(defun dotspacemacs/user-config ()
  "Configuration for user code: This function is called at the very end of
Spacemacs startup, after
layer configuration. Put your configuration code here, except for
variables that should be set before packages are loaded."
  (navid/config/indentation)
  (navid/config/latex)
  (navid/config/typescript)
  (navid/config/font-dpi-hooks)
  (navid/config/lsp)
  (navid/config/window-styling)
  (navid/config/cr-comments)
  (navid/config/pdf-viewing)
  (navid/config/ocaml-lsp)
  (navid/config/evil-keys)
  (navid/config/misc)
  )



;; Do not write anything past this comment. This is where Emacs will
;; auto-generate custom variable definitions.
(defun dotspacemacs/emacs-custom-settings ()
  "Emacs custom settings.
This is an auto-generated function, do not modify its content directly, use
Emacs customize menu instead.
This function is called at the very end of Spacemacs initialization."
  (custom-set-variables
   ;; custom-set-variables was added by Custom.
   ;; If you edit it by hand, you could mess it up, so be careful.
   ;; Your init file should contain only one such instance.
   ;; If there is more than one, they won't work right.
   '(custom-safe-themes
     '("fc3e49bdacf0be94db17e480803d4a59d2ea6501d28ac4183b89085a136033bd"
       "95b51aab1acd95ebcc7f47a60dd02d1a6b4b2c4aa68027b6d4138c2f70c583ae" default))
   '(menu-bar-mode nil)
   '(package-selected-packages
     '(ace-link add-node-modules-path aggressive-indent alert all-the-icons
                all-the-icons-dired amx anaconda-mode auctex-latexmk auto-compile
                auto-highlight-symbol auto-yasnippet avy-jump-helm-line blacken
                bui cdlatex centered-cursor-mode cfrs clean-aindent-mode closql
                cmake-mode code-cells column-enforce-mode company-anaconda
                company-auctex company-c-headers company-lua company-math
                company-reftex company-web concurrent counsel counsel-css
                counsel-projectile cpp-auto-include ctable cython-mode dap-mode
                deferred define-word devdocs diminish dired-quick-sort
                disable-mouse disaster dotenv-mode drag-stuff dumb-jump dune eat
                edit-indirect elisp-def elisp-demos elisp-slime-nav emacsql
                emmet-mode emr epc esh-help eshell-prompt-extras eshell-z
                eval-sexp-fu evil-anzu evil-args evil-cleverparens evil-collection
                evil-easymotion evil-escape evil-evilified-state evil-exchange
                evil-goggles evil-iedit-state evil-indent-plus evil-lion
                evil-lisp-state evil-matchit evil-mc evil-nerd-commenter
                evil-numbers evil-org evil-surround evil-tex evil-textobj-line
                evil-tutor evil-unimpaired evil-visual-mark-mode evil-visualstar
                exec-path-from-shell expand-region eyebrowse fancy-battery flx
                flycheck-ocaml gendoxy ggtags ghostel ghub git-link git-messenger
                git-modes git-timemachine gitignore-templates gntp gnuplot
                golden-ratio google-c-style google-translate grizzl haml-mode helm
                helm-ag helm-bibtex helm-c-yasnippet helm-comint helm-company
                helm-core helm-css-scss helm-descbinds helm-ls-git helm-make
                helm-mode-manager helm-org helm-org-rifle helm-projectile
                helm-purpose helm-swoop helm-xref hide-comnt highlight-indentation
                highlight-numbers highlight-parentheses hl-todo holy-mode
                hungry-delete hybrid-mode impatient-mode import-js importmagic
                indent-guide info+ inspector ivy ivy-avy ivy-bibtex ivy-hydra
                ivy-purpose ivy-xref ivy-yasnippet js-doc js2-mode js2-refactor
                launchctl link-hint live-py-mode livid-mode llama load-env-vars
                log4e lorem-ipsum lsp-docker lsp-ivy lsp-pyright lsp-treemacs
                lua-mode macrostep magit magit-section merlin merlin-company
                merlin-eldoc merlin-iedit multi-line multi-term multi-vterm
                multiple-cursors nameless nerd-icons nerd-icons-dired nodejs-repl
                nose npm-mode ocamlformat ocp-indent open-junk-file org
                org-category-capture org-cliplink org-contrib org-download
                org-mime org-pomodoro org-present org-project-capture
                org-projectile org-ref org-rich-yank org-superstar osx-clipboard
                osx-dictionary osx-trash overseer page-break-lines paradox
                password-generator pcre2el pdf-tools pdf-view-restore pet pfuture
                pip-requirements pipenv pippel poetry popper popwin prettier-js
                pug-mode py-isort pydoc pyenv-mode pylookup python-pytest pythonic
                pyvenv quickrun rainbow-delimiters reader reformatter
                restart-emacs reveal-in-osx-finder ruff-format sass-mode scss-mode
                shell-pop simple-httpd skewer-mode slim-mode smeargle space-doc
                spaceline spacemacs-purpose-popwin spacemacs-whitespace-cleanup
                sphinx-doc string-edit-at-point swiper symbol-overlay symon
                tablist tagedit term-cursor terminal-here tern toc-org toml-mode
                treemacs treemacs-evil treemacs-icons-dired treemacs-persp
                treemacs-projectile treepy tuareg typescript-mode undo-fu-session
                utop uuidgen uv vi-tilde-fringe volatile-highlights vterm vundo
                web-beautify web-completion-data web-mode wfnames wgrep winum
                with-editor writeroom-mode ws-butler xcscope yaml-mode yapfify
                yasnippet-snippets))
   '(package-vc-selected-packages
     '((reader :url "https://codeberg.org/MonadicSheep/emacs-reader" :make "all")))
   '(safe-local-variable-values
     '((TeX-master . MIT)
       (org-format-latex-options :foreground default :background default :scale
                                 1.4 :html-foreground "Black" :html-background
                                 "Transparent" :html-scale 1.0 :matchers
                                 ("begin" "$1" "$" "$$" "\\(" "\\["))
       (org-format-latex-options :foreground default :background default :scale
                                 1.2 :html-foreground "Black" :html-background
                                 "Transparent" :html-scale 1.0 :matchers
                                 ("begin" "$1" "$" "$$" "\\(" "\\["))
       (eval org-latex-preview '(16))
       (org-format-latex-options :foreground default :background default :scale
                                 2.0 :html-foreground "Black" :html-background
                                 "Transparent" :html-scale 1.0 :matchers
                                 ("begin" "$1" "$" "$$" "\\(" "\\["))
       (org-format-latex-options :foreground default :background default :scale
                                 1.5 :html-foreground "Black" :html-background
                                 "Transparent" :html-scale 1.0 :matchers
                                 ("begin" "$1" "$" "$$" "\\(" "\\["))
       (org-format-latex-options :foreground default :background default :scale
                                 2.5 :html-foreground "Black" :html-background
                                 "Transparent" :html-scale 1.0 :matchers
                                 ("begin" "$1" "$" "$$" "\\(" "\\["))
       (org-format-latex-options :foreground default :background default :scale
                                 1.0 :html-foreground "Black" :html-background
                                 "Transparent" :html-scale 1.0 :matchers
                                 ("begin" "$1" "$" "$$" "\\(" "\\["))
       (typescript-backend . tide) (typescript-backend . lsp)
       (javascript-backend . tide) (javascript-backend . tern)
       (javascript-backend . lsp))))
  (custom-set-faces
   ;; custom-set-faces was added by Custom.
   ;; If you edit it by hand, you could mess it up, so be careful.
   ;; Your init file should contain only one such instance.
   ;; If there is more than one, they won't work right.
   )
  )
