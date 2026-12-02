;;; early-init.el --- executado antes do frame e dos pacotes  -*- lexical-binding: t; -*-

;; GC alto durante a inicialização; init.el devolve o valor normal depois.
(setq gc-cons-threshold most-positive-fixnum)

;; Sem barras antes do frame existir (evita o flash)
(push '(menu-bar-lines . 0)   default-frame-alist)
(push '(tool-bar-lines . 0)   default-frame-alist)
(push '(vertical-scroll-bars) default-frame-alist)

;; O init.el chama package-initialize sozinho
(setq package-enable-at-startup nil)

;; Compilação nativa silenciosa
(setq native-comp-async-report-warnings-errors 'silent)
