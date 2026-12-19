#set text(font: "New Computer Modern Sans", size: 9pt)
#set par(justify: true, spacing: 1.5em)
#set heading(numbering: "1.1")
#show heading: set block(above: 1.5em, below: 1.2em)
#show heading: set text(weight: "medium")
#show figure.caption: set text(size: 8pt)
#set figure(gap: 0.8em)

#text(size: 1.2em)[
  STAT 133 : Exploratory Data Analysis
] \ The art of storytelling Data \
_Cuatriz, Macabantad, Mana-ay, Obrero_

#v(2em)

= Background

== Heart Diseases
Heart diseases remain on top of the list of common cases of deaths all over the world and the Philippines. In 2023, roughly 9.5 million deaths globally, which is approximately 16% of the total deaths related to heart diseases and complications, was recorded (WHO, 2026). Among these recorded deaths, the most common causes include Ischemic heart disease and stroke. In the Philippine setting, Ischemic heart disease ranks number one on the list of causes of deaths in 2024 with 135 250 cases, which is approximately 19.7% of the total recorded deaths, while stroke ranks number three after cancer (PSA, 2026). Understanding current data and determining trends in the increasing cases of heart diseases in relation to different factors, such as heat index, a person's lifestyle, and physical features, is therefore important for preventing the rapid increase of this trend. Exploratory data analysis (EDA) can help with this.

== Exploratory Data Analysis
EDA is an essential component of statistical analysis and data science. It involves examining, organizing, visualizing, and interpreting datasets to uncover meaningful patterns, relationships, trends, structures, and unusual observations. In the case of heart disease, EDA can interpret existing data and trends to further improve preventive measures.

== Data Exploration
The dataset used in this paper comes from the UC Irvine Machine Learning Repository's Heart Disease collection. It contains medical records from 1988 across four databases: Cleveland, Hungary, Switzerland, and Long Beach V. The original data has 76 attributes, including the predicted attribute, but all published experiments use a subset of 14 of them.

The 14 variables are 9 categorical (sex, cp, fbs, restecg, exang, slope, ca, thal, and the outcome target) and 5 numerical (age, trestbps, chol, thalach, oldpeak). The data is complete with no missing values, but some rows are identical. The analysis is organized in five tiers, following the course guide:

+ Data profiling and preliminary exploration.
+ Correlation and association analysis, and pairwise relationships.
+ Conditional and grouped data exploration.
+ Multivariable visualization.
+ Advanced visualization.

== Methods
All figures were produced in Julia with CairoMakie for this report. Quantitative distributions are summarized with box plots that use the 1 times interquartile range (IQR) rule: whiskers reach the most extreme observations within 1.5 IQR of the box, and points beyond them are outliers. Densities use Gaussian kernel density estimates with Silverman's rule-of-thumb bandwidth, and two-dimensional densities use the product of two such kernels. Linear association is measured with the Pearson correlation coefficient r. Unless stated otherwise, plots use all 1,025 rows, following the descriptive analysis in the draft. Target 0 denotes no heart disease (orange in the figures) and target 1 denotes heart disease (purple).

= Data Profiling and Preliminary Exploration

== Variable classification
The variables are classified by measurement scale in @tab-scales. The categorical variables are treated as nominal. Some of them, such as chest pain type and the slope of the peak exercise ST segment, have an implied order, but their codes do not carry a known spacing, so they are analyzed as categories.

#figure(
  table(
    columns: (auto, 1fr, auto, auto),
    align: (left, left, left, left),
    stroke: 0.4pt,
    table.header[*Variable*][*Description*][*Abbreviation*][*Scale*],
    [Sex], [Sex of the patient (0 = female, 1 = male)], [sex], [Nominal],
    [Chest pain], [Chest pain type (0 to 3)], [cp], [Nominal],
    [Fasting blood sugar], [Fasting blood sugar above 120 mg/dl], [fbs], [Nominal],
    [Resting ECG], [Resting electrocardiographic results (0 to 2)], [restecg], [Nominal],
    [Exercise angina], [Exercise-induced angina], [exang], [Nominal],
    [ST slope], [Slope of the peak exercise ST segment (0 to 2)], [slope], [Nominal],
    [Major vessels], [Number of major vessels (0 to 4)], [ca], [Nominal],
    [Thallium test], [Thallium stress test blood-flow status (0 to 3)], [thal], [Nominal],
    [Outcome], [Angiographic heart disease diagnosis (0 = no, 1 = yes)], [target], [Nominal],
    [Age], [Age in years], [age], [Ratio],
    [Resting BP], [Resting blood pressure in mm Hg], [trestbps], [Ratio],
    [Cholesterol], [Serum cholesterol in mg/dl], [chol], [Ratio],
    [Max heart rate], [Maximum heart rate during exercise testing (bpm)], [thalach], [Ratio],
    [ST depression], [ST depression induced by exercise relative to rest (mm)], [oldpeak], [Ratio],
  ),
  caption: [Variables, descriptions, and measurement scales.],
) <tab-scales>

