# 01. mtcars: 선택 → Ctrl+Enter로 바로 실행 ----
# 프로젝트 루트를 작업 폴더로 지정하고 아래 준비 코드를 실행하세요.
# AI Studio 연결 설정은 00_시작과_AI설정.R을 참고하세요.
library(dplyr)
library(broom)
source("ai_clients.R", encoding = "UTF-8")

# 1. 자료 일부를 보고 변수 설명 받기 (콘솔)
head(mtcars) %>%
  aistudio("이 데이터의 변수를 설명해줘", viewer = FALSE)

# 2. 같은 질문을 RStudio Viewer에서 보기
head(mtcars) %>%
  aistudio("이 데이터의 변수를 표로 설명해줘", viewer = TRUE)

# 3. 필요한 변수만 선택하여 연구질문 만들기
mtcars %>%
  select(mpg, hp, wt, cyl, am) %>%
  aistudio("연비 mpg를 중심으로 연구질문 3개와 분석 방법을 제안해줘.",
           viewer = FALSE)

# 4. 직접 계산한 요약 결과를 해석받기
mtcars %>%
  group_by(cyl) %>%
  summarise(n = n(), 평균연비 = mean(mpg), 표준편차 = sd(mpg),
            .groups = "drop") %>%
  aistudio("실린더 수별 연비의 평균과 표준편차를 해석해줘. 인과관계로 단정하지 마.",
           viewer = TRUE)

# 5. 상관검정 결과 해석
cor.test(mtcars$mpg, mtcars$wt) %>%
  broom::tidy() %>%
  aistudio("mpg와 wt의 Pearson 상관검정 결과를 APA 양식으로 보고해줘.",
           viewer = TRUE)

# 6. 요청하신 형태: 회귀분석 → 정리된 표 → 질문창
lm(mpg ~ hp + wt, data = mtcars) %>%
  broom::tidy() %>%
  aistudio_window("회귀분석 결과를 APA 양식으로 보고해줘")
# 질문창이 열리며 첫 질문을 바로 실행합니다.
# 이 표에는 모형 전체 F, R제곱, 잔차 자유도가 없습니다.
# 모형 전체 보고는 아래 8번처럼 glance() 결과도 전달합니다.

# 7. 신뢰구간을 포함한 회귀계수 표 해석
lm(mpg ~ hp + wt, data = mtcars) %>%
  broom::tidy(conf.int = TRUE) %>%
  aistudio("mpg는 연비, hp는 마력, wt는 1000파운드 단위야.
각 회귀계수와 95% 신뢰구간을 APA 양식으로 설명해줘.
다른 변수를 통제한 계수의 의미를 적고, 표에 없는 수치는 만들지 마.",
           viewer = TRUE)

# 8. 계수 표와 모형 적합도 함께 전달하여 결과 문단 작성
fit <- lm(mpg ~ hp + wt, data = mtcars)
list(
  회귀계수 = broom::tidy(fit, conf.int = TRUE),
  모형적합도 = broom::glance(fit)
) %>%
  aistudio_window("mtcars의 mpg ~ hp + wt 회귀 결과야.
제공된 계수, 신뢰구간, R제곱, F, 자유도, p값으로 APA 결과 문단을 써줘.
잔차 가정은 아직 확인하지 않았어. 확인하지 않은 진단 결과를 만들지 마.")

# 9. 자동/수동의 연비 차이: Welch t검정
mtcars %>%
  mutate(am = factor(am, levels = c(0, 1), labels = c("자동", "수동"))) %>%
  { t.test(mpg ~ am, data = .) } %>%
  broom::tidy() %>%
  aistudio("자동과 수동의 연비 차이를 APA 양식으로 보고해줘.
estimate1은 자동, estimate2는 수동이야.
집단 순서를 확인하고, 변속기가 차이의 원인이라고 단정하지 마.",
           viewer = FALSE)

# 10. 데이터의 차종 이름까지 보내기
# 기본 전달 방식은 행 이름을 생략하므로 명시적인 열로 바꿉니다.
mtcars %>%
  tibble::rownames_to_column("car") %>%
  aistudio("연비가 높은 차종을 표로 정리하고, 이 자료에 한정하여 설명해줘.",
           viewer = TRUE)
