#T-SQL Math 19: Markov Chain

library(ggplot2)

states <- c("Browsing", "Purchased", "Inactive")
P <- matrix(
  c(0.6, 0.3, 0.1,
    0.2, 0.7, 0.1,
    0.1, 0.0, 0.9),
  nrow = 3, byrow = TRUE,
  dimnames = list(states, states)
)
stopifnot(all(abs(rowSums(P) - 1) < 1e-9))

simulate_path <- function(start = "Browsing", n_steps = 20) {
  path <- character(n_steps + 1)
  path[1] <- start
  for (i in seq_len(n_steps)) {
    path[i + 1] <- sample(states, size = 1, prob = P[path[i], ])
  }
  path
}

n_paths <- 8
n_steps <- 20

paths <- do.call(rbind, lapply(seq_len(n_paths), function(p) {
  data.frame(
    Path  = factor(paste("Path", p), levels = paste("Path", seq_len(n_paths))),
    Step  = 0:n_steps,
    State = factor(simulate_path("Browsing", n_steps), levels = states)
  )
}))

 
paths$StateNum <- as.numeric(paths$State)
paths$Offset   <- (as.numeric(paths$Path) - (n_paths + 1) / 2) * 0.07
paths$Y        <- paths$StateNum + paths$Offset

# Plot1
p1 <- ggplot(paths, aes(x = Step, y = Y, colour = Path)) +
  geom_step(linewidth = 0.8, alpha = 0.85) +
  geom_point(size = 1.6) +
  scale_y_continuous(breaks = seq_along(states), labels = states,
                     limits = c(0.5, length(states) + 0.5)) +
  scale_x_continuous(breaks = seq(0, n_steps, by = 2)) +
  labs(
    title    = "Eight possible customer journeys",
    subtitle = "Every path starts in Browsing and follows the same transition matrix",
    x = "Step", y = NULL
  ) +
  theme_minimal(base_size = 13) +
  theme(panel.grid.minor = element_blank(),
        legend.position = "right")

# plot2
state_colours <- c(Browsing = "#4C78A8", Purchased = "#54A24B", Inactive = "#B0B0B0")

p2 <- ggplot(paths, aes(x = Step, y = 1, fill = State)) +
  geom_tile(colour = "white", linewidth = 0.4, height = 0.9) +
  facet_wrap(~ Path, ncol = 1, strip.position = "left") +
  scale_fill_manual(values = state_colours) +
  scale_x_continuous(breaks = seq(0, n_steps, by = 2), expand = c(0, 0)) +
  labs(
    title = "The same journeys as a state timeline",
    x = "Step", y = NULL, fill = "State"
  ) +
  theme_minimal(base_size = 13) +
  theme(axis.text.y = element_blank(),
        panel.grid = element_blank(),
        strip.text.y.left = element_text(angle = 0, hjust = 1),
        legend.position = "bottom")

print(p1)
print(p2)
