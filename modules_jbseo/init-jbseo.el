;; show buffer-file-name in *message*
(defun jbseo/show-file-name ()
   "Show the full path file name in the minibuffer."
     (interactive)
       (message (buffer-file-name)))

(defun jbseo/copy-full-path-to-kill-ring ()
   "copy buffer's full path to kill ring"
     (interactive)
       (when buffer-file-name
            (kill-new (file-truename buffer-file-name))))

;; vi path +lineno 할 때 편함.
(defun jbseo/copy-full-path-linum ()
   "copy buffer's full path to kill ring"
     (interactive)
       (when buffer-file-name
            (kill-new (concat (file-truename buffer-file-name) " +" (number-to-string (line-number-at-pos))))))

;;; https://www.emacswiki.org/emacs/KillMatchingLines#:~:text=The%20command%20'M%2Dx%20kill%2Dmatching,to%20your%20InitFile%20for%20Emacs.
(defun jbseo/kill-matching-lines (regexp &optional rstart rend interactive)
  "Kill lines containing matches for REGEXP.

See `flush-lines' or `keep-lines' for behavior of this command.

If the buffer is read-only, Emacs will beep and refrain from deleting
the line, but put the line in the kill ring anyway.  This means that
you can use this command to copy text from a read-only buffer.
\(If the variable `kill-read-only-ok' is non-nil, then this won't
even beep.)"
  (interactive
   (keep-lines-read-args "Kill lines containing match for regexp"))
  (let ((buffer-file-name nil)) ;; HACK for `clone-buffer'
    (with-current-buffer (clone-buffer nil nil)
      (let ((inhibit-read-only t))
        (keep-lines regexp rstart rend interactive)
        (kill-region (or rstart (line-beginning-position))
                     (or rend (point-max))))
      (kill-buffer)))
  (unless (and buffer-read-only kill-read-only-ok)
    ;; Delete lines or make the "Buffer is read-only" error.
    (flush-lines regexp rstart rend interactive)))

;;; https://emacsredux.com/blog/2013/04/03/delete-file-and-buffer/
(defun jbseo/delete-file-and-buffer ()
  "Kill the current buffer and deletes the file it is visiting."
  (interactive)
  (let ((filename (buffer-file-name)))
    (when filename
      (if (vc-backend filename)
          (vc-delete-file filename)
        (progn
          (delete-file filename)
          (message "Deleted file %s" filename)
          (kill-buffer))))))

(defun jbseo/quit-compilation-window ()
  "Bury/close the *compilation* window(s) without leaving the selected window."
  (interactive)
  (when (get-buffer "*compilation*")
    (quit-windows-on "*compilation*")))

(defun jbseo/--parse-remote-url (url)
  "Return (HOST . PATH) parsed from git remote URL.
Supports scp-like (git@host:owner/repo.git) and URL forms
\(https://host/owner/repo.git, ssh://git@host:22/owner/repo)."
  (when (and url
             (string-match
              "\\`\\(?:[a-z+]+://\\)?\\(?:[^@/]+@\\)?\\([^:/]+\\)\\(?::[0-9]+\\)?[:/]\\(.+?\\)\\(?:\\.git\\)?/?\\'"
              url))
    (cons (match-string 1 url) (match-string 2 url))))

(defun jbseo/--merge-request-url (remote-url branch)
  "Return the URL to create a MR/PR for BRANCH on REMOTE-URL."
  (pcase (jbseo/--parse-remote-url remote-url)
    (`("github.com" . ,path)
     (format "https://github.com/%s/compare/%s?expand=1" path branch))
    (`("gitlab.snjlab.iso" . ,path)
     (format "http://gitlab.snjlab.iso/%s/-/merge_requests/new?merge_request%%5Bsource_branch%%5D=%s"
             path (url-hexify-string branch)))
    (`(,host . ,path)
     (if (string-match-p "gitlab" host)
         (format "https://%s/%s/-/merge_requests/new?merge_request%%5Bsource_branch%%5D=%s"
                 host path (url-hexify-string branch))
       (user-error "Unsupported git host: %s" host)))
    (_ (user-error "Cannot parse remote url: %s" remote-url))))

(defun jbseo/open-merge-request-url ()
  "Open the page to create a merge request (GitLab) or pull request (GitHub)."
  (interactive)
  (let* ((push-remote (or (magit-get-push-remote)
                          (car (magit-list-remotes))
                          "origin"))
         (branch (or (magit-get-current-branch)
                     (user-error "Not on a branch"))))
    (browse-url (jbseo/--merge-request-url
                 (magit-get "remote" push-remote "url")
                 branch))))

(eval-after-load 'magit
  '(define-key magit-mode-map "v"
               #'jbseo/open-merge-request-url))

;;; 창 하나만 크게 보기 <-> 직전 분할 복구 (winner-undo 와 달리 왕복 1:1)
(defvar jbseo/maximize-window-config nil
  "Window configuration saved before maximizing.")

(defun jbseo/toggle-maximize-window ()
  "Maximize the selected window, or restore the saved layout.
  최대화 상태에서 수동으로 배치를 또 바꾸면 저장된 구 배치가 복원된다.
  그런 경우는 `winner-undo`를 쓴다."
  (interactive)
  (if jbseo/maximize-window-config
      (progn
        (set-window-configuration jbseo/maximize-window-config)
        (setq jbseo/maximize-window-config nil))
    (if (one-window-p)
        (message "Already a single window")
      (setq jbseo/maximize-window-config (current-window-configuration))
      (delete-other-windows))))

(global-set-key (kbd "C-x 1") 'jbseo/toggle-maximize-window)

(provide 'init-jbseo)
