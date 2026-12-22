# Rock-Paper-Scissors and Nash equilibrium
# Run install.packages("stratEst") once if the package is not installed

setwd("D:/STUDENT/article")

data("WXZ2014", package = "stratEst")
rps <- as.data.frame(WXZ2014)
rps <- rps[order(rps$id, rps$game, rps$period), ]
for (v in c("choice", "other.choice", "result"))
  rps[[v]] <- tolower(as.character(rps[[v]]))

moves <- c("r", "p", "s");  Moves <- c("Rock", "Paper", "Scissors")
outs  <- c("win", "lose", "tie");  After <- c("After Win", "After Loss", "After Draw")
bw    <- c("black", "gray60", "white")

# 1. Move frequencies (Table 2)
counts <- table(factor(rps$choice, moves, Moves))
share  <- prop.table(counts) * 100
print(counts);  print(round(share, 2))
print(chisq.test(counts))

# Expected payoffs against observed opponent moves

opponent_counts <- table(
  factor(rps$other.choice, moves, Moves)
)

opponent_probs <- prop.table(opponent_counts)

payoffs <- c(
  Rock = opponent_probs["Scissors"] - opponent_probs["Paper"],
  Paper = opponent_probs["Rock"] - opponent_probs["Scissors"],
  Scissors = opponent_probs["Paper"] - opponent_probs["Rock"]
)

print(opponent_counts)
print(round(opponent_probs, 4))
print(round(payoffs, 4))

# 2. Differences between players (Table 3)
by_id <- table(rps$id, factor(rps$choice, moves, Moves))
pp <- prop.table(by_id, 1) * 100
print(round(cbind(Mean = colMeans(pp), SD = apply(pp, 2, sd),
                  Lowest = apply(pp, 2, min), Highest = apply(pp, 2, max)), 2))
p_each <- apply(by_id, 1, function(x) chisq.test(x)$p.value)
cat("Players differing from an equal mix (5% level):", sum(p_each < 0.05), "\n")

# 3. Outcomes
res <- table(factor(rps$result, outs))
print(res);  print(round(prop.table(res) * 100, 2))

# Previous move and result for each player and game
g <- interaction(rps$id, rps$game, drop = TRUE)
lag1 <- function(x) c(NA, head(x, -1))
rps$prev_choice <- ave(rps$choice, g, FUN = lag1)
rps$prev_result <- ave(rps$result, g, FUN = lag1)
d <- rps[!is.na(rps$prev_choice), ]

# 4. Transition probabilities (Table 4)
trans <- prop.table(table(Previous = factor(d$prev_choice, moves, Moves),
                          Next = factor(d$choice, moves, Moves)), 1)
print(round(trans * 100, 1))
d$stay <- d$choice == d$prev_choice
rate <- tapply(d$stay, d$id, mean)
cat("Average repeat rate (%):", round(mean(rate) * 100, 2), "\n")
print(t.test(rate, mu = 1/3))

beats <- c(r = "p", p = "s", s = "r")

d$counter <- unname(beats[d$prev_choice])

d$counter_result <- ifelse(
  d$counter == d$choice, "tie",
  ifelse(
    (d$counter == "r" & d$choice == "s") |
      (d$counter == "p" & d$choice == "r") |
      (d$counter == "s" & d$choice == "p"),
    "win", "lose"
  )
)

counter_outcomes <- prop.table(
  table(factor(d$counter_result, levels = c("win", "tie", "lose")))
)

print(round(counter_outcomes, 4))
print(round(counter_outcomes["win"] - counter_outcomes["lose"], 4))

# 5. Effect of the previous result (Table 5)
after_res <- prop.table(table(factor(d$prev_result, outs, After),
                              factor(d$choice, moves, Moves)), 1)
print(round(after_res * 100, 1))
beats <- c(r = "p", p = "s", s = "r")
d$shift <- ifelse(d$stay, "Stay",
                  ifelse(d$choice == beats[d$prev_choice], "Upgrade", "Downgrade"))
shift <- prop.table(table(factor(d$prev_result, outs, After),
                          factor(d$shift, c("Stay", "Upgrade", "Downgrade"))), 1)
print(round(shift * 100, 1))

# Figures
save_plot <- function(file) png(file, 1800, 1100, res = 250)
grouped <- function(m, groups, top, ylab) {
  barplot(t(m) * 100, beside = TRUE, col = bw, names.arg = groups,
          ylim = c(0, top), ylab = ylab, legend.text = colnames(m),
          args.legend = list(x = "top", horiz = TRUE, bty = "n"))
  abline(h = 100/3, lty = 2)
}

save_plot("figure1.png")
barplot(as.numeric(share), names.arg = Moves, col = "gray40",
        ylim = c(0, 45), ylab = "Percentage of moves")
abline(h = 100/3, lty = 2)
legend("topright", "Nash prediction = 33.33%", lty = 2, bty = "n")
invisible(dev.off())

save_plot("figure2.png")
grouped(trans, paste("After", Moves), 60, "Next move (%)")
invisible(dev.off())

save_plot("figure3.png")
grouped(after_res, After, 50, "Next move (%)")
invisible(dev.off())

save_plot("figure4.png")
grouped(shift, After, 65, "Next choice (%)")
invisible(dev.off())
