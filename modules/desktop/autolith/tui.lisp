;;;; -- Ctrl-U and Ctrl-K --

;; Delete to the start of the line, or join the line above if already there.
(defun tui-kill-to-line-start (editor)
  (let* ((text    (line-editor-text editor))
         (cursor  (line-editor-cursor editor))
         (newline (position #\Newline text :end cursor :from-end t))
         (start   (cond ((null newline) 0)
                        ((= (1+ newline) cursor) newline)
                        (t (1+ newline)))))
    (line-editor-set-text editor
                          (concatenate 'string (subseq text 0 start) (subseq text cursor))
                          :cursor start)
    nil))

;; Delete to the end of the line, or join the line below if already there.
(defun tui-kill-to-line-end (editor)
  (let* ((text    (line-editor-text editor))
         (cursor  (line-editor-cursor editor))
         (newline (position #\Newline text :start cursor))
         (end     (cond ((null newline) (length text))
                        ((= newline cursor) (1+ newline))
                        (t newline))))
    (line-editor-set-text editor
                          (concatenate 'string (subseq text 0 cursor) (subseq text end))
                          :cursor cursor)
    nil))

;; Clinedi's versions treat a multi-line draft as one line.
(setf (fdefinition 'clinedi::line-editor--kill-to-start) #'tui-kill-to-line-start
      (fdefinition 'clinedi::line-editor--kill-to-end)   #'tui-kill-to-line-end)

;;;; -- Undo --

(defparameter *tui-undo-limit* 200)

;; editor -> (last-event-kind . ((text cursor attachments) ...)), newest first
(defvar *tui-undo-states* (make-hash-table :test #'eq :weakness :key :synchronized t))

(defun tui-undo--event-kind (event)
  (if (consp event) (first event) event))

(defun tui-undo--continues-p (event last-kind)
  "Group typing by word, and consecutive deletes together."
  (let ((kind (tui-undo--event-kind event)))
    (and (eq kind last-kind)
         (case kind
           ((:backspace :delete) t)
           (:insert (notany #'serapeum:whitespacep (second event)))))))

;; Handle each key as usual, then save the old draft if the key changed it.
(defmethod terminal-ui-dispatch-event :around ((ui terminal-ui) port event)
  (declare (ignore port))
  (if (eq event ':undo)
      (call-next-method)
      (let* ((editor (terminal-ui-editor ui))
             (step   (with-terminal-ui-locked (ui)
                       (list (line-editor-text editor)
                             (line-editor-cursor editor)
                             (terminal-ui--copy-image-attachments (terminal-ui-image-attachments ui))))))
        (multiple-value-prog1 (call-next-method)
          (let ((state (alexandria:ensure-gethash editor *tui-undo-states* (cons nil nil)))
                (text  (line-editor-text editor)))
            (cond
              ((string= text (first step)))
              ;; Clear the undo history once a draft is sent.
              ((and (member event '(:submit :complete)) (zerop (length text)))
               (setf (rest state) nil))
              ((not (and (rest state) (tui-undo--continues-p event (first state))))
               (push step (rest state))
               (when (> (length (rest state)) *tui-undo-limit*)
                 (setf (rest state) (subseq (rest state) 0 *tui-undo-limit*)))))
            (setf (first state) (tui-undo--event-kind event)))))))

;; Put back the last saved draft.
(defmethod terminal-ui-dispatch-event ((ui terminal-ui) port (event (eql ':undo)))
  (declare (ignore port))
  (unless (or (terminal-ui-boot-divert-event ui event) (terminal-ui-selector ui))
    (let* ((editor (terminal-ui-editor ui))
           (state  (gethash editor *tui-undo-states*))
           (step   (pop (rest state))))
      (if step
          (destructuring-bind (text cursor attachments) step
            (with-terminal-ui-locked (ui)
              (terminal-ui--clear-completions ui)
              (terminal-ui--end-completion ui)
              (line-editor-set-text editor text :cursor cursor)
              (setf (terminal-ui-image-attachments ui)      attachments
                    (terminal-ui-completion-dismissed-p ui) t
                    (first state)                           nil)
              (terminal-ui--repaint-live ui)))
          (terminal-ui-set-notice ui "Nothing to undo." :duration-seconds 2))))
  nil)

(setkey :undo '("Ctrl-Y" . "Undo the last edit to the draft."))

;;;; -- Recall waiting messages --

;; Empty Tab recalls the newest steering message, or the newest follow-up if there is no steering.
;; TODO: https://github.com/lambda-symbolics/autolith/issues/415
;; TODO: https://github.com/lambda-symbolics/autolith/issues/416
(defmethod input-port-apply ((view channel-view) (action (eql ':edit-queue)) &optional payload)
  (declare (ignore payload))
  (unless (channel-view-read-only-p view)
    (handler-case
        (let* ((connection-id (channel-view--physical-id view))
               (state         (channel-view--physical-call view ':state :connection-id connection-id))
               (entry         (first (last (getf (getf state :queue) :entries)))))
          (when entry
            (channel-view--show-recalled
             view
             (list* :connection-id connection-id
                    (channel-view--physical-call
                     view ':cancel-input
                     :connection-id connection-id
                     :fields        (list :submission-id (getf entry :submission-id) :return-draft-p t))))
            t))
      ((or autolith-error world-protocol-error) (condition)
        (channel-view--failure view condition)
        nil))))

;;;; -- Reasoning summaries --

;; Show summaries in full.
(setf *application-reasoning-summary-paragraph-limit*      most-positive-fixnum
      *application-reasoning-summary-paragraph-word-limit* most-positive-fixnum)

;; Stream summaries into the transcript instead of the short preview above the prompt.
(sb-int:encapsulate 'terminal-channel-records--publish 'tui-stream-reasoning
                    (lambda (publish renderer)
                      (terminal-channel-records--flush-preview renderer)
                      (funcall publish renderer)))
