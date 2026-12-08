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
    x = c(924075110.0, 606526609.5, 604906558.0, 607098644.5, 924469698.0, 924119046.5, 606894097.5, 924552618.0, 200663967.5, 749108157.5, 585754747.5, 605073141.0, 605138826.5, 924402223.5, 749139651.5, 607256605.0, 606949418.5, 605527736.0, 607319352.0, 924096192.0, 924433137.5, 749208309.0, 604965066.0, 606647063.0, 924032928.5, 605185987.5, 924082322.0, 200635073.0, 585692672.0, 749158094.0),                 # Specific x positions
    y = 20,                    # Specific y positions
    label = c('ACADS', 'ANO3', 'ANO5', 'BDNF', 'BICDL1', 'CABP1', 'CCDC34', 'CIT', 'DDX11', 'DHX9', 
              'DOCK11', 'FANCF', 'GAS2', 'GCN1', 'HEBP2', 'KIF18A', 'LGR4', 'LUZP2', 'METTL15', 'MLEC', 
              'RAB35', 'RC3H1', 'SLC17A6', 'SLC5A12', 'SPPL3', 'SVIP', 'UNC119B', 'WASHC1', 'WDR44', 'ZBTB37'),
    size=5
  ) +
  coord_cartesian(xlim = c(600000000, 610000000))

ggsave(filename = paste0(input, ".nosigline_chr5_zoomed.png"), 
       width = 20, height = 5, units = "in")