# 03. 콘솔 / Viewer / 옵션 비교 ----
# 먼저 00_setup.R을 불러오세요. 원하는 함수 한 개씩 실행합니다.

practice_console <- function() {
  # 응답 본문을 콘솔에 표시. stream=TRUE는 응답을 조금씩 받습니다.
  aistudio(prompt = "평균과 중앙값의 차이를 예시와 함께 설명해줘.",
    viewer = FALSE, echo = TRUE, stream = TRUE,
    max_tokens = 1024L, auto_continue = FALSE)
}
# practice_console()

practice_viewer <- function() {
  # RStudio Viewer에 Markdown 표/수식을 렌더링. 콘솔에는 진행 정보 표시.
  aistudio(prompt = paste(
    "평균·중앙값·표준편차를 Markdown 표로 비교해줘.",
    "표본평균 수식도 LaTeX로 작성해줘."),
    viewer = TRUE, echo = FALSE, stream = TRUE,
    max_tokens = 2048L, auto_continue = FALSE)
}
# practice_viewer()

practice_both <- function() {
  # Viewer와 콘솔에 본문을 모두 표시하려면 echo=TRUE를 명시합니다.
  aistudio(prompt = "상관분석과 회귀분석을 비교하는 표를 만들어줘.",
    viewer = TRUE, echo = TRUE, progress = FALSE,
    max_tokens = 1024L, auto_continue = FALSE)
}
# practice_both()

practice_capture <- function() {
  # 출력 없이 문자열로 받기. API 요청은 여전히 실행됩니다.
  answer <- aistudio(prompt = "표준오차를 두 문장으로 설명해줘.",
    viewer = FALSE, echo = FALSE, progress = FALSE, stream = FALSE,
    max_tokens = 1024L, auto_continue = FALSE)
  # 다음 줄은 필요한 경우 선택 실행하세요.
  # cat(answer)
  # writeLines(answer, "표준오차_답변.md", useBytes = TRUE)
  answer
}
# answer <- practice_capture()
# cat(answer)

practice_options <- function() {
  # options()는 실습용 practice_ask()를 통해서만 적용됩니다.
  # 호출별 인수 > practice.ai 전역 옵션 > 원래 함수 기본값 순서입니다.
  old <- options(practice.ai = list(provider = "aistudio",
    viewer = FALSE, echo = TRUE, stream = FALSE, temperature = 0.2,
    max_tokens = 1024L, max_rows = 150L, max_chars = 30000L,
    timeout = 120L, retries = 0L, auto_continue = FALSE))
  on.exit(options(old), add = TRUE)  # 함수 종료 시 이전 옵션 복원
  practice_ask(prompt = "분산과 표준편차를 비교해줘.")
  # 같은 설정을 사용하고 이번 호출의 길이/온도만 변경
  practice_ask(prompt = "iris를 이용한 탐색적 분석 질문 세 개를 제안해줘.",
               temperature = 0.5, max_tokens = 2048L)
}
# practice_options()
# 원래 함수를 직접 호출할 때는 options() 대신 인수로 지정합니다.
# aistudio(iris, prompt = "변수 설명을 표로 써줘.", viewer = FALSE,
#          temperature = 0.2, max_rows = 150L, max_tokens = 2048L)

practice_window <- function() {
  # Viewer는 답변 표시용, 질문창은 질문 입력·수정·히스토리용입니다.
  aistudio_window(prompt = "정규분포를 초보자에게 설명해줘.",
    auto_run = FALSE, max_tokens = 2048L, auto_continue = FALSE)
}
# practice_window()
# 창에서 + 질문 → 질문 입력 → Ctrl+Enter / 질문 실행 → PV·MD 확인.
# 빈 질문창(요청하지 않음): aistudio_window()
# 즉시 첫 질문 실행: aistudio_window(prompt = "유의수준을 설명해줘.")
# 이전 응답 복원(요청하지 않음):
# aistudio_window(initial_response = ai_last_response())
# MD Pro 문서에 누적(온라인 Viewer와 8765 포트 필요):
# aistudio_md(iris, prompt = "변수 설명을 작성해줘.", max_rows = 150,
#             auto_run = FALSE, auto_continue = FALSE)
