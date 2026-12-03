# R AI Clients · jjstat 통합 준비판

## 파이프로 바로 실행하는 실습 (practice2)

[practice2 실습 안내](practice2/README.md)는 함수 정의 없이 데이터를 AI에 바로 전달하는 예제입니다. 각 R 파일 상단의 패키지 로드와 source를 실행한 뒤, 원하는 코드 블록을 선택하여 Ctrl+Enter로 실행합니다. iris·mtcars 분석, APA 보고, 콘솔·Viewer 출력, AI Studio와 다른 AI 설정을 포함합니다.

## iris·mtcars 실습 파일

[실습 안내와 실행 순서](practice/README.md)에 AI Studio 설정, iris·mtcars 분석, 콘솔과 RStudio Viewer 출력, 생성 옵션, 질문창 및 Ollama·LM Studio·Lemonade 비교 실습을 넣었습니다. 먼저 `source("practice/00_setup.R", encoding = "UTF-8")`를 실행하고 안내에 따라 원하는 실습 함수를 선택합니다. 파일을 불러오는 것만으로 API 요청을 보내지는 않습니다.


## MD Pro Viewer에 실시간 기록

기존 질문창을 전체 폭으로 열고 MD Pro Viewer는 기본으로 접어둡니다. 상단 **MDPro** 버튼으로 문서를 열고 닫을 수 있습니다. 접어도 같은 문서와 AI 설정을 유지하며 R 질문·답변은 계속 누적됩니다.

```r
source('ai_clients.R', encoding = 'UTF-8')

lemonade_md()  # 질문창을 열고 질문 입력을 기다림
ollama_md()
aistudio_md()
lmstudio_md()

# 기존 질문창 함수에서도 동일하게 사용
lemonade_window(mdpro = TRUE)

# 분석 결과와 질문을 전달하면 바로 실행
lemonade_md(head(iris), prompt = '이 자료를 표와 함께 설명해줘')

# 모델·주소는 각 공급자의 저장 설정 사용, 호출마다 재지정도 가능
lemonade_md(prompt = '한국어로 간단히 인사해줘',
            model = '실제 모델 ID', base_url = 'http://127.0.0.1:13305/api/v1')
```

