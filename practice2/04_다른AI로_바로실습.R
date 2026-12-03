# 04. 함수 이름만 바꾸어 다른 AI로 실습 ----
# 프로젝트 루트를 작업 폴더로 지정하고 아래 준비 코드를 실행하세요.
# 아래에서 사용할 AI의 설정과 예제만 선택 실행합니다.
library(dplyr)
library(broom)
source("ai_clients.R", encoding = "UTF-8")

# 1. Ollama ----
# Ollama 앱에서 모델 다운로드 및 서버 실행 후:
ollama_setting(base_url = "http://127.0.0.1:11434", port = 11434)
# 연결 / 모델 목록 → 모델 선택 → 모델 로드 → 응답 테스트 → 설정 저장
head(mtcars) %>%
  ollama("이 데이터의 변수를 설명해줘.", viewer = FALSE)

lm(mpg ~ hp + wt, data = mtcars) %>%
  broom::tidy(conf.int = TRUE) %>%
  ollama_window("회귀분석 결과를 APA 양식으로 보고해줘.")

# 2. LM Studio ----
# 앱에서 모델을 로드하고 API 서버를 시작하세요.
# 실제 포트가 1234일 때의 예시입니다. 프로젝트 기본 포트는 5678입니다.
lmstudio_setting(base_url = "http://127.0.0.1:1234", port = 1234)
# 연결 / 모델 목록 → 모델 선택 → 모델 로드 → 응답 테스트 → 설정 저장
head(mtcars) %>%
  lmstudio("이 데이터의 변수를 설명해줘.", viewer = TRUE)

lm(mpg ~ hp + wt, data = mtcars) %>%
  broom::tidy(conf.int = TRUE) %>%
  lmstudio_window("회귀분석 결과를 APA 양식으로 보고해줘.")

# 3. Lemonade ----
# 앱에서 모델을 로드하고 서버의 실제 API 주소/포트를 확인하세요.
lemonade_setting(base_url = "http://127.0.0.1:13305/api/v1", port = 13305)
# 연결 / 모델 목록 → 모델 선택 → 모델 로드 → 응답 테스트 → 설정 저장
head(mtcars) %>%
  lemonade("이 데이터의 변수를 설명해줘.", viewer = FALSE)

lm(mpg ~ hp + wt, data = mtcars) %>%
  broom::tidy(conf.int = TRUE) %>%
  lemonade_window("회귀분석 결과를 APA 양식으로 보고해줘.")

# 4. 같은 표와 질문으로 AI Studio와 로컬 AI 비교 ----
# 두 공급자 모두 설정을 마친 뒤 원하는 두 블록만 실행하세요.
회귀표 <- lm(mpg ~ hp + wt, data = mtcars) %>%
  broom::tidy(conf.int = TRUE)

회귀표 %>%
  aistudio("회귀계수와 신뢰구간을 해석해줘. 없는 수치는 만들지 마.",
           viewer = FALSE)

회귀표 %>%
  ollama("회귀계수와 신뢰구간을 해석해줘. 없는 수치는 만들지 마.",
         viewer = FALSE)
# 수치 일치, 부호 해석, 근거 없는 주장 여부를 직접 비교합니다.
# 로컬 서버 인증이 없다면 키 칸은 비워두세요.
# 인증을 사용하면 해당 서버에서 설정한 토큰을 설정 창에 입력합니다.