== Descriptive statistics
@tab-desc summarizes the five quantitative variables. Average age is 54.4 years, average resting blood pressure is 131.6 mm Hg, and average cholesterol is 246.0 mg/dl. The maximum cholesterol of 564 mg/dl sits far above the 75th percentile of 275 mg/dl. For ST depression, the mean (1.07 mm) is above the median (0.8 mm), which indicates a right-skewed distribution in which many patients have little or no depression.

#figure(
  table(
    columns: (auto, auto, auto, auto, auto, auto),
    align: (left, right, right, right, right, right),
    stroke: 0.4pt,
    table.header[*Statistic*][*age*][*trestbps*][*chol*][*thalach*][*oldpeak*],
    [Mean], [54.43], [131.61], [246.00], [149.11], [1.07],
    [Std. dev.], [9.07], [17.52], [51.59], [23.01], [1.18],
    [Min], [29], [94], [126], [71], [0.0],
    [25%], [48], [120], [211], [132], [0.0],
    [Median], [56], [130], [240], [152], [0.8],
    [75%], [61], [140], [275], [166], [1.8],
    [Max], [77], [200], [564], [202], [6.2],
  ),
  caption: [Descriptive statistics of the quantitative variables (n = 1,025).],
) <tab-desc>

#set page(columns: 2)
== Frequency distributions
@fig-freq shows the frequency distributions of the eight categorical predictors. Several are strongly imbalanced. Category 1 of sex (male) has about 715 rows, more than twice category 0 (about 310). Fasting blood sugar is 0 in about 870 rows. Exercise-induced angina is absent in about 680 rows. The number of major vessels is 0 in about 580 rows, and restecg category 2 has only about 15 rows. The thal categories 2 and 3 account for most rows, while thal category 0 is nearly empty. These imbalances matter for later grouped comparisons, because very small categories give unstable estimates.

#figure(
  image("fig03_frequency_bars_categorical.png", width: 100%),
  caption: [Frequency distributions of the categorical variables.],
) <fig-freq>

== Duplicates and outliers
The raw data contains 1,025 rows, but only 302 are unique. The 723 duplicate rows probably come from the same patients appearing in more than one source database. Duplicates inflate sample density and can bias later comparisons. The analyses below keep the duplicates so that they match the draft, and a duplicate-free version is available in the accompanying notebook.

@fig-box shows box plots of the five quantitative variables. Age has no outliers. Resting blood pressure has high outliers above about 170 mm Hg, reaching 200 mm Hg. Cholesterol has high outliers above about 390 mg/dl, including the extreme value of 564 mg/dl. Maximum heart rate has a single low outlier near 71 bpm, and ST depression has high outliers above about 4.4 mm, reaching 6.2 mm. These values are extreme but clinically plausible, so they are kept rather than removed.

#figure(
  image("fig01_boxplots_quantitative.png", width: 100%),
  caption: [Box plots of the quantitative variables. Whiskers reach 1.5 IQR, and points beyond them are outliers.],
) <fig-box>

== Distributions of quantitative variables
@fig-hist shows histograms with kernel density overlays. Age is slightly bimodal, with peaks near 43 and 58 years. Resting blood pressure is centered between 120 and 140 mm Hg, with spikes at rounded readings such as 120, 130, and 140. Cholesterol is roughly bell-shaped around 240 mg/dl, with a long right tail driven by the few values above 400 mg/dl. Maximum heart rate is left-skewed, peaking between 150 and 165 bpm. ST depression is heavily right-skewed, with the largest group of patients at or near 0 mm.

#figure(
  image("fig02_histograms_kde_quantitative.png", width: 100%),
  caption: [Histograms with kernel density estimates for the quantitative variables.],
) <fig-hist>

= Correlation and Association Analysis

== Pearson correlation matrix
@fig-corr shows the pairwise Pearson correlations. Most of the coefficients are weak. The strongest are age with maximum heart rate (r = -0.39) and maximum heart rate with ST depression (r = -0.35). Older patients tend to reach lower maximum heart rates, and patients with higher maximum heart rates tend to show less ST depression. Age also has weak positive correlations with resting blood pressure (0.27), cholesterol (0.22), and ST depression (0.21). Correlation measures only linear association, so these results describe patterns and do not establish causes.

#figure(
  image("fig04_correlation_matrix_pearson.png", width: 70%),
  caption: [Pearson correlation matrix of the quantitative variables.],
) <fig-corr>

== Pairwise relationship between age and maximum heart rate
@fig-scatter plots age against maximum heart rate, the strongest pair in the matrix. The fitted line has a slope of about -0.6 bpm per year of age (r = -0.39, r² = 0.15). Age therefore accounts for roughly 15% of the variation in maximum heart rate. The points are widely scattered around the line, so the trend describes the average pattern but predicts individual patients poorly.