- `*_md()`는 `*_window(mdpro=TRUE)`의 단축 함수입니다. 같은 R 세션에서는 열려 있는 MD Pro 창을 재사용하며, 새 데이터·질문·모델 설정을 그 창으로 전달합니다. 이 창의 히스토리와 MD Pro 누적 문서도 유지됩니다. 별도 창은 `reuse=FALSE`로 열 수 있습니다. 응답 생성 중에는 완료하거나 중지한 뒤 다시 호출하세요. 질문이 없으면 대기하고, `prompt`나 `data`를 주면 기존 질문창과 같이 자동 실행합니다. `auto_run=FALSE`로 실행을 보류할 수 있습니다.
- 같은 창의 새 질문은 문서 끝에 추가하며 **이어서 작성**은 이전 답변의 뒷부분만 덧붙입니다. **중지**하면 이미 전달된 부분은 남습니다. 과거 기록을 열어 보는 동작은 다시 전송하지 않습니다.
- Viewer의 기존 외부 입력 기능을 사용하므로 로컬 **8765 포트**가 필요합니다. 한 R 세션에서 여러 공급자 창은 연결 서버를 공유합니다. 다른 앱이나 다른 R 세션이 해당 포트를 쓰면 오류를 표시하며 기존 서비스를 종료하지 않습니다.
- Viewer의 문서 초기화 완료를 확인한 뒤 전송을 시작합니다. 준비 중 생성된 응답도 보관했다가 전달하므로 초기 로딩 때문에 답변이 사라지지 않습니다.
- Viewer는 평소 문서 편집·저장과 AI 설정을 사용할 수 있습니다. R 응답을 작성하는 동안에만 편집을 잠급니다. Viewer에서 작업한 후 새 R 질문을 실행하면 문서 끝에 새 절을 추가해 기존 편집을 보존합니다. Viewer를 조작한 뒤 **이어서 작성**을 실행하면 이어진 전체 R 답변을 새 절에 추가합니다.
- **문서 연결 끊기**는 이후의 자동 전달을 끝냅니다. 연결을 끊은 창은 자동 재연결하지 않습니다. 새 연결은 R에서 `*_md(reuse=FALSE)`로 엽니다.
- **AI 기록 MD 저장**은 R 질문창에서 전달이 확인된 질문·답변을 `.md`로 내려받습니다. Viewer에서 직접 편집했거나 Jena로 작성한 내용은 Viewer의 저장 기능으로 보관합니다. 이미 열려 있던 다른 Viewer 탭과 연결되는 방식이 아니라, 창마다 새 문서를 만듭니다.
- 내부 Viewer의 로컬 AI를 쓸 때 브라우저가 로컬 네트워크 접근을 물으면 **허용**합니다. Viewer의 ENV에서 **모델 확인 → 모델 선택 → 연결 테스트**를 사용합니다. 프레임에 로컬/LAN·루프백 접근을 위임하지만, 사용자가 차단한 브라우저 권한을 자동으로 변경하지는 않습니다. [Edge 공식 안내](https://learn.microsoft.com/en-us/deployedge/ms-edge-local-network-access)
- 온라인 Viewer 접속과 실행 중인 R 세션이 필요합니다. Viewer 수신 오류·새로고침·확인 응답 시간 초과 시 전송을 중단하며, 중복 삽입을 피하려고 자동 재전송하지 않습니다. 왼쪽 질문창의 생성과 기록 기능은 계속 사용할 수 있습니다.
- AI 서버 요청과 API 키는 R 측에서 처리합니다. Viewer에는 질문과 생성된 Markdown만 전달하며 모델 API 키나 분석 원자료 자체를 브리지로 전달하지 않습니다. 생성 답변에 포함된 데이터는 문서 내용에 포함됩니다.

개발용 회귀 검사: `Rscript jjstat_integration/tools/verify_mdpro.R` (Node.js, Playwright, Edge 필요). 실행 환경의 Playwright 위치는 `PLAYWRIGHT_MODULE`로 지정할 수 있습니다.

## AI 설정 전체 안내

이 절은 이 폴더의 `ai_clients.R`과 원본 모듈 `jjstat_integration/R/`에 구현된 설정을 한곳에 모은 안내입니다. 아래 모델 ID 예제는 자리표시자이므로 `ai_models()`로 조회한 실제 값으로 바꿉니다. GPU 항목은 기존 적용 기록이며 현재 PC 상태를 자동으로 확인한 결과가 아닙니다.

### 1. 실행 환경과 처음 시작하기

- R 4.1 이상과 PATH에서 실행 가능한 `curl`이 필요합니다. Windows에서는 `curl.exe`를 사용합니다.
- HTTP 요청에는 `jsonlite`, `processx`, Markdown 렌더링에는 `commonmark`가 필요합니다.
- RStudio Viewer와 toConsole에는 `rstudioapi`가 필요하고, toConsole 브리지에는 `later`도 필요합니다.
- `*_setting()` 설정 창과 `engine='tk'` 질문창에는 Tcl/Tk를 지원하는 데스크톱 R이 필요합니다. 기본 HTML 질문창은 Node.js나 Shiny 없이 별도 R 프로세스로 실행됩니다.
- 독립 실행 시 `ai_clients.R`과 `assets/`를 함께 유지합니다. jjstat 설치 시에는 `inst/assets/`까지 포함합니다.

```r
install.packages(c('jsonlite', 'processx', 'commonmark', 'rstudioapi', 'later'))
source('ai_clients.R', encoding = 'UTF-8')

# 사용할 서버를 먼저 실행한 뒤 설정 창에서 연결합니다.
lmstudio_setting()
# 연결 / 모델 목록 → 모델 선택 → 선택 모델 로드 → 짧은 응답 테스트 → 설정 저장
lmstudio('한국어로 간단히 인사해줘')

# RStudio 밖에서 실행할 때
lmstudio('한국어로 간단히 인사해줘', viewer = FALSE)
```

### 2. 공급자별 주소·포트·키

#### 2.1. 공급자별 설정

| 공급자 | 요청 / 설정 / 질문창 함수 | 이 프로젝트의 기본 주소 | 키 환경변수 |
|---|---|---|---|
| Ollama | `ollama()` / `ollama_setting()` / `ollama_window()` | `http://127.0.0.1:11434` | `OLLAMA_API_KEY` |
| LM Studio | `lmstudio()` / `lmstudio_setting()` / `lmstudio_window()` | `http://127.0.0.1:5678` | `LM_API_TOKEN` |
| Google AI Studio (Gemini) | `aistudio()` / `aistudio_setting()` / `aistudio_window()` | `https://generativelanguage.googleapis.com/v1beta` | `GEMINI_API_KEY` |
| Lemonade | `lemonade()` / `lemonade_setting()` / `lemonade_window()` | `http://127.0.0.1:13305/api/v1` | `LEMONADE_API_KEY` |

LM Studio의 `5678`은 이 프로젝트의 기본값입니다. 실제 서버가 `1234` 등 다른 포트를 사용하면 `port` 또는 `base_url`을 맞춥니다. R 코드는 서버 설치나 서버 시작을 대신하지 않습니다.

로컬 공급자의 키는 서버에서 인증을 요구할 때 입력하며 Bearer 토큰으로 보냅니다. AI Studio는 키가 필요하며 `x-goog-api-key` 헤더를 사용합니다. 주소에는 `http://` 또는 `https://`를 포함하고 키·쿼리·사용자 인증 정보를 넣지 않습니다. 포트는 1~65535의 정수입니다.

LM Studio는 생성 주소에 `/v1/chat/completions`, Lemonade는 `/api/v1/chat/completions`를 사용합니다. 두 서버는 `/v1` 또는 `/api/v1`까지 포함한 주소도 처리합니다. Ollama는 생성 시 주소 뒤에 `/api/chat`을 붙이므로 `base_url`에는 `/api/chat`이나 `/api`를 붙이지 않고 서버 루트 주소를 사용합니다. AI Studio는 기본 주소의 `/v1beta`를 유지합니다.

#### 2.2. 공급자별 설치 방법 — 설치 주소·모델 주소·키 준비

처음 사용하는 경우 **공식 사이트에서 설치 → 모델 다운로드 또는 API 키 준비 → 서버 주소 확인 → R 설정 창에서 연결·테스트·저장** 순서로 진행합니다. 아래는 Windows PC 기준이며 다른 운영체제는 각 공식 다운로드 페이지에서 선택합니다. 설치 파일과 모델 파일은 별개입니다. 로컬 모델은 디스크 공간과 실행용 RAM·VRAM이 모두 필요하므로 설치 전에 모델 크기와 PC 사양을 확인합니다. 메뉴 이름과 제공 모델은 버전에 따라 달라질 수 있습니다.

##### 2.2.1. Ollama

| 용도 | 공식 주소 / 설정 위치 |
|---|---|
| 홈페이지 | [Ollama](https://ollama.com/) |
| 설치 파일 | [Windows 다운로드](https://ollama.com/download/windows) · [운영체제별 다운로드](https://ollama.com/download) |
| 모델 검색·다운로드 명령 확인 | [모델 라이브러리](https://ollama.com/library) · [연결 확인용 예제 Qwen3 0.6B](https://ollama.com/library/qwen3:0.6b) |
| 설치·실행 안내 | [공식 빠른 시작](https://docs.ollama.com/quickstart) |
| 키 안내 / 클라우드 키 관리 | [인증 안내](https://docs.ollama.com/api/authentication) · [API 키 관리](https://ollama.com/settings/keys) |

1. Windows 다운로드 페이지에서 설치 파일을 받아 실행하고, 설치 후 Ollama 앱을 엽니다. 설치 직후 명령을 찾지 못하면 PowerShell을 새로 엽니다.
2. 모델 라이브러리에서 텍스트 생성 모델을 선택하고 모델 이름과 태그를 확인합니다. 아래 명령은 **R 콘솔이 아닌 PowerShell**에서 실행합니다. `qwen3:0.6b`는 작은 연결 확인용 예제이며 분석 품질을 보장하는 모델 선택은 아닙니다.

```powershell
ollama --version
ollama pull qwen3:0.6b
ollama list
ollama run qwen3:0.6b
```

3. 채팅에서 짧은 질문을 보내 응답을 확인하고 `/bye`로 나옵니다. `ollama pull`은 모델 다운로드, `ollama run`은 모델 실행·채팅 명령입니다. 앱이 서버를 이미 실행 중이면 `ollama serve`를 중복 실행하지 않습니다. 서버가 실행되지 않은 환경에서는 `ollama serve`로 시작하고 그 터미널을 유지합니다.
4. 기본 로컬 API 주소는 `http://127.0.0.1:11434`입니다. 일반 로컬 사용에는 회원 가입이나 API 키가 필요 없으므로 R의 키 칸을 비웁니다. `OLLAMA_API_KEY`는 로컬 모델 사용의 필수 준비물이 아닙니다. 클라우드 직접 호출에는 별도의 키가 필요하며 로컬 설치와 구분합니다.
5. **R 콘솔**에서 아래 설정 창을 열고 **연결 / 모델 목록 → 모델 선택 → 선택 모델 로드 → 짧은 응답 테스트 → 설정 저장**을 진행합니다. 모델 ID는 `ollama list`와 R 목록의 실제 값을 사용합니다.

```r
ollama_setting(base_url = 'http://127.0.0.1:11434', port = 11434,
               model = 'qwen3:0.6b', api_key = '')
```

##### 2.2.2. LM Studio

| 용도 | 공식 주소 / 설정 위치 |
|---|---|
| 홈페이지 | [LM Studio](https://lmstudio.ai/) |
| 설치 파일 | [다운로드 페이지](https://lmstudio.ai/download)의 **Download LM Studio for Windows** |
| 모델 찾기 | 앱의 **Discover** · [공식 모델 다운로드 안내](https://lmstudio.ai/docs/app/basics/download-model) · [Hugging Face 모델 검색](https://huggingface.co/models?library=gguf) |
| 서버 주소·포트 설정 | 앱의 **Developer → Server Settings** · [서버 설정 안내](https://lmstudio.ai/docs/developer/core/server/settings) |
| API 토큰 생성 | **Server Settings → Manage Tokens → Create Token** · [인증 안내](https://lmstudio.ai/docs/developer/core/authentication) |

1. 다운로드 페이지에서 **LM Studio** 설치 파일을 선택해 설치합니다. 같은 페이지에 별도로 표시되는 Bionic과 구분하고, 설치 후 LM Studio를 실행합니다.
2. 앱의 **Discover**에서 모델을 검색합니다. Hugging Face 모델 페이지 주소를 검색 칸에 붙여 넣을 수도 있습니다. Windows에서는 앱이 지원하는 GGUF 텍스트 생성 모델과 PC 메모리에 맞는 양자화 파일을 선택해 다운로드합니다. 파일명에 같은 모델 이름이 있어도 용량·양자화가 다르므로 다운로드 항목을 확인합니다.
3. **Developer / Local Server** 화면에서 모델을 선택·로드하고 서버를 시작합니다. 실제 API 주소와 **Server Port**를 확인합니다. LM Studio의 일반적인 기본 포트는 `1234`이고, **이 프로젝트는 `5678`을 기본값으로 사용**하므로 처음 연결할 때 반드시 맞춥니다.
4. 인증을 사용하지 않으면 R의 키 칸을 비웁니다. 인증을 사용하려면 **Require Authentication**을 켠 뒤 **Manage Tokens → Create Token**에서 이름과 필요한 권한을 지정해 생성하고 토큰을 복사합니다. 토큰은 웹사이트에서 발급하는 공용 키가 아니라 **설치한 LM Studio 서버에서 생성**합니다. R에서 모델 조회·생성·로드에 필요한 권한을 허용합니다.
5. 서버가 `1234`라면 아래처럼 R의 주소와 포트를 함께 지정합니다. 키를 사용한다면 빈 문자열 대신 `Sys.getenv('LM_API_TOKEN')` 또는 설정 창에 입력한 토큰을 사용합니다.

```r
lmstudio_setting(base_url = 'http://127.0.0.1:1234', port = 1234,
                 api_key = '')
```

6. **연결 / 모델 목록**에서 실제 모델 ID를 선택하고 로드·응답 테스트 후 저장합니다. Hugging Face 저장소 이름이나 GGUF 파일명을 R 모델 ID로 그대로 추측해 넣지 않습니다. 상세 입력 예시와 로딩 API가 지원되지 않을 때의 방법은 **3-2**를 참고합니다.

##### 2.2.3. Google AI Studio (Gemini)

| 용도 | 공식 주소 / 설정 위치 |
|---|---|
| 홈페이지·웹에서 시험하기 | [Google AI Studio](https://aistudio.google.com/) |
| API 키 생성·관리 | [API Keys](https://aistudio.google.com/apikey) · [키 발급 공식 안내](https://ai.google.dev/gemini-api/docs/api-key) |
| 사용 가능한 모델·모델 코드 | [Gemini 모델 안내](https://ai.google.dev/gemini-api/docs/models) |
| API 시작 안내 | [Gemini API 빠른 시작](https://ai.google.dev/gemini-api/docs/quickstart) |
| 비용·사용 한도 | [API 요금](https://ai.google.dev/gemini-api/docs/pricing) · [요청 한도](https://ai.google.dev/gemini-api/docs/rate-limits) |

1. Google 계정으로 AI Studio에 로그인하고 필요한 약관 절차를 완료합니다. **클라우드 API이므로 PC용 AI 서버 설치나 모델 파일 다운로드가 필요하지 않습니다.** R 패키지 준비는 앞의 1절대로 진행합니다.
2. **API Keys** 페이지에서 사용할 프로젝트를 선택하고 키를 생성·복사합니다. 새 계정은 기본 프로젝트·키가 준비될 수 있으며 기존 프로젝트는 **Dashboard → Projects → Import projects**로 가져온 뒤 키를 생성할 수 있습니다. 프로젝트 생성·키 발급 권한이 없다면 계정 관리자에게 확인합니다.
3. R에서 `aistudio_setting()`을 열어 **API 토큰** 칸에 발급한 키 원문을 입력합니다. `Bearer `를 붙이지 않습니다. 홈페이지 주소 `https://aistudio.google.com/`를 서버 주소로 넣지 말고, API 주소 `https://generativelanguage.googleapis.com/v1beta`를 사용합니다. 로컬 서버용 `11434`, `1234`, `13305` 포트는 입력하지 않습니다.

```r
aistudio_setting(base_url = 'https://generativelanguage.googleapis.com/v1beta')
# 열린 설정 창에 키 입력 → 연결 / 모델 목록 → 실제 모델 선택
# → 모델 사용 확인 → 짧은 응답 테스트 → 설정 저장
```

4. 모델 안내에서 용도와 모델 코드를 확인하고, R의 **연결 / 모델 목록**에서 해당 키로 조회되는 텍스트 생성 모델을 선택합니다. Gemini 모델은 PC에 로드하지 않으므로 **모델 사용 확인**을 사용합니다. 모델 이름·이용 가능 여부는 계정과 시점에 따라 달라집니다.
5. **짧은 응답 테스트**까지 확인하고 저장합니다. API 사용량·요금·요청 한도는 연결된 프로젝트 기준이므로 사용 전에 위 공식 페이지를 확인합니다. 키를 다음 R 세션에도 사용하려면 아래 공통 환경변수 안내를 따릅니다.

##### 2.2.4. Lemonade

| 용도 | 공식 주소 / 설정 위치 |
|---|---|
| 홈페이지 | [Lemonade](https://lemonade-server.ai/) |
| 설치 안내·설치 파일 | [운영체제별 설치](https://lemonade-server.ai/docs/guide/install/) · [Windows 설치](https://lemonade-server.ai/docs/guide/install/windows/) · [공식 릴리스 다운로드](https://github.com/lemonade-sdk/lemonade/releases) |
| 모델 검색·다운로드 | 앱의 **Models** · [모델 관리 안내](https://lemonade-server.ai/docs/guide/app/models/) |
| 앱 접속·사용 | [Lemonade App 안내](https://lemonade-server.ai/docs/guide/app/) · 로컬 실행 후 `http://localhost:13305` |
| 포트·인증 설정 | [서버 구성과 API 키 안내](https://lemonade-server.ai/docs/guide/configuration/) |
| API 경로 확인 | [공식 API 안내](https://lemonade-server.ai/docs/api/) |

1. Windows 설치 안내에서 현재 지원 사양과 필요한 GPU 드라이버·백엔드를 확인하고, 안내된 설치 파일을 다운로드해 설치합니다. 릴리스 페이지에서는 설치 안내에 맞는 Windows 설치 자산을 선택하며 소스 코드 압축파일과 구분합니다.
2. 설치 후 Lemonade 앱을 열고 서버 실행 상태를 확인합니다. 현재 공식 안내는 설치 후 OS와 함께 서버가 자동 시작되는 구성을 설명하지만, 설치 버전에 따라 실행 방식이 다를 수 있으므로 앱 상태·시작 로그를 확인합니다. 기본 포트는 `13305`입니다. 로컬 앱을 브라우저로 열 수 있는 버전은 `http://localhost:13305`에서도 확인합니다.
3. 앱의 **Models**에서 사용 가능한 텍스트 생성 모델을 선택해 다운로드·로드합니다. 해당 모델을 실행할 백엔드와 하드웨어 지원도 확인합니다. 모델 파일을 임의로 내려받기보다 앱의 모델 목록과 공식 모델 관리 안내를 기준으로 시작합니다. 첫 다운로드·백엔드 설치·로딩이 끝난 뒤 앱에서 짧은 채팅으로 확인합니다.
4. 일반 로컬 사용에서 서버 인증이 꺼져 있으면 키를 비웁니다. 인증이 필요하면 서버 구성 안내의 **API Key and Security**에 따라 서버에 키를 설정하고, 같은 값을 R의 **API 토큰** 칸 또는 `LEMONADE_API_KEY`에 준비합니다. 별도 홈페이지에서 공용 API 키를 발급받는 방식이 아닙니다. R에 키만 입력해도 서버 인증이 활성화되는 것은 아닙니다.
5. **R 콘솔**에서 아래 창을 열고 모델 조회·선택·로드·응답 테스트 후 저장합니다. 모델 ID는 Lemonade가 반환한 값을 그대로 사용합니다.

```r
lemonade_setting(base_url = 'http://127.0.0.1:13305/api/v1',
                 port = 13305, api_key = '')
```

6. 홈페이지나 앱 화면 주소와 R에 넣는 API 주소를 구분합니다. 이 프로젝트의 기본 API 경로는 `/api/v1`입니다. 설치 버전이 `/v1`을 안내하거나 404가 나면 **3-3의 API 경로 차이**에 따라 설정하고, 로딩 실패 시 앱에서 먼저 로딩한 뒤 응답을 테스트합니다.

##### 2.2.5. 공통: 키 보관과 설치 후 확인

키는 설정 창에 직접 입력할 수 있습니다. 다음 R 세션에도 사용하려면 개인 `.Renviron`에 **사용하는 공급자의 항목만** 저장하고 R을 다시 시작합니다. 아래는 파일에 넣는 형식이며 예시 문자열을 실제 키로 바꿉니다. 키 파일을 Git에 커밋하거나 공유 문서에 넣지 않습니다.

```text
GEMINI_API_KEY=발급받은_Gemini_키
LM_API_TOKEN=인증을_켠_LM_Studio_토큰
LEMONADE_API_KEY=Lemonade_서버에_설정한_키
OLLAMA_API_KEY=인증이_필요한_경우의_키
```

로컬 Ollama·LM Studio·Lemonade에서 인증을 쓰지 않으면 해당 키 항목은 만들지 않아도 됩니다. 환경변수 파일을 준비한 뒤에는 키 원문을 출력하지 않고 설정 여부만 확인합니다.

```r
nzchar(Sys.getenv('GEMINI_API_KEY'))  # Gemini를 사용할 때 TRUE인지 확인
# 환경변수가 준비된 경우 설정 창에 전달하는 예
# 기존 세션 설정이 있더라도 지정한 환경변수 값을 사용합니다.
aistudio_setting(api_key = Sys.getenv('GEMINI_API_KEY'))
```

설치가 끝나면 아래 항목을 순서대로 확인합니다. 자세한 설정 창 조작과 오류 해결은 다음 **3절**을 참고합니다.

| 확인 단계 | 완료 기준 |
|---|---|
| 프로그램·키 준비 | 로컬 공급자는 앱 설치·서버 실행, Gemini는 API 키 준비 |
| 모델 준비 | 로컬 모델 다운로드 완료, Gemini는 계정에서 사용할 모델 확인 |
| 주소·포트·키 입력 | 앱의 실제 API 주소와 일치, 인증이 켜져 있으면 키 입력 |
| 연결 / 모델 목록 | 사용할 텍스트 모델의 실제 ID가 표시됨 |
| 모델 로드 / 사용 확인 | 로컬 모델 로드 성공 또는 Gemini 모델 사용 확인 |
| 짧은 응답 테스트 | 실제 응답 도착. 첫 다운로드·로딩은 앱에서 먼저 완료 |
| 설정 저장 | 주소·모델 저장. 키는 설정 저장과 별도로 환경변수 등에서 준비 |

### 3. 설정 창에서 연결하기

```r
ollama_setting()
lmstudio_setting()
aistudio_setting()
lemonade_setting()
```

1. 서버 주소·포트를 확인하고 필요한 키를 입력합니다.
2. **연결 / 모델 목록**으로 사용 가능한 텍스트 생성 모델을 조회합니다. 임베딩·이미지·음성 전용 모델은 제외합니다.
3. 모델을 선택하거나 모델 ID를 직접 입력합니다.
4. **선택 모델 로드**로 로컬 모델을 로딩합니다. Ollama는 빈 생성 요청, LM Studio는 native v1 로딩 API, Lemonade는 `/load`를 사용합니다. LM Studio에는 해당 로딩 API를 지원하는 서버 버전이 필요합니다. Lemonade는 미설치 모델을 다운로드할 수 있습니다.
5. AI Studio는 로컬 로딩 대신 **모델 사용 확인**으로 목록 내 모델 사용 가능 여부를 확인합니다.
6. **짧은 응답 테스트**로 실제 생성까지 확인합니다. 이 테스트는 `Reply with OK.`, 출력 한도 128토큰, 제한시간 90초로 실행하며 AI Studio 사용량이 발생할 수 있습니다.
7. **설정 저장**을 눌러 적용합니다. 다음 R 세션에도 유지하려면 **주소·모델을 다음 R 세션에도 저장**을 체크합니다.

모델 목록 조회 성공, 모델 로딩 성공, 실제 생성 성공은 서로 다른 확인 단계입니다. 설정 창을 열기만 해서는 입력한 값이 저장되지 않습니다. AI 응답 생성 중에는 같은 세션의 설정 테스트를 기다려야 합니다.

#### 3-1. 입력 전에 확인할 값

먼저 **AI 서버를 실행하는 앱**과 **R 설정 창**을 구분합니다. LM Studio나 Lemonade 앱에서 채팅이 된다고 외부 연결용 API 서버까지 실행된 것은 아닙니다. 앱의 서버 화면·설정·시작 로그에서 실제 API 주소와 포트를 확인한 뒤 R에 입력합니다. 메뉴 이름은 설치 버전에 따라 다를 수 있습니다.

| 설정 창 항목 | 입력 방법과 주의점 |
|---|---|
| **서버 주소** | `http://127.0.0.1:1234`처럼 프로토콜부터 입력합니다. 아래 공급자별 예시의 경로를 사용하고 `/models`, `/load`, `/chat/completions`는 붙이지 않습니다. |
| **포트** | 서버 주소에 적힌 포트와 같은 숫자를 입력합니다. **이 칸이 비어 있지 않으면 주소에 적힌 포트를 덮어씁니다.** 주소만 `1234`로 바꾸고 이 칸을 `5678`로 남겨두지 않습니다. |
| **API 토큰 (선택)** | 서버 인증이 꺼져 있으면 비웁니다. 켜져 있으면 서버에서 설정·발급한 토큰 원문만 입력합니다. `Bearer `는 코드가 붙이므로 입력하지 않습니다. |
| **모델 선택 / 직접 입력** | **연결 / 모델 목록**으로 조회한 ID를 선택합니다. 모델 파일명이나 화면 표시 이름을 추측해서 입력하지 않습니다. |
| **주소·모델을 다음 R 세션에도 저장** | 다음 실행에도 쓸 주소·모델이면 체크하고 **설정 저장**을 누릅니다. 토큰은 이 체크로 영구 저장되지 않습니다. |

아래는 **R과 서버가 같은 Windows PC에서 실행되는 경우**입니다. 모델 ID는 실제로 설치된 모델에 따라 달라지므로 목록의 값으로 바꿉니다. 예제의 `api_key = ''`는 이전 세션 키·환경변수에서 가져온 키를 지우고 인증 없는 서버에 연결하기 위한 값입니다. 인증을 켠 서버에서는 실제 토큰을 사용합니다.

#### 3-2. LM Studio 실례: 서버 포트가 1234인 PC

1. LM Studio에서 텍스트 생성 모델을 다운로드합니다. 처음에는 PC 메모리에 맞는 작은 모델로 시작합니다.
2. **Developer / Local Server** 화면에서 서버 포트를 확인합니다. 이 예시는 `1234`입니다. 서버 시작 버튼으로 실행하고 화면이나 로그에 표시된 접속 주소를 확인합니다.
3. R에서 다음 코드로 설정 창을 엽니다. 이 코드는 창의 초기 입력값을 지정하며, 저장은 창에서 따로 합니다.

```r
lmstudio_setting(base_url = 'http://127.0.0.1:1234',
                 port = 1234, api_key = '')
```

| 설정 창 항목 | 이 예시에서 넣을 값 |
|---|---|
| 서버 주소 | `http://127.0.0.1:1234` |
| 포트 | `1234` |
| API 토큰 (선택) | 인증을 사용하지 않으면 빈칸 |
| 모델 선택 / 직접 입력 | 조회된 텍스트 모델 ID. 예: 목록에 `google/gemma-4-e4b`가 **실제로 있을 때만** 선택 |

4. **연결 / 모델 목록**을 눌러 `연결 성공 · 사용 가능한 텍스트 모델 …개`가 표시되는지 확인합니다.
5. 목록에서 모델을 고르고 **선택 모델 로드**를 누릅니다. 성공 시 반환된 실행 모델 ID로 입력칸이 바뀔 수 있으므로 그 값을 유지합니다.
6. **짧은 응답 테스트**를 눌러 `응답 성공: …`을 확인합니다. 반드시 글자가 `OK`여야 하는 것은 아니며 실제 답변이 돌아오는지 확인합니다.
7. 영구 저장 체크 → **설정 저장** → 아래 순서로 저장값과 일반 질문을 확인합니다.

```r
ai_settings('lmstudio')  # base_url, model, api_key_set 확인
lmstudio('한국어로 한 문장만 인사해줘', viewer = FALSE, max_tokens = 128)
```

**서버가 5678 또는 다른 포트라면:** 실제 서버가 `5678`일 때만 주소와 포트 모두 `5678`로 입력합니다. 예를 들어 서버를 `1235`로 바꾸었다면 `lmstudio_setting(base_url = 'http://127.0.0.1:1235', port = 1235)`로 다시 엽니다. 서버 포트를 R 코드가 변경해 주지는 않습니다.

**목록은 나오지만 로드 버튼만 실패한다면:** LM Studio 버전이 이 클라이언트의 native v1 로딩 API를 지원하는지 확인합니다. LM Studio 앱에서 모델을 직접 로딩한 뒤 API에 표시되는 모델 ID를 R 입력칸에 넣고 **짧은 응답 테스트**를 실행할 수 있습니다. 생성까지 성공하면 저장합니다.

서버 포트·인증 옵션의 의미는 [LM Studio 서버 설정 공식 안내](https://lmstudio.ai/docs/developer/core/server/settings)를 참고합니다.

#### 3-3. Lemonade 실례: 서버 포트가 13305인 PC

1. Lemonade 앱 또는 설치한 버전의 서버 실행 방식으로 API 서버를 시작합니다. 시작 로그에서 포트가 `13305`인지 확인합니다. 앱 화면 주소와 API 주소가 다르게 표시되면 API 주소를 기준으로 합니다.
2. 모델 관리 화면에서 텍스트 생성 모델을 준비합니다. 첫 다운로드와 첫 로딩은 연결 확인보다 오래 걸릴 수 있으므로 먼저 앱에서 다운로드·로딩을 마치면 문제를 구분하기 쉽습니다.
3. R에서 다음 코드로 설정 창을 엽니다.

```r
lemonade_setting(base_url = 'http://127.0.0.1:13305/api/v1',
                 port = 13305, api_key = '')
```

| 설정 창 항목 | 이 예시에서 넣을 값 |
|---|---|
| 서버 주소 | `http://127.0.0.1:13305/api/v1` |
| 포트 | `13305` |
| API 토큰 (선택) | 서버 인증을 사용하지 않으면 빈칸 |
| 모델 선택 / 직접 입력 | 조회된 텍스트 모델 ID. 예: 목록에 `Qwen3-0.6B-GGUF`가 **실제로 있을 때만** 선택 |

4. **연결 / 모델 목록** → 모델 선택 → **선택 모델 로드** 순서로 진행합니다. 미설치 모델을 고르면 다운로드가 시작될 수 있습니다. 다운로드나 메모리 오류는 주소 연결 실패와 구분해서 서버 로그를 확인합니다.
5. **짧은 응답 테스트**에서 실제 응답을 확인하고, 영구 저장 체크 후 **설정 저장**을 누릅니다.

```r
ai_settings('lemonade')
lemonade('한국어로 한 문장만 인사해줘', viewer = FALSE, max_tokens = 128)
```

**API 경로 차이:** 이 프로젝트의 기본값은 `/api/v1`이며 서버 루트만 넣어도 코드가 이 경로를 붙입니다. 설치한 서버가 `/v1`을 안내하고 `/api/v1/models` 조회가 404라면 `lemonade_setting(base_url = 'http://127.0.0.1:13305/v1', port = 13305)`로 명시해 다시 조회합니다. `/v1`을 명시하면 코드가 `/api/v1`을 추가하지 않습니다. 단, 목록·생성 API가 연결되어도 `/load` 지원 여부는 별도로 확인해야 합니다. 로딩 API가 맞지 않으면 앱에서 직접 로딩한 뒤 응답 테스트로 확인합니다. 설치 버전의 경로는 [Lemonade API 공식 안내](https://lemonade-server.ai/docs/api/)와 서버 로그를 참고합니다.

#### 3-4. 인증을 켠 서버에 연결하는 예시

LM Studio의 **Require Authentication**을 켰다면 서버에서 발급한 토큰이 필요합니다. Lemonade도 서버에 API 키 인증을 설정했다면 동일한 키를 클라이언트에 입력합니다. R에 환경변수를 설정하는 것만으로 서버 인증이 켜지지는 않습니다.

토큰을 설정 창의 **API 토큰 (선택)** 칸에 직접 입력하거나, 개인 환경변수를 준비한 경우 아래처럼 전달합니다. 환경변수가 비어 있으면 실제 토큰을 전달할 수 없으므로 설정 여부부터 확인합니다.

```r
nzchar(Sys.getenv('LM_API_TOKEN'))       # TRUE여야 토큰이 준비된 상태
lmstudio_setting(base_url = 'http://127.0.0.1:1234', port = 1234,
                 api_key = Sys.getenv('LM_API_TOKEN'))

nzchar(Sys.getenv('LEMONADE_API_KEY'))
lemonade_setting(base_url = 'http://127.0.0.1:13305/api/v1', port = 13305,
                 api_key = Sys.getenv('LEMONADE_API_KEY'))
```

이후 목록 조회 → 로드 → 응답 테스트 → 저장 순서는 같습니다. 다음 R 세션에는 환경변수에서 키를 다시 읽거나 설정 창에 다시 입력합니다. 서버 인증을 껐는데 예전 토큰이 남아 있다면 창에서 지우고 저장하거나 `*_setting(api_key = '', open = FALSE)`로 세션 키를 비웁니다.

#### 3-5. PC마다 연결이 다를 때 확인 순서

| 증상 / 환경 | 확인과 조치 |
|---|---|
| 연결 거부 / 접속 시간 초과 | 앱 실행 외에 API 서버도 시작했는지 확인합니다. 서버 로그의 포트와 R의 주소·포트 칸을 맞춥니다. `localhost`로 실패하면 `127.0.0.1`로 다시 확인합니다. |
| 주소는 바꿨는데 계속 이전 포트로 접속 | 설정 창의 **포트** 칸이 주소를 덮어씁니다. 두 칸을 함께 바꾸고 저장합니다. |
| HTTP 401 / 403 | 인증 설정과 토큰·접근 정책을 확인합니다. 토큰 칸에는 `Bearer ` 없이 원문만 넣습니다. |
| HTTP 404 | 서버 종류·API 경로가 맞는지 확인합니다. 주소 끝에 `/models`나 `/chat/completions`를 넣지 않습니다. Lemonade의 `/api/v1`·`/v1` 차이는 3-3을 참고합니다. |
| 연결 성공인데 모델 0개 | 서버에 텍스트 생성 모델을 설치했는지 확인합니다. 임베딩·이미지·음성 전용 모델은 이 목록에서 제외됩니다. |
| 로드 실패 / 응답 테스트만 실패 | 모델 ID, 서버 로그, 지원 API와 메모리를 확인합니다. 앱에서 모델을 직접 로딩하고 테스트합니다. 메모리 부족이면 작은 모델이나 더 짧은 서버 문맥 크기로 시도합니다. 설정 창의 응답 테스트는 90초 제한이므로 첫 다운로드·로딩은 앱에서 먼저 마칩니다. |
| 포트 충돌 | 서버 로그에 포트 사용 중 오류가 있는지 확인합니다. 서버에서 다른 포트로 변경·재시작한 뒤 R의 주소와 포트를 함께 수정합니다. |
| 다른 PC / WSL / 컨테이너 / 원격 RStudio | `127.0.0.1`은 **R이 실행되는 환경 자신**을 가리킵니다. 서버가 있는 Windows PC를 가리킨다고 가정하지 않습니다. 해당 환경에서 접근 가능한 서버 IP·포트와 포트 전달 설정을 확인합니다. |
| 같은 LAN의 다른 PC에서 접속 | 예를 들어 서버 PC IP가 `192.168.0.20`이면 LM Studio 주소는 `http://192.168.0.20:1234`입니다. 서버의 LAN 수신 설정(예: **Serve on Local Network**)과 해당 포트의 방화벽 허용, 인증을 함께 설정합니다. 방화벽 전체를 끄지 말고 필요한 사설망 범위만 허용합니다. |
| 브라우저는 되는데 R은 실패 / 그 반대 | 모델 목록 HTTP 주소로 먼저 경로를 비교합니다. 이 프로젝트는 R의 curl로 AI 서버를 호출하며 기본 web 질문창도 R 보조 프로세스를 거치므로, 브라우저 CORS를 무조건 켜는 것으로 해결하지 않습니다. |
| 저장 후에도 예전 설정 사용 | `ai_settings()`로 저장 결과를 확인합니다. 이미 열린 질문창은 닫고 다시 엽니다. 요청에 직접 전달한 `base_url`·`model`이 저장값을 덮어쓰는지도 확인합니다. |

설정 창과 분리해서 확인하려면 **Windows PowerShell**에서 다음을 실행합니다. 서버가 다른 포트·주소를 사용하면 명령도 바꿉니다. 인증이 꺼진 서버의 예시이며, 인증 서버에서 401이 반환되면 토큰 없는 요청이 거절된 것이므로 R 설정 창에 토큰을 넣어 다시 확인합니다.

```powershell
# TCP 포트 확인: True면 해당 포트 연결 성공. 모델·생성 성공까지 의미하지는 않습니다.
Test-NetConnection 127.0.0.1 -Port 1234
Test-NetConnection 127.0.0.1 -Port 13305

# 모델 목록 HTTP 응답 확인: JSON 목록인지, 401/404인지 확인합니다.
curl.exe --connect-timeout 5 --max-time 30 -i http://127.0.0.1:1234/v1/models
curl.exe --connect-timeout 5 --max-time 30 -i http://127.0.0.1:13305/api/v1/models
# Lemonade 서버가 /v1을 안내하는 경우 비교
curl.exe --connect-timeout 5 --max-time 30 -i http://127.0.0.1:13305/v1/models
```

TCP 연결 → 모델 목록 → 모델 로딩 → 실제 생성 순서로 확인하면 실패 지점을 좁힐 수 있습니다. 문제를 문의할 때는 공급자·서버 버전, R이 실행되는 위치, 실제 API 주소·포트, 실패한 버튼과 오류 문구를 함께 적고 토큰은 제외합니다.

### 4. 창 없이 설정하기

네 `*_setting()` 함수는 같은 인수를 받습니다.

| 인수 | 기본값 | 의미 |
|---|---|---|
| `base_url` | `NULL` | 현재 설정 주소 사용. 지정하면 주소 변경 |
| `port` | `NULL` | 주소의 포트만 변경하며 기존 경로는 유지 |
| `model` | `NULL` | 현재 모델 유지. 지정하면 모델 ID 변경 |
| `api_key` | `NULL` | 현재 키 유지. 문자열을 지정하면 세션 키 변경 |
| `open` | `TRUE` | 설정 창 열기. `FALSE`이면 즉시 적용 |
| `save` | `FALSE` | `TRUE`이면 주소·모델을 설정 파일에도 저장 |

```r
ollama_setting(base_url = 'http://127.0.0.1:11434',
               model = '실제 Ollama 모델 ID', open = FALSE, save = TRUE)
lmstudio_setting(port = 1234, model = '실제 LM Studio 모델 ID',
                 open = FALSE, save = TRUE)
lemonade_setting(base_url = 'http://127.0.0.1:13305/api/v1',
                 model = '실제 Lemonade 모델 ID', open = FALSE, save = TRUE)

# 환경변수를 사용하는 예: 실제 키는 공유 문서나 코드에 적지 않습니다.
Sys.setenv(GEMINI_API_KEY = '발급받은 키')
aistudio_setting(model = '실제 Gemini 모델 ID', open = FALSE, save = TRUE)

# 현재 주소·모델 및 키 설정 여부만 확인 (키 원문은 반환하지 않음)
ai_settings('lmstudio')
ai_settings('aistudio')

# 요청 한 번의 주소·모델을 직접 지정할 수도 있습니다.
lmstudio('요약해줘', base_url = 'http://127.0.0.1:1234',
         model = '실제 LM Studio 모델 ID')
```

주소·모델은 요청 인수, 현재 세션 설정(처음에는 저장 파일에서 읽음), 기본값 순으로 적용합니다. 모델이 지정되지 않고 저장된 모델도 비어 있으면 목록의 첫 텍스트 모델을 선택해 세션에 재사용합니다. 모델이 정해져 있으면 생성할 때마다 목록 조회·테스트·재로딩을 하지 않습니다. 요청에서 직접 지정한 값이 모두 영구 설정으로 저장되는 것은 아니므로 계속 쓸 주소·모델은 `*_setting(open=FALSE, ...)`로 설정합니다.

키는 명시한 `api_key`, 공급자별 세션 키, 환경변수 순으로 사용합니다. 세션에 빈 키가 저장되면 환경변수보다 우선하므로 새 환경변수 값을 쓰려면 `*_setting(api_key=Sys.getenv('변수명'), open=FALSE)`로 갱신합니다. AI Studio의 생성 경로는 빈 키일 때 `GEMINI_API_KEY`를 다시 확인합니다.

### 5. 모델 목록·로딩·응답 테스트 함수

```r
ids <- ai_models('lmstudio')
print(ids)
ai_models('lmstudio', details = TRUE)  # id, loaded 열; 로딩 상태 미제공 시 NA

# 목록에서 사용하려는 모델을 선택합니다.
selected_model <- ids[[1L]]             # 목록이 비어 있지 않을 때
ai_load_model('lmstudio', selected_model, timeout = 300)
ai_test_connection('lmstudio', model = selected_model)
lmstudio_setting(model = selected_model, open = FALSE, save = TRUE)
```

- `ai_models(provider='lmstudio', base_url=NULL, api_key=NULL, details=FALSE)`는 모델 ID 벡터 또는 상세 표를 반환합니다. 기본 목록 요청 제한시간은 30초입니다.
- `ai_load_model(provider, model, base_url=NULL, api_key=NULL, timeout=300)`은 로컬 로딩 결과를 보이지 않게 반환합니다. AI Studio에서는 사용 가능 여부만 확인합니다.
- `ai_test_connection(provider, model=NULL, base_url=NULL, api_key=NULL)`은 짧은 실제 응답을 보이지 않게 반환합니다. `answer <- ai_test_connection(...)`으로 받아 확인할 수 있습니다.
- 공급자 이름은 `'ollama'`, `'lmstudio'`, `'aistudio'`, `'lemonade'` 중 하나입니다. 모델은 공급자마다 따로 선택합니다.

### 6. 생성·출력·입력 데이터 옵션

아래는 네 공개 요청 함수에 적용되는 기본값입니다. `...`에는 구현된 아래 옵션을 전달합니다. 서버 전용 임의 인수(`num_ctx`, `num_gpu`, `top_p` 등)를 그대로 전달하는 인터페이스는 없습니다.

| 인수 | 기본값 | 설명 |
|---|---|---|
| `data` | `NULL` | 분석 객체. 파이프로 전달 가능 |
| `prompt` | `NULL` | 사용자 질문. 첫 인수가 단일 문자열이면 질문으로 처리 |
| `model`, `base_url`, `api_key` | `NULL` | 공급자의 설정 사용, 요청별 재정의 가능 |
| `viewer` | `TRUE` | RStudio Markdown Viewer 표시 |
| `window` | `FALSE` | 응답 표시용 Tcl/Tk 텍스트 창도 열기. `*_window()` 질문창과 별도 |
| `stream` | `TRUE` | 도착하는 응답 본문을 즉시 전달 |
| `progress` | `isTRUE(viewer)` | 콘솔 진행률·경과 시간 표시 |
| `echo` | `NULL` | 진행률을 사용하지 않으면 기본 콘솔 출력. `TRUE`로 명시하면 본문 출력 |
| `temperature` | `0.2` | 서버에 전달하는 생성 온도 |
| `max_tokens` | `4096` | 요청 한 번의 출력 토큰 한도, 양의 정수 |
| `auto_continue` | `TRUE` | 서버가 출력 한도 종료를 알리면 자동 이어쓰기 |
| `max_continuations` | `3` | 추가 요청 횟수, 0~20의 정수 |
| `system_prompt` | 한국어 통계·학술 연구 조교 지시문 | 제공된 결과에 근거한 해석과 수치 임의 생성 금지 등. 문자열로 재정의 가능 |
| `max_rows` | `100` | 데이터프레임에서 전송할 앞부분 행 수 |
| `max_chars` | `30000` | 분석 객체를 텍스트로 변환한 뒤의 최대 문자 수 |
| `timeout` | `600` | 각 생성 HTTP 요청의 제한시간(초) |
| `retries` | `3` | Gemini의 재시도 가능한 HTTP 오류에 대한 추가 시도 횟수 |
| `retry_wait` | `2` | 재시도 대기 시작 시간(초), 지수 증가하며 최대 30초 |
| `include_usage` | `TRUE` | LM Studio·Lemonade 스트리밍 요청에서 사용량 정보 요청 |
| `on_chunk` | `NULL` | 수신 본문 조각을 받는 R 콜백 함수 |
| `on_status` | `NULL` | 상태 문자열을 받는 R 콜백 함수 |

```r
report <- lmstudio(
  data = head(iris), prompt = '분석 결과를 한국어 보고서로 작성해줘',
  temperature = 0.2, max_tokens = 4096,
  max_rows = 100, max_chars = 30000,
  timeout = 600, auto_continue = TRUE, max_continuations = 3
)

# 콘솔에서 즉시 본문 확인 / 완료 후 한 번에 받기
lmstudio('요약해줘', viewer = FALSE, stream = TRUE, echo = TRUE)
lmstudio('요약해줘', stream = FALSE)
# 구버전 OpenAI 호환 서버에서 stream_options 오류가 날 때
lmstudio('요약해줘', include_usage = FALSE)
# 공급자 선택형 Viewer
ai_viewer(head(iris), '표로 설명해줘', provider = 'lemonade')
```

`max_rows`는 데이터프레임에 적용하며 행렬·일반 객체는 `print()` 결과를 사용합니다. `max_chars`는 분석 데이터 텍스트에 적용하며 질문·시스템 지시문·전체 대화 이력을 합한 토큰 제한은 아닙니다. `max_tokens`도 모델의 입력 문맥 크기를 설정하지 않습니다. 자동 이어쓰기 때에는 원래 데이터와 누적 대화를 다시 전달하므로 문맥 사용량이 증가합니다.

기본 시스템 지시문은 한국어 응답, 제공된 수치에 근거한 해석, 반올림된 `p=0.00`을 `p=0`으로 단정하지 않기, 원자료 없이 효과크기·신뢰구간·가정검정 결과를 만들지 않기, 반복된 집단별 통계량을 한 검정으로 해석하기, 집단 순서 없이 t값 방향을 단정하지 않기, 추론 한계 구분을 포함합니다.

현재 자동 재시도는 Gemini의 HTTP 429·500·502·503·504에 한해 아직 본문을 받지 않았을 때 적용합니다. 로컬 공급자 오류 전체를 재시도하는 옵션은 아닙니다. `echo=TRUE, stream=TRUE`는 콘솔 본문 출력을 우선하고 진행 막대를 생략합니다. reasoning/thinking 이벤트는 답변 본문에 섞지 않습니다.

### 7. 질문창·Viewer·기록 설정

```r
lmstudio_window(data = head(iris), prompt = '이 결과를 설명해줘')
ollama_window()
lemonade_window()
aistudio_window()

# 브라우저를 자동으로 열지 않고 주소와 종료 핸들 받기
win <- lmstudio_window(launch = FALSE)
win$url
# 필요할 때 종료
win$close()

# 요청 없이 기존 Markdown 복원
lmstudio_window(initial_response = ai_last_response())
# R 콜백이 필요한 경우 기존 Tk 엔진 사용
lmstudio_window(engine = 'tk', on_chunk = function(text) cat(text))

# 기본 web 창의 기록 폴더를 지정할 수도 있습니다.
lmstudio_window(history_dir = file.path(getwd(), 'my-ai-history'))
ai_history(limit = 100)
```

- 공통 질문창은 `ai_window(provider=..., data=NULL, prompt='이 분석결과를 설명해줘', model=NULL, api_key=NULL, initial_response=NULL, engine='web', launch=TRUE, ...)`입니다. `base_url`, `stream`, `max_tokens`, `temperature` 등은 추가 인수로 전달합니다.
- 기본 web 창은 열 때 설정·키를 받아 별도 프로세스에서 요청합니다. 설정을 바꾼 뒤에는 새 창을 엽니다. `on_chunk`·`on_status` R 콜백은 `engine='tk'`에서 사용합니다. web 창은 출력과 진행률을 자체 관리하므로 `viewer`, `window`, `echo`, `progress`는 창의 출력 설정으로 적용되지 않습니다.
- 창을 여는 것만으로 생성하지 않습니다. **질문 실행** 또는 Ctrl+Enter로 실행하고 Enter는 줄바꿈입니다. 모델은 상단 입력칸에서 변경합니다.
- PV/MD 탭, 라이트·다크 테마, 질문·정보 접기, 표·코드·전체 복사, Markdown 다운로드를 제공합니다. KaTeX·Mermaid 등 렌더링 파일은 로컬 assets를 사용합니다.
- 왼쪽 **히스토리** 버튼으로 접힌 사이드바를 펼칩니다. 요청과 결과는 자동 저장되며, **이 창의 기록**에서 항목을 선택하면 요청 전문과 응답을 다시 볼 수 있습니다. **전체 기록**에서는 다른 창과 이전 실행의 기록도 조회합니다. 창을 닫아도 저장 기록은 유지됩니다.
- 저장 기록은 조회용이며, 새 질문은 현재 창에 전달한 분석 데이터를 사용합니다.
- **새 질문**은 원래 분석 데이터를 유지한 독립 요청을 준비합니다. **이어서 작성**은 현재 대화를 이어갑니다. **응답 중지** 후에도 받은 본문은 보존됩니다.
- R 코드의 **toConsole**은 주 RStudio 콘솔에 코드를 넣고 사용자가 실행하도록 합니다. 자동 실행하지 않습니다.
- 기본 질문 기록은 `file.path(tools::R_user_dir('jjstat','data'),'ai-history')` 아래 JSON입니다. `history_dir`를 바꾼 창의 기록은 그 폴더에서 관리하며 `ai_history()`는 기본 폴더를 조회합니다.
- 주 세션의 마지막 응답은 `ai_last_response()`, 주 세션의 이어쓰기는 `ai_continue()`로 확인합니다. web 작업 프로세스 응답은 해당 창과 질문 기록에서 확인합니다.

### 8. 저장 위치와 키 관리

```r
# 실제 PC의 저장 경로 확인
aisettings_file <- file.path(tools::R_user_dir('jjstat', 'config'), 'ai-settings.rds')
aihistory_dir <- file.path(tools::R_user_dir('jjstat', 'data'), 'ai-history')
aisettings_file
aihistory_dir
```

- 주소·모델: `save=TRUE`일 때 `ai-settings.rds`에 저장합니다. 파일에는 공급자별 `base_url`과 `model`만 저장합니다. `save=FALSE`는 세션에만 적용하며 이미 저장된 파일을 삭제하지 않습니다.
- 키: 세션 옵션의 상태 환경에 보관하고 위 설정 파일이나 질문 기록에는 저장하지 않습니다. 환경변수는 R 실행 전에 운영체제나 개인 `.Renviron`에서 설정할 수도 있습니다. `.Renviron`에 넣으면 해당 파일에 키가 남는 방식이며 이 프로젝트의 `save=TRUE`와는 별개입니다.
- HTTP 인증: curl용 임시 설정 파일에 키를 전달하고 호출 종료 시 삭제합니다. web 질문창 작업 프로세스로 넘길 때에는 키를 포함한 임시 부팅 파일을 만들고 작업 프로세스가 읽은 뒤 삭제합니다. 따라서 키를 디스크에 전혀 쓰지 않는 방식은 아닙니다.
- 질문 기록: 질문·응답·공급자·모델·시각 등을 저장합니다. 원래 분석 객체나 API 키를 별도 필드로 저장하지 않지만 질문과 보고서에 분석 내용이 포함될 수 있습니다.
- 기본 요청 함수의 마지막 대화는 R 세션 메모리에 유지합니다. web 질문창의 영구 질문 기록과 구분합니다.

### 9. GPU·컨텍스트·동시 실행 설정

GPU 오프로딩과 모델 문맥 크기는 각 서버에서 설정합니다. R 클라이언트는 CPU 강제 옵션이나 GPU 레이어 수를 보내지 않습니다. 아래는 [기존 GPU 적용 기록](jjstat_integration/GPU_SETUP.md)에 적힌 2026-11-07 환경의 값입니다. 장비는 RTX 4060 Laptop GPU, VRAM 8,188MiB였으며 현재 하드웨어·설치 버전·로딩 상태는 별도로 확인해야 합니다.

**LM Studio 기록:** `google/gemma-4-e4b`, 컨텍스트 16,384, GPU max(기록상 39레이어), 동시 요청 1. 다음 명령은 기존 모델을 내렸다 다시 올리므로 생성 중인 요청이 없는 상태에서 해당 모델을 사용할 때 실행합니다.

```powershell
lms ps --json
lms unload google/gemma-4-e4b
lms load google/gemma-4-e4b --gpu max --context-length 16384 --parallel 1 --identifier google/gemma-4-e4b --yes
```

**Lemonade 기록:** 서버 설정의 `llamacpp.backend = cuda`, `llamacpp.prefer_system = false`, `ctx_size = 16384`. 기록에서는 다음 llama.cpp 모델 로딩부터 적용하도록 저장했으며 추가 모델의 실제 GPU 로딩은 검증하지 않았습니다.

**Ollama 기록:** 서버 프로세스 환경변수에 다음 값을 설정했습니다. R의 API 인증용 `OLLAMA_API_KEY`와 별개입니다.

```text
OLLAMA_CONTEXT_LENGTH=16384
OLLAMA_NUM_PARALLEL=1
OLLAMA_MAX_LOADED_MODELS=1
OLLAMA_FLASH_ATTENTION=1
```

이 값은 새 서버 프로세스부터 적용합니다. 기존 트레이 프로세스도 종료하고 재시작해야 새 환경을 읽습니다. 기록 당시 Ollama는 종료 상태여서 실제 모델 실행을 검증하지 않았습니다. 실행 후 `ollama ps`의 PROCESSOR와 `nvidia-smi`로 실제 GPU 사용을 확인합니다. 여러 서버의 큰 모델을 동시에 로딩하면 GPU 메모리 요구량이 늘어납니다.

AI Studio는 클라우드 API이므로 이 클라이언트에서 로컬 GPU를 설정하지 않습니다. 입력 데이터·대화 이력·생성 출력은 서버 모델의 문맥 한도 내에서 사용해야 합니다.

### 10. 연결·출력 문제 확인

| 증상 | 확인할 설정 |
|---|---|
| 연결 실패 / 모델 목록이 비어 있음 | 서버 실행 상태, 실제 포트, 주소 경로, 텍스트 생성 모델 설치 여부 |
| LM Studio가 연결되지만 모델 로딩 실패 | native v1 로딩 API 지원 여부, 모델 ID. 서버 앱에서 직접 로딩 후 짧은 응답 테스트 |
| AI Studio 키 오류 / 권한 오류 | `ai_settings('aistudio')$api_key_set`, `GEMINI_API_KEY`, 세션 키 재설정, 해당 모델 권한 |
| Gemini 429 / 503 | 서버가 반환한 사용 한도·일시 과부하 메시지, `retries`·`retry_wait`, 사용할 모델 |
| 응답이 잘림 | `max_tokens`, `auto_continue`, `max_continuations`, 서버 문맥 크기. 받은 본문이 있으면 `ai_continue()` |
| 본문 없이 추론 상태가 지속됨 | reasoning/thinking 단계인지 확인. `stream=TRUE`도 서버가 본문을 보내기 전에는 표시할 본문이 없음 |
| RStudio 외부에서 Viewer 오류 | `viewer=FALSE` 또는 기본 web 질문창 사용 |
| Tcl/Tk 설정 창을 열 수 없음 | `capabilities('tcltk')` 확인. `*_setting(open=FALSE, ...)`로 설정 |
| `stream_options` 관련 오류 | LM Studio·Lemonade 요청에 `include_usage=FALSE` |
| toConsole 비활성화 | RStudio에서 `rstudioapi`·`later` 설치 후 다시 source하고 새 창 열기 |
| 설정 변경이 기존 질문창에 반영되지 않음 | 기존 창을 닫고 새 질문창 열기. 코드 교체 시 `ai_clients.R`도 다시 source |
| 수식·Mermaid·Markdown UI 파일 오류 | 독립 실행의 `assets/`, 패키지의 `inst/assets/`가 코드와 함께 배포되었는지 확인 |

독립 스크립트의 원본은 `jjstat_integration/R/`입니다. 모듈 수정 후 프로젝트 루트에서 `Rscript --vanilla jjstat_integration/tools/build_standalone.R`로 `ai_clients.R`을 다시 생성합니다. 패키지 병합 절차는 [통합 README](jjstat_integration/README.md), 과거 검증 범위는 [VALIDATION.md](jjstat_integration/VALIDATION.md)를 참고합니다.

## 기존 기능 및 상세 사용 안내

기존 사용자는 이 폴더의 `ai_clients.R`과 `assets/`를 함께 두고 다음처럼 다시 불러오면 됩니다.

```r
source('ai_clients.R', encoding='UTF-8')
lmstudio_setting()
# 연결 / 모델 목록 → 모델 선택 → 로드·짧은 응답 테스트 → 설정 저장
lmstudio('이 분석결과를 설명해줘')
```

- `ollama()`, `lmstudio()`, `aistudio()`, `lemonade()` 모두 `viewer=TRUE`가 기본입니다.
- 공급자별 `*_setting()`은 주소·포트·모델·키를 입력하고 연결과 실제 응답을 테스트하는 별도 창입니다.
- Lemonade 기본 주소는 `http://127.0.0.1:13305/api/v1`입니다. LM Studio는 기존 포트 `5678`을 유지했습니다.
- Viewer는 흰 배경 기본, 다크 모드, 표 복사·전체 복사, 수식 렌더링을 제공합니다. 콘솔에는 추정 진행률과 경과 시간을 표시합니다.
- 토큰 제한으로 잘린 답변은 기본 최대 3회 자동 이어쓰기를 수행합니다. `ai_continue()`로 직접 이어 쓸 수도 있습니다.
- 키는 현재 R 세션에만 보관합니다. 선택적으로 저장하는 설정 파일에는 주소와 모델만 포함됩니다.

**jjstat에 넣을 파일과 상세 사용법은 [jjstat_integration/README.md](jjstat_integration/README.md)에 정리했습니다.** 해당 폴더의 `R/`, `inst/`, `man/`을 기존 패키지에 병합하고, DESCRIPTION·NAMESPACE 추가 항목을 반영합니다. 기존 jjstat의 메타데이터를 덮어쓰지 않습니다.

개발 시 `jjstat_integration/R/`가 모듈 원본입니다. 모듈 수정 후 `jjstat_integration/tools/build_standalone.R`을 실행하면 이 폴더의 독립 실행용 `ai_clients.R`도 다시 생성됩니다.

실제 RStudio Viewer가 없는 환경에서는 `viewer=FALSE`를 지정합니다. `progress=FALSE`는 진행률을 끄고 기존 콘솔 스트리밍을 사용합니다.

## Context와 생성 속도

기본 진행률 줄과 Viewer 완료 상태에 토큰 지표를 표시합니다.

```text
[AI] [====================] 100% | 완료 | 118.9초
| Context = 1,234 tok | Output = 1,332 tok | 11.2 tok/s
```

- `Context`는 이번 요청의 입력 토큰 수입니다. 시스템 지시문·분석 데이터·전달한 대화 이력 등을 포함하는 서버 카운터이며, 모델의 최대 문맥 용량과는 다릅니다.
- `Output`은 서버가 보고한 이번 요청의 출력 토큰 수입니다. Gemini의 내부 thinking 토큰은 보이는 응답 토큰과 별도로 취급합니다.
- Ollama의 `eval_count / eval_duration`, LM Studio의 처리량 통계, Lemonade의 `timings`가 있으면 서버의 생성 속도를 사용합니다.
- 서버의 생성 시간 통계가 없지만 출력 토큰 수가 있으면 전체 요청 경과 시간으로 나누고 `tok/s (요청 평균)`으로 표시합니다. 이 값에는 서버 대기·로딩·입력 처리·통신 시간이 포함됩니다.
- 토큰 수는 글자 수로 추정하지 않습니다. 아직 도착하지 않은 값은 `--`, 완료 후에도 서버가 제공하지 않은 값은 `미제공`으로 표시합니다. 서버에 따라 카운터는 응답 마지막에만 도착합니다.
- 자동·수동 이어쓰기에서는 각 추가 요청의 지표를 표시합니다. 대화가 다시 입력되므로 각 요청의 Context를 단순 합산하지 않습니다.
- LM Studio·Lemonade의 스트리밍 요청에는 `stream_options.include_usage=TRUE`를 전달합니다. 이를 지원하지 않는 구버전 서버라면 `include_usage=FALSE`를 지정할 수 있으며 제공되지 않는 카운터는 표시할 수 없습니다.

수정 후 `ai_clients.R`을 다시 `source()`하거나 병합한 패키지를 다시 설치·로드해야 적용됩니다. 토큰 메타데이터 검증은 `Rscript --vanilla jjstat_integration/tools/verify_metrics.R`로 실행합니다.

## 빠른 스트리밍·두 줄 진행률·중지

네 공급자 함수의 공개 인수에 `stream=TRUE`가 기본값으로 표시됩니다.

```r
lmstudio('보고서를 작성해줘', stream=TRUE)
# 콘솔 본문도 즉시 확인하려면 (진행 막대 대신 본문 스트리밍)
lmstudio('보고서를 작성해줘', stream=TRUE, echo=TRUE)
# 완성된 응답을 한 번에 받으려면
lmstudio('보고서를 작성해줘', stream=FALSE)
```

저장한 모델/주소가 있으면 모델 목록 조회·연결 테스트·모델 재로딩 없이 바로 생성 POST를 보냅니다. 최초 자동 선택한 모델도 세션에 재사용합니다. curl 버퍼링을 끄고 25ms 간격으로 수신하며, 첫 본문은 바로 Viewer 스냅샷에 저장합니다. 이후 스냅샷은 최대 100ms 간격으로 갱신하고 Viewer도 100ms 간격으로 확인합니다. 상태 정보만 바뀌면 이미 변환한 Markdown HTML을 재사용합니다.

추론 전용 이벤트와 본문을 구분합니다. 모델이 reasoning/thinking만 보내는 동안은 **모델 추론 중 (본문 대기)**라고 표시하며, 추론 텍스트를 보고서 본문에 섞지 않습니다. 생성된 토큰 전부가 추론인 경우 본문은 추론이 끝난 뒤에야 도착할 수 있습니다. `stream=TRUE`는 도착한 본문을 즉시 전달하는 옵션입니다.

진행률과 지표를 두 줄로 표시합니다.

```text
[AI] [====================] 100% | 완료 | 201.6초
| Context = 547 tok | Output = 2,668 tok | 13.2 tok/s (요청 평균)
```

생성 중에는 두 번째 줄의 수신 정보를 갱신합니다. 서버가 실사용량을 매번 보내면 그 값을 사용합니다. 실사용량이 마지막에만 오는 서버에서는 다음처럼 스트림 조각 수 기준 추정치에 `≈`와 `추정`을 붙이며, 실제 사용량이 오면 교체합니다. 하나의 조각이 여러 토큰일 수 있어 정확한 토큰 수와 일치하지 않습니다. 입력 Context는 서버 카운터를 받을 때까지 `--`로 표시합니다. 토큰 수를 얻으려고 매번 토큰화 API를 호출하거나 본문 전달을 지연하지 않습니다.

```text
[AI] [=======             ]  46% | 응답 생성 중 · 추정 | 12.3초
| Context = -- | Output = ≈178 tok (추정) | ≈19.4 tok/s (수신 추정)
```

RStudio에서는 두 번째 줄을 계속 갱신하고, 단계 변경·완료 시 첫 줄을 새로 표시합니다. 일반 터미널이 커서 이동을 지원하면 두 줄을 제자리에서 갱신합니다.

Viewer 상단 **응답 중지** 버튼으로 연결을 끊을 수 있습니다. 본문이 아직 없어도 중지할 수 있으며, 받은 본문은 보존합니다. 중지 요청은 현재 Viewer의 임의 토큰으로 보호된 로컬 제어 주소로만 전달됩니다. 추가 패키지나 별도 상주 서버를 설치하지 않습니다. 요청이 끝나면 제어 포트를 닫고 버튼을 비활성화합니다.

```r
# 중지한 뒤 받은 내용 확인
ai_last_response()
# 일부 본문을 받았다면 이어 쓰기
ai_continue()
# 사용자 콜백·Tk 버튼 등에서도 중지 가능
ai_stop()
```

RStudio 콘솔이 실행 중일 때 다른 R 명령을 입력할 수는 없으므로, 즉시 중지할 때는 Viewer 버튼 또는 RStudio의 Esc/Stop을 사용합니다. `ai_stop()`는 콜백이나 Tk 이벤트에서 호출할 수 있습니다. `echo=TRUE, stream=TRUE`는 콘솔 본문 전달을 우선하고 진행 막대는 생략합니다.

GPU 설정 적용 내용은 병합용 폴더의 `GPU_SETUP.md`를 참고하십시오.

## Markdown/PV 질문창과 질문 기록

```r
# 기존 창을 닫고 새 코드와 assets를 다시 불러옵니다.
source('ai_clients.R', encoding='UTF-8')
ttest_results$I_insa %>% lmstudio_window()
# 같은 화면: ollama_window(), lemonade_window(), aistudio_window()
```

기본 질문창은 독립 HTML 창입니다. Windows에서는 Edge 앱 창을 열며, Edge를 찾지 못하면 기본 브라우저를 사용합니다. RStudio 콘솔을 점유하지 않는 별도 R 작업 프로세스가 스트리밍을 처리합니다. Node.js나 Shiny를 설치할 필요가 없습니다. 저장된 주소·모델·세션 API 키를 사용하며, 모델 확인 요청 없이 질문 실행 버튼을 누르면 생성 요청을 보냅니다.

- **PV 미리보기 / Markdown 원문** 탭을 전환합니다. `viewer=TRUE`에도 같은 탭과 렌더러를 사용합니다.
- 표 복사는 HTML 표와 탭 구분 텍스트, 코드 복사는 코드 원문을 제공합니다.
- fenced `mermaid` 코드는 다이어그램으로 렌더링합니다. 코드 보기와 코드 복사도 제공합니다. 스트리밍 중에는 닫힌 코드 블록부터 렌더링합니다. 문법 오류 시 코드를 보존하고 오류를 표시합니다.
- **PV 전체 복사**는 렌더링된 본문과 표를 복사하고, Mermaid는 가능한 경우 PNG 이미지로 변환합니다. 붙여넣는 앱의 HTML/이미지 지원에 따라 결과가 달라질 수 있습니다. 수식의 복사 텍스트는 TeX 원문을 사용합니다.
- **MD 복사 / MD 다운로드**는 원래 Markdown 본문을 보존합니다. 다이어그램 코드도 포함됩니다.
- 질문은 여러 줄로 입력하며 입력창 아래 모서리를 끌어 높이를 조절할 수 있습니다. Enter는 줄바꿈, Ctrl+Enter 또는 **질문 실행**은 요청 실행입니다. 창 전체도 크기를 조절할 수 있습니다. 데이터나 질문을 인수로 넘기면 창을 열 때 첫 요청을 한 번 자동 실행합니다. 빈 창과 `initial_response` 복원은 요청하지 않으며, `auto_run=FALSE`로 수동 실행할 수 있습니다.
- **새 질문**은 입력과 표시를 비우고 원래 분석 데이터를 유지하여 새로운 독립 요청을 준비합니다. **이어서 작성**은 현재 응답과 대화를 이어갑니다. 실행 중 **응답 중지**로 멈춰도 받은 내용은 보존됩니다.
- **질문 히스토리**에서 저장된 질문을 선택하면 질문과 응답을 다시 볼 수 있습니다. 완료·중지·오류 시 질문, 응답, 공급자, 모델, 시각을 로컬 JSON으로 저장합니다. API 키와 원래 분석 객체는 따로 저장하지 않습니다. 보고서에는 분석 내용이 포함될 수 있습니다.

기록 위치는 `file.path(tools::R_user_dir('jjstat','data'),'ai-history')`이며, `ai_history()`로 최근 기록 목록을 볼 수 있습니다. 이 디렉터리는 R을 다시 실행해도 유지됩니다. 질문창의 작업 프로세스에서 생성한 응답은 질문창과 기록에서 확인합니다. 주 R 세션의 `ai_last_response()`는 주 세션에서 실행한 요청을 반환합니다. 새 질문창의 설정 변경은 이미 열린 창에 적용되지 않으므로 설정 변경 후 새 창을 여십시오.

이전 R 응답을 요청 없이 복원하려면 `lmstudio_window(initial_response=ai_last_response())`를 사용합니다. 기존 Tcl/Tk 텍스트 창과 R 콜백이 필요하면 `lmstudio_window(engine='tk', on_chunk=function(text) ...)`를 사용합니다. Markdown/PV·Mermaid·다운로드·저장 기록 기능은 기본 web 창에서 제공합니다.

RStudio Viewer는 `lmstudio('질문', viewer=TRUE)`처럼 사용합니다. Viewer의 질문 실행·기록 관리는 별도 질문창에서 제공합니다. KaTeX·Mermaid·DOMPurify·UI 파일을 모두 함께 배포하므로 렌더링에 외부 CDN을 사용하지 않습니다. 창을 닫으면 로컬 보조 프로세스는 유휴 시간 후 종료되고, R 세션 종료 시에도 정리됩니다.

## 상단 메뉴 · 특수문자 볼드 · toConsole (2026-11-08)

PV/Markdown 탭과 복사·다운로드 메뉴를 제목 옆 상단 도구막대에 모았습니다. 질문과 상태는 그 아래 작은 줄에 표시하고, 긴 질문은 마우스를 올리면 전체 내용을 볼 수 있습니다. 좁은 화면에서는 메뉴가 줄바꿈됩니다. 질문창의 입력란 크기 조절도 유지합니다.

짝을 이룬 `**...**`는 괄호, 따옴표, 세미콜론, 대괄호 등 내부 문장부호나 뒤에 붙은 한글 때문에 볼드가 풀리지 않도록 처리합니다. 볼드 안의 링크·인라인 코드·수식을 유지하고, 표 셀 안의 볼드에 포함된 `|`도 셀을 나누지 않습니다. 코드 블록과 코드 문자열의 `**`는 원문으로 보존합니다. 저장 기록을 다시 열 때도 현재 렌더러를 적용합니다. 원래 Markdown 파일 내용은 바꾸지 않습니다.

R 코드 블록에는 **코드 복사** 옆에 **toConsole**이 있습니다. 누르면 해당 코드 전체를 주 RStudio 세션의 콘솔 입력란으로 보냅니다. `rstudioapi::sendToConsole(..., execute=FALSE)`를 사용하므로 자동 실행하지 않으며, 사용자가 Enter를 눌러 실행합니다. Viewer와 기본 HTML 질문창에서 모두 지원하며, 응답 완료 후에도 사용할 수 있습니다.

이 기능은 RStudio와 `later` 패키지가 필요합니다. 독립 스크립트 사용 중 버튼이 비활성화되면 RStudio에서 `install.packages('later')` 후 코드를 다시 source()하고 새 창을 여십시오. RStudio 밖에서는 콘솔 전송 버튼을 비활성화하며 코드 복사는 그대로 사용할 수 있습니다. jjstat에는 DESCRIPTION.additions의 Imports에 later를 함께 병합합니다. 기존 창은 닫고 새 코드를 다시 불러와야 UI와 브리지가 갱신됩니다.

## 답변 중심 접기 화면 (2026-11-08)

기본 화면은 질문 입력·질문/토큰 정보·상세 메뉴를 접고 답변을 크게 표시합니다.

- **+ 질문**: 입력창을 열거나 접습니다. 접어도 작성 중인 질문은 보존합니다. 질문 실행 후에는 자동으로 접힙니다. 추가 질문은 질문 실행 버튼 또는 Ctrl+Enter로 시작합니다.
- **모델**: 상단의 작은 입력칸에서 확인·변경합니다. 긴 모델 ID는 마우스를 올려 전체 이름을 볼 수 있습니다.
- **PV / MD**: 상단의 작은 탭으로 전환합니다.
- **+ 정보**: 전체 질문, 진행 상태, Context/Output/tok/s 정보를 펼쳐 봅니다. 다시 눌러 접습니다. 작은 상태 표시는 상단에 유지합니다.
- **⋯ 메뉴**: PV/MD 복사, MD 다운로드, 새 질문, 이어쓰기, 질문 기록, 테마 기능을 열어 사용합니다. 메뉴는 답변 위에 잠시 펼쳐지고, 항목 선택·바깥 클릭·Esc로 닫습니다.
- 새 질문은 입력창을 열며, 기록을 선택하면 입력창과 기록 패널을 접어 선택한 답변을 넓게 보여줍니다.

Viewer에도 작은 PV/MD 탭, 정보 접기, 상세 메뉴를 적용합니다. Viewer의 새 질문은 별도 *_window()에서 작성합니다. 기존 창을 닫고 현재 ai_clients.R을 다시 source()한 뒤 새 질문창을 열어야 새 화면이 적용됩니다. jjstat 설치본은 inst/assets/ui를 포함하여 다시 설치합니다.

### 콘솔에서 질문창의 첫 질문 실행

```r
head(iris) %>% lmstudio_window("iris데이터의 변수설명과 여러가지 데이터 분석이 가능한 것을 제시해줘")
# 첫 질문을 바로 실행합니다. 수동 실행은 auto_run = FALSE
lmstudio_window()  # 빈 질문창은 요청 없이 열립니다.
```

`curl 종료 7`은 지정 주소의 API 서버에 연결하지 못했다는 뜻입니다. LM Studio에서 API 서버를 시작하고 표시된 주소를 사용하십시오. 예를 들어 서버가 1234라면 `lmstudio_setting(base_url="http://127.0.0.1:1234", open=FALSE)`를 실행한 후 새 질문창을 여십시오. 기존 창은 생성 당시 주소를 사용합니다. `head(iris)`는 첫 6행만 전달하므로 전체 데이터 분석은 `iris %>% lmstudio_window(...)`를 사용하십시오.
