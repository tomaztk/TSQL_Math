set.seed(2908)
estimate_pi <- function(nof_samples){
  x <- runif(nof_samples, -1,1)
  y <- runif(nof_samples, -1,1)
  num_inside <- sum(x^2 + y^2 <= 1)
  PI_est <- 4 * num_inside / nof_samples
  return(PI_est)
}

nof_samples <- 3000
pi_estimate <- estimate_pi(nof_samples)

x <- runif(nof_samples, -1,1)
y <- runif(nof_samples, -1,1)

plot(x,y, pch=20, col = "black", main = sprintf("Estimate of number PI: %.5f", pi_estimate), xlab = "", ylab = "")
t <- seq(0, pi/2, length.out = 100)
lines(cos(t), sin(t), col = "red", lwd =2)