#figure(
  image("fig05_scatter_age_vs_thalach_pearson.png", width: 62%),
  caption: [Age against maximum heart rate with the fitted least-squares line.],
) <fig-scatter>

== Scatterplot matrix
@fig-smat shows every pair of quantitative variables, colored by target. The histograms on the diagonal repeat the distributions in @fig-hist. The off-diagonal panels show a downward trend between age and maximum heart rate, and a weaker downward trend between maximum heart rate and ST depression. Most other pairs look like clouds without a clear line, which matches the weak coefficients in @fig-corr. The two target groups overlap in every panel, but heart disease cases (purple) sit more often at higher maximum heart rates and lower ST depression.

#figure(
  image("fig06_scatterplot_matrix_by_target.png", width: 88%),
  caption: [Scatterplot matrix of the quantitative variables, colored by target.],
) <fig-smat>

== Chest pain and heart disease
@fig-bar compares chest pain types between the two target groups. Chest pain type 0 is mostly associated with no heart disease, with about 375 cases without disease against about 125 with disease. Types 1, 2, and 3 contain more heart disease cases. Type 2 shows the largest gap, with about 220 disease cases against about 65 without. Chest pain type is therefore one of the more informative categorical variables for separating the two groups.

#figure(
  image("fig07_grouped_bar_chest_pain_by_target.png", width: 62%),
  caption: [Chest pain type counts grouped by target.],
) <fig-bar>

== Sex and heart disease
@fig-mosaic shows sex against target status. Female patients make up roughly 30% of the sample. Among them, about 72% have heart disease. Among male patients, the share is about 42%. The disease share is therefore much higher for female patients in this sample, which suggests that sex and disease status are not independent. The mosaic does not show whether this difference is statistically significant, and it also reflects the composition of the sample.

#figure(
  image("fig08_mosaic_sex_by_target.png", width: 62%),
  caption: [Mosaic plot of sex (column width) and target status (segment height within each column).],
) <fig-mosaic>

= Conditional and Grouped Data Exploration

== Grouped descriptive statistics
@tab-group compares group means by target. Maximum heart rate shows the clearest separation, averaging 158.6 bpm with heart disease against 139.1 bpm without. The mean age is lower in the heart disease group (52.4 years against 56.6). Cholesterol and resting blood pressure differ very little between the groups. These are descriptive differences only, and a formal test is needed before calling any of them a significant predictor.

#figure(
  table(
    columns: (auto, auto, auto, auto, auto),
    align: (left, right, right, right, right),
    stroke: 0.4pt,
    table.header[*Target*][*Mean age*][*Mean thalach*][*Mean chol*][*Mean trestbps*],
    [0 (no disease)], [56.57], [139.13], [251.29], [134.11],
    [1 (heart disease)], [52.41], [158.59], [240.98], [129.25],
  ),
  caption: [Group means of selected variables by target.],
) <tab-group>

== ST depression by target
@fig-viol-sym compares ST depression between the two groups with symmetric violin plots. Each violin shows the full distribution, with width proportional to density, and the box inside gives the median and IQR. The no disease group has a median near 1.4 mm and a wide spread up to about 4 mm. The heart disease group has a median near 0.2 mm, with most patients at or close to zero. The two shapes overlap in the lower range, but the heart disease distribution sits well below the no disease distribution in the middle range.

#figure(
  image("fig09_violin_symmetric_oldpeak_by_target.png", width: 62%),
  caption: [Symmetric violin plots of ST depression by target, with boxplots inside.],
) <fig-viol-sym>

== Resting blood pressure distributions
@fig-dens shows kernel density estimates of resting blood pressure for each group. The two curves overlap heavily, peaking near 125 to 130 mm Hg. The no disease group has a heavier right tail above 150 mm Hg, while the heart disease group has slightly more mass below 130 mm Hg. Resting blood pressure therefore shows only a small shift between the groups.

#figure(
  image("fig11_density_trestbps_by_target.png", width: 62%),
  caption: [Grouped kernel density estimates of resting blood pressure by target.],
) <fig-dens>

== Cholesterol distributions with rain
@fig-rain shows a raincloud plot of cholesterol by target. Each row combines a density cloud, a box with whiskers, and one dot per patient. Both groups have medians close to 240 mg/dl, and both have a long right tail with a few extreme values. The no disease group has the more visible spread toward values above 400 mg/dl. Cholesterol alone does not separate the two groups, since the clouds overlap almost entirely.

#figure(
  image("fig12_raincloud_chol_by_target.png", width: 80%),
  caption: [Raincloud plot of serum cholesterol by target. Cloud: density. Box: median and IQR. Dots: individual patients.],
) <fig-rain>

