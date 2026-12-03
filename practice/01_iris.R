# 01. iris 실습 ----
# 먼저 00_setup.R을 불러온 다음 이 파일을 source()하세요.
# 아래 함수 중 원하는 것만 실행합니다. 기본 AI는 AI Studio입니다.

practice_iris_console <- function() {
  # 데이터 없이 개념 질문 → 콘솔 출력
  aistudio(prompt = "iris의 꽃받침과 꽃잎 변수, Species의 의미를 한국어로 설명해줘.",
           viewer = FALSE, echo = TRUE, max_tokens = 1024L, auto_continue = FALSE)
}
# practice_iris_console()

practice_iris_variables <- function(viewer = FALSE) {
  # head(iris)는 6행뿐입니다. 전체 150행을 보내려면 max_rows를 늘립니다.
  # 기본 max_rows=100이면 뒤의 50행이 빠져 품종별 비교가 불완전해집니다.
  aistudio(iris, prompt = paste(
    "전달한 iris 데이터의 변수와 단위를 표로 설명해줘.",
    "품종별로 탐색할 연구질문 3개와 필요한 R 코드를 제안해줘.",
    "검정을 직접 실행했다고 쓰거나 검정 수치를 추측하지 마."),
    max_rows = nrow(iris), max_chars = 30000L,
    viewer = viewer, max_tokens = 2048L, auto_continue = FALSE)
}
# practice_iris_variables(viewer = FALSE)  # 콘솔
# practice_iris_variables(viewer = TRUE)   # RStudio Viewer

practice_iris_anova <- function(viewer = TRUE) {
  # 수치 계산은 R에서, 해석은 계산 결과를 전달하여 요청합니다.
  fit <- aov(Sepal.Length ~ Species, data = iris)
  result <- paste(capture.output({
    cat("품종별 꽃받침 길이 평균(cm)\n")
    print(aggregate(Sepal.Length ~ Species, iris, mean))
    cat("\nANOVA\n")
    print(summary(fit))
    cat("\nTukey 사후비교\n")
    print(TukeyHSD(fit))
  }), collapse = "\n")
  aistudio(result, prompt = paste(
    "제공된 R 출력만 근거로 집단 평균, F와 자유도, p값 및 사후비교를 해석해줘.",
    "APA 형식의 결과 문단과 초보자용 설명을 따로 써줘.",
    "등분산성·잔차 정규성은 아직 확인하지 않았음을 명시해줘."),
    viewer = viewer, max_tokens = 2048L, auto_continue = FALSE)
  invisible(fit)
}
# fit_iris <- practice_iris_anova()
# plot(fit_iris, which = 1)  # R에서 잔차 확인
# ai_continue("위 분석의 가정 점검 R 코드와 결과 해석 시 주의점을 추가해줘.",
#             viewer = FALSE, max_tokens = 1024L, auto_continue = FALSE)

practice_iris_plot <- function(viewer = TRUE) {
  iris |> aistudio(prompt = paste(
    "Species별 Sepal.Length 상자그림과 Petal.Length 대 Petal.Width 산점도를",
    "base R로 그리는 실행 가능한 코드를 작성해줘.",
    "색상 범례를 넣고 관계를 인과관계로 해석하지 마."),
    max_rows = nrow(iris), viewer = viewer,
    max_tokens = 2048L, auto_continue = FALSE)
}
# practice_iris_plot()
# Viewer의 R 코드 블록 → toConsole → 코드를 확인하고 Enter.
# toConsole은 RStudio/later가 필요하며 자동으로 실행하지 않습니다.

practice_iris_window <- function() {
  # 질문을 미리 넣되 자동 전송은 보류. 창에서 질문 수정 → 질문 실행.
  aistudio_window(iris,
    prompt = "Species별 꽃잎 길이를 비교할 연구질문과 분석 순서를 설명해줘.",
    max_rows = nrow(iris), auto_run = FALSE,
    max_tokens = 2048L, auto_continue = FALSE)
}
# practice_iris_window()
# aistudio_window(iris, prompt = "변수 설명을 표로 작성해줘.", max_rows = 150)
# 위 호출은 data/prompt가 있으므로 첫 질문을 자동 실행합니다.
