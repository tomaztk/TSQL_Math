obs <- data.frame(
  ObservationID = 1:12,
  X = c(1.0, 1.5, 2.0, 2.0, 8.0, 8.5, 9.0, 9.5, 1.0, 1.5, 2.0, 2.5),
  Y = c(1.0, 2.0, 1.5, 2.5, 8.0, 9.0, 8.5, 9.0, 8.0, 9.0, 8.5, 9.5)
)

# Step 2: Initial centroids = first three observations
K <- 3
points <- as.matrix(obs[, c("X", "Y")])
init <- points[1:K, ]

# Steps 3-5: Lloyd's algorithm (assign, recalculate, repeat)
fit <- kmeans(points, centers = init, iter.max = 100, algorithm = "Lloyd")
obs$ClusterID <- fit$cluster
centers <- fit$centers

# Step 6: Results
print(obs[order(obs$ClusterID, obs$ObservationID), ], row.names = FALSE)
print(round(centers, 4))
cat("Iterations:", fit$iter, "\n")
cat("WCSS:", round(fit$tot.withinss, 4), "\n")


# Diagram
plot_clusters <- function(data, centers, title) {
  cols   <- c("#0072B2", "#D55E00", "#009E73")
  shapes <- c(16, 17, 15)
  
  plot(data$X, data$Y, type = "n", xlim = c(0, 11), ylim = c(0, 11),
       xlab = "X", ylab = "Y", main = title, asp = 1)
  grid()
  for (k in sort(unique(data$ClusterID))) {
    d <- data[data$ClusterID == k, ]
    h <- chull(d$X, d$Y)
    polygon(d$X[h], d$Y[h], col = adjustcolor(cols[k], 0.15), border = cols[k])
  }
  segments(data$X, data$Y,
           centers[data$ClusterID, 1], centers[data$ClusterID, 2],
           col = adjustcolor(cols[data$ClusterID], 0.5), lty = 3)
  
  points(data$X, data$Y, col = cols[data$ClusterID],
         pch = shapes[data$ClusterID], cex = 1.4)
  text(data$X, data$Y, labels = data$ObservationID, cex = 0.75,
       pos = ifelse(data$Y < centers[data$ClusterID, 2], 1, 3))
  points(centers[, 1], centers[, 2], pch = 4, cex = 2, lwd = 3)
  
  legend("bottomright", bg = "white",
         legend = c(paste("Cluster", 1:nrow(centers)), "Centroid"),
         col = c(cols[1:nrow(centers)], "black"),
         pch = c(shapes[1:nrow(centers)], 4))
}

plot_clusters(obs, centers,
              sprintf("K-Means, K = 3 (WCSS = %.2f)", fit$tot.withinss))