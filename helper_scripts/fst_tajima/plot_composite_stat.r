# Load required packages, installing if necessary
required_packages <- c("qqman", "hexbin", "readr", "ggrepel", "ggplot2", "dplyr", "RColorBrewer", "data.table")
installed_packages <- rownames(installed.packages())

cat("Checking required packages...\n")
for (pkg in required_packages) {
  if (!(pkg %in% installed_packages)) {
    install.packages(pkg, repos = "http://forn.us.r-project.org")
  }
  library(pkg, character.only = TRUE)
}

cat("Parsing command-line arguments...\n")
args <- commandArgs(trailingOnly = TRUE)
input <- args[1]
color1 <- args[2]
color2 <- args[3]
cutoff <- as.numeric(args[4])
chrfile <- args[5]

metric <- "composite_score"


data <- fread(input, sep = "\t", na.strings = c("", "NA"), data.table = TRUE)

metric_cutoff <- as.numeric(min(data$composite_score[data$highest_composite], na.rm = TRUE))

data$position <- as.numeric(data$position)

data[[metric]] <- as.numeric(data[[metric]])

# Prepare data for plotting
cat("Preparing data for plotting...\n")

chr_ids <- read.csv(chrfile, header = FALSE)
data$chromo <- factor(data$chromo, levels = chr_ids$V1)

plot_data <- data %>%
  group_by(chromo) %>%
  summarise(chr_len = max(position)) %>%
  mutate(tot = cumsum(chr_len) - chr_len) %>%
  select(-chr_len) %>%
  left_join(data, by = "chromo") %>%
  arrange(chromo, position) %>%
  mutate(BPcum = position + tot)

axisdf <- plot_data %>%
  group_by(chromo) %>%
  summarize(center = mean(BPcum))


# Plot
cat("Generating plot...\n")

cat(metric_cutoff)

ggplot(plot_data, aes(x = BPcum, y = !!sym(metric))) +
  geom_point(aes(color = as.factor(chromo)), alpha = 0.8, size = 1) +
  scale_color_manual(values = rep(c(color1, color2), length.out = length(unique(plot_data$chromo)))) +
  scale_x_continuous(labels = axisdf$chromo, breaks = axisdf$center, guide = guide_axis(n.dodge = 2)) +
  scale_y_continuous(expand = c(0, 0)) +
  labs(x = "Chromosome", y = "Composite Statistic") +
  #geom_hline(yintercept = cutoff) +
  theme_bw(base_size = 22) +
  theme(
    plot.title = element_text(hjust = 0.5),
    legend.position = "none",
    #panel.border = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.minor.x = element_blank()
  ) +
  annotate(
    geom = "label",
    x = 4.0,              # Your specific x position
    y = 25,               # Your specific y position
    label = "Target Zone",
    fill = "lightyellow", # Box background color
    color = "black"       # Text color
  )

ggsave(filename = paste0(input, ".nosigline.png"), 
       width = 20, height = 5, units = "in")