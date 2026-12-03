# 00. 시작과 AI Studio 설정 ----
# RStudio에서 프로젝트 폴더를 작업 폴더로 지정하세요.
# 이 파일은 전체 Source 대신 필요한 줄/블록을 선택하고 Ctrl+Enter로 실행합니다.
# 각 AI 호출은 실행 즉시 질문을 보냅니다.

# 1. 처음 한 번만 필요한 패키지를 설치합니다.
# install.packages(c("dplyr", "broom", "jsonlite", "processx",
#                    "commonmark", "rstudioapi", "later"))

# 2. R을 새로 열 때마다 실행합니다.
library(dplyr)  # library(tidyverse)를 사용해도 됩니다.
library(broom)
source("ai_clients.R", encoding = "UTF-8")

# 3. AI Studio 설정 창을 엽니다.
aistudio_setting()
# https://aistudio.google.com/apikey 에서 준비한 키를 설정 창에 입력하세요.
# 연결 / 모델 목록 → 모델 선택 → 모델 사용 확인
# → 짧은 응답 테스트 → 설정 저장 후 다음 줄을 실행합니다.
# 모델 ID를 직접 추측할 필요 없이 목록에서 선택하면 됩니다.

# 4. 설정 확인과 첫 질문
ai_settings("aistudio")  # 키 원문은 표시하지 않습니다.
aistudio("안녕하세요. R 통계 실습을 도와줘.", viewer = FALSE)

# 5. 가장 간단한 데이터 질문
head(mtcars) %>%
  aistudio("이 데이터의 변수를 설명해줘", viewer = FALSE)

# 참고: 키는 이 실습 파일에 적지 마세요.
# 설정 창으로 입력한 키는 현재 R 세션에서 사용합니다.
# 다음 세션에서도 키를 쓰려면 개인 ~/.Renviron에 GEMINI_API_KEY를 설정하고
# R을 재시작하세요. 설정 저장은 주소와 모델만 저장하며 키는 저장하지 않습니다.
