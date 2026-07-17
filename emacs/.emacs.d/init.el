;; Configurações básicas de interface
(setq visible-bell t)
(menu-bar-mode   -1)
(tool-bar-mode   -1)
(scroll-bar-mode  1)

;; Comportamento das linhas
(global-display-line-numbers-mode t) ; Enum. de linhas
(global-hl-line-mode     t)
(global-visual-line-mode t)
(setq display-line-numbers-width 3)

;; Encoding
(prefer-coding-system 'utf-8)

;; Rolagem suave
(setq mouse-wheel-scroll-amount '(2 ((shift) . 1))
      mouse-wheel-progressive-speed nil
      mouse-wheel-follow-mouse 't
      scroll-step 1)

;; Backups
(setq backup-directory-alist `(("." . "~/.saves")))

;; Sanidade mental
(global-unset-key (kbd "C-z")) ; inibe Ctrl-Z
(delete-selection-mode t)

;; Diretório padrão
(setq default-directory
      (if (eq system-type 'windows-nt)
          "~/source/repos/"
        "~/src/"))

;; Execução de código no texto
(with-eval-after-load 'org
  (org-babel-do-load-languages
   'org-babel-load-languages
   '((sql    . t)
     (sqlite . t)
     (python . t)
     (shell  . t)))
  (setq org-confirm-babel-evaluate nil)
  (setq org-babel-default-header-args:sql
        '((:engine   . "postgresql")
          (:dbhost   . "/var/run/postgresql")
          (:dbuser   . "postgres")
          (:database . "labbd"))))

;; LaTeX (MiKTeX só no Windows)
(require 'ox-latex)
(setq org-latex-compiler "pdflatex")
(when (eq system-type 'windows-nt)
  (add-to-list 'exec-path
               "C:/Users/lucas/AppData/Local/Programs/MiKTeX/miktex/bin/x64/"))

;; Atalho pra inserir snippets
(global-set-key (kbd "C-c y") 'yas-insert-snippet)

;;
(defun lucas/hugo-update-date ()
  "Atualiza o campo date: do front matter pro timestamp atual."
  (interactive)
  (save-excursion
    (goto-char (point-min))
    (when (re-search-forward
           "^date:.*$" nil t)
      (replace-match
       (concat "date: \""
               (format-time-string "%Y-%m-%dT%H:%M:%S-03:00")
               "\"")))))
(global-set-key (kbd "C-c h d") #'lucas/hugo-update-date)

;; Pacotes
(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)

;; Ativa use-package
(eval-when-compile
  (require 'use-package))
(setq use-package-always-ensure t)  ; sempre instala se não existir

(use-package naysayer-theme
  :config
  (load-theme 'naysayer t))

(use-package org-modern
  :hook (org-mode . org-modern-mode))

(use-package magit
  :bind ("C-x g" . magit-status))


;; LSPs
(use-package lsp-mode
  :ensure t
  :hook ((c-mode      . lsp)
         (c++-mode    . lsp)
         (csharp-mode . lsp)
         (go-mode     . lsp)
         (java-mode   . lsp)
	 (python-mode . lsp)
	 (rust-mode   . lsp-deferred))
  :commands lsp
  :config
  (setq lsp-prefer-flymake nil
        lsp-headerline-breadcrumb-enable nil
	lsp-rust-analyzer-cargo-watch-command "clippy"))

(use-package lsp-ui
  :ensure t
  :commands lsp-ui-mode
  :config
  (setq lsp-ui-doc-enable t
        lsp-ui-doc-position 'at-point))

(use-package lsp-java
 :ensure t
 :after lsp-mode)


;; (use-package lsp-java
;;     :ensure t
;;     :after lsp-mode
;;     :config
;;     (setq lsp-java-jdt-ls-prefer-native-command t))

;; (use-package csharp-mode
;;   :ensure t
;;   :hook (csharp-mode . lsp-deferred)
;;   :init
;;   (setq lsp-csharp-server-path "csharp-ls"
;;         lsp-clients-omnisharp-server-path nil))  ;; desabilita omnisharp
;; (setq lsp-disabled-clients '(omnisharp))

;; (use-package go-mode
;;   :ensure t
;;   :config
;;   (add-hook 'before-save-hook 'gofmt-before-save))

(use-package rust-mode
  :ensure t
  :config
  (setq rust-format-on-save t)
  (add-hook 'rust-mode-hook
            (lambda ()
              (setq indent-tabs-mode nil))))

(add-to-list 'exec-path (expand-file-name "~/.cargo/bin"))
(setenv "PATH" (concat (expand-file-name "~/.cargo/bin") ":" (getenv "PATH")))

(add-to-list 'exec-path (expand-file-name "~/.local/bin"))
(setenv "PATH" (concat (expand-file-name "~/.local/bin") ":" (getenv "PATH")))

;; Snippets e autocomplete
(use-package yasnippet
  :ensure t
  :config
  (yas-global-mode 1))

(with-eval-after-load 'company
  (define-key company-active-map (kbd "TAB") nil)
  (define-key company-active-map (kbd "<tab>") nil))

(use-package yasnippet-snippets  ;; coleção de snippets prontos
  :ensure t)

(use-package company
  :ensure t
  :hook (prog-mode . company-mode)
  :config
  (setq company-idle-delay 0.1
        company-minimum-prefix-length 1
        company-selection-wrap-around t))

(use-package envrc
  :ensure t
  :hook (after-init . envrc-global-mode))


(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(auth-source-save-behavior nil)
 '(inhibit-startup-screen t)
 '(package-selected-packages
   '(company envrc exec-path-from-shell lsp-java lsp-ui magit
	     naysayer-theme org-modern rust-mode yasnippet-snippets)))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )
