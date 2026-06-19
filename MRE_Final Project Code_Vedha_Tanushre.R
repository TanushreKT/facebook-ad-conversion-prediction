# FACEBOOK AD-SALES ANALYSIS: PREDICTIVE SEGMENTATION & MODELING

# 1. Load Necessary Libraries
library(e1071)        # For Naive Bayes
library(randomForest) # For Random Forest
library(cluster)      # For clusplot
library(mclust)       # For Adjusted Rand Index
library(gplots)       # For Heatmaps
library(RColorBrewer) # For Color Palettes


# PART A: DATA INGESTION & PREPARATION

# Upload Data and Find Dimensions
getwd()
fb_data <- read.csv("facebook.csv") # Ensure this file is in your working directory
print("Dimensions of Dataset:")
dim(fb_data)

# Summarize and Showcase Structure
print("Structure of Dataset:")
str(fb_data)
summary(fb_data)

# Visualize Approved Conversion Distribution
hist(fb_data$Approved_Conversion, 
     main="Distribution of Approved Conversions", 
     xlab="Number of Conversions", 
     col="skyblue", 
     border="white")

# Remove ID Columns (ad_id, xyz_campaign_id, fb_campaign_id)
fb_clean <- fb_data[, -c(1, 2, 3)]

# Create Categorical Target Variable: Conversion Levels
# Low (<=2), Average (<10), High (>=10)
fb_clean$Conv_Level <- factor(ifelse(fb_clean$Approved_Conversion <= 2, "low",
                                     ifelse(fb_clean$Approved_Conversion < 10, "average", "high")),
                              levels = c("low", "average", "high"))

# Convert demographics to factors
fb_clean$age <- factor(fb_clean$age)
fb_clean$gender <- factor(fb_clean$gender)

# PART B: DATA UNDERSTANDING (VISUAL DISCOVERY)

# Aggregate numerical data by Conversion Level
fb_agg <- aggregate(cbind(Impressions, Clicks, Spent) ~ Conv_Level, data=fb_clean, mean)
rownames(fb_agg) <- fb_agg$Conv_Level
fb_agg_matrix <- as.matrix(fb_agg[, -1])

# Perceptual Heatmap: Average Metrics by Level
heatmap.2(fb_agg_matrix, 
          main = "Average Metrics by Conversion Level",
          trace = "none", scale = "column", 
          col = brewer.pal(9, "GnBu"), 
          key = FALSE, margins = c(15, 10))

# PART C: PREDICTIVE MODELING (TRAIN/TEST SPLIT)

# Prevent Data Leakage: Remove the original conversion count columns
fb_model_df <- fb_clean[, -c(7, 8)] 

# Split into Training (65%) and Testing (35%)
set.seed(04625)
train.prop <- 0.65
train.cases <- sample(nrow(fb_model_df), nrow(fb_model_df) * train.prop)
fb.train <- fb_model_df[train.cases, ]
fb.test  <- fb_model_df[-train.cases, ]

# MODEL 1: NAIVE BAYES (Baseline)

fb.nb <- naiveBayes(Conv_Level ~ ., data = fb.train)
fb.nb.pred <- predict(fb.nb, fb.test)

print("--- NAIVE BAYES PERFORMANCE ---")
table(Predicted = fb.nb.pred, Actual = fb.test$Conv_Level)
print(paste("NB Accuracy:", round(mean(fb.nb.pred == fb.test$Conv_Level), 4)))

clusplot(fb.test[, -ncol(fb.test)], fb.nb.pred, 
         color=TRUE, shade=TRUE, labels=4, lines=0,
         main="Naive Bayes: Predicted Conversion Segments")

# MODEL 2: BALANCED RANDOM FOREST (Class Imbalance Correction)
# Find the exact size of the smallest class to balance the sampling
min_class_size <- min(table(fb.train$Conv_Level))

set.seed(11954)
fb.rf.balanced <- randomForest(Conv_Level ~ ., 
                               data = fb.train, 
                               ntree = 3000, 
                               importance = TRUE,
                               sampsize = c(min_class_size, min_class_size, min_class_size))

fb.rf.bal.pred <- predict(fb.rf.balanced, fb.test)

print("--- BALANCED RANDOM FOREST PERFORMANCE ---")
table(Predicted = fb.rf.bal.pred, Actual = fb.test$Conv_Level)
print(paste("Balanced RF Accuracy:", round(mean(fb.rf.bal.pred == fb.test$Conv_Level), 4)))
print(paste("Adjusted Rand Index:", round(adjustedRandIndex(fb.rf.bal.pred, fb.test$Conv_Level), 4)))

# PART D: STRATEGIC OUTPUTS & VISUALIZATIONS

# 1. Top Discriminating Factors (Standard Plot)
varImpPlot(fb.rf.balanced, main="Variable Importance (Balanced Model)")

# 2. Variable Importance Heatmap
imp_matrix <- t(importance(fb.rf.balanced)[ , 1:3]) # Extract Importance for classes
heatmap.2(imp_matrix, 
          key=FALSE, trace="none", dend="none",
          col=brewer.pal(9, "Purples"), 
          margins=c(10, 10), 
          main="Feature Importance by Segment")

# 3. Cluster Plot of Predictions
clusplot(fb.test[, -ncol(fb.test)], fb.rf.bal.pred, 
         color=TRUE, shade=TRUE, labels=4, lines=0,
         main="Random Forest: Predicted Conversion Segments")

# PREDICTING NEW AD PERFORMANCE

# Step 1: Create a mock "New Ad" profile
# Imagine the marketing team proposes a new $150 campaign targeting 30-34 yr old females
new_ad_campaign <- data.frame(
  age = factor("30-34", levels = levels(fb.train$age)),       # Must match training levels
  gender = factor("F", levels = levels(fb.train$gender)), # Must match training levels
  interest = 16,                                          # Example interest code
  Impressions = 200000,                                   # Estimated reach
  Clicks = 55,                                            # Estimated clicks
  Spent = 150.00                                          # Proposed budget
)

# Step 2: Feed the new ad into your Balanced Random Forest Model
predicted_outcome <- predict(fb.rf.balanced, new_ad_campaign)

# Step 3: View the Result
print(paste("The predicted conversion level for this new ad is:", predicted_outcome))

# View the probability of it landing in each category
predicted_probs <- predict(fb.rf.balanced, new_ad_campaign, type = "prob")
print("Probabilities across categories:")
print(predicted_probs)

