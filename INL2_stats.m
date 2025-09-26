% Data from Table 2
programmer_data = [
    1, 104, 71.3;
    2, 102, 110;
    3, 159, 178;
    4, 168, 153;
    5, 150, 120;
    6, 151, 174;
    7, 111, 94.9;
    8, 105, 86.1;
    9, 137, 115;
    10, 124, 175
];

% Rearranging data based on Table 1 (experimental design)
% Columns are: Programmer ID, Time Prog-1, Time Prog-2
% Order in Table 1 is crucial:
% P1,3,4,7,9: IDE-A for Prog-1, IDE-B for Prog-2
% P2,5,6,8,10: IDE-A for Prog-2, IDE-B for Prog-1

times_IDE_A = zeros(10, 1);
times_IDE_B = zeros(10, 1);

% Populating times for IDE-A and IDE-B
for i = 1:10
    programmer_id = programmer_data(i, 1);
    time_prog1 = programmer_data(i, 2);
    time_prog2 = programmer_data(i, 3);

    if ismember(programmer_id, [1, 3, 4, 7, 9])
        % Programmers 1,3,4,7,9: IDE-A for Prog-1, IDE-B for Prog-2
        times_IDE_A(i) = time_prog1;
        times_IDE_B(i) = time_prog2;
    elseif ismember(programmer_id, [2, 5, 6, 8, 10])
        % Programmers 2,5,6,8,10: IDE-A for Prog-2, IDE-B for Prog-1
        times_IDE_A(i) = time_prog2;
        times_IDE_B(i) = time_prog1;
    end
end

% Descriptive statistics
mean_IDE_A = mean(times_IDE_A);
median_IDE_A = median(times_IDE_A);
std_IDE_A = std(times_IDE_A);

mean_IDE_B = mean(times_IDE_B);
median_IDE_B = median(times_IDE_B);
std_IDE_B = std(times_IDE_B);

fprintf('--- Descriptive Statistics ---\n');
fprintf('IDE-A: Mean = %.2f, Median = %.2f, Std Dev = %.2f\n', mean_IDE_A, median_IDE_A, std_IDE_A);
fprintf('IDE-B: Mean = %.2f, Median = %.2f, Std Dev = %.2f\n', mean_IDE_B, median_IDE_B, std_IDE_B);

% Visualizations

% 1. Box plots
figure;
boxplot([times_IDE_A, times_IDE_B], {'IDE-A', 'IDE-B'});
title('Box Plot of Development Times for IDE-A vs. IDE-B');
ylabel('Time (in minutes)');
grid on;

% 2. Histograms
figure;
subplot(1, 2, 1);
histogram(times_IDE_A);
title('Histogram for IDE-A');
xlabel('Time (in minutes)');
ylabel('Frequency');

subplot(1, 2, 2);
histogram(times_IDE_B);
title('Histogram for IDE-B');
xlabel('Time (in minutes)');
ylabel('Frequency');

% 3. Scatter plot (comparing individual performance - this is 'paired' at the programmer level)
% We create 'paired' data so that each programmer has one time for IDE-A and one for IDE-B
% Although they are not the same programs, the idea is to see consistency
figure;
scatter(times_IDE_A, times_IDE_B, 'filled');
xlabel('Time with IDE-A (min)');
ylabel('Time with IDE-B (min)');
title('Scatter Plot of Development Times: IDE-A vs. IDE-B (Paired by Programmer)');
refline(1, 0); % Adds a reference line y=x to make differences easier to see
grid on;
axis equal; % Ensures that the axes have the same scale

% Calculating differences for normality check of differences
differences = times_IDE_A - times_IDE_B;
figure;
histogram(differences);
title('Histogram of Differences (Time IDE-A - Time IDE-B)');
xlabel('Difference in Time (min)');
ylabel('Frequency');

% Normality check of differences
differences = times_IDE_A - times_IDE_B;

% Lilliefors test for normality (suitable for small samples)
[h_normality, p_normality] = lillietest(differences);

fprintf('\n--- Normality Check of Differences ---\n');
if h_normality == 0
    fprintf('Lilliefors test p-value = %.4f. We do not reject the null hypothesis of normality. (Differences are normally distributed).\n', p_normality);
    chosen_test = 'Paired t-test';
else
    fprintf('Lilliefors test p-value = %.4f. We reject the null hypothesis of normality. (Differences are NOT normally distributed).\n', p_normality);
    chosen_test = 'Wilcoxon Signed-Rank Test';
end
fprintf('Chosen test: %s\n', chosen_test);

% Running the selected statistical test
if strcmp(chosen_test, 'Paired t-test')
    [h, p, ci, stats] = ttest(times_IDE_A, times_IDE_B); % ttest for paired samples
    fprintf('\n--- Paired t-test Results ---\n');
    fprintf('t-stat = %.2f, df = %d\n', stats.tstat, stats.df);
else % Wilcoxon Signed-Rank Test
    [p, h, stats] = signrank(times_IDE_A, times_IDE_B); % signrank for paired samples
    fprintf('\n--- Wilcoxon Signed-Rank Test Results ---\n');
    fprintf('Z-value (approximate for large samples) = %.2f\n', stats.zval); % Z-value is for larger samples, for small samples only p-value is key
end

fprintf('P-value = %.4f\n', p);

alpha = 0.05; % Significance level
if p < alpha
    fprintf('P-value (%.4f) is less than the significance level (%.2f). We reject the null hypothesis.\n', p, alpha);
    fprintf('There is a statistically significant difference in development time between IDE-A and IDE-B.\n');
else
    fprintf('P-value (%.4f) is greater than the significance level (%.2f). We do not reject the null hypothesis.\n', p, alpha);
    fprintf('There is no statistically significant difference in development time between IDE-A and IDE-B.\n');
end

% Interpretation of results
if mean_IDE_A < mean_IDE_B
    fprintf('IDE-A is faster on average.\n');
elseif mean_IDE_B < mean_IDE_A
    fprintf('IDE-B is faster on average.\n');
else
    fprintf('Average times are similar.\n');
end

fprintf('\n--- Interpretation for the study goal ---\n');
if p < alpha
    fprintf('This result implies that one of the IDEs significantly improves programmer efficiency compared to the other. [cite: 4.1, 4.2]\n');
    fprintf('Based on the mean values (IDE-A: %.2f, IDE-B: %.2f), it appears that IDE-%s is more efficient.\n', mean_IDE_A, mean_IDE_B, (mean_IDE_A < mean_IDE_B)*'A' + (mean_IDE_B < mean_IDE_A)*'B' + (mean_IDE_A == mean_IDE_B)*'Both');
else
    fprintf('This result implies that there is not enough evidence to conclude that one of the IDEs significantly improves programmer efficiency compared to the other. [cite: 4.1, 4.2]\n');
    fprintf('It is possible that both IDEs are equally efficient, or that the experiment had insufficient statistical power to detect a smaller difference.\n');
end