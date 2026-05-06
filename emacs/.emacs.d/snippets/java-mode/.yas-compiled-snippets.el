;;; "Compiled" snippets and support files for `java-mode'  -*- lexical-binding:t -*-
;;; Snippet definitions:
;;;
(yas-define-snippets 'java-mode
		     '(("jmain"
			"public class ${1:`(file-name-base (buffer-file-name))`} {\n    public static void main(String[] args) {\n        $0\n    }\n}"
			"Java main class" nil nil nil
			"/home/lucas-x86/.emacs.d/snippets/java-mode/jmain"
			nil nil)
		       ("sout" "System.out.println($0);" "java-sout"
			nil nil nil
			"/home/lucas-x86/.emacs.d/snippets/java-mode/java-sout"
			nil nil)
		       ("jgs"
			"public ${1:Type} get${2:Field}() {\n    return ${3:field};\n}\n\npublic void set$2($1 ${3:field}) {\n    this.$3 = $3;\n}\n$0"
			"java-getset" nil nil nil
			"/home/lucas-x86/.emacs.d/snippets/java-mode/java-getset"
			nil nil)
		       ("jclass"
			"public class ${1:`(file-name-base (buffer-file-name))`} {\n    \n    public $1($2) {\n        $0\n    }\n}"
			"java-class" nil nil nil
			"/home/lucas-x86/.emacs.d/snippets/java-mode/java-class"
			nil nil)))


;;; Do not edit! File generated at Tue May  5 17:54:36 2026
