# practice2 — 파이프로 바로 실행하는 AI 실습

함수를 새로 정의하지 않고 **데이터 → 분석 → AI 질문** 순서로 실행하는 예제입니다. 기존 practice 자료는 그대로 유지합니다.

## 처음 시작

RStudio에서 프로젝트 루트를 작업 폴더로 지정합니다. 필요한 패키지를 설치한 뒤 아래를 실행하세요.

```r
# 처음 한 번만:
# install.packages(c("dplyr", "broom", "jsonlite", "processx",
#                    "commonmark", "rstudioapi", "later"))

library(dplyr)  # library(tidyverse)도 가능
library(broom)
source("ai_clients.R", encoding = "UTF-8")

aistudio_setting()
```

설정 창에 준비한 API 키를 입력하고 **연결 / 모델 목록 → 모델 선택 → 모델 사용 확인 → 짧은 응답 테스트 → 설정 저장**을 진행합니다. 키를 실습 파일에 직접 적지 않습니다.

## 이렇게 사용합니다

```r
head(mtcars) %>%
  aistudio("이 데이터의 변수를 설명해줘", viewer = FALSE)

head(mtcars) %>%
  aistudio("이 데이터의 변수를 표로 설명해줘", viewer = TRUE)

lm(mpg ~ hp + wt, data = mtcars) %>%
  broom::tidy() %>%
  aistudio_window("회귀분석 결과를 APA 양식으로 보고해줘")
```

**R 파일을 열고 원하는 코드 블록을 선택하여 Ctrl+Enter로 실행하세요.** 전체 Source는 모든 질문을 연속 전송하므로 선택 실행을 권합니다. 파이프 앞의 데이터는 첫 번째 인수, 따옴표 안의 문장은 질문으로 전달됩니다.

## 파일 순서

| 파일 | 실습 |
|---|---|
| [00_시작과_AI설정.R](00_시작과_AI설정.R) | 패키지, AI Studio 설정, 첫 질문 |
| [01_mtcars_바로실습.R](01_mtcars_바로실습.R) | 변수 설명, 요약, 상관, 회귀 APA 보고, t검정 |
| [02_iris_바로실습.R](02_iris_바로실습.R) | 변수 설명, 품종별 요약, ANOVA, 사후비교, 그래프 코드 |
| [03_출력과_옵션.R](03_출력과_옵션.R) | 콘솔·Viewer·질문창, 생성 옵션, 응답 저장, 후속 질문 |
| [04_다른AI로_바로실습.R](04_다른AI로_바로실습.R) | Ollama·LM Studio·Lemonade 설정과 같은 방식의 질문 |

## 기억할 것

- `viewer = FALSE`: 콘솔에 답변. `viewer = TRUE`: RStudio Viewer에 답변.
- `aistudio_window("질문")`: 별도 질문창에서 실행. 질문을 고친 뒤 보내려면 `auto_run = FALSE`를 추가합니다.
- `head()`는 처음 6행만 전달합니다. iris 전체 150행을 보내려면 `iris %>% aistudio("질문", max_rows = 150)`을 사용합니다.
- `broom::tidy()`는 회귀계수 표입니다. 전체 APA 보고에 필요한 모형 적합도는 `broom::glance()`로 함께 전달합니다(01번 파일 8번).
- R이 계산한 결과를 AI에 전달합니다. 생성된 수치·해석·코드는 직접 확인하세요.
- 실행한 AI 호출마다 요청이 발생합니다. 클라우드 사용량과 비용은 사용 계정에 적용됩니다.
- 로컬 AI는 해당 앱에서 모델과 서버를 먼저 준비합니다. 실제 주소와 포트를 설정하세요.

상세 설치 안내는 [기존 README](../README.md)의 공급자별 설정 절에서 확인할 수 있습니다.
