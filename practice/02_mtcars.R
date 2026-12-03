# 02. mtcars 실습 ----
# 먼저 00_setup.R을 불러온 다음 이 파일을 source()하세요.

practice_mtcars_data <- function() {
  # 기본 직렬화는 행 이름을 보내지 않으므로 차종을 명시적인 열로 만듭니다.
  data.frame(car = rownames(mtcars), mtcars, row.names = NULL)
}

practice_mtcars_questions <- function(viewer = FALSE) {
  aistudio(practice_mtcars_data(), prompt = paste(
    "mtcars의 mpg, wt, hp, cyl, am 변수와 단위를 표로 설명해줘.",
    "연비를 주제로 기술통계·상관·집단비교·회귀 질문을 각각 하나씩 제안해줘.",
    "wt는 1000파운드 단위, am은 0=자동·1=수동임을 구분해줘.",
    "이 32대 자동차 자료를 전체 자동차로 일반화하는 데 한계가 있음을 설명해줘."),
    viewer = viewer, max_rows = 32L, max_tokens = 2048L, auto_continue = FALSE)
}
# practice_mtcars_questions(viewer = TRUE)
# practice_mtcars_questions(viewer = TRUE)

practice_mtcars_correlation <- function(viewer = TRUE) {
  test <- cor.test(mtcars$mpg, mtcars$wt, method = "pearson")
  result <- paste(capture.output(print(test)), collapse = "\n")
  aistudio(result, prompt = paste(
    "mpg(연비)와 wt(1000파운드)의 Pearson 상관검정 출력이야.",
    "상관계수·신뢰구간·p값을 출력에 근거해 설명해줘.",
    "상관이 인과를 뜻하지 않는 이유와 산점도 확인 R 코드도 작성해줘."),
    viewer = viewer, max_tokens = 2048L, auto_continue = FALSE)
  invisible(test)
}
# practice_mtcars_correlation()
cor.test(mtcars$mpg, mtcars$wt, method = "pearson") %>%
  aistudio_md("이 결과를 apa양식으로 작성해줘 ")

practice_mtcars_regression <- function(viewer = TRUE) {
  fit <- lm(mpg ~ wt + hp, data = mtcars)
  result <- paste(capture.output({
    print(summary(fit))
    cat("\n회귀계수의 95% 신뢰구간\n")
    print(confint(fit))
  }), collapse = "\n")
  aistudio(result, prompt = paste(
    "mtcars의 mpg ~ wt + hp 회귀 결과야.",
    "wt는 1000파운드, hp는 마력이야. 다른 변수를 고정한 계수의 의미,",
    "모형 설명력과 신뢰구간을 해석하고 APA 결과 문단을 써줘.",
    "제공되지 않은 진단 결과는 추측하지 말고 진단용 R 코드를 제안해줘."),
    viewer = viewer, max_tokens = 2048L, auto_continue = FALSE)
  invisible(fit)
}
# fit_cars <- practice_mtcars_regression()
# plot(fit_cars, which = 1)
# ai_continue("위 결과를 통계 초보자가 이해할 수 있도록 5문장으로 풀어줘.",
#             viewer = FALSE, max_tokens = 1024L, auto_continue = FALSE)

practice_mtcars_ttest <- function(viewer = FALSE) {
  cars <- transform(mtcars, transmission = factor(am, levels = c(0, 1),
                                                labels = c("자동", "수동")))
  result <- paste(capture.output({
    print(aggregate(mpg ~ transmission, cars, mean))
    print(t.test(mpg ~ transmission, data = cars))
  }), collapse = "\n")
  aistudio(result, prompt = paste(
    "자동과 수동의 연비를 비교한 Welch t검정이야.",
    "집단 순서에 따른 차이의 방향과 신뢰구간을 해석해줘.",
    "차량 중량 등 교란요인 때문에 변속기가 연비 차이의 원인이라고",
    "단정할 수 없다는 한계도 적어줘."),
    viewer = viewer, max_tokens = 2048L, auto_continue = FALSE)
}
# practice_mtcars_ttest()

practice_mtcars_window <- function() {
  aistudio_window(practice_mtcars_data(),
    prompt = "연비를 종속변수로 하는 회귀분석 절차와 R 코드를 제안해줘.",
    auto_run = FALSE, max_tokens = 2048L, auto_continue = FALSE)
}
# practice_mtcars_window()
