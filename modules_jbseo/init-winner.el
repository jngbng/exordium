;;; init-winner.el -- 창 배치 변경 되돌리기 -*- lexical-binding: t -*-
;;; Commentary:
;;
;; winner-mode 는 창 배치 변경을 ring 에 기록해서 되돌릴 수 있게 한다.
;; C-x 1 (delete-other-windows) 로 화면을 한 버퍼로 채운 뒤 직전 분할
;; 상태로 복귀할 때 쓴다.
;;
;; 키 바인딩은 추가하지 않는다. M-x winner-undo / M-x winner-redo 로 쓴다.
;;
;; winner 의 기본 바인딩 C-c <left> / C-c <right>는 exordium의
;; init-window-manager.el 이 windmove-left / windomove-right 에 쓰고 있다.
;; winner-mode-map 은 마이너 모드 맵이라 전역 맵을 가리므로 그냥 켜면
;; windmove 가 죽는다. winner-dont-bind-my-keys 를 t 로 두면 winner.el 이
;; 그 두 개의 define-key 를 건너뛰어 키맵이 빈 상태로 남는다.
;;
;; 이 변수는 defvar 의 초기값 폼에서 한번만 평가되므로 winner.el 이
;; 로드되기 전에 설정해야 한다. 그래서 :config 가 아니라 :init에 둔다.

;;; code:
(use-package winner
  :ensure nil
  :init
  (setq winner-dont-bind-my-keys t)
  :config
  (winner-mode 1))

(provide 'init-winner)
;;; init-winner.el ends here
