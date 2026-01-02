clc; close all;
addpath(genpath(fileparts(mfilename('fullpath'))));

% ==== KONFIGURACJA PROBLEMU ====
% Używamy Himmelblau, bo ma 4 minima globalne - idealne do testu siatki!
test.name = 'Himmelblau 2D';
test.f    = @himmelblau_2d;
test.n    = 2;

lb = [-6; -6];
ub = [ 6;  6];

% ==== KONFIGURACJA SIATKI (GRID) ====
% Ile punktów na wymiar? (np. 3 oznacza siatkę 3x3 = 9 punktów)
pts_per_dim = 3; 

% Generowanie siatki deterministycznej w oparciu o dziedzinę
% Używamy linspace z marginesem, żeby nie startować idealnie na krawędzi
margin = 0.05 * (ub - lb);
lin_dims = cell(1, test.n);
for k = 1:test.n
    lin_dims{k} = linspace(lb(k) + margin(k), ub(k) - margin(k), pts_per_dim);
end
[G{1:test.n}] = ndgrid(lin_dims{:});

% Spłaszczamy siatkę do macierzy [n x liczba_punktów]
start_points = zeros(test.n, numel(G{1}));
for k = 1:test.n
    start_points(k,:) = G{k}(:);
end

fprintf('Uruchamianie algorytmu dla %d punktów startowych...\n', size(start_points, 2));

% ==== USTAWIENIA OPTYMALIZATORA ====
nmOpts = optimset('Display','off', ...
                  'MaxIter',2000, ...
                  'MaxFunEvals',20000, ...
                  'TolX',1e-8, ...
                  'TolFun',1e-10);

n_steps = 10;
deltas_log = logspace(log10(0.01), log10(0.8), n_steps);
params.delta_list = unique(sort([deltas_log, 0.6, 1.0]));
params.epsImprove = 1e-10;
params.boundPenalty = 1e6;

% ==== PĘTLA PO PUNKTACH SIATKI ====
results_all = struct('best_x', {}, 'best_f', {}, 'iterations', {});

for i = 1:size(start_points, 2)
    x0 = start_points(:, i);
    
    % Uruchamiamy Twój silnik NFFM dla danego punktu
    res = run_nffm_nm(test.f, x0, lb, ub, nmOpts, params);
    
    % Zapisujemy wynik
    results_all(i).best_x = res.best_x;
    results_all(i).best_f = res.best_f;
    results_all(i).iterations = res.outer_iterations;
    
    fprintf('Punkt %2d/%d: Start=%.2f,%.2f -> Min=%.6g (Iter: %d)\n', ...
        i, size(start_points,2), x0(1), x0(2), res.best_f, res.outer_iterations);
end

% ==== ANALIZA WYNIKÓW (KLASTROWANIE) ====
fprintf('\n--- ANALIZA WYNIKÓW ---\n');

% 1. Znajdź najlepszą wartość ze wszystkich prób
all_f = [results_all.best_f];
global_min_val = min(all_f);

% 2. Wybierz kandydatów bliskich minimum globalnemu (tolerancja wartości)
tol_f = 1e-4; 
candidates_idx = find(all_f <= global_min_val + tol_f);

% 3. Grupuj punkty leżące blisko siebie (tolerancja przestrzenna)
unique_minima = [];
tol_x = 1e-2;

for idx = candidates_idx
    x_cand = results_all(idx).best_x;
    
    is_new = true;
    for u = 1:size(unique_minima, 2)
        % Jeśli punkt jest blisko już zapisanego, ignorujemy go
        if norm(x_cand - unique_minima(:,u)) < tol_x
            is_new = false;
            break;
        end
    end
    
    if is_new
        unique_minima = [unique_minima, x_cand]; %#ok<AGROW>
    end
end

num_globals = size(unique_minima, 2);
fprintf('Znaleziono %d unikalnych minimów globalnych (f ~= %.6g):\n', ...
    num_globals, global_min_val);

for k = 1:num_globals
    fprintf('  Minimum %d: %s\n', k, mat2str(unique_minima(:,k), 5));
end

if num_globals > 1
    fprintf('\nWNIOSEK: Funkcja posiada wiele minimów globalnych!\n');
else
    fprintf('\nWNIOSEK: Funkcja posiada jedno wyraźne minimum globalne.\n');
end

% ==== WIZUALIZACJA ====
if test.n == 2
    plot_2d_summary(test, lb, ub, start_points, results_all, unique_minima);
end