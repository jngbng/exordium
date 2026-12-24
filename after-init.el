;;; after-init.el -- override key binding

;;; M-x all-the-icons-install-fonts

(message "***** after_init.el ****")

;;; buffer-move
(exordium-require 'init-buffer-move :location "modules_jbseo")

(exordium-require 'init-rect-mark :location "modules_jbseo")

(exordium-require 'init-eshell-toggle :location "modules_jbseo")

(exordium-require 'init-korean :location "modules_jbseo")

(exordium-require 'init-editorconfig :location "modules_jbseo")

(exordium-require 'init-ffip :location "modules_jbseo")

(exordium-require 'init-jbseo :location "modules_jbseo")

(exordium-require 'rainbow-csv :location "modules_jbseo")

(exordium-require 'init-zig :location "modules_jbseo")

(exordium-require 'init-agent-shell :location "modules_jbseo")

(exordium-require 'init-server :location "modules_jbseo")

(exordium-require 'init-winner :location "modules_jbseo")

(use-package helm-ls-git)

;; grep 에서 헤더 없에기
;; https://stackoverflow.com/questions/16122801/remove-header-information-from-rgrep-grep-output-in-emacs
;; You can later widen to reveal these lines again with C-xnw.

(defun delete-grep-header ()
  (save-excursion
    (with-current-buffer grep-last-buffer
      (goto-line 5)
      (narrow-to-region (point) (point-max)))))

(defadvice grep (after delete-grep-header activate) (delete-grep-header))
(defadvice rgrep (after delete-grep-header activate) (delete-grep-header))

;; (global-set-key (kbd "C-M-g") 'rgrep)

;; Magit
(global-set-key (kbd "C-x g") 'magit-status)

;; helm
(global-set-key [remap ibuffer] 'helm-buffers-list)
(global-set-key (kbd "C-x C-p") 'helm-browse-project)

;; agent-shell
(global-set-key (kbd "C-x q") 'agent-shell)

(defun up-down-case-char ()
  ;; mark & get cursor-char
  (interactive)
  (set-mark-command ())
  (forward-char 1)
  (let ((myStr (buffer-substring (region-beginning) (region-end))))
    ;; make upper-case selected region
    (if (string-equal myStr (upcase myStr))
        (downcase-region (region-beginning) (region-end))
      (upcase-region (region-beginning) (region-end)))))

(global-set-key [(control ?`)] 'up-down-case-char)


(defun other-window-reverse (&optional _beg _end)
  "Nativate window back"
  (interactive)
  (other-window -1))

;; (global-set-key (kbd "C->") 'other-window)
;; (global-set-key (kbd "C-<") 'other-window-reverse)

(unbind-key "C->" c-mode-base-map)
(global-set-key (kbd "C->") 'next-multiframe-window)
(global-set-key (kbd "C-<") 'previous-multiframe-window)

;;; C-[ 세번 누르면 ESC 새번 누른 것과 같은 효과인데, keyboard-escape-quit가 실행되면서 프레임 분할이 다 꺼짐. 짜증나니 없애버림.
(global-unset-key (kbd "M-ESC ESC"))


;; 왼쪽 윈도우를 App 키로 윈도우에서 remap 하고, App을 Super키로 쓴다.
(setq w32-pass-apps-to-system nil)
(setq w32-apps-modifier 'super)

(when (member "Symbola" (font-family-list))
  (set-fontset-font t 'unicode "Symbola" nil 'prepend))

; expend all tab to spaces
;; no tabs by default. modes that really need tabs should enable
;; indent-tabs-mode explicitly. makefile-mode already does that, for
;; example.
(setq-default indent-tabs-mode nil)
;; if indent-tabs-mode is off, untabify before saving

;; but in emacs 24?!
(add-hook 'write-file-hooks
 (lambda ()
   (if (not indent-tabs-mode)
    (untabify (point-min) (point-max)))
   nil))


(use-package smart-shift
  :init
  (global-smart-shift-mode 1))

(use-package yaml-mode)

(use-package indent-tools
  :bind
  (:map yaml-mode-map
        ("C-c >" . 'indent-tools-hydra/body)
        ("C-c C-c C-f" . 'yafolding-toggle-element)
        ("C-M-p" . 'indent-tools-goto-previous-sibling)
        ("C-M-n" . 'indent-tools-goto-next-sibling)
        ("C-M-d" . 'indent-tools-goto-child)
        ("C-M-u" . 'indent-tools-goto-parent)
        ("C-M-e" . 'indent-tools-goto-end-of-tree)))

(when (boundp 'scroll-bar-mode)
  (scroll-bar-mode 0))

(add-hook 'lsp-mode-hook
 (lambda ()
  ;; (set-face-attribute 'lsp-face-highlight-textual nil :background "#666" :foreground "#ffffff")
  ;; (set-face-attribute 'lsp-face-highlight-read nil :background "#666" :foreground "#ffff99")
  ;; (set-face-attribute 'lsp-face-highlight-write nil :background "#666" :foreground "#ff99ff")

  (setq lsp-enable-on-type-formatting nil)
  (setq lsp-idle-delay 1)

  ;; disable cursor hover
  (setq lsp-ui-doc-show-with-mouse nil)
  (setq lsp-ui-doc-show-with-cursor nil)

  (setq lsp-log-io nil)

  (local-set-key (kbd "C-c C-?") 'lsp-ui-doc-glance)
 ))

;; M-, 뒤로가기로 복구
;; (define-key c-mode-base-map "\M-," (function rtags-location-stack-back))

;; helm buffer detail 켜기
(setq helm-buffer-details-flag t)

(use-package ansi-color
    :hook (compilation-filter . ansi-color-compilation-filter))

;; C-x h -> 전체 선택
;; C-u M-| => 외부 커맨드 (파이프)
;; xmllint --format - RET => - 로 stdin

;; (global-set-key (kbd "C-x 1") 'zygospore-toggle-delete-other-windows)

;; which-key 기능 짜증남. 수동으로 켜도록 설정

;; Allow C-h to trigger which-key before it is done automatically
(setq which-key-show-early-on-C-h t)
;; make sure which-key doesn't show normally but refreshes quickly after it is triggered.
(setq which-key-idle-delay 10000)
(setq which-key-idle-secondary-delay 0.05)

;; init-lsp.el 에서 :capf로 설정하고, lsp가 버전 올라가면서 none이 아니고 company-mode가 있으면 활성화 해버린다.
(setq lsp-completion-provider :none)

;;; Switch between .h <--> .inl.h / .hpp

(defconst exordium-cpp-header-switches
  '(("t.cpp"   . ("h" "cpp"))
    ("g.cpp"   . ("h" "cpp"))
    ("u.t.cpp" . ("h" "cpp"))
    ("i.t.cpp" . ("h" "cpp"))
    ("h"       . ("cpp" "cc" "t.cpp" "g.cpp" "u.t.cpp" "i.t.cpp" "c" "hpp" "inl.h"))
    ("hpp"     . ("cpp" "cc" "t.cpp" "g.cpp" "u.t.cpp" "i.t.cpp" "c" "h"))
    ("inl.h"   . ("cpp" "cc" "t.cpp" "g.cpp" "u.t.cpp" "i.t.cpp" "c" "h"))
    ("cpp"     . ("h" "hpp" "t.cpp" "g.cpp" "u.t.cpp" "i.t.cpp"))
    ("cc"      . ("h" "hpp" "t.cc" "u.t.cc" "i.t.cc"))
    ("c"       . ("h")))
  "A-list of extension -> list of matching extensions.")

(defun bde-file-name-extension (file-name)
  "Like `file-name-extension' respecting a BDE-style test driver infixes."
  (cond ((string-suffix-p ".u.t.cpp" file-name)
         "u.t.cpp")
        ((string-suffix-p ".i.t.cpp" file-name)
         "i.t.cpp")
        ((string-suffix-p ".t.cpp" file-name)
         "t.cpp")
        ((string-suffix-p ".g.cpp" file-name)
         "g.cpp")
        ((string-suffix-p ".inl.h" file-name)
         "inl.h")
        (t
         (file-name-extension file-name))))

;; treesit 모드(c-ts-mode/c++-ts-mode)는 CC Mode 파생이 아니라서 키맵 상속 사슬이
;; c++-ts-mode-map -> c-ts-base-mode-map -> prog-mode-map 이다. init-cpp.el 이
;; c-mode-base-map 에 걸어둔 C-<tab> 바인딩이 조회되지 않으므로 다시 걸어준다.
(when exordium-treesit-modes-enable
  (with-eval-after-load 'c-ts-mode
    (bind-key "C-<tab>" #'cpp-switch-h-cpp c-ts-base-mode-map)))

;; python-mode 에서 forward-sexp하면 단어 단위가 아니라 expression 끝으로 가서 귀찮다.
(add-hook 'python-mode-hook
          (lambda () (setq forward-sexp-function nil)))


;; prefs.el에서 lsp-clangd-version 를 설정해도 여전히 global clangd를 쓰는 문제 수정
(with-eval-after-load 'lsp-clangd
  (when (file-executable-p lsp-clangd-binary-path)
    (setq lsp-clients-clangd-executable lsp-clangd-binary-path)

    (let ((clangd-root (file-name-directory
                        (directory-file-name
                         (file-name-directory lsp-clangd-binary-path)))))
      (add-to-list 'lsp-clients-clangd-library-directories clangd-root))))

;; C-x b (switch-to-buffer) 에서 파일 이름이 짤려 보인다. nil이 동작을 이상하게 하는 듯.
(setq helm-buffer-max-length 40)

(with-eval-after-load 'forge
  (setq auth-sources '("~/.authinfo"))
  (add-to-list 'ghub-insecure-hosts "gitlab.snjlab.iso")
  (add-to-list 'forge-alist
               '("gitlab.snjlab.iso"  ; GITHOST
                 "gitlab.snjlab.iso/api/v4"  ; APIHOST
                 "gitlab.snjlab.iso"  ; WEBHOST and INSTANCE_ID
                 forge-gitlab-repository)))

(unless exordium-treesit-modes-enable
  (setq font-lock-maximum-decoration
        '((c++-mode . 2)
          (t . t))))

(provide 'after-init)
;;; after-init.el ends here
