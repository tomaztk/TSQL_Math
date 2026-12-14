library(ggplot2)
library(patchwork)    

t  <- seq(0, 2, by = 0.001)
x1 <- sin(2*pi*t)
x2 <- 0.5*sin(6*pi*t)
df <- data.frame(
  t     = rep(t, 3),
  value = c(x1, x2, x1 + x2),
  wave  = factor(rep(c("sin(2πt)", "0.5 sin(6πt)", "sum"), each = length(t)),
                 levels = c("sin(2πt)", "0.5 sin(6πt)", "sum"))
)

p1 <- ggplot(df, aes(t, value)) +
  geom_line() +
  facet_wrap(~ wave, ncol = 1) +
  labs(x = "t (s)", y = "amplitude")

# Fourier transform
fs <- 100
ts <- seq(0, 2 - 1/fs, by = 1/fs)
x  <- sin(2*pi*ts) + 0.5*sin(6*pi*ts)
N  <- length(x)
f  <- (0:(N - 1)) * fs / N
amp <- 2 * Mod(fft(x)) / N
spec <- data.frame(f, amp)[f <= 10, ]

p2 <- ggplot(spec, aes(f, amp)) +
  geom_segment(aes(xend = f, yend = 0)) +
  geom_point() +
  labs(x = "Frequency (Hz)", y = "|X(f)|")

# Pathc together
p1 / p2 + plot_layout(heights = c(3, 1))