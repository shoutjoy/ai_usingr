# 04. 다른 AI 설정과 같은 질문 비교 ----
# 먼저 00_setup.R을 불러오세요.
# 서버 설치/모델 다운로드/서버 시작은 각 앱에서 먼저 진행합니다.
# 아래 명령은 필요한 공급자의 것만 선택 실행하세요.

# Ollama: 기본 서버 루트 주소. /api/chat을 붙이지 않습니다.
# ollama_setting(base_url = "http://127.0.0.1:11434", port = 11434)
# LM Studio: 실제 서버가 1234일 때의 예시. 프로젝트 기본값은 5678입니다.
# lmstudio_setting(base_url = "http://127.0.0.1:1234", port = 1234)
# Lemonade: 설치 버전에서 안내하는 실제 API 경로와 포트를 확인합니다.
# lemonade_setting(base_url = "http://127.0.0.1:13305/api/v1", port = 13305)
# 각 설정 창: 연결 / 모델 목록 → 모델 선택 → 모델 로드
# → 짧은 응답 테스트 → 설정 저장. 인증이 없으면 키는 비웁니다.
# 인증 환경변수: OLLAMA_API_KEY, LM_API_TOKEN, LEMONADE_API_KEY
# ai_models("ollama")
# ai_models("lmstudio")
# ai_models("lemonade")
# ai_settings("lmstudio")  # 주소/모델과 키 설정 여부만 확인

practice_other_ai <- function(provider = c("ollama", "lmstudio", "lemonade"),
                              viewer = FALSE) {
  provider <- match.arg(provider)
  practice_ask(iris, provider = provider,
    prompt = "Species와 네 수치 변수의 의미를 표로 쓰고, 분석 질문 세 개를 제시해줘.",
    viewer = viewer, max_rows = nrow(iris), max_chars = 30000L,
    max_tokens = 2048L, auto_continue = FALSE)
}
# practice_other_ai("ollama", viewer = FALSE)   # 콘솔
# practice_other_ai("lmstudio", viewer = TRUE)  # RStudio Viewer
# practice_other_ai("lemonade", viewer = FALSE)

# 원래 공급자 함수를 직접 사용하는 예제
# ollama(mtcars, prompt = "연비 분석을 위한 R 코드를 제안해줘.", viewer = FALSE)
# lmstudio(mtcars, prompt = "연비 분석을 위한 R 코드를 제안해줘.", viewer = TRUE)
# lemonade(mtcars, prompt = "연비 분석을 위한 R 코드를 제안해줘.", viewer = FALSE)
# ollama_window(iris, prompt = "품종별 비교를 설명해줘.", max_rows = 150, auto_run = FALSE)
# lmstudio_window(mtcars, prompt = "변수들을 설명해줘.", auto_run = FALSE)
# lemonade_window(mtcars, prompt = "회귀 절차를 설명해줘.", auto_run = FALSE)

practice_compare <- function(providers = c("aistudio", "ollama")) {
  # 선택한 모든 공급자가 준비된 뒤 실행. 공급자마다 별도의 요청을 보냅니다.
  providers <- match.arg(providers,
    c("aistudio", "ollama", "lmstudio", "lemonade"), several.ok = TRUE)
  output <- paste(capture.output(print(summary(lm(mpg ~ wt + hp, mtcars)))),
                  collapse = "\n")
  question <- paste("동일한 mtcars 회귀 출력이야. 계수의 방향과 설명력을 해석하고",
                    "출력에 없는 진단 결과는 만들지 마. 한국어 5문장 이내로 써줘.")
  answers <- setNames(vector("list", length(providers)), providers)
  for (provider in providers) {
    cat("\n===== ", provider, " =====\n", sep = "")
    answers[[provider]] <- practice_ask(output, prompt = question,
      provider = provider, viewer = FALSE, echo = TRUE, progress = FALSE,
      temperature = 0.2, max_tokens = 2048L, auto_continue = FALSE)
  }
  invisible(answers)
}
# answers <- practice_compare(c("aistudio", "lmstudio"))
# names(answers)
# cat(answers[["aistudio"]])
# 숫자 일치, 누락, 인과관계 과장, 코드 실행 가능성을 R 출력과 비교하세요.
