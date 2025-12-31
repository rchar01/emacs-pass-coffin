;;; pass-coffin-test.el --- Tests for pass-coffin.el -*- lexical-binding: t; -*-

;; Copyright (C) 2025 Robert Charusta

;; Author: Robert Charusta <rch-public@posteo.net>
;; URL: https://codeberg.org/rch/emacs-pass-coffin
;; Package-Requires: ((emacs "28.1"))

;; This file is NOT part of GNU Emacs.

;; This program is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published by
;; the Free Software Foundation, either version 3 of the License, or
;; (at your option) any later version.
;;
;; This program is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this program.  If not, see
;; <https://www.gnu.org/licenses/>.

;;; Commentary:

;; Minimal ERT tests for pass-coffin.el.
;;
;; These tests are hermetic: they do not call the real `pass'
;; executable.  Instead, `pass-coffin--run-pass' is rebound with
;; `cl-letf' so the tests can verify the argument list passed to `pass'
;; without invoking external programs.
;;
;; Note: We intentionally do NOT rebind built-in subrs such as `message'
;; or `read-string', to avoid native-comp subr-trampoline issues in some
;; environments.

;;; Code:

(require 'ert)
(require 'cl-lib)
(require 'pass-coffin)

(ert-deftest pass-coffin--strip-ansi-strips-escapes-and-newline ()
  "Ensure ANSI escape sequences and trailing newline are removed."
  (should (equal (pass-coffin--strip-ansi "\x1b[31mred\x1b[0m\n") "red")))

(ert-deftest pass-coffin-open-builds-command-without-time ()
  "Ensure `pass-coffin-open' runs pass open when TIME is nil."
  (let (seen-args)
    (cl-letf (((symbol-function #'pass-coffin--run-pass)
               (lambda (&rest args)
                 (setq seen-args args)
                 "ok")))
      (should (equal (pass-coffin-open nil) "ok"))
      (should (equal seen-args '("open"))))))

(ert-deftest pass-coffin-open-builds-command-with-time ()
  "Ensure `pass-coffin-open' uses -t when TIME is provided."
  (let (seen-args)
    (cl-letf (((symbol-function #'pass-coffin--run-pass)
               (lambda (&rest args)
                 (setq seen-args args)
                 "ok")))
      (should (equal (pass-coffin-open "5s") "ok"))
      (should (equal seen-args '("open" "-t" "5s"))))))

(ert-deftest pass-coffin-open-timer-empty-duration-runs-pass-open ()
  "Ensure empty duration in `pass-coffin-open-timer' runs pass open."
  (let (seen-args)
    (cl-letf (((symbol-function #'pass-coffin--run-pass)
               (lambda (&rest args)
                 (setq seen-args args)
                 "ok")))
      (should (equal (pass-coffin-open-timer "") "ok"))
      (should (equal seen-args '("open"))))))

(ert-deftest pass-coffin-open-timer-duration-runs-pass-open-t ()
  "Ensure non-empty duration in `pass-coffin-open-timer' uses -t."
  (let (seen-args)
    (cl-letf (((symbol-function #'pass-coffin--run-pass)
               (lambda (&rest args)
                 (setq seen-args args)
                 "ok")))
      (should (equal (pass-coffin-open-timer "10s") "ok"))
      (should (equal seen-args '("open" "-t" "10s"))))))

(ert-deftest pass-coffin-close-runs-pass-close ()
  "Ensure `pass-coffin-close' runs pass close."
  (let (seen-args)
    (cl-letf (((symbol-function #'pass-coffin--run-pass)
               (lambda (&rest args)
                 (setq seen-args args)
                 "ok")))
      (should (equal (pass-coffin-close) "ok"))
      (should (equal seen-args '("close"))))))

(ert-deftest pass-coffin-timer-runs-pass-timer ()
  "Ensure `pass-coffin-timer' runs pass timer."
  (let (seen-args)
    (cl-letf (((symbol-function #'pass-coffin--run-pass)
               (lambda (&rest args)
                 (setq seen-args args)
                 "ok")))
      (should (equal (pass-coffin-timer) "ok"))
      (should (equal seen-args '("timer"))))))

(ert-deftest pass-coffin-timer-stop-runs-pass-timer-stop ()
  "Ensure `pass-coffin-timer-stop' runs pass timer stop."
  (let (seen-args)
    (cl-letf (((symbol-function #'pass-coffin--run-pass)
               (lambda (&rest args)
                 (setq seen-args args)
                 "ok")))
      (should (equal (pass-coffin-timer-stop) "ok"))
      (should (equal seen-args '("timer" "stop"))))))

(provide 'pass-coffin-test)
;;; pass-coffin-test.el ends here
