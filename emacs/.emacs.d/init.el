;;; init.el --- Python, notebooks (.ipynb) e Typst  -*- lexical-binding: t; -*-

;; Uso (Emacs 29+), sem tocar no setup atual:
;;   emacs --init-directory ~/dotfiles/emacs/novo
;;
;; Ferramentas externas:
;;   uv ou pip, basedpyright, ruff, jupyter/ipykernel, jupytext,
;;   typst, tinymist, typstyle, git, gcc (para compilar gramáticas tree-sitter)

;;; --- Pacotes ----------------------------------------------------------------

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

(require 'use-package)
(setq use-package-always-ensure t)

;;; --- Básico -----------------------------------------------------------------

(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

(setq inhibit-startup-screen t
      use-short-answers t
      ring-bell-function #'ignore
      sentence-end-double-space nil
      require-final-newline t
      auto-save-default nil
      create-lockfiles nil)

(prefer-coding-system 'utf-8)

;; Backups centralizados
(let ((dir (locate-user-emacs-file "backups/")))
  (make-directory dir t)
  (setq backup-directory-alist `(("." . ,dir))
        backup-by-copying t
        version-control t
        delete-old-versions t))

(recentf-mode 1)
(savehist-mode 1)
(save-place-mode 1)
(global-auto-revert-mode 1)
(delete-selection-mode 1)
(electric-pair-mode 1)
(column-number-mode 1)
(which-key-mode 1)               ; embutido no Emacs 30

(setq-default indent-tabs-mode nil)

(add-hook 'prog-mode-hook #'display-line-numbers-mode)
(add-hook 'prog-mode-hook #'hl-line-mode)
(global-visual-line-mode 1)

(setq scroll-conservatively 101
      mouse-wheel-progressive-speed nil)

(global-unset-key (kbd "C-z"))

;; Tema embutido (Modus), sem pacote externo
(setq modus-themes-italic-constructs t
      modus-themes-bold-constructs t)
(load-theme 'modus-vivendi t)    ; troque por 'modus-operandi para tema claro

;;; --- PATH -------------------------------------------------------------------

(dolist (dir '("~/.local/bin" "~/.cargo/bin"))
  (let ((d (expand-file-name dir)))
    (when (file-directory-p d)
      (add-to-list 'exec-path d)
      (setenv "PATH" (concat d ":" (getenv "PATH"))))))

;;; --- Completion -------------------------------------------------------------

(use-package vertico
  :init (vertico-mode 1))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia
  :init (marginalia-mode 1))

(use-package consult
  :bind (("C-x b"   . consult-buffer)
         ("M-y"     . consult-yank-pop)
         ("M-g g"   . consult-goto-line)
         ("M-s r"   . consult-ripgrep)
         ("M-s l"   . consult-line)
         ("C-c i"   . consult-imenu)))

(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.15)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  :init (global-corfu-mode 1))

(use-package cape
  :init
  (add-hook 'completion-at-point-functions #'cape-file))

;;; --- Git --------------------------------------------------------------------

(use-package magit
  :bind ("C-x g" . magit-status))

(use-package diff-hl
  :hook ((prog-mode . diff-hl-mode)
         (magit-post-refresh . diff-hl-magit-post-refresh)))

;;; --- Ambiente (direnv / venv) -----------------------------------------------

(use-package envrc
  :hook (after-init . envrc-global-mode))

;;; --- Tree-sitter ------------------------------------------------------------

(setq treesit-language-source-alist
      ;; Emacs 30.1 só suporta gramáticas com ABI <= 14; por isso as tags fixas.
      '((python "https://github.com/tree-sitter/tree-sitter-python" "v0.23.6")
        (typst  "https://github.com/uben0/tree-sitter-typst")
        (toml   "https://github.com/tree-sitter/tree-sitter-toml" "v0.5.1")
        (yaml   "https://github.com/ikatyang/tree-sitter-yaml" "v0.5.0")
        (json   "https://github.com/tree-sitter/tree-sitter-json" "v0.24.8")))

(defun lucas/treesit-install-missing ()
  "Instala as gramáticas de `treesit-language-source-alist' que faltarem."
  (interactive)
  (dolist (entry treesit-language-source-alist)
    (let ((lang (car entry)))
      (unless (treesit-language-available-p lang)
        (treesit-install-language-grammar lang)))))

(setq major-mode-remap-alist
      '((python-mode . python-ts-mode)))

;;; --- LSP (Eglot, embutido) --------------------------------------------------

(use-package eglot
  :ensure nil
  :hook ((python-base-mode . eglot-ensure)
         (typst-ts-mode    . eglot-ensure))
  :custom
  (eglot-autoshutdown t)
  (eglot-events-buffer-config '(:size 0))   ; sem log gigante
  :config
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode)
                 . ("basedpyright-langserver" "--stdio")))
  (add-to-list 'eglot-server-programs
               '(typst-ts-mode . ("tinymist")))
  :bind (:map eglot-mode-map
              ("C-c r" . eglot-rename)
              ("C-c a" . eglot-code-actions)
              ("C-c f" . eglot-format)))

;; Diagnósticos (Flymake, embutido)
(use-package flymake
  :ensure nil
  :bind (:map flymake-mode-map
              ("M-n" . flymake-goto-next-error)
              ("M-p" . flymake-goto-prev-error)))

;;; --- Python -----------------------------------------------------------------

(setq python-indent-guess-indent-offset-verbose nil
      python-shell-interpreter "python3"
      python-shell-interpreter-args "-i")

;; REPL básico: o pyrepl não funciona em terminal "dumb" do Emacs
(setenv "PYTHON_BASIC_REPL" "1")

;; Detecta o venv do projeto (.venv, uv, poetry...) e ajusta, por buffer, o
;; interpretador do REPL e o servidor do Eglot. Roda antes do eglot-ensure.
(use-package pet
  :init
  (add-hook 'python-base-mode-hook #'pet-mode -10))

;; Formata ao salvar, de forma assíncrona (ruff)
(use-package apheleia
  :config
  (setf (alist-get 'python-ts-mode apheleia-mode-alist) 'ruff
        (alist-get 'python-mode    apheleia-mode-alist) 'ruff)
  (apheleia-global-mode 1))

(use-package python-pytest
  :bind (:map python-base-mode-map
              ("C-c t" . python-pytest-dispatch)))

;; Debug (DAP) com debugpy: pip install debugpy
(use-package dape
  :defer t)

;;; --- Notebooks (.ipynb) -----------------------------------------------------
;;
;; Fluxo: abrir um .ipynb o converte via jupytext para texto com células
;; "# %%"; ao salvar, converte de volta. Requer `jupytext` no PATH.
;; C-c C-c avalia a célula no REPL Python; C-c C-n / C-c C-p navegam.

(use-package code-cells
  :mode ("\\.ipynb\\'" . code-cells-convert-ipynb)
  :hook (python-base-mode . code-cells-mode)
  :bind (:map code-cells-mode-map
              ("C-c C-c" . code-cells-eval)
              ("C-c C-n" . code-cells-forward-cell)
              ("C-c C-p" . code-cells-backward-cell)))

;;; --- Typst ------------------------------------------------------------------

(use-package typst-ts-mode
  :mode "\\.typ\\'"
  :custom
  (typst-ts-mode-indent-offset 2)
  :config
  ;; Ao abrir um .typ: compila com `tinymist compile` (o binário `typst' não é
  ;; necessário) a cada pausa na digitação e mostra o PDF numa janela à direita.
  (defvar-local lucas/typst-timer nil)
  (defvar-local lucas/typst-proc nil)
  (defun lucas/typst--pdf () (concat (file-name-sans-extension buffer-file-name) ".pdf"))
  (defun lucas/typst--show-pdf (src-buf)
    "Mostra o PDF de SRC-BUF numa janela à direita (cria se necessário)."
    (with-current-buffer src-buf
      (let* ((pdf (lucas/typst--pdf))
             (pbuf (or (find-buffer-visiting pdf)
                       (save-window-excursion (find-file-noselect pdf)))))
        (if (get-buffer-window pbuf)
            (with-current-buffer pbuf
              (condition-case nil
                  (revert-buffer :ignore-auto :noconfirm)
                (error (kill-buffer pbuf)
                       (lucas/typst--show-pdf src-buf))))
          (let ((win (or (window-in-direction 'right)
                         (split-window-right))))
            (set-window-buffer win pbuf))))))
  (defun lucas/typst--compile (buf)
    "Compila BUF para um PDF temporário e só o publica se a compilação passar."
    (when (buffer-live-p buf)
      (with-current-buffer buf
        (when (buffer-modified-p) (let ((inhibit-message t)) (save-buffer)))
        (when (process-live-p lucas/typst-proc) (kill-process lucas/typst-proc))
        (let* ((pdf (lucas/typst--pdf))
               (tmp (concat (file-name-sans-extension pdf) ".tmp.pdf")))
          (setq lucas/typst-proc
                (make-process
                 :name "typst-compile" :buffer (get-buffer-create "*typst-compile*")
                 :command (list "tinymist" "compile" buffer-file-name tmp)
                 :noquery t
                 :sentinel
                 (lambda (proc _)
                   (when (eq (process-status proc) 'exit)
                     (if (and (zerop (process-exit-status proc))
                              (file-exists-p tmp))
                         (progn (rename-file tmp pdf t)
                                (lucas/typst--show-pdf buf))
                       (when (file-exists-p tmp) (delete-file tmp)))))))))))
  (defun lucas/typst--schedule (&rest _)
    (when (timerp lucas/typst-timer) (cancel-timer lucas/typst-timer))
    (setq lucas/typst-timer
          (run-with-idle-timer 0.4 nil #'lucas/typst--compile (current-buffer))))
  (define-minor-mode lucas/typst-live-mode
    "Compila e atualiza o PDF ao vivo enquanto você digita."
    :lighter " Live"
    (if lucas/typst-live-mode
        (progn (add-hook 'after-change-functions #'lucas/typst--schedule nil t)
               (lucas/typst--compile (current-buffer)))
      (remove-hook 'after-change-functions #'lucas/typst--schedule t)))
  (add-hook 'typst-ts-mode-hook
            (lambda () (when buffer-file-name (lucas/typst-live-mode 1))))
  (defun lucas/typst-preview ()
    "Abre o preview ao vivo no navegador (tinymist)."
    (interactive)
    (start-process "tinymist-preview" "*tinymist-preview*"
                   "tinymist" "preview" buffer-file-name))
  :bind (:map typst-ts-mode-map
              ("C-c C-v" . lucas/typst-preview)
              ("C-c C-l" . lucas/typst-live-mode)))

(use-package pdf-tools
  :ensure t
  :mode ("\\.pdf\\'" . pdf-view-mode)
  :config
  (pdf-tools-install :no-query))

;;; --- Final ------------------------------------------------------------------

(setq gc-cons-threshold (* 16 1024 1024))

;;; init.el ends here
