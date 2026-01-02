function result = run_nffm_nm(f, x0, lb, ub, nmOpts, params)
% run_nffm_nm  NFFM-like filled-function search using Nelder–Mead (fminsearch)
%
% Flow:
% 1) minimize f from x0 -> local minimum xk
% 2) define filled function Psi at xk (parameter-free NFFM)
% 3) for growing step delta, try multiple deterministic directions (axes + diagonals)
%    minimize Psi from x_start = xk + delta*d -> x_p
%    then minimize f from x_p -> x_f
%    accept if f(x_f) improves
% 4) repeat until no improvement or max iterations reached
%
% Inputs:
%   f       - function handle, accepts n-vector
%   x0      - start point (n x 1)
%   lb, ub  - box bounds (n x 1)
%   nmOpts  - optimset options for fminsearch
%   params  - struct with fields:
%       delta_list, epsImprove, boundPenalty
%
% Output:
%   result struct: best_x, best_f, accepted_x, accepted_f, iterations

n = numel(x0);
range = ub - lb;

% Inicjalizacja liczników kosztów
total_simplex_iters = 0; % Ile razy fminsearch przesunął trójkąt
total_func_evals    = 0; % Ile razy policzono wartość funkcji

% Objective with soft box penalty
f_box = @(x) f(x) + boundary_penalty(x, lb, ub, params.boundPenalty);

% Step 1: local minimization of original f
% Pobieramy strukturę 'output' (4. argument)
[xk, fk, ~, output] = fminsearch(@(x) f_box(x), x0, nmOpts);

% Sumujemy koszt startowy
total_simplex_iters = total_simplex_iters + output.iterations;
total_func_evals    = total_func_evals    + output.funcCount;

accepted_x = xk;
accepted_f = fk;

best_x = xk;
best_f = fk;

% Deterministic directions
dirs = build_directions(n);

% Licznik pętli zewnętrznych (restartów)
outer_iterations = 0;
max_main_iters = 200; 

while outer_iterations < max_main_iters
    outer_iterations = outer_iterations + 1;
    
    psi_box = @(x) psi_nffm(x, xk, fk, f, lb, ub, params);
    improved = false;

    for a0 = 1:numel(params.delta_list)
        delta = params.delta_list(a0);

        for id = 1:size(dirs,2)
            d = dirs(:,id);
            scale_factor = 1 / max(abs(d)); 
            x_start = xk + delta * (d .* range) * scale_factor;

            if any(x_start < lb - 10*range) || any(x_start > ub + 10*range)
                continue;
            end

            % --- Minimalizacja PSI ---
            [x_p, ~, ~, out_psi] = fminsearch(@(x) psi_box(x), x_start, nmOpts);
            
            % Doliczamy koszt PSI
            total_simplex_iters = total_simplex_iters + out_psi.iterations;
            total_func_evals    = total_func_evals    + out_psi.funcCount;

            % --- Minimalizacja F (z nowego punktu) ---
            [x_f, f_new, ~, out_f] = fminsearch(@(x) f_box(x), x_p, nmOpts);
            
            % Doliczamy koszt F
            total_simplex_iters = total_simplex_iters + out_f.iterations;
            total_func_evals    = total_func_evals    + out_f.funcCount;

            if f_new < fk - params.epsImprove
                xk = x_f;
                fk = f_new;

                accepted_x(:,end+1) = xk; %#ok<AGROW>
                accepted_f(end+1)   = fk; %#ok<AGROW>

                if fk < best_f
                    best_f = fk;
                    best_x = xk;
                end

                improved = true;
                break;
            end
        end

        if improved
            break; 
        end
    end

    if ~improved
        break;
    end
end

% Zapisujemy wszystkie statystyki do wyniku
result.best_x = best_x;
result.best_f = best_f;
result.accepted_x = accepted_x;
result.accepted_f = accepted_f;
result.outer_iterations = outer_iterations;
result.total_simplex_iters = total_simplex_iters;
result.total_func_evals = total_func_evals;

end