= Multivariable Visualization

== Resting blood pressure, cholesterol, age, sex, and target
@fig-multi encodes four variables in one plot: resting blood pressure (x), cholesterol (y), target (color), sex (marker shape), and age (marker size). The two groups overlap across the whole range. Larger markers, which represent older patients, are spread across the middle of the plot with no clear pattern. A few extreme cholesterol values stand apart from the rest. Adding variables this way makes the plot denser, so the conclusions here are visual rather than statistical.

#figure(
  image("fig13_scatter_multivariable_trestbps_chol.png", width: 62%),
  caption: [Multivariable scatterplot: color = target, marker = sex, size = age.],
) <fig-multi>

== Parallel coordinates
@fig-par plots each patient as a line across the five variables, normalized to the range 0 to 1 and colored by target. The heart disease lines (purple) tend to reach high normalized values on maximum heart rate and low values on ST depression. The no disease lines (orange) spread more evenly across both. The bundles overlap considerably, so the separation is only partial. The plot also shows that maximum heart rate and ST depression move in opposite directions for most patients.

#figure(
  image("fig14_parallel_coordinates_by_target.png", width: 100%),
  caption: [Parallel coordinates for the five quantitative variables, colored by target.],
) <fig-par>

== Interactive view: asymmetric violin plots
The guide's interactive multivariable requirement is met with asymmetric (split) violin plots in the accompanying notebook. Each violin is split at its center line, with the left half showing one sex and the right half showing the other, and a single box sits at the center. @fig-viol-asym shows age by target, split by sex. Among patients without heart disease, the median age is about 61 for women and about 57 for men. Among patients with heart disease, the median age is about 54 for women and about 52 for men. In both sex groups, patients with heart disease are younger at the median, and the two halves of each violin overlap substantially. The notebook lets readers change the variable, the grouping, and the split to explore other combinations.

#figure(
  image("fig10_violin_asymmetric_age_by_target_sex.png", width: 62%),
  caption: [Asymmetric violin plots of age by target. Left half: female. Right half: male. The center box shows the median and IQR of each half.],
) <fig-viol-asym>

= Advanced Visualization

== Ridge plot
@fig-ridge shows maximum heart rate by chest pain type. Each ridge is scaled to the same peak height, so the comparison is of shape rather than group size. The distribution for chest pain type 0 is broad and centered near 145 bpm. The higher chest pain types have distributions shifted toward higher heart rates, with the peak of type 3 near 165 to 175 bpm. Because the ridges are scaled, the amount of data behind each shape is not visible, and the smaller groups should be read with caution.

#figure(
  image("fig15_ridge_thalach_by_chest_pain.png", width: 70%),
  caption: [Ridge plot of maximum heart rate by chest pain type.],
) <fig-ridge>

== Hexbin plot
@fig-hex bins age against cholesterol and colors each hexagon by its count. The densest area lies between 50 and 60 years and between about 220 and 300 mg/dl. Counts drop off quickly away from that center, and the few observations above 400 mg/dl are isolated. The joint pattern is weak, which suggests that age and cholesterol have little shared structure in this sample.

#figure(
  image("fig16_hexbin_age_vs_chol.png", width: 62%),
  caption: [Hexbin plot of age against serum cholesterol. Color shows the count per hexagon.],
) <fig-hex>

== Two-dimensional density
@fig-dens2d shows two-dimensional density estimates of age against ST depression, one panel per target group. In the no disease group, the density peaks at ages 55 to 62 with ST depression between about 0 and 1.5 mm. In the heart disease group, the density peaks at younger ages, around 42 to 55, with ST depression close to zero. The two panels therefore show that patients with heart disease in this sample tend to be younger and to have less ST depression.

#figure(
  image("fig17_density2d_age_vs_oldpeak_by_target.png", width: 100%),
  caption: [Two-dimensional density of age against ST depression by target. Orange: no disease. Purple: heart disease.],
) <fig-dens2d>

= Discussion

The analysis points to three main patterns. First, maximum heart rate and ST depression are the most useful quantitative variables for separating the two groups, with lower maximum heart rate and higher ST depression more common in the no disease group. Second, chest pain type and sex show large differences in disease share, which is consistent with their role as strong categorical predictors. Third, the quantitative variables are only weakly correlated with each other, so no single pair explains the outcome.

The results also have limitations. The analysis is descriptive and observational. No formal hypothesis tests were run, and the differences in group means and shares should not be treated as significant effects without them. The dataset contains 723 duplicate rows, and the results may change once duplicates are removed. Several categorical codes, such as chest pain type, are treated as nominal even though some have an implied order. Finally, the data come from 1988 and a limited set of sites, so the findings may not generalize to current populations.

Future work should test the group differences formally, examine the duplicate-free data, and model the outcome with several variables at once.
