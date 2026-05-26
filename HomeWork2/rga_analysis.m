% rga_analysis.m
% RGA Variations Analysis
clear; clc; close all;

pop_size = 50;
max_gen = 100;
cr = 0.8;
mr = 0.1;
fitness_func = @(x) -15*sin(2*x).^2 - (x-2).^2 + 160;

disp('Starting RGA Variations Analysis...');
sel_names = {'Roulette', 'Tournament'};
cx_names = {'PullAway', 'GetCloser'};
% For Mutation, we will test 3 different S values
S_values = [0.1, 1.0, 3.0];
mut_names = {'S_0.1', 'S_1.0', 'S_3.0'};

results = struct();
counter = 1;

for s = 1:2
    for c = 1:2
        for m = 1:3
            fprintf('Running RGA: Sel=%s, Cx=%s, Mut=%s...\n', sel_names{s}, cx_names{c}, mut_names{m});
            
            [best_x, best_fit, history] = run_rga_var(pop_size, cr, mr, max_gen, fitness_func, s, c, S_values(m));
            
            results(counter).sel = sel_names{s};
            results(counter).cx = cx_names{c};
            results(counter).mut = mut_names{m};
            results(counter).best_x = best_x;
            results(counter).best_fit = best_fit;
            
            % Plotting
            fig = figure('Name', sprintf('RGA %s-%s-%s', sel_names{s}, cx_names{c}, mut_names{m}), 'Color', 'w');
            plot(1:max_gen, history, 'r-', 'LineWidth', 1.5);
            title(sprintf('RGA: %s Sel, %s Cx, Mut(S=%.1f)\nBest f(x)=%.4f', sel_names{s}, cx_names{c}, S_values(m), best_fit), 'Color', 'k');
            xlabel('Generation', 'Color', 'k'); ylabel('Best Fitness', 'Color', 'k');
            grid on;
            set(gca, 'Color', 'w', 'XColor', 'k', 'YColor', 'k');
            
            drawnow;
            pause(0.5); 
            
            filename = sprintf('RGA_%s_%s_%s.png', sel_names{s}, cx_names{c}, mut_names{m});
            saveas(fig, filename);
            close(fig);
            
            counter = counter + 1;
        end
    end
end

disp('Simulation complete. 12 images saved.');

% Display Results in Command Window
disp(' ');
disp('--- Final Results for RGA Combinations ---');
for i = 1:length(results)
    fprintf('%-10s | %-10s | %-10s -> Best X: %7.4f, Max f(X): %8.4f\n', ...
        results(i).sel, results(i).cx, results(i).mut, results(i).best_x, results(i).best_fit);
end


% =========================================================================
function [best_x, best_fit, history] = run_rga_var(pop_size, cr, mr, max_gen, fitness_func, sel_type, cx_type, S_val)
    pop = -10 + 20 * rand(pop_size, 1);
    history = zeros(max_gen, 1);
    
    for gen = 1:max_gen
        % Evaluation
        fitness = fitness_func(pop);
        
        % Prevent negative fitness for roulette wheel
        min_fit = min(fitness);
        if min_fit < 0
            fit_adj = fitness - min_fit + 1e-5;
        else
            fit_adj = fitness;
        end
        
        [best_fit, idx] = max(fitness);
        best_x = pop(idx);
        history(gen) = best_fit;
        
        % Selection
        new_pop = zeros(size(pop));
        if sel_type == 1 % Roulette Wheel
            prob = fit_adj / sum(fit_adj);
            cum_prob = cumsum(prob);
            for i = 1:pop_size
                r = rand();
                idx = find(cum_prob >= r, 1, 'first');
                new_pop(i) = pop(idx);
            end
        elseif sel_type == 2 % Tournament
            for i = 1:pop_size
                idx1 = randi([1, pop_size]);
                idx2 = randi([1, pop_size]);
                if fit_adj(idx1) > fit_adj(idx2)
                    new_pop(i) = pop(idx1);
                else
                    new_pop(i) = pop(idx2);
                end
            end
        end
        pop = new_pop;
        
        % Crossover
        for i = 1:2:pop_size-1
            if rand() < cr
                p1 = pop(i);
                p2 = pop(i+1);
                r_val = rand();
                
                if cx_type == 1 % Pull away (Extrapolation)
                    % Push children outside of [p1, p2]
                    dist = abs(p1 - p2);
                    if p1 < p2
                        pop(i) = p1 - r_val * dist;
                        pop(i+1) = p2 + r_val * dist;
                    else
                        pop(i) = p1 + r_val * dist;
                        pop(i+1) = p2 - r_val * dist;
                    end
                elseif cx_type == 2 % Get closer (Interpolation)
                    % Children are between [p1, p2]
                    pop(i) = r_val * p1 + (1 - r_val) * p2;
                    pop(i+1) = (1 - r_val) * p1 + r_val * p2;
                end
            end
        end
        
        % Boundary Check after Crossover
        pop = max(min(pop, 10), -10);
        
        % Mutation: X' = X + S * random noise
        for i = 1:pop_size
            if rand() < mr
                % random noise can be normally distributed (randn) or uniformly distributed
                % We use randn() to allow exploring nearby spaces
                pop(i) = pop(i) + S_val * randn(); 
            end
        end
        
        % Boundary Check after Mutation
        pop = max(min(pop, 10), -10);
    end
end
