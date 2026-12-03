# 02. iris: 선택 → Ctrl+Enter로 바로 실행 ----
# 프로젝트 루트를 작업 폴더로 지정하고 아래 준비 코드를 실행하세요.
# AI Studio 연결 설정은 00_시작과_AI설정.R을 참고하세요.
library(dplyr)
library(broom)
source("ai_clients.R", encoding = "UTF-8")

# 1. 처음 6행으로 변수 설명
head(iris) %>%
  aistudio("이 데이터의 변수와 측정 단위를 설명해줘.", viewer = FALSE)
# head(iris)는 첫 품종의 6행만 포함합니다. 전체 품종 비교에는 아래를 사용합니다.

# 2. 전체 150행을 전달하여 분석 방향 질문
iris %>%
  aistudio("세 품종을 비교할 연구질문 3개와 알맞은 분석 방법을 제안해줘.",
           max_rows = 150, viewer = TRUE)
# 기본 max_rows=100이므로 iris 전체를 보낼 때는 150을 지정합니다.

# 3. 품종별 꽃받침 길이 요약을 직접 계산하여 해석
iris %>%
  group_by(Species) %>%
  summarise(n = n(), 평균 = mean(Sepal.Length),
            표준편차 = sd(Sepal.Length), .groups = "drop") %>%
  aistudio("품종별 꽃받침 길이(cm)의 차이를 기술통계 중심으로 설명해줘.
이 표만으로 유의한 차이가 있다고 결론 내리지 마.", viewer = TRUE)

# 4. 분산분석 결과를 APA 문장으로 작성
aov(Sepal.Length ~ Species, data = iris) %>%
  broom::tidy() %>%
  aistudio_window("꽃받침 길이에 대한 품종별 일원분산분석 결과를 APA 양식으로 보고해줘.
Residuals 행은 오차 자유도야. 가정 점검은 아직 하지 않았어.")

# 5. Tukey 사후비교 결과 해석
aov(Sepal.Length ~ Species, data = iris) %>%
  TukeyHSD() %>%
  broom::tidy() %>%
  aistudio("어느 품종끼리 차이가 있는지 조정 p값과 신뢰구간으로 설명해줘.
비교에 표시된 품종 순서와 차이의 부호를 확인해줘.", viewer = TRUE)

# 6. 상관검정 결과 해석
cor.test(iris$Petal.Length, iris$Petal.Width) %>%
  broom::tidy() %>%
  aistudio("꽃잎 길이와 너비의 상관검정을 APA 양식으로 보고해줘.
세 품종을 합친 상관이므로 품종 내부 관계와 다를 수 있음을 설명해줘.",
           viewer = FALSE)

# 7. 그래프 코드를 받아 직접 실행하기
iris %>%
  aistudio_window("품종별로 색상을 구분한 꽃잎 길이와 너비 산점도를
ggplot2로 그리는 R 코드를 작성하고 범례와 축 단위를 표시해줘.",
                  max_rows = 150)
# 답변의 R 코드 → toConsole → 확인 후 Enter로 실행합니다.
# 그래프는 R에서 직접 실행한 결과를 보고 판단합니다.
