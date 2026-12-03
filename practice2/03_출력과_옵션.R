# 03. 복잡한 함수 없이 출력과 옵션 바꾸기 ----
# 프로젝트 루트를 작업 폴더로 지정하고 아래 준비 코드를 실행하세요.
# AI Studio 연결 설정은 00_시작과_AI설정.R을 참고하세요.
library(dplyr)
library(broom)
source("ai_clients.R", encoding = "UTF-8")

# 1. 콘솔에 답변
head(mtcars) %>%
  aistudio("변수를 설명해줘.", viewer = FALSE)

# 2. RStudio Viewer에 답변 (기본값도 TRUE)
head(mtcars) %>%
  aistudio("변수를 표로 설명해줘.", viewer = TRUE)

# 3. 콘솔과 Viewer 양쪽에 답변 본문
head(mtcars) %>%
  aistudio("변수를 표로 설명해줘.",
           viewer = TRUE, echo = TRUE, progress = FALSE)

# 4. 바로 질문창 열고 첫 질문 실행
lm(mpg ~ hp + wt, data = mtcars) %>%
  broom::tidy() %>%
  aistudio_window("회귀분석 결과를 APA 양식으로 보고해줘")

# 5. 질문창에서 질문을 고친 뒤 실행하기
head(mtcars) %>%
  aistudio_window("이 데이터로 할 수 있는 분석을 제안해줘.", auto_run = FALSE)
# + 질문에서 수정한 뒤 질문 실행 또는 Ctrl+Enter.

# 6. 자료 없이 질문하기
aistudio("p값과 유의수준의 차이를 예시로 설명해줘.", viewer = FALSE)
# 빈 질문창만 열기:
aistudio_window()

# 7. 생성 옵션을 호출에 직접 지정
mtcars %>%
  aistudio("연비 분석에 사용할 연구질문을 세 개 제시해줘.",
           viewer = FALSE,
           temperature = 0.2,    # 생성 다양성 (모델의 지원 범위에 맞춤)
           max_tokens = 2048,    # 요청 1회 출력 한도
           stream = TRUE,       # 답변을 조금씩 수신
           auto_continue = FALSE, # 출력 한도 도달 시 자동 이어쓰기 끄기
           timeout = 120,       # 제한 시간(초)
           retries = 0)         # 자동 재시도 끄기

# 8. 응답을 화면에 출력하지 않고 변수로 받기
답변 <- head(mtcars) %>%
  aistudio("변수를 간단히 설명해줘.",
           viewer = FALSE, echo = FALSE, progress = FALSE, stream = FALSE)
cat(답변)
# 필요한 경우 저장:
# writeLines(답변, "mtcars_변수설명.md", useBytes = TRUE)

# 9. 이전 콘솔/Viewer 답변을 바탕으로 추가 질문
lm(mpg ~ hp + wt, data = mtcars) %>%
  broom::tidy(conf.int = TRUE) %>%
  aistudio("계수와 신뢰구간을 설명해줘.", viewer = FALSE)
ai_continue("위 결과를 통계 초보자용 5문장으로 풀어줘.", viewer = FALSE)
# ai_continue()는 주 R 세션의 이전 답변을 이어갑니다.
# 질문창에서 실행한 답변의 후속 질문은 그 창의 이어서 작성으로 진행하세요.

# 10. 원자료 전송 범위
iris %>%
  aistudio("세 품종의 분석 방향을 제안해줘.",
           viewer = FALSE, max_rows = 150, max_chars = 30000)
# max_rows 기본값은 100, max_chars 기본값은 30000입니다.

# 11. MD Pro 문서로 누적하기 (선택 실습)
# 온라인 Viewer 접속과 로컬 8765 포트가 필요합니다.
# head(mtcars) %>%
#   aistudio_md("이 데이터의 변수를 설명해줘")
# 이 기능은 RStudio의 viewer=TRUE와 별개입니다.

# 참고: options(viewer=FALSE) 같은 전역 옵션은 이 AI 함수에 적용되지 않습니다.
# 이 실습에서는 viewer, max_tokens 등을 위처럼 호출마다 직접 지정합니다.
