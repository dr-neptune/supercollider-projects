;;; supercollider-project.el --- Reload this project's scores -*- lexical-binding: t; -*-

(require 'sclang)

(defconst supercollider-project--launcher
  (expand-file-name "../bin/sclang"
                    (file-name-directory (or load-file-name buffer-file-name)))
  "Interpreter launcher belonging to this checkout.")

(defvar supercollider-project--restarting nil)

(defun supercollider-project--wait (ready timeout description)
  "Wait up to TIMEOUT seconds for READY while processing interpreter output.
DESCRIPTION identifies the operation if it fails.  Cancel with `keyboard-quit'."
  (let ((deadline (+ (float-time) timeout)))
    (while (not (funcall ready))
      (unless (process-live-p (sclang-get-process))
        (user-error "Sclang exited while %s. See the SuperCollider post buffer"
                    description))
      (when (> (float-time) deadline)
        (user-error "Timed out while %s. See the SuperCollider post buffer"
                    description))
      (accept-process-output nil 0.1))))

;;;###autoload
(defun supercollider-project-restart-and-play ()
  "Restart SuperCollider, reload this score from disk, and play it.
Use this checkout's Nix launcher.  Wait for the audio server to exit and
for the new interpreter to initialize.  Ask before discarding unsaved
buffer edits.  Run from a local .scd file.  Cancel waiting with C-g."
  (interactive)
  (unless (and buffer-file-name
               (string-equal (file-name-extension buffer-file-name) "scd")
               (not (file-remote-p buffer-file-name)))
    (user-error "Run this command from a local .scd file"))
  (unless (file-readable-p buffer-file-name)
    (user-error "The score file is missing or unreadable"))
  (unless (file-executable-p supercollider-project--launcher)
    (user-error "Project launcher is missing at %s" supercollider-project--launcher))
  (when supercollider-project--restarting
    (user-error "A SuperCollider restart is already in progress"))
  (let ((score-buffer (current-buffer))
        (supercollider-project--restarting t))
    ;; Resolve unsaved edits before stopping playback.
    (when (and (buffer-modified-p)
               (not (yes-or-no-p "Discard unsaved score edits and reload from disk? ")))
      (user-error "Restart cancelled"))
    (revert-buffer t t t)
    (message "Restarting SuperCollider...")
    (when (process-live-p (sclang-get-process))
      (supercollider-project--wait
       #'sclang-library-initialized-p 180 "initializing the current interpreter")
      (sclang-eval-sync
       "{ var server = s ? Server.default; CmdPeriod.run; server.quit; nil }.value")
      (supercollider-project--wait
       (lambda () (sclang-eval-sync "(s ? Server.default).applicationRunning.not"))
       10 "stopping the audio server"))
    (sclang-stop)
    (setq sclang-program supercollider-project--launcher)
    (sclang-start)
    (supercollider-project--wait
     #'sclang-library-initialized-p 180 "starting the project interpreter")
    (with-current-buffer score-buffer
      (sclang-eval-string (sclang-format "%o.load;" buffer-file-name))
      (message "Loaded %s in the restarted SuperCollider"
               (file-name-nondirectory buffer-file-name)))))

(define-key sclang-mode-map (kbd "C-c r")
            #'supercollider-project-restart-and-play)

(provide 'supercollider-project)
;;; supercollider-project.el ends here
