
% More discussions are exitsed in the following published papers
% Sulaiman Z. Almutairi, Abdullah M. Shaheen, "A Kangaroo Escape Optimizer-Enabled Fractional-Order PID Controller for Enhancing Dynamic Stability in Multi-area Power Systems", Fractal and Fractional, 2025
% A. S. Aljumah, M. H. Alqahtani, A. R. Ginidi, and A. M. Shaheen, “A novel Kangaroo Escape Algorithm for efficient combined heat and power economic dispatch: Feasibility analysis and validations,” Energy Reports, vol. 14, pp. 2535–2556, Dec. 2025, doi: 10.1016/J.EGYR.2025.09.016.

clc
clear
Algorithm = menu('What is your favorite Algorithm?', ...
                   'Kangeroo Escape optimizer Technique (KET)', 'Rime Ice optimizer (RIME)', 'Particle Swarm optimizer (PSO)', 'Mantis Shrimp Optimization Algorithm (MShoa)', 'Walrus optimizer (WO)', 'Water Uptake and Transport in Plants (WUTP)');
                     
if Algorithm==1
        Tool='Kangeroo Escape optimizer'
elseif Algorithm==2
        Tool='Rime Ice optimizer'
elseif Algorithm==3
        Tool='Particle Swarm optimizer'
elseif Algorithm==4
        Tool='Mantis Shrimp Optimization Algorithm'
elseif Algorithm==5
        Tool='Walrus optimizer'
elseif Algorithm==6
        Tool='Water Uptake and Transport in Plants'
end

Trials=50;

tic
for run_No=1:Trials
numKangaroos = 50;
numIterations = 300;
dim = 7;
lb = [2.6 0.7 17 7.3 7.3 2.9 5];
ub = [3.6 0.8 28 8.3 8.3 3.9 5.5];

if Algorithm==1
        [optSolution, optScore, convergenceCurve] = KET(numKangaroos, numIterations, dim, lb, ub);
elseif Algorithm==2
        [optSolution, optScore, convergenceCurve] = RIME(numIterations,numKangaroos,  dim, lb, ub);
elseif Algorithm==3
        [optSolution, optScore, convergenceCurve] = PSO(numIterations,numKangaroos,  dim, lb, ub);
elseif Algorithm==4
        [optSolution, optScore, convergenceCurve] = MShOA(numIterations,numKangaroos,  dim, lb, ub);
elseif Algorithm==5
        [optSolution, optScore, convergenceCurve] = WO(numIterations,numKangaroos,  dim, lb, ub);
elseif Algorithm==6
        [optSolution, optScore, convergenceCurve] = WUTP(numIterations,numKangaroos,  dim, lb, ub);
end
run_No;
optScore;
Fitness(run_No)=optScore;
Solutions_Opt(:,run_No)=optSolution';
% Convergence_curve_store(:,run_No)=convergenceCurve';
end
toc

CPUtime=toc/Trials
% Convergence_curve_plot = min(Convergence_curve_store);
% figure,semilogy(Convergence_curve_plot(1,:),'LineWidth',2); xlabel('Iteration'); ylabel('Best score of the OF (V^2)');

ff1=min(Fitness);
ff2=mean(Fitness);
ff3=max(Fitness);
ff4=std(Fitness);

fprintf('Minimum Fitness: %.4f\n', ff1);
fprintf('Mean Fitness: %.4f\n', ff2);
fprintf('Maximum Fitness: %.4f\n', ff3);
fprintf('STD of Fitness: %.4f\n', ff4);

data=Fitness;
n = length(data);             % Number of samples (50)
x_bar = mean(data);           % Sample mean
s = std(data);                % Sample standard deviation
alpha = 0.05;                 % For 95% confidence

% t-distribution critical value
t_crit = tinv(1 - alpha/2, n - 1);

% Margin of error
margin = t_crit * s / sqrt(n);

% Confidence interval
CI_lower = x_bar - margin;
CI_upper = x_bar + margin;
CI_data1=[CI_lower, CI_upper];
fprintf('95%% Confidence Interval: [%.4f, %.4f]\n', CI_lower, CI_upper);

