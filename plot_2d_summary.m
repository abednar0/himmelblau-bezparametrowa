function plot_2d_summary(test, lb, ub, start_points, results_all, unique_minima)
% Wizualizacja wyników Grid Search dla NFFM

f = test.f;
N = 250;
x1 = linspace(lb(1), ub(1), N);
x2 = linspace(lb(2), ub(2), N);
[X1, X2] = meshgrid(x1, x2);
Z = zeros(size(X1));

for i = 1:N
    for j = 1:N
        Z(j,i) = f([X1(j,i); X2(j,i)]);
    end
end

figure;
% Skala logarytmiczna dla lepszej widoczności dołków
Z_log = log10(Z + 1e-6); 
contourf(X1, X2, Z_log, 40); 
colorbar; hold on;
xlabel('x_1'); ylabel('x_2');

% Tytuł z informacją o najlepszym wyniku
best_overall = min([results_all.best_f]);
title(sprintf('%s (Grid %dx%d) | Global min f = %.3g', ...
    test.name, sqrt(size(start_points,2)), sqrt(size(start_points,2)), best_overall));

% 1. Rysuj punkty startowe (siatka)
plot(start_points(1,:), start_points(2,:), 'k.', 'MarkerSize', 8, 'DisplayName', 'Start Points');

% 2. Rysuj punkty końcowe wszystkich prób
end_points = [results_all.best_x];
plot(end_points(1,:), end_points(2,:), 'rx', 'MarkerSize', 8, 'LineWidth', 1, 'DisplayName', 'Local Results');

% 3. Rysuj UNIKALNE minima globalne (duże gwiazdy)
plot(unique_minima(1,:), unique_minima(2,:), 'wp', 'MarkerSize', 15, ...
    'MarkerFaceColor', 'y', 'DisplayName', 'Global Minima');

% Dodaj etykiety do minimów globalnych
for k = 1:size(unique_minima, 2)
    text(unique_minima(1,k), unique_minima(2,k)+0.3, sprintf(' MG%d', k), ...
        'Color', 'w', 'FontWeight', 'bold', 'FontSize', 10);
end

legend('show', 'Location', 'best');
hold off;
end