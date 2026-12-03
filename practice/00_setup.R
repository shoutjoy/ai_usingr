# 00. 준비와 AI Studio 설정 ----
# 프로젝트 루트에서 source("practice/00_setup.R", encoding = "UTF-8")
# 이 파일은 함수만 준비합니다. 설정 창/API 요청은 아래 예제 명령을 선택 실행하세요.
local({
  paths <- vapply(sys.frames(), function(f) {
    if (is.null(f$ofile)) "" else as.character(f$ofile)[1L]
  }, character(1))
  paths <- paths[nzchar(paths)]
  root <- if (length(paths)) dirname(dirname(normalizePath(tail(paths, 1L),
    winslash = "/", mustWork = TRUE))) else getwd()
  source(file.path(root, "ai_clients.R"), local = .GlobalEnv,
         encoding = "UTF-8", keep.source = TRUE)
})

# 최초 1회(필요한 패키지만 설치):
# install.packages(c("jsonlite", "processx", "commonmark", "rstudioapi", "later"))

# 방법 A: 설정 창에 키를 직접 입력하고 모델 목록 → 모델 선택
# → 모델 사용 확인 → 짧은 응답 테스트 → 설정 저장 순서로 진행합니다.
# aistudio_setting()
# ai_settings("aistudio")  # 키 원문 없이 설정 확인

# 방법 B: 개인 환경변수 GEMINI_API_KEY가 준비된 경우
# 키는 프로젝트 파일에 쓰지 말고 개인 ~/.Renviron 등에 보관하세요.
# file.edit(path.expand("~/.Renviron"))
# 개인 파일에 GEMINI_API_KEY=발급받은키 저장 후 R을 재시작합니다.
# 이 클라이언트는 GOOGLE_API_KEY 대신 GEMINI_API_KEY를 읽습니다.
# nzchar(Sys.getenv("GEMINI_API_KEY"))  # 값 자체는 출력하지 않습니다.
# ids <- ai_models("aistudio")
# print(ids)
# 선택한_모델 <- ids[[1L]]  # 목록을 읽고 원하는 실제 ID로 바꿔도 됩니다.
# aistudio_setting(model = 선택한_모델, api_key = Sys.getenv("GEMINI_API_KEY"),
#                  open = FALSE, save = TRUE)
# save=TRUE는 주소와 모델만 저장합니다. 키는 파일에 저장하지 않습니다.

practice_setup_aistudio <- function(model = NULL) {
  if (!nzchar(Sys.getenv("GEMINI_API_KEY"))) {
    stop("GEMINI_API_KEY를 준비하거나 aistudio_setting()에서 키를 입력하세요.")
  }
  ids <- ai_models("aistudio", api_key = Sys.getenv("GEMINI_API_KEY"))
  if (!length(ids)) stop("이 키로 사용할 수 있는 텍스트 모델이 없습니다.")
  if (is.null(model)) {
    print(ids)
    return(invisible(ids))  # 목록만 확인. 생성 요청은 하지 않습니다.
  }
  if (!model %in% ids) stop("조회된 목록의 실제 모델 ID를 사용하세요.")
  aistudio_setting(model = model, api_key = Sys.getenv("GEMINI_API_KEY"),
                   open = FALSE, save = TRUE)
}
# practice_setup_aistudio()          # 모델 목록 조회
# practice_setup_aistudio("목록에서 선택한 실제 ID")
# ai_test_connection("aistudio")     # 짧은 생성 요청

# 실습 전용 options() 연결 함수 ----
# 기존 aistudio()/ollama() 등은 practice.ai 옵션을 직접 읽지 않습니다.
# practice_ask()를 통해 호출할 때만 아래 전역 옵션을 사용합니다.
practice_ask <- function(data = NULL, prompt, provider = NULL, ...) {
  defaults <- getOption("practice.ai", list())
  if (!is.list(defaults)) stop("practice.ai는 list로 설정하세요.")
  if (is.null(provider)) provider <- defaults$provider
  if (is.null(provider)) provider <- "aistudio"
  provider <- match.arg(provider, c("aistudio", "ollama", "lmstudio", "lemonade"))
  defaults$provider <- NULL
  defaults$data <- NULL
  defaults$prompt <- NULL
  args <- utils::modifyList(defaults, list(...), keep.null = TRUE)
  fun <- switch(provider, aistudio = aistudio, ollama = ollama,
                lmstudio = lmstudio, lemonade = lemonade)
  do.call(fun, c(list(data = data, prompt = prompt), args))
}
# options(practice.ai = list(provider = "aistudio", viewer = FALSE,
#   stream = TRUE, temperature = 0.2, max_tokens = 2048L,
#   auto_continue = FALSE))
# practice_ask(prompt = "상관과 회귀의 차이를 세 문장으로 설명해줘.")
# practice_ask(prompt = "통계 가설검정의 절차를 설명해줘.", viewer = TRUE)
# options(practice.ai = NULL)  # 실습 전역 옵션 해제
