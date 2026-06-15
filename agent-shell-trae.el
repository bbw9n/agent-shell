;;; agent-shell-trae.el --- Trae agent configurations -*- lexical-binding: t; -*-

;; Copyright (C) 2024 Alvaro Ramirez

;; Author: Alvaro Ramirez https://xenodium.com
;; URL: https://github.com/xenodium/agent-shell

;; This package is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation; either version 3, or (at your option)
;; any later version.

;; This package is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.

;; You should have received a copy of the GNU General Public License
;; along with GNU Emacs.  If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;
;; This file includes Trae-specific configurations.
;;

;;; Code:

(eval-when-compile
  (require 'cl-lib))
(require 'shell-maker)
(require 'acp)

(declare-function agent-shell--indent-string "agent-shell")
(declare-function agent-shell--make-acp-client "agent-shell")
(declare-function agent-shell-make-agent-config "agent-shell")
(autoload 'agent-shell-make-agent-config "agent-shell")
(declare-function agent-shell--dwim "agent-shell")

(defcustom agent-shell-trae-acp-command
  '("traecli" "acp" "serve")
  "Command and parameters for the Trae CLI ACP client.

The first element is the command name, and the rest are command parameters."
  :type '(repeat string)
  :group 'agent-shell)

(defcustom agent-shell-trae-environment
  nil
  "Environment variables for the Trae CLI client.

This should be a list of environment variables to be used when
starting the Trae CLI client process."
  :type '(repeat string)
  :group 'agent-shell)

(defun agent-shell-trae-make-agent-config ()
  "Create a Trae agent configuration.

Returns an agent configuration alist using `agent-shell-make-agent-config'."
  (agent-shell-make-agent-config
   :identifier 'trae
   :mode-line-name "Trae"
   :buffer-name "Trae"
   :shell-prompt "Trae> "
   :shell-prompt-regexp "Trae> "
   :icon-name "trae.png"
   :welcome-function #'agent-shell-trae--welcome-message
   :client-maker (lambda (buffer)
                   (agent-shell-trae-make-client :buffer buffer))
   :install-instructions "See https://docs.trae.cn/cli_agent-client-protocol for ACP setup."))

(defun agent-shell-trae-start-agent ()
  "Start an interactive Trae CLI agent shell."
  (interactive)
  (agent-shell--dwim :config (agent-shell-trae-make-agent-config)
                     :new-shell t))

(cl-defun agent-shell-trae-make-client (&key buffer)
  "Create a Trae CLI ACP client with BUFFER as context."
  (unless buffer
    (error "Missing required argument: :buffer"))
  (when (and (boundp 'agent-shell-trae-command) agent-shell-trae-command)
    (user-error "Please migrate to use agent-shell-trae-acp-command and eval (setq agent-shell-trae-command nil)"))
  (agent-shell--make-acp-client :command (car agent-shell-trae-acp-command)
                                :command-params (cdr agent-shell-trae-acp-command)
                                :environment-variables agent-shell-trae-environment
                                :context-buffer buffer))

(defun agent-shell-trae--welcome-message (config)
  "Return Trae welcome message using `shell-maker' CONFIG."
  (let ((art (agent-shell--indent-string 4 (agent-shell-trae--ascii-art)))
        (message (string-trim-left (shell-maker-welcome-message config) "\n")))
    (concat "\n\n"
            art
            "\n\n"
            message)))

(defun agent-shell-trae--ascii-art ()
  "Trae ASCII art."
  (let* ((is-dark (eq (frame-parameter nil 'background-mode) 'dark))
         (text (string-trim "
 ████████╗██████╗  █████╗ ███████╗
 ╚══██╔══╝██╔══██╗██╔══██╗██╔════╝
    ██║   ██████╔╝███████║█████╗
    ██║   ██╔══██╗██╔══██║██╔══╝
    ██║   ██║  ██║██║  ██║███████╗
    ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝
" "\n")))
    (propertize text 'font-lock-face (if is-dark
                                         '(:foreground "#12D3A8" :inherit fixed-pitch)
                                       '(:foreground "#008C76" :inherit fixed-pitch)))))

(provide 'agent-shell-trae)

;;; agent-shell-trae.el ends here