alpha = 0.1;                 % For 95% confidence

% t-distribution critical value
t_crit = tinv(1 - alpha/2, n - 1);

% Margin of error
margin = t_crit * s / sqrt(n);

% Confidence interval
CI_lower = x_bar - margin;
CI_upper = x_bar + margin;
CI_data2=[CI_lower, CI_upper];
fprintf('90%% Confidence Interval: [%.4f, %.4f]\n', CI_lower, CI_upper);

alpha = 0.15;                 % For 95% confidence

% t-distribution critical value
t_crit = tinv(1 - alpha/2, n - 1);

% Margin of error
margin = t_crit * s / sqrt(n);

% Confidence interval
CI_lower = x_bar - margin;
CI_upper = x_bar + margin;
CI_data3=[CI_lower, CI_upper];
fprintf('85%% Confidence Interval: [%.4f, %.4f]\n', CI_lower, CI_upper);

alpha = 0.2;                 % For 95% confidence

% t-distribution critical value
t_crit = tinv(1 - alpha/2, n - 1);

% Margin of error
margin = t_crit * s / sqrt(n);

% Confidence interval
CI_lower = x_bar - margin;
CI_upper = x_bar + margin;
CI_data4=[CI_lower, CI_upper];
fprintf('80%% Confidence Interval: [%.4f, %.4f]\n', CI_lower, CI_upper);

alpha = 0.25;                 % For 95% confidence

% t-distribution critical value
t_crit = tinv(1 - alpha/2, n - 1);

% Margin of error
margin = t_crit * s / sqrt(n);

% Confidence interval
CI_lower = x_bar - margin;
CI_upper = x_bar + margin;
CI_data5=[CI_lower, CI_upper];
fprintf('75%% Confidence Interval: [%.4f, %.4f]\n', CI_lower, CI_upper);

alpha = 0.3;                 % For 95% confidence

% t-distribution critical value
t_crit = tinv(1 - alpha/2, n - 1);

% Margin of error
margin = t_crit * s / sqrt(n);

% Confidence interval
CI_lower = x_bar - margin;
CI_upper = x_bar + margin;
CI_data6=[CI_lower, CI_upper];
fprintf('70%% Confidence Interval: [%.4f, %.4f]\n', CI_lower, CI_upper);



% Confidence Interval Data
CI_levels = [95, 90, 85, 80, 75, 70];
CI_data = [
    CI_data1;  % 95%
    CI_data2;  % 90%
    CI_data3  % 85%
    CI_data4;  % 80%
    CI_data5;  % 75%
    CI_data6   % 70%
];

% Split into lower and upper bounds
lower_bounds = CI_data(:,1);
upper_bounds = CI_data(:,2);

% Plot vertical bars for each CI
figure('Color', 'w'); hold on;
colors = lines(length(CI_levels));

for i = 1:length(CI_levels)
    x = CI_levels(i);  % Confidence level on x-axis
    y1 = lower_bounds(i);
    y2 = upper_bounds(i);
    plot([x x], [y1 y2], '-', 'LineWidth', 6, 'Color', colors(i,:));
  % Add CI range text above the bar
  y_mid = (y1 + y2) / 2;
  text(x, y_mid, sprintf('[%.2f, %.2f]', y1, y2), 'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'top', 'Rotation', 90, 'FontSize', 10);
end

% Add connecting lines for lower and upper boundaries
plot(CI_levels, lower_bounds, '--k', 'LineWidth', 2);  % Lower limit curve
plot(CI_levels, upper_bounds, '--k', 'LineWidth', 2);  % Upper limit curve

% Labels and formatting
xlabel('Confidence Level (%)', 'FontWeight', 'bold', 'FontSize', 12);
ylabel('Value', 'FontWeight', 'bold', 'FontSize', 12);
title(Tool, 'FontWeight', 'bold', 'FontSize', 13);
grid on;
box on;

% Axis thickness
ax = gca;
