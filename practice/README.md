# iris·mtcars로 배우는 R AI 실습

RStudio에서 프로젝트 폴더를 작업 폴더로 지정하고 아래 순서로 진행합니다. R 기본 데이터인 iris와 mtcars를 사용하므로 별도 자료 파일은 필요 없습니다.

## 1. 시작하기

```r
# 처음 한 번, 필요한 패키지를 설치합니다.
install.packages(c("jsonlite", "processx", "commonmark", "rstudioapi", "later"))

source("practice/00_setup.R", encoding = "UTF-8")
aistudio_setting()
```

[Google AI Studio API Keys](https://aistudio.google.com/apikey)에서 키를 준비합니다. 설정 창에 키 원문을 입력하고 **연결 / 모델 목록 → 모델 선택 → 모델 사용 확인 → 짧은 응답 테스트 → 설정 저장**을 진행합니다. 서버 주소는 `https://generativelanguage.googleapis.com/v1beta`입니다. 모델은 계정에서 조회된 실제 ID를 선택합니다. PC에 Gemini 모델을 설치할 필요는 없습니다. [공식 키 안내](https://ai.google.dev/gemini-api/docs/api-key)

키를 코드·과제·Git 저장소에 적지 마세요. 설정 창으로 입력한 키는 현재 R 세션에서 사용합니다. 다음 세션에서도 사용하려면 개인 `~/.Renviron`에 `GEMINI_API_KEY=발급받은키`를 저장하고 R을 재시작합니다. 이 프로젝트는 `GEMINI_API_KEY`를 읽습니다. `save=TRUE`는 주소와 모델만 저장합니다. 실습 자료와 질문은 선택한 AI 서버로 전송되며, 클라우드 API 호출에는 사용 한도와 비용이 적용될 수 있습니다.

```r
ai_settings("aistudio")  # 키 원문은 출력하지 않습니다.
# 환경변수로 키를 준비했다면:
practice_setup_aistudio()  # 모델 목록만 확인
# practice_setup_aistudio("조회된 실제 모델 ID")
# ai_test_connection("aistudio")  # 생성 요청으로 연결 확인
```

## 2. 실습 파일과 실행 순서

| 파일 | 주요 내용 |
|---|---|
| [00_setup.R](00_setup.R) | 함수 불러오기, AI Studio 설정, 환경변수, 실습 공통 옵션 |
| [01_iris.R](01_iris.R) | 변수 설명, 전체 150행 전달, ANOVA·사후비교, 그래프, 질문창 |
| [02_mtcars.R](02_mtcars.R) | 연구질문, 상관, 회귀, Welch t검정, 차종 이름 전달 |
| [03_options_and_viewer.R](03_options_and_viewer.R) | 콘솔·Viewer·동시 출력, 응답 저장, 전역 옵션, 질문창·MD Pro |
| [04_other_ai.R](04_other_ai.R) | Ollama·LM Studio·Lemonade 설정, 동일 질문의 응답 비교 |

**파일을 source()하는 것만으로 질문을 전송하지 않습니다.** 함수 정의를 불러온 다음 원하는 실습 함수를 한 개씩 실행합니다. RStudio에서 파일을 열어 주석의 예제 명령을 선택 실행해도 됩니다.

```r
source("practice/01_iris.R", encoding = "UTF-8")
source("practice/02_mtcars.R", encoding = "UTF-8")
source("practice/03_options_and_viewer.R", encoding = "UTF-8")
source("practice/04_other_ai.R", encoding = "UTF-8")

practice_iris_console()                     # 개념 질문, 콘솔
practice_iris_variables(viewer = TRUE)      # 변수 설명, Viewer
fit_iris <- practice_iris_anova(viewer = TRUE)
practice_iris_plot(viewer = TRUE)
practice_mtcars_questions(viewer = FALSE)
practice_mtcars_correlation(viewer = TRUE)
fit_cars <- practice_mtcars_regression(viewer = TRUE)
practice_mtcars_ttest(viewer = FALSE)
```

숫자는 R에서 먼저 계산하고 그 출력을 AI에 전달하여 해석을 요청합니다. AI가 제안한 코드는 확인한 뒤 실행합니다. Viewer의 코드 블록에서 **toConsole**을 누르면 RStudio 콘솔 입력란으로 이동하며 Enter로 직접 실행합니다.

## 3. 콘솔과 Viewer에 같은 질문 보내기

```r
aistudio(iris, prompt = "변수 설명을 표로 써줘.",
         max_rows = 150, viewer = FALSE)  # 콘솔 본문
aistudio(iris, prompt = "변수 설명을 표로 써줘.",
         max_rows = 150, viewer = TRUE)   # RStudio Viewer
aistudio(prompt = "상관과 회귀의 차이를 설명해줘.",
         viewer = TRUE, echo = TRUE, progress = FALSE) # 두 곳에 본문
answer <- aistudio(prompt = "표준오차를 설명해줘.",
                   viewer = FALSE, echo = FALSE, progress = FALSE)
cat(answer)
# writeLines(answer, "AI_답변.md", useBytes = TRUE)
```

`viewer=TRUE`는 RStudio와 `rstudioapi`가 필요합니다. 일반 R 콘솔이나 Rscript에서는 `viewer=FALSE`를 사용합니다. Viewer는 Markdown 답변 표시 화면이며, 화면에서 직접 질문을 입력하고 수정하려면 별도 질문창을 엽니다.

```r
practice_iris_window()     # 질문을 준비하고 실행을 기다림
practice_mtcars_window()
# 직접 호출:
aistudio_window(iris, prompt = "품종별 비교 방법을 알려줘.",
                max_rows = 150, auto_run = FALSE)
# auto_run=FALSE를 빼면 data/prompt가 있는 첫 질문은 자동 실행합니다.
# aistudio_window()  # 빈 질문창, 요청하지 않음
```

질문창에서 **+ 질문 → 입력 → 질문 실행 또는 Ctrl+Enter**로 실행하고 PV/MD 탭에서 답변을 확인합니다. 질문 히스토리·복사·다운로드는 메뉴에서 사용합니다. **새 질문**은 원래 자료로 독립 요청을 준비하며 **이어서 작성**은 현재 대화를 이어갑니다. 주 R 세션의 `ai_continue()`는 주 세션의 이전 요청을 이어갑니다. 질문창에서 만든 답변은 질문창과 `ai_history()`에서 확인합니다.

MD Pro에 문서를 누적하려면 `aistudio_md(iris, prompt="변수 설명", max_rows=150, auto_run=FALSE)`를 사용합니다. 이는 RStudio Viewer와 별도 기능이며 온라인 Viewer 접속과 로컬 8765 포트가 필요합니다.

## 4. 옵션 실습

| 인수 | 적용과 실습 포인트 |
|---|---|
| `viewer` | TRUE: RStudio Viewer / FALSE: 콘솔 또는 문자열 수신 |
| `echo` | TRUE: 콘솔에도 본문 출력 / FALSE: 본문 출력 억제. 기본값은 진행 표시 여부에 따라 결정 |
| `progress` | 콘솔 진행 표시. Viewer 호출에서 기본 TRUE |
| `stream` | TRUE: 답변을 조금씩 수신 / FALSE: 완성된 응답 수신 |
| `temperature` | 생성 다양성 설정. 기본 0.2, 공급자·모델의 지원 범위에 맞춤 |
| `max_tokens` | 요청 1회의 출력 토큰 한도. 일반 질문 함수 기본 4096 |
| `auto_continue` | 출력 한도에 걸렸을 때 자동 이어쓰기. 실습 함수는 FALSE로 지정 |
| `max_continuations` | 자동 이어쓰기 최대 횟수. 기본 3 |
| `max_rows` | 데이터프레임 전송 행 수. 기본 100이므로 iris 전체는 150으로 지정 |
| `max_chars` | 입력 자료 문자열 길이 한도. 기본 30000. max_rows와 함께 적용 |
| `timeout` | 요청 제한 시간(초). 기본 600 |
| `retries` / `retry_wait` | 재시도 횟수와 대기 초. 기본 3 / 2, 재시도 가능한 오류에 적용 |
| `system_prompt` | 응답 역할·기준을 직접 지정. 제공된 R 출력에 근거하도록 지시 가능 |
| `auto_run` | 질문창 함수에서 첫 질문 자동 실행 여부. 일반 질문 함수의 인수가 아님 |

`head(iris)`는 첫 6행만 전달합니다. `max_rows=150`을 지정해도 이미 잘라낸 6행이 복구되지는 않습니다. mtcars의 행 이름은 기본 전송에서 생략되므로 실습에서는 차종을 `car` 열로 만듭니다.

`options()`로 여러 실습에 같은 설정을 적용하려면 **00_setup.R에서 제공한 practice_ask()**를 사용합니다. 기존 `aistudio()` 등은 `practice.ai`를 직접 읽지 않습니다.

```r
old <- options(practice.ai = list(provider = "aistudio",
  viewer = FALSE, stream = TRUE, temperature = 0.2,
  max_tokens = 2048L, max_rows = 150L, auto_continue = FALSE))
practice_ask(iris, prompt = "변수와 분석 주제를 설명해줘.")
practice_ask(mtcars, prompt = "연비 분석 절차를 설명해줘.", viewer = TRUE)
options(old)
```

개별 호출 인수가 실습 전역 옵션보다 우선합니다. 공급자를 바꿀 때 전역 옵션에 이전 공급자의 `model`, `base_url`, `api_key`를 넣어 두지 마세요. 공급자 연결 정보는 `*_setting()`에 저장하고 공통 옵션에는 출력·생성 설정을 넣는 편이 간단합니다.

## 5. 다른 AI 사용

프로젝트가 지원하는 네 공급자를 사용합니다. 로컬 AI는 해당 앱에서 모델 다운로드·로드와 API 서버 시작을 먼저 완료합니다. 주소·모델 ID는 현재 서버가 표시하는 값을 사용합니다. 자세한 설치 안내는 [프로젝트 README](../README.md)의 공급자별 설정 절을 참고합니다.

```r
ollama_setting(base_url = "http://127.0.0.1:11434", port = 11434)
lmstudio_setting(base_url = "http://127.0.0.1:1234", port = 1234)
lemonade_setting(base_url = "http://127.0.0.1:13305/api/v1", port = 13305)
# 필요한 설정 창만 열어 모델 조회·선택·로드·테스트·저장합니다.

practice_other_ai("ollama", viewer = FALSE)
practice_other_ai("lmstudio", viewer = TRUE)
practice_other_ai("lemonade", viewer = FALSE)
# 두 공급자 모두 연결 준비가 끝난 후:
answers <- practice_compare(c("aistudio", "lmstudio"))
```

동일한 회귀 결과와 질문을 보내 수치 일치·누락·인과관계 과장·R 코드의 실행 가능성을 비교합니다. 질문마다 요청이 발생합니다.

## 6. 스스로 해 볼 질문과 확인 과제

1. iris: Sepal.Length와 Petal.Length의 관계를 어떤 그림으로 볼 수 있는가? R 코드 작성 → 직접 실행 → 결과 해석 요청.
2. iris: ANOVA의 유의한 결과만으로 어느 품종끼리 다른지 알 수 있는가? 사후비교 출력과 연결해 설명 요청.
3. mtcars: wt 계수와 hp 계수의 크기를 단위가 다른 상태에서 바로 비교해도 되는가?
4. mtcars: 자동·수동 연비 차이를 변속기의 인과효과라고 말할 수 있는가?
5. 같은 R 출력을 콘솔과 Viewer에서 각각 질문하고 표·수식·코드 표시의 차이를 확인.
6. 같은 질문을 두 공급자에 보내 결과를 대조하고 틀리거나 근거가 없는 문장을 표시.

## 7. 연결이 안 될 때

- Viewer 오류: RStudio에서 실행하는지 확인하거나 `viewer=FALSE` 사용.
- 키/권한 오류: `ai_settings("aistudio")`에서 키 설정 여부 확인 후 설정 창에서 재입력.
- 모델 오류: `ai_models("aistudio")`로 다시 조회하여 실제 ID 선택.
- 요청 한도/비용: 프로젝트의 API 사용량을 확인하고 반복 실습 횟수 조절.
- curl 종료 7: 로컬 API 서버 시작 여부와 실제 주소·포트 확인.
- 설정 변경이 질문창에 반영되지 않음: 기존 질문창을 닫고 다시 열기.

이 자료의 검증은 R 구문과 실제 분석 계산, 요청 인수·질문 구성을 확인하는 오프라인 점검입니다. 실제 AI 응답과 RStudio 화면 동작은 설정한 서버에서 실습하며 확인해야 합니다.
