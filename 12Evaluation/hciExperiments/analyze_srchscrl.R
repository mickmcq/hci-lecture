## ---------------------------------------------------------------
## Search vs. Scroll: within-subjects analysis of srchscrl.csv
##
## Design: 20 subjects x 2 techniques (Search, Scroll), each subject
## used both techniques in counterbalanced order -> paired design.
## DVs: Time (seconds, continuous), Errors (count), Effort (1-7 rating)
##
## Plan:
##   Time   -> paired-samples t-test (after checking normality of the
##             paired differences and an order/carryover check);
##             Wilcoxon signed-rank as a fallback
##   Errors -> Wilcoxon signed-rank test (counts, small range)
##             plus a Poisson mixed-effects model as a check
##   Effort -> Wilcoxon signed-rank test (ordinal Likert data)
## ---------------------------------------------------------------

library(car)      # leveneTest
library(lme4)     # glmer
library(ggplot2)

d <- read.csv("srchscrl.csv")
d$Subject   <- factor(d$Subject)
d$Technique <- factor(d$Technique, levels = c("Search", "Scroll"))
d$Order     <- factor(d$Order)

## ---- 1. Descriptives --------------------------------------------
cat("\n==== Descriptive statistics by Technique ====\n")
desc <- aggregate(cbind(Time, Errors, Effort) ~ Technique, data = d,
                  FUN = function(x) c(mean = mean(x), sd = sd(x), median = median(x)))
print(desc)

## Wide format: one row per subject, for paired tests
w <- reshape(d[, c("Subject", "Technique", "Time", "Errors", "Effort")],
             idvar = "Subject", timevar = "Technique", direction = "wide")
w$dTime   <- w$Time.Search   - w$Time.Scroll
w$dErrors <- w$Errors.Search - w$Errors.Scroll
w$dEffort <- w$Effort.Search - w$Effort.Scroll

## ---- 2. Order / carryover check (counterbalancing worked?) -------
## If Order affects Time, there is a learning/carryover effect.
cat("\n==== Order effect check on Time (independent-samples t-test) ====\n")
print(leveneTest(Time ~ Order, data = d, center = median))
print(t.test(Time ~ Order, data = d, var.equal = TRUE))

## ---- 3. TIME: paired t-test -------------------------------------
cat("\n==== TIME ====\n")
cat("Shapiro-Wilk on paired differences (Search - Scroll):\n")
print(shapiro.test(w$dTime))

tt <- t.test(w$Time.Search, w$Time.Scroll, paired = TRUE)
print(tt)

## Cohen's d for paired data (mean difference / SD of differences)
d_time <- mean(w$dTime) / sd(w$dTime)
cat(sprintf("Cohen's d (paired) = %.2f\n", d_time))

## Nonparametric fallback (report if differences are non-normal)
cat("\nWilcoxon signed-rank (fallback):\n")
print(wilcox.test(w$Time.Search, w$Time.Scroll, paired = TRUE, exact = FALSE))

## ---- 4. ERRORS: Wilcoxon signed-rank + Poisson GLMM check -------
cat("\n==== ERRORS ====\n")
print(wilcox.test(w$Errors.Search, w$Errors.Scroll, paired = TRUE, exact = FALSE))

cat("\nPoisson mixed-effects model check (Errors ~ Technique + (1|Subject)):\n")
m_err <- glmer(Errors ~ Technique + (1 | Subject), data = d, family = poisson)
print(summary(m_err)$coefficients)
cat("Overdispersion ratio (should be ~1 for Poisson):",
    round(sum(residuals(m_err, type = "pearson")^2) / df.residual(m_err), 2), "\n")

## ---- 5. EFFORT: Wilcoxon signed-rank ----------------------------
cat("\n==== EFFORT (1-7 rating) ====\n")
print(wilcox.test(w$Effort.Search, w$Effort.Scroll, paired = TRUE, exact = FALSE))

## ---- 6. Plots ---------------------------------------------------
pdf("srchscrl_plots.pdf", width = 10, height = 4)
par(mfrow = c(1, 3))
boxplot(Time   ~ Technique, data = d, main = "Task time (s)",   ylab = "Seconds", col = c("steelblue", "tan"))
boxplot(Errors ~ Technique, data = d, main = "Errors",          ylab = "Count",   col = c("steelblue", "tan"))
boxplot(Effort ~ Technique, data = d, main = "Perceived effort", ylab = "Rating (1-7)", col = c("steelblue", "tan"))
dev.off()

p <- ggplot(d, aes(x = Technique, y = Time, group = Subject)) +
  geom_line(alpha = 0.4) + geom_point(aes(colour = Technique), size = 2) +
  labs(title = "Task time per subject, Search vs. Scroll", y = "Seconds") +
  theme_minimal()
ggsave("srchscrl_paired_time.png", p, width = 5, height = 4, dpi = 150)
cat("\nPlots saved: srchscrl_plots.pdf, srchscrl_paired_time.png\n")

p1 <- ggplot(d, aes(x = Technique, y = Time, fill = Technique)) +
  geom_boxplot() + geom_jitter(width=0.1, alpha=0.2) +
  labs(title = "Task time (s)", y = "Seconds") +
  theme_minimal()
ggsave("srchscrl_time_box.png", p1, width=5, height=4, dpi=150